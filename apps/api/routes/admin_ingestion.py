"""Admin ingestion: geographic and scientific runs, jobs, schedules, scheduler tick."""

import hashlib
import logging
from collections import Counter
from datetime import UTC, datetime, timedelta
from typing import Annotated, Any, Literal
from urllib.parse import urlsplit
from uuid import uuid4

from fastapi import APIRouter, Header, HTTPException, status
from pydantic import AwareDatetime, BaseModel, Field, ValidationError

from apps.api.dependencies.container import get_container
from apps.api.routes.admin_common import (
    _admin_client,
    _parse_datetime,
    _require_admin,
    _require_scheduler_token,
)
from apps.api.routes.admin_notifications import run_early_warning
from packages.core.application.services.list_nearby_radar_places import bounding_box
from packages.core.domain.geo.models import Coordinates, haversine_distance_km

router = APIRouter(prefix="/admin", tags=["admin"])
logger = logging.getLogger(__name__)


def _failure_text(code: str, exc: BaseException, reference: str | None = None) -> str:
    """What a failed run tells the client and the job tables (which the portal shows): a fixed
    code, the exception's type and a reference to the log line. Never `str(exc)`: a database or
    provider message can carry internal details (passive security review 8/12/2026). An
    HTTPException of ours already says only what we wrote."""
    if isinstance(exc, HTTPException):
        return str(exc.detail)
    reference = reference or uuid4().hex[:12]
    kind = type(exc).__name__
    logger.warning("admin ingestion failed: %s (%s), ref %s", code, kind, reference)
    return f"{code} ({kind}), ref {reference}"


class GeographicAreaRequest(BaseModel):
    latitude: float = Field(ge=-90, le=90)
    longitude: float = Field(ge=-180, le=180)
    # No largest radius: the team decides it in the portal, and the map shows it.
    radius_km: float = Field(gt=0, allow_inf_nan=False)


class GeographicZoneRequest(GeographicAreaRequest):
    """A circle, for the events and, with a file (`place_sources`), for the places too."""

    source_key: str | None = Field(default=None, min_length=3, max_length=60)


class WholeFileRequest(BaseModel):
    """Everything in one file: a country, or a region that has its own file."""

    source_key: str = Field(min_length=3, max_length=60)
    whole: Literal[True] = True


class CountrySpreadRequest(BaseModel):
    """Many countries at once, each at its own day and hour: the first at [first_run_at], the
    next ones [gap_hours] later each."""

    source_keys: list[Annotated[str, Field(min_length=3, max_length=60)]] = Field(
        min_length=1, max_length=300
    )
    first_run_at: AwareDatetime
    gap_hours: int = Field(ge=0, le=8760)
    interval_hours: int = Field(ge=1, le=8760)


class ScientificDiscoveryRequest(BaseModel):
    query: str = Field(min_length=2, max_length=500)
    species: Literal[
        "dog",
        "cat",
        "small_mammal",
        "bird",
        "reptile_amphibian",
        "fish",
        "other",
    ] = "dog"
    intent: Literal[
        "clinical_question",
        "nutrition_question",
        "behavior_question",
        "preventive_care",
    ] = "clinical_question"
    max_results: int = Field(default=10, ge=1, le=20)


class AdminScheduleRequest(BaseModel):
    name: str = Field(min_length=2, max_length=120)
    engine: Literal["geographic", "scientific"]
    interval_hours: int = Field(ge=1, le=8760)
    payload: dict[str, Any]
    enabled: bool = True
    run_immediately: bool = False
    # Day and hour of the first run; the next ones follow every `interval_hours`.
    first_run_at: AwareDatetime | None = None


class AdminScheduleUpdateRequest(BaseModel):
    name: str = Field(min_length=2, max_length=120)
    interval_hours: int = Field(ge=1, le=8760)
    payload: dict[str, Any]
    first_run_at: AwareDatetime | None = None


class AdminScheduleActionRequest(BaseModel):
    action: Literal["enable", "disable", "run_now", "delete"]


_SCIENTIFIC_DISCOVERY_HOSTS = frozenset(
    {
        "doi.org",
        "europepmc.org",
        "openalex.org",
        "pmc.ncbi.nlm.nih.gov",
        "pubmed.ncbi.nlm.nih.gov",
    }
)


def _retrieve_scientific_evidence(request: ScientificDiscoveryRequest) -> tuple[Any, list[Any]]:
    from packages.core.application.ports.evidence_retriever import (
        EvidenceRetrievalRequest,
    )

    container = get_container()
    evidence = container.evidence_retriever.retrieve(
        EvidenceRetrievalRequest(
            query=request.query,
            species=request.species,
            intent=request.intent,
            max_results=request.max_results,
        )
    )
    return container, evidence


