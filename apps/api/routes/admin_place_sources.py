"""Admin: the files and the live server the places come from, and the bubble."""

from __future__ import annotations

from datetime import UTC, datetime
from typing import Any

from fastapi import APIRouter, HTTPException
from pydantic import BaseModel, ValidationError

from apps.api.routes.admin_common import _admin_client, _require_admin
from apps.api.routes.admin_event_sources import _reason
from packages.core.domain.radar_places.zones import PlaceImportSettings, PlaceSource
from packages.shared.config.external_hosts import forbidden_reason, paused_reason

router = APIRouter(prefix="/admin/place-sources", tags=["admin"])

_MIGRATION = "Place zones migration is not available"
_BUBBLES_SHOWN = 100


class PlaceSourceBody(BaseModel):
    """Checked by `PlaceSource`, so a refusal carries our own words, readable in the portal."""

    source: dict[str, Any]


class PlaceSettingsBody(BaseModel):
    settings: dict[str, Any]


@router.get("")
def list_place_sources() -> dict[str, object]:
    """The sources, the bubble's settings, the bubbles opened (rounded centres: nobody is named)
    and how many owners there are by country and outside every zone, as numbers only."""
    _require_admin()
    client = _admin_client()
    try:
        sources = client.table("place_sources").select("*").order("key").execute().data or []
        settings = client.table("place_import_settings").select("*").limit(1).execute().data or []
        bubbles = (
            client.table("place_zones")
            .select("*")
            .eq("origin", "bubble")
            .order("imported_at", desc=True)
            .limit(_BUBBLES_SHOWN)
            .execute()
            .data
            or []
        )
        outside = client.rpc("place_users_outside_zones", {}).execute().data
        users = client.rpc("place_users_by_country", {}).execute().data or []
    except Exception:
        raise HTTPException(status_code=503, detail=_MIGRATION) from None
    return {
        "sources": sources,
        "settings": PlaceImportSettings.model_validate(settings[0] if settings else {}).model_dump(
            mode="json"
        ),
        "bubbles": bubbles,
        "users_outside_zones": int(outside or 0),
        # By country of the nearest place; the ones with no place near are where data is missing.
        "users_by_country": {row["country"]: row["users"] for row in users if row["country"]},
        "users_without_places": sum(row["users"] for row in users if not row["country"]),
    }


@router.post("")
def save_place_source(request: PlaceSourceBody) -> dict[str, object]:
    """Adds a source or replaces the one with the same key. Nothing is read from the site."""
    _require_admin()
    try:
        source = PlaceSource.model_validate(request.source)
    except ValidationError as exc:
        raise HTTPException(status_code=422, detail=_reason(exc)) from None
    client = _admin_client()
    if source.enabled:
        today = datetime.now(UTC).date()
        if reason := forbidden_reason(source.url) or paused_reason(source.url, today):
            raise HTTPException(status_code=422, detail=f"sito escluso: {reason}")
        if source.kind == "live":
            _only_live_source(client, source.key)
    try:
        client.table("place_sources").upsert(
            {**source.model_dump(mode="json"), "updated_at": datetime.now(UTC).isoformat()},
            on_conflict="key",
        ).execute()
    except Exception:
        raise HTTPException(status_code=503, detail=_MIGRATION) from None
    return {"saved": True}


def _only_live_source(client: Any, key: str) -> None:
    try:
        rows = (
            client.table("place_sources")
            .select("key,name")
            .eq("kind", "live")
            .eq("enabled", True)
            .execute()
            .data
            or []
        )
    except Exception:
        raise HTTPException(status_code=503, detail=_MIGRATION) from None
    if other := next((row for row in rows if row["key"] != key), None):
        raise HTTPException(
            status_code=422, detail=f"è già accesa «{other['name']}»: prima va spenta"
        )


@router.post("/settings")
def save_place_settings(request: PlaceSettingsBody) -> dict[str, object]:
    _require_admin()
    try:
        settings = PlaceImportSettings.model_validate(request.settings)
    except ValidationError as exc:
        raise HTTPException(status_code=422, detail=_reason(exc)) from None
    try:
        _admin_client().table("place_import_settings").upsert(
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
