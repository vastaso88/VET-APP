"""Read the same country snapshot as the scheduled Overture importer."""

from __future__ import annotations

import gzip
import json
import logging
import re
from collections.abc import Mapping
from typing import TYPE_CHECKING, Any, cast
from urllib.parse import urlsplit

from packages.core.application.services.request_radar_places_ingestion import (
    RequestRadarPlacesIngestionInput,
)
from packages.core.domain.geo.models import Coordinates, haversine_distance_km
from packages.core.domain.radar_places.models import OVERTURE_SOURCE_NAME, RadarPlace
from packages.core.domain.radar_places.zones import PlaceSource
from packages.infrastructure.radar_places.overture_mapping import overture_rows_to_places
from packages.shared.errors.base import ProviderError

if TYPE_CHECKING:
    from supabase import Client

BUCKET = "place-extracts"
OBJECT_PREFIX = f"/storage/v1/object/authenticated/{BUCKET}/"
_OBJECT = re.compile(r"(\d{4}-\d{2}-\d{2}\.\d+)/([A-Z]{2})\.json\.gz")
_logger = logging.getLogger(__name__)


def read_country_snapshot(client: Client, release: str, country: str) -> list[dict[str, Any]]:
    packed = client.storage.from_(BUCKET).download(f"{release}/{country}.json.gz")
    return list(json.loads(gzip.decompress(packed)))


def rows_within(
    rows: list[dict[str, Any]], centre: Coordinates, radius_km: float
) -> list[dict[str, Any]]:
    return [row for row in rows if _inside(row, centre, radius_km)]


def _inside(row: Mapping[str, Any], centre: Coordinates, radius_km: float) -> bool:
    latitude, longitude = row.get("latitude"), row.get("longitude")
    if not isinstance(latitude, int | float) or not isinstance(longitude, int | float):
        return False
    if not (-90 <= latitude <= 90 and -180 <= longitude <= 180):
        return False
    return haversine_distance_km(centre, Coordinates(latitude=latitude, longitude=longitude)) <= (
        radius_km
    )


class OvertureSnapshotPlacesSource:
    name = OVERTURE_SOURCE_NAME

    def __init__(
        self,
        client: Client,
        *,
        source: PlaceSource,
        supabase_url: str,
        min_confidence: float | None,
    ) -> None:
        self._client = client
        self._source = source
        self._supabase_url = supabase_url.rstrip("/")
        self._min_confidence = min_confidence

    def fetch_places(self, data: RequestRadarPlacesIngestionInput) -> list[RadarPlace]:
        url = urlsplit(self._source.url)
        path = _OBJECT.fullmatch(url.path.removeprefix(OBJECT_PREFIX))
        if (
            not path
            or self._source.url != f"{self._supabase_url}{OBJECT_PREFIX}{path[0]}"
            or self._source.country != path[2]
            or self._min_confidence is None
        ):
            raise ProviderError("Invalid Overture snapshot source")
        release, country = path.groups()
        centre = Coordinates(latitude=data.center_latitude, longitude=data.center_longitude)
        try:
            rows = read_country_snapshot(self._client, release, country)
            local_rows = rows_within(rows, centre, data.radius_km)
            exclusions = (
                self._client.table("radar_place_overrides")
                .select("source_id")
                .eq("source", OVERTURE_SOURCE_NAME)
                .eq("action", "exclude")
                .execute()
                .data
            )
            places = overture_rows_to_places(
                local_rows,
                release=release,
                min_confidence=self._min_confidence,
                excluded_source_ids=frozenset(
                    str(row["source_id"]) for row in cast(list[dict[str, Any]], exclusions or [])
                ),
            )
        except Exception as exc:
            _logger.warning("Overture snapshot unavailable (%s)", type(exc).__name__)
            raise ProviderError("Overture snapshot unavailable") from None
        if not places:
            raise ProviderError("No matching places in the configured Overture snapshot")
        _logger.info(
            "Overture %s: %d raw local rows, %d mapped", release, len(local_rows), len(places)
        )
        return places
