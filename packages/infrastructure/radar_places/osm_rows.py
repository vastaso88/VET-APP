"""The rows of `radar_places_osm`, written by the import of the zones and by the bubbles."""

from __future__ import annotations

from collections.abc import Callable, Collection, Iterator, Sequence
from typing import Any

from packages.core.application.services.list_nearby_radar_places import bounding_box
from packages.core.domain.geo.countries import radar_country_for_point
from packages.core.domain.geo.models import Coordinates, haversine_distance_km
from packages.core.domain.radar_places.models import OSM_SOURCE_NAME, RadarPlace

TABLE = "radar_places_osm"
# ISO 3166-1 keeps ZZ for "unknown": a bubble may open in any country.
UNKNOWN_COUNTRY = "ZZ"
_PAGE = 1000  # rows PostgREST gives at most in one answer
_BATCH = 200


def place_to_osm_row(
    place: RadarPlace, *, imported_at: str, source_key: str, country: str | None = None
) -> dict[str, Any]:
    if country is None:
        found = radar_country_for_point(place.location)
        country = found.code if found else UNKNOWN_COUNTRY
    return {
        "id": f"{OSM_SOURCE_NAME}|{place.source_external_id}",
        "country": country,
        "source_key": source_key,
        "place_type": place.place_type,
        "subtype": place.subtype,
        "name": place.name,
        "summary": place.summary,
        "opening_hours": place.opening_hours,
        "species": place.species,
        "details": place.details,
        "city": place.city,
        "address_label": place.address_label,
        "latitude": place.latitude,
        "longitude": place.longitude,
        "source_external_id": place.source_external_id,
        "source_url": place.source_url,
        "phone": place.phone,
        "website_url": place.website_url,
        "imported_at": imported_at,
    }


def _batches(values: Sequence[Any]) -> Iterator[Sequence[Any]]:
    for start in range(0, len(values), _BATCH):
        yield values[start : start + _BATCH]


def write_circle(
    client: Any,
    rows: list[dict[str, Any]],
    *,
    centre: Coordinates,
    radius_km: float,
    still_there: Collection[str],
    only: Callable[[Any], Any],
) -> int:
    """Upserts [rows], then deletes from the circle what is not in [still_there] any more. [only]
    narrows the rows that may be deleted to the ones this source knows about: outside the circle,
    and for what another source brought, nothing is touched. Returns how many were deleted."""
    for batch in _batches(rows):
        client.table(TABLE).upsert(list(batch)).execute()
    box = bounding_box(centre, radius_km)
    gone: list[str] = []
    read = 0
    while True:
        query = only(client.table(TABLE).select("id,latitude,longitude"))
        page = (
            query.gte("latitude", box.min_latitude)
            .lte("latitude", box.max_latitude)
            .gte("longitude", box.min_longitude)
            .lte("longitude", box.max_longitude)
            .order("id")
            .range(read, read + _PAGE - 1)
            .execute()
            .data
            or []
        )
        gone += [
            row["id"]
            for row in page
            if row["id"] not in still_there
            and haversine_distance_km(
                centre, Coordinates(latitude=row["latitude"], longitude=row["longitude"])
            )
            <= radius_km
        ]
        read += len(page)
        if len(page) < _PAGE:
            break
    for batch in _batches(gone):
        client.table(TABLE).delete().in_("id", list(batch)).execute()
    return len(gone)
