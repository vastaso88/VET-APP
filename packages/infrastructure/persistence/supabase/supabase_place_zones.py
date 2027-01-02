"""Circles of places and the bubble's settings, in Supabase (service-role client)."""

from __future__ import annotations

import logging
from datetime import UTC, datetime
from typing import TYPE_CHECKING, Any, cast

from packages.core.application.ports.place_zones_repository import PlaceZonesRepository
from packages.core.domain.geo.models import Coordinates
from packages.core.domain.radar_places.models import (
    OVERTURE_SOURCE_NAME,
    RadarCountryCoverage,
    RadarPlace,
)
from packages.core.domain.radar_places.zones import PlaceImportSettings, PlaceSource, PlaceZone
from packages.infrastructure.radar_places.osm_rows import place_to_osm_row, write_circle
from packages.infrastructure.radar_places.overture_mapping import place_to_open_row

if TYPE_CHECKING:
    from supabase import Client

_logger = logging.getLogger(__name__)


class SupabasePlaceZonesRepository(PlaceZonesRepository):
    """Reads answer "nothing" when the tables are not there yet: the radar then works on what was
    imported before, and the bubble stays off."""

    def __init__(self, client: Client) -> None:
        self._client = client

    def zones_at(self, point: Coordinates) -> list[PlaceZone]:
        return [PlaceZone.model_validate(row) for row in self._at("place_zones_at", point)]

    def country_at(self, point: Coordinates) -> RadarCountryCoverage | None:
        rows = self._at("place_country_at", point)
        return RadarCountryCoverage.model_validate(rows[0]) if rows else None

    def _at(self, function: str, point: Coordinates) -> list[Any]:
        try:
            rows = (
                self._client.rpc(
                    function, {"p_latitude": point.latitude, "p_longitude": point.longitude}
                )
                .execute()
                .data
            )
        except Exception as exc:
            _logger.warning("%s could not be read (%s)", function, type(exc).__name__)
            return []
        return cast(list[Any], rows or [])

    def settings(self) -> PlaceImportSettings:
        rows = self._rows("place_import_settings")
        return PlaceImportSettings.model_validate(rows[0]) if rows else PlaceImportSettings()

    def live_source(self) -> PlaceSource | None:
        rows = self._rows("place_sources", kind="live", enabled=True)
        return PlaceSource.model_validate(rows[0]) if rows else None

    def _rows(self, table: str, **equal: Any) -> list[dict[str, Any]]:
        try:
            query = self._client.table(table).select("*")
            for column, value in equal.items():
                query = query.eq(column, value)
            return cast(list[dict[str, Any]], query.limit(1).execute().data or [])
        except Exception as exc:
            _logger.warning("%s could not be read (%s)", table, type(exc).__name__)
            return []

    def claim_bubble(self, owner_id: str, *, wait_hours: int) -> bool:
        answer = self._client.rpc(
            "place_bubble_claim", {"p_owner_id": owner_id, "p_wait_hours": wait_hours}
        ).execute()
        return answer.data is True

    def save_bubble(
        self, zone: PlaceZone, places: list[RadarPlace], *, overture_country: str | None = None
    ) -> None:
        imported_at = zone.imported_at.isoformat()
        if overture_country is not None:
            # Snapshot rows can overlap another bubble or an existing scheduled import.
            # The country importer owns replacements and removals from the open catalog.
            rows = [
                place_to_open_row(place, imported_at=imported_at, country=overture_country)
                for place in places
            ]
            for start in range(0, len(rows), 200):
                self._client.table("radar_places_open").upsert(
                    rows[start : start + 200], ignore_duplicates=True
                ).execute()
            self._client.table("data_sources").upsert(
                {
                    "source": OVERTURE_SOURCE_NAME,
                    "release": places[0].release,
                    "license": "CDLA-Permissive-2.0 / Apache-2.0",
                    "attribution": "© Overture Maps Foundation — Places",
                    "url": "https://overturemaps.org",
                    "place_count": len(places),
                    "imported_at": imported_at,
                },
                ignore_duplicates=True,
            ).execute()
        else:
            rows = [
                place_to_osm_row(place, imported_at=imported_at, source_key=zone.source_key)
                for place in places
            ]
            write_circle(
                self._client,
                rows,
                centre=Coordinates(latitude=zone.latitude, longitude=zone.longitude),
                radius_km=zone.radius_km,
                still_there={row["id"] for row in rows},
                only=lambda query: query.eq("source_key", zone.source_key),
            )
        # Last: the circle counts only once its places are in.
        self._client.table("place_zones").upsert(zone.model_dump(mode="json")).execute()

    def stop_source(self, key: str, reason: str) -> None:
        now = datetime.now(UTC).isoformat()
        self._client.table("place_sources").update(
            {
                "enabled": False,
                "last_run_at": now,
                "last_status": "stopped",
                "last_error": reason,
                "updated_at": now,
            }
        ).eq("key", key).execute()