def _scientific_domain_host(
    source_url: str | None,
    doi: str | None,
    pmid: str | None,
) -> str | None:
    host = ""
    if source_url:
        try:
            host = (urlsplit(source_url).hostname or "").lower()
        except ValueError:
            host = ""
    if host in _SCIENTIFIC_DISCOVERY_HOSTS:
        return host
    if pmid:
        return "pubmed.ncbi.nlm.nih.gov"
    if doi:
        return "doi.org"
    return None


def _scientific_canonical_url(
    source_url: str | None,
    doi: str | None,
    pmid: str | None,
) -> str | None:
    if doi:
        normalized = doi.strip().lower()
        for prefix in ("https://doi.org/", "http://doi.org/", "doi:"):
            if normalized.startswith(prefix):
                normalized = normalized.removeprefix(prefix)
        if normalized:
            return f"https://doi.org/{normalized}"
    if pmid and pmid.strip():
        return f"https://pubmed.ncbi.nlm.nih.gov/{pmid.strip()}/"
    return source_url.strip() if source_url and source_url.strip() else None


def _scientific_catalog_payload(client: Any, limit_count: int = 50) -> dict[str, object]:
    response = client.rpc("admin_scientific_catalog", {"limit_count": limit_count}).execute()
    data = getattr(response, "data", None)
    if isinstance(data, dict):
        return data
    if isinstance(data, list) and data and isinstance(data[0], dict):
        # Defensive compatibility for PostgREST/client versions that wrap a scalar JSON result.
        return data[0]
    return {
        "metrics": {
            "trusted_domains": 0,
            "documents": 0,
            "eligible_for_rag": 0,
            "embedded": 0,
            "chunks": 0,
        },
        "trusted_domains": [],
        "registries": [],
        "recent_documents": [],
    }


@router.post("/geographic/preview")
def admin_geographic_preview(request: GeographicAreaRequest) -> dict[str, object]:
    """What the database already has in the circle. Nothing is asked to any site: the places
    come with the import of the zone."""
    _require_admin()
    centre = Coordinates(latitude=request.latitude, longitude=request.longitude)
    try:
        catalog = get_container().radar_catalog_repository
        box = bounding_box(centre, request.radius_km)
        places = [
            place
            for place in (*catalog.list_osm_places(box), *catalog.list_open_places(box))
            if haversine_distance_km(centre, place.location) <= request.radius_km
        ]
    except Exception as exc:
        failure = _failure_text("geographic_preview_failed", exc)
        raise HTTPException(
            status_code=status.HTTP_502_BAD_GATEWAY,
            detail=f"Geographic preview failed: {failure}",
        ) from None
    return {
        "place_count": len(places),
        "by_type": dict(sorted(Counter(place.place_type for place in places).items())),
    }


@router.get("/jobs")
def admin_jobs() -> dict[str, object]:
    _require_admin()
    client = _admin_client()
    response = (
        client.table("scrape_runs")
        .select(
            "id,job_id,engine,owner_id,coverage_key,status,search_radius_km,"
            "ingestion_radius_km,freshness_ttl_hours,source_names,place_count,"
            "error_message,requested_at,started_at,finished_at,created_at,updated_at"
        )
        .order("created_at", desc=True)
        .limit(250)
        .execute()
    )
    return {"jobs": getattr(response, "data", None) or []}


def _checked(model: type[BaseModel], payload: dict[str, Any]) -> dict[str, Any]:
    try:
        return model.model_validate(payload).model_dump(mode="json")
    except ValidationError as exc:
        fields = ", ".join(str(error["loc"][0]) for error in exc.errors() if error["loc"])
        raise HTTPException(status_code=422, detail=f"Valori non validi: {fields}") from None


def _validated_schedule_payload(engine: str, payload: dict[str, Any]) -> dict[str, Any]:
    if engine == "geographic":
        return _checked(
            WholeFileRequest if payload.get("whole") else GeographicZoneRequest, payload
        )
    if engine == "scientific":
        return _checked(ScientificDiscoveryRequest, payload)
    raise HTTPException(status_code=422, detail="Unsupported schedule engine")


def _schedule(client: Any, schedule_id: str) -> dict[str, Any]:
    found = (
        client.table("admin_ingestion_schedules")
        .select("*")
        .eq("id", schedule_id)
        .limit(1)
        .execute()
    )
    schedules = getattr(found, "data", None) or []
    if not schedules:
        raise HTTPException(status_code=404, detail="Schedule not found")
    return dict(schedules[0])


