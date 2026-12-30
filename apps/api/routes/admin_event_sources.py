"""Admin: the library of event sources, the excluded words and what is covered."""

from __future__ import annotations

from collections import Counter
from datetime import UTC, datetime
from typing import Annotated, Any

from fastapi import APIRouter, HTTPException
from pydantic import BaseModel, Field, ValidationError

from apps.api.routes.admin_common import _admin_client, _require_admin
from packages.core.domain.events.sources import EventSource, ImportSettings, ImportZone
from packages.core.domain.geo.models import Coordinates
from packages.core.domain.territory.rules import KNOWN_COUNTRIES
from packages.shared.config.external_hosts import forbidden_reason

router = APIRouter(prefix="/admin/event-sources", tags=["admin"])

_PAGE = 1000
_MAX_EVENTS = 20_000
_MIGRATION = "Event sources migration is not available"


class EventSourceBody(BaseModel):
    """Checked by `EventSource`, so a refusal carries our own words, readable in the portal."""

    source: dict[str, Any]


class SettingsBody(BaseModel):
    # The narrower limits, with their own words, are in `ImportSettings`.
    excluded_words: list[Annotated[str, Field(max_length=200)]] = Field(max_length=500)


def _reason(exc: ValidationError) -> str:
    first = exc.errors(include_url=False, include_input=False)[0]
    where = ".".join(str(part) for part in first["loc"])
    message = str(first["msg"]).removeprefix("Value error, ")
    return f"{where}: {message}" if where else message


def _upcoming_events(client: Any) -> list[dict[str, Any]]:
    today = datetime.now(UTC).date().isoformat()
    rows: list[dict[str, Any]] = []
    while len(rows) < _MAX_EVENTS:
        page = (
            client.table("events")
            .select("country,level,latitude,longitude")
            .eq("status", "published")
            .gte("ends_on", today)
            .order("id")
            .range(len(rows), len(rows) + _PAGE - 1)
            .execute()
            .data
            or []
        )
        rows.extend(page)
        if len(page) < _PAGE:
            break
    return rows


@router.get("")
def list_event_sources() -> dict[str, object]:
    """The library with, per country, how many sources are on and how many events are to come.
    `zones` are the enabled geographic schedules of «Ingestion jobs», with their own radius:
    this page shows them, it does not set another one."""
    _require_admin()
    client = _admin_client()
    try:
        sources = client.table("event_sources").select("*").order("key").execute().data or []
        settings_rows = (
            client.table("event_import_settings").select("*").limit(1).execute().data or []
        )
        zones = [
            ImportZone.model_validate(zone)
            for zone in client.rpc("event_import_zones", {}).execute().data or []
        ]
        events = _upcoming_events(client)
    except Exception:
        raise HTTPException(status_code=503, detail=_MIGRATION) from None

    settings = ImportSettings.model_validate(settings_rows[0] if settings_rows else {})
    listed = Counter(code for source in sources for code in source["countries"])
    active = Counter(
        code for source in sources if source["enabled"] for code in source["countries"]
    )
    upcoming = Counter(str(event["country"]).upper() for event in events)
    points = [
        Coordinates(latitude=event["latitude"], longitude=event["longitude"])
        for event in events
        if event.get("latitude") is not None and event.get("longitude") is not None
    ]
    return {
        "sources": sources,
        "settings": settings.model_dump(mode="json"),
        "countries": [
            {
                "code": code,
                "sources": listed[code],
                "active_sources": active[code],
                "upcoming_events": upcoming[code],
            }
            for code in sorted(KNOWN_COUNTRIES | listed.keys() | upcoming.keys())
        ],
        "zones": [
            {
                "name": zone.name,
                "radius_km": zone.radius_km,
                "has_users": zone.has_users,
                "upcoming_events": sum(zone.contains(point) for point in points),
            }
            for zone in zones
        ],
    }


@router.post("")
def save_event_source(request: EventSourceBody) -> dict[str, object]:
    """Adds a source or replaces the one with the same key. Nothing is read from the site."""
    _require_admin()
    try:
        source = EventSource.model_validate(request.source)
    except ValidationError as exc:
        raise HTTPException(status_code=422, detail=_reason(exc)) from None
    if source.enabled and (reason := forbidden_reason(source.feed_url or "")):
        raise HTTPException(status_code=422, detail=f"sito escluso: {reason}")
    client = _admin_client()
    try:
        client.table("event_sources").upsert(
            {
                **source.model_dump(mode="json"),
                # Read at the next daily run, so a change is seen soon.
                "next_run_at": None,
                "updated_at": datetime.now(UTC).isoformat(),
            },
            on_conflict="key",
        ).execute()
    except Exception:
        raise HTTPException(status_code=503, detail=_MIGRATION) from None
    return {"saved": True, "missing_to_enable": source.missing_to_enable()}


@router.post("/settings")
def save_import_settings(request: SettingsBody) -> dict[str, object]:
    _require_admin()
    try:
        settings = ImportSettings.model_validate(request.model_dump())
    except ValidationError as exc:
        raise HTTPException(status_code=422, detail=_reason(exc)) from None
    client = _admin_client()
    try:
        client.table("event_import_settings").upsert(
            {
                "id": True,
                **settings.model_dump(mode="json"),
                "updated_at": datetime.now(UTC).isoformat(),
            },
            on_conflict="id",
        ).execute()
    except Exception:
        raise HTTPException(status_code=503, detail=_MIGRATION) from None
    return {"saved": True}