@router.get("/schedules")
def admin_schedules() -> dict[str, object]:
    _require_admin()
    response = (
        _admin_client()
        .table("admin_ingestion_schedules")
        .select("*")
        .order("next_run_at")
        .limit(1000)
        .execute()
    )
    return {"schedules": getattr(response, "data", None) or []}


@router.post("/schedules")
def admin_create_schedule(request: AdminScheduleRequest) -> dict[str, object]:
    admin = _require_admin()
    client = _admin_client()
    payload = _validated_schedule_payload(request.engine, request.payload)
    now = datetime.now(UTC)
    next_run = request.first_run_at or (
        now if request.run_immediately else now + timedelta(hours=request.interval_hours)
    )
    response = (
        client.table("admin_ingestion_schedules")
        .insert(
            {
                "name": request.name,
                "engine": request.engine,
                "enabled": request.enabled,
                "interval_hours": request.interval_hours,
                "payload": payload,
                "next_run_at": next_run.isoformat(),
                "created_by": admin.id,
            }
        )
        .execute()
    )
    rows = getattr(response, "data", None) or []
    return {"schedule": rows[0] if rows else None}


@router.put("/schedules/{schedule_id}")
def admin_update_schedule(
    schedule_id: str, request: AdminScheduleUpdateRequest
) -> dict[str, object]:
    """Changes a schedule in place. Without a day and hour it runs at the next tick, so the
    change is seen soon."""
    _require_admin()
    client = _admin_client()
    schedule = _schedule(client, schedule_id)
    response = (
        client.table("admin_ingestion_schedules")
        .update(
            {
                "name": request.name,
                "interval_hours": request.interval_hours,
                "payload": _validated_schedule_payload(str(schedule["engine"]), request.payload),
                "next_run_at": (request.first_run_at or datetime.now(UTC)).isoformat(),
            }
        )
        .eq("id", schedule_id)
        .execute()
    )
    rows = getattr(response, "data", None) or []
    return {"schedule": rows[0] if rows else None}


@router.post("/schedules-spread")
def admin_spread_countries(request: CountrySpreadRequest) -> dict[str, object]:
    """Puts many countries in the calendar, one after the other. A country already there keeps
    its row and gets the new day, hour and frequency."""
    admin = _require_admin()
    client = _admin_client()
    names = {
        str(row["key"]): str(row["name"])
        for row in client.table("place_sources")
        .select("key,name")
        .in_("kind", ["file", "overture"])
        .execute()
        .data
        or []
    }
    keys = list(dict.fromkeys(request.source_keys))
    if unknown := [key for key in keys if key not in names]:
        raise HTTPException(status_code=422, detail=f"Fonti sconosciute: {', '.join(unknown)}")
    existing = {
        row["payload"].get("source_key"): row["id"]
        for row in client.table("admin_ingestion_schedules")
        .select("id,payload")
        .eq("engine", "geographic")
        .execute()
        .data
        or []
        if row["payload"].get("whole")
    }
    new: list[dict[str, Any]] = []
    for position, key in enumerate(keys):
        when = request.first_run_at + timedelta(hours=request.gap_hours * position)
        values = {
            "interval_hours": request.interval_hours,
            "next_run_at": when.isoformat(),
            "enabled": True,
        }
        if key in existing:
            client.table("admin_ingestion_schedules").update(values).eq(
                "id", existing[key]
            ).execute()
        else:
            new.append(
                {
                    **values,
                    "name": names[key][:120],
                    "engine": "geographic",
                    "payload": {"source_key": key, "whole": True},
                    "created_by": admin.id,
                }
            )
    if new:
        client.table("admin_ingestion_schedules").insert(new).execute()
    return {"scheduled": len(keys)}


@router.post("/schedules/{schedule_id}")
def admin_schedule_action(
    schedule_id: str,
    request: AdminScheduleActionRequest,
) -> dict[str, object]:
    admin = _require_admin()
    client = _admin_client()

    if request.action == "delete":
        client.table("admin_ingestion_schedules").delete().eq("id", schedule_id).execute()
        return {"deleted": True}

    if request.action in {"enable", "disable"}:
        response = (
            client.table("admin_ingestion_schedules")
            .update(
                {
                    "enabled": request.action == "enable",
                    "locked_at": None,
                }
            )
            .eq("id", schedule_id)
            .execute()
        )
        rows = getattr(response, "data", None) or []
        return {"schedule": rows[0] if rows else None}

    schedule = _schedule(client, schedule_id)
    if schedule["engine"] == "geographic":
        # A zone is read from a file of gigabytes: the job on GitHub does it at the next tick.
        response = (
            client.table("admin_ingestion_schedules")
            .update({"enabled": True, "next_run_at": datetime.now(UTC).isoformat()})
            .eq("id", schedule_id)
            .execute()
        )
        rows = getattr(response, "data", None) or []
        return {"schedule": rows[0] if rows else None, "queued": True}

    now = datetime.now(UTC)
    interval_hours = int(schedule["interval_hours"])
    payload = dict(schedule.get("payload") or {})
    engine = str(schedule["engine"])

    try:
        if engine == "scientific":
            result = _execute_scientific_ingestion(
                ScientificDiscoveryRequest(**payload),
                actor_id=admin.id,
            )
        else:
            raise ValueError(f"Unsupported engine: {engine}")
    except Exception as exc:
        failure = _failure_text("schedule_run_failed", exc)
        client.table("admin_ingestion_schedules").update(
            {
                "last_run_at": now.isoformat(),
                "last_status": "failed",
                "last_error": failure,
                "locked_at": None,
            }
        ).eq("id", schedule_id).execute()
        if isinstance(exc, HTTPException):
            raise
        raise HTTPException(
            status_code=status.HTTP_502_BAD_GATEWAY, detail=f"Schedule run failed: {failure}"
        ) from None

    response = (
        client.table("admin_ingestion_schedules")
        .update(
            {
                "enabled": True,
                "last_run_at": now.isoformat(),
                "last_status": "completed",
                "last_error": None,
                "last_job_id": result.get("job_id"),
                "next_run_at": (now + timedelta(hours=interval_hours)).isoformat(),
                "locked_at": None,
            }
        )
        .eq("id", schedule_id)
        .execute()
    )
    rows = getattr(response, "data", None) or []
    return {"schedule": rows[0] if rows else None, "result": result}


@router.post("/scheduler/tick")
def admin_scheduler_tick(
    x_vetapp_scheduler: str | None = Header(default=None, alias="X-VetApp-Scheduler"),
) -> dict[str, object]:
    _require_scheduler_token(x_vetapp_scheduler)
    client = _admin_client()
    claimed = client.rpc(
        "admin_claim_due_schedules", {"limit_count": 1, "p_engine": "scientific"}
    ).execute()
    schedules = list(getattr(claimed, "data", None) or [])
    outcomes: list[dict[str, object]] = []
    now = datetime.now(UTC)

    for schedule in schedules:
        schedule_id = str(schedule["id"])
        interval_hours = int(schedule["interval_hours"])
        next_run = _parse_datetime(schedule.get("next_run_at")) or now
        while next_run <= now:
            next_run += timedelta(hours=interval_hours)

        try:
            engine = str(schedule["engine"])
            payload = dict(schedule.get("payload") or {})
            actor_id = f"schedule:{schedule_id}"
            if engine == "scientific":
                result = _execute_scientific_ingestion(
                    ScientificDiscoveryRequest(**payload),
                    actor_id=actor_id,
                )
            else:
                raise ValueError(f"Unsupported engine: {engine}")

            job_id = str(result.get("job_id") or "")
            client.table("admin_ingestion_schedules").update(
                {
                    "last_run_at": now.isoformat(),
                    "last_status": "completed",
                    "last_error": None,
                    "last_job_id": job_id or None,
                    "next_run_at": next_run.isoformat(),
                    "locked_at": None,
                }
            ).eq("id", schedule_id).execute()
            outcomes.append({"id": schedule_id, "status": "completed", "job_id": job_id})
        except Exception as exc:
            failure = _failure_text("schedule_run_failed", exc)
            client.table("admin_ingestion_schedules").update(
                {
                    "last_run_at": now.isoformat(),
                    "last_status": "failed",
                    "last_error": failure,
                    "next_run_at": next_run.isoformat(),
                    "locked_at": None,
                }
            ).eq("id", schedule_id).execute()
            outcomes.append({"id": schedule_id, "status": "failed", "error": failure})

    response: dict[str, object] = {"claimed": len(schedules), "outcomes": outcomes}
    if not schedules:
        # The zones are imported by the job on GitHub, which the workflow of this tick starts.
        response["places_due"] = client.rpc("place_import_due", {}).execute().data is True
    if not schedules and get_container().settings.admin_early_warning_enabled:
        try:
            response["early_warning"] = run_early_warning(client)
        except Exception as exc:
            logger.warning("Early Warning tick failed (%s)", type(exc).__name__)
            response["early_warning"] = {"status": "unavailable"}
    return response


@router.get("/scientific")
def admin_scientific_catalog() -> dict[str, object]:
    _require_admin()
    return _scientific_catalog_payload(_admin_client())


@router.post("/scientific/discover")
def admin_scientific_discover(
    request: ScientificDiscoveryRequest,
) -> dict[str, object]:
    _require_admin()
    container, evidence = _retrieve_scientific_evidence(request)
    return {
        "backend": container.settings.evidence_backend,
        "results": [item.model_dump(mode="json") for item in evidence],
    }


def _execute_scientific_ingestion(
    request: ScientificDiscoveryRequest,
    *,
    actor_id: str,
) -> dict[str, object]:
    client = _admin_client()
    container, evidence = _retrieve_scientific_evidence(request)

    job_id = str(uuid4())
    now = datetime.now(UTC).isoformat()
    query_key = hashlib.sha256(
        f"{request.species}|{request.intent}|{request.query.strip().lower()}".encode()
    ).hexdigest()[:16]
    coverage_key = f"scientific:{request.species}:{query_key}"
    backend = container.settings.evidence_backend

    client.table("scrape_runs").insert(
        {
            "id": job_id,
            "job_id": job_id,
            "engine": "scientific_papers",
            "owner_id": actor_id,
            "coverage_key": coverage_key,
            "status": "running",
            "source_names": [backend],
            "place_count": 0,
            "requested_at": now,
            "started_at": now,
            "created_at": now,
            "updated_at": now,
        }
    ).execute()

    rows: list[dict[str, object]] = []
    for item in evidence:
        canonical_url = _scientific_canonical_url(item.source_url, item.doi, item.pmid)
        domain_host = _scientific_domain_host(item.source_url, item.doi, item.pmid)
        if canonical_url is None or domain_host is None:
            continue
        rows.append(
            {
                "canonical_url": canonical_url,
                "domain_host": domain_host,
                "title": item.title,
                "journal": item.journal,
                "doi": item.doi,
                "pmid": item.pmid,
                "publication_year": item.year,
                "species": item.species,
                "clinical_domain": item.clinical_domain,
                "reliability_tier": item.tier,
                "summary": item.snippet,
                "metadata": {
                    "retrieval_backend": backend,
                    "original_source_url": item.source_url,
                    "access_depth": item.access_depth,
                    "discovery_query": request.query,
                    "discovery_intent": request.intent,
                    "discovered_by_actor_id": actor_id,
                },
            }
        )

    try:
        response = client.rpc(
            "admin_ingest_scientific_documents",
            {"payload": rows},
        ).execute()
        ingestion = getattr(response, "data", None)
        if isinstance(ingestion, list) and ingestion and isinstance(ingestion[0], dict):
            ingestion = ingestion[0]
        if not isinstance(ingestion, dict):
            ingestion = {
                "inserted": 0,
                "updated": 0,
                "skipped": len(rows),
                "documents": 0,
            }
    except Exception as exc:
        failure = _failure_text("scientific_ingestion_failed", exc, job_id)
        finished = datetime.now(UTC).isoformat()
        client.table("scrape_runs").update(
            {
                "status": "failed",
                "error_message": failure,
                "finished_at": finished,
                "updated_at": finished,
            }
        ).eq("id", job_id).execute()
        raise HTTPException(
            status_code=status.HTTP_502_BAD_GATEWAY,
            detail=f"Scientific ingestion failed: {failure}",
        ) from None

    finished = datetime.now(UTC).isoformat()
    client.table("scrape_runs").update(
        {
            "status": "completed",
            "place_count": int(ingestion.get("inserted", 0)) + int(ingestion.get("updated", 0)),
            "error_message": None,
            "finished_at": finished,
            "updated_at": finished,
        }
    ).eq("id", job_id).execute()

    return {
        "backend": backend,
        "job_id": job_id,
        "discovered": len(evidence),
        "submitted": len(rows),
        "ingestion": ingestion,
        "results": [item.model_dump(mode="json") for item in evidence],
        "catalog": _scientific_catalog_payload(client),
    }


@router.post("/scientific/ingest")
def admin_scientific_ingest(
    request: ScientificDiscoveryRequest,
) -> dict[str, object]:
    admin = _require_admin()
    return _execute_scientific_ingestion(request, actor_id=admin.id)
