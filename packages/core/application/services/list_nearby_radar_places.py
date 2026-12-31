import math
from collections import Counter
from datetime import UTC, datetime
from typing import Any, Literal

from pydantic import BaseModel, Field

from packages.core.application.ports.place_zones_repository import PlaceZonesRepository
from packages.core.application.ports.radar_catalog_repository import (
    BoundingBox,
    RadarCatalogRepository,
)
from packages.core.application.ports.radar_places_repository import RadarPlacesRepository
from packages.core.application.services.radar_reports import (
    RadarCommunityView,
    run_together,
)
from packages.core.application.services.request_radar_places_ingestion import (
    RequestRadarPlacesIngestionInput,
    RequestRadarPlacesIngestionService,
)
from packages.core.domain.coverage.country_coverage import CoverageLevel, coverage_level
from packages.core.domain.coverage.models import (
    KM_PER_DEGREE_LATITUDE,
    RADAR_COVERAGE_TIERS,
    RadarCoverage,
    RadarCoverageTier,
    ingestion_radius_km,
    tier_for_radius,
)
from packages.core.domain.geo.countries import radar_country_for_point
from packages.core.domain.geo.models import Coordinates, haversine_distance_km
from packages.core.domain.radar_places.competences import (
    RadarCompetenceClaim,
    competences_of,
)
from packages.core.domain.radar_places.dedup import merge_radar_places
from packages.core.domain.radar_places.models import (
    OSM_SOURCE_NAME,
    RadarDataSource,
    RadarPlace,
)
from packages.core.domain.radar_places.person_names import is_hidden_person
from packages.core.domain.radar_places.zones import PlaceZone
from packages.shared.errors.base import ProviderError

# The cache is shared by cell, so imports are not attributed to whoever
# happened to trigger them.
SHARED_RADAR_OWNER_ID = "shared"

# fresh: served from a valid import. refreshed: imported during this
# request. stale: the import expired and could not be renewed. partial:
# something is missing - a narrower radius than requested, or one source
# could not be read (see `search_radius_km` for how far the answer reaches).
CoverageStatus = Literal["fresh", "refreshed", "stale", "partial"]

# Never truncated by `per_type_limit`: a clinic missing from the list is
# the one failure this page cannot afford, and even the widest radius
# holds only a few hundred of them.
UNCAPPED_PLACE_TYPES = frozenset({"veterinary"})


class ListNearbyRadarPlacesInput(BaseModel):
    latitude: float
    longitude: float
    radius_km: float | None = None
    place_types: list[str] = Field(default_factory=list)
    # Cap per category rather than overall: in a city a plain "nearest N"
    # is all dog parks and pet shops. Clinics are exempt altogether (see
    # UNCAPPED_PLACE_TYPES).
    per_type_limit: int = 60
    # Who is asking, to report back their own votes. Never stored.
    viewer_id: str | None = None


class NearbyRadarPlace(BaseModel):
    place: RadarPlace
    distance_km: float


class ListNearbyRadarPlacesOutput(BaseModel):
    places: list[NearbyRadarPlace]
    coverage_key: str
    coverage_status: CoverageStatus
    refreshed_at: str | None
    search_radius_km: float
    sources: list[RadarDataSource] = Field(default_factory=list)
    # Supported country of the searched point (ISO 3166-1 alpha-2) and how
    # well it is covered; the app says so when the data is not complete.
    country: str | None = None
    coverage_level: CoverageLevel = "unsupported"
    # Community data per place id (pending report, rating): kept apart
    # from the place so open-data records stay as their source gave them.
    extras: dict[str, dict[str, Any]] = Field(default_factory=dict)


class _OsmPlaces(BaseModel):
    places: list[RadarPlace]
    status: CoverageStatus
    search_radius_km: float
    coverage_key: str
    refreshed_at: str | None


class ListNearbyRadarPlacesService:
    """Pet services around a point, from our own database.

    Two kinds of data are combined, in memory, per request:

    - the catalog, read by bounding box: OpenStreetMap by country and
      by circles (the zones of the admin portal and the bubbles, zones.py), Overture by country;
    - the per-cell cache of OpenStreetMap/Overpass calls, used only where
      the offline OSM import does not reach.

    Nobody waits for a public server (collaudo F29, owner decision of
    2026-11-25: the places are downloaded beforehand): an area with nothing
    imported answers at once with what there is, possibly nothing, and
    `coverage_level` says so. `live_search` (RADAR_LIVE_SEARCH_ENABLED, off)
    brings back the live call as a last resort; when it fails, whatever else
    is available is served, and only an area with no data can fail."""

    def __init__(
        self,
        repository: RadarPlacesRepository,
        ingestion_service: RequestRadarPlacesIngestionService,
        catalog: RadarCatalogRepository,
        community: RadarCommunityView | None = None,
        *,
        max_search_radius_km: float,
        freshness_ttl_hours: int,
        open_sources: frozenset[str] | None = None,
        exotic_name_matching: bool = False,
        live_search: bool = False,
        zones: PlaceZonesRepository | None = None,
    ) -> None:
        self._repository = repository
        self._ingestion_service = ingestion_service
        self._catalog = catalog
        self._community = community
        self._max_search_radius_km = max_search_radius_km
        self._freshness_ttl_hours = freshness_ttl_hours
        # Imported sources (other than OpenStreetMap) that are served;
        # None is all of them.
        self._open_sources = open_sources
        # Read exotic-animal competence from practice names too
        # (RADAR_EXOTIC_NAME_MATCHING, off until the owner decides).
        self._exotic_name_matching = exotic_name_matching
        self._live_search = live_search
        self._zones = zones

    def _with_competences(
        self, places: list[RadarPlace], confirmed_claims: list[RadarCompetenceClaim]
    ) -> list[RadarPlace]:
        """Veterinary practices with the exotic-animal competences their
        sources declare (competences.py); other places unchanged."""
        claims = _claims_by_place(confirmed_claims)
        result: list[RadarPlace] = []
        for place in places:
            if place.place_type != "veterinary":
                result.append(place)
                continue
            competences = competences_of(
                place.place_type,
                source_name=place.source_name,
                name=place.name,
                details=place.details,
                read_at=place.source_fetched_at,
                name_matching=self._exotic_name_matching,
                confirmed_claims=claims.get((place.source_name, place.source_external_id), []),
            )
            result.append(
                place.model_copy(update={"competences": competences}) if competences else place
            )
        return result

    def execute(self, data: ListNearbyRadarPlacesInput) -> ListNearbyRadarPlacesOutput:
        origin = Coordinates(latitude=data.latitude, longitude=data.longitude)
        requested_radius_km = data.radius_km or RADAR_COVERAGE_TIERS[0].search_radius_km
        tier = tier_for_radius(requested_radius_km, max_search_radius_km=self._max_search_radius_km)
        search_radius_km = min(requested_radius_km, tier.search_radius_km)
        box = bounding_box(origin, search_radius_km)
        sources = {
            source.source: source
            for source in self._catalog.list_sources()
            if source.source == OSM_SOURCE_NAME
            or self._open_sources is None
            or source.source in self._open_sources
        }

        # Everything imported that is not OpenStreetMap (Overture, municipal
        # datasets) shares one table.
        has_open_sources = any(name != OSM_SOURCE_NAME for name in sources)
        osm_source = sources.get(OSM_SOURCE_NAME)
        country = radar_country_for_point(origin)
        country_row = next(
            (
                row
                for row in self._catalog.list_country_coverage()
                if country is not None and row.country == country.code
            ),
            None,
        )
        # Italy was imported before the country table existed and is
        # recorded as an area in `data_sources`; both ways count.
        legacy_covered = osm_source is not None and osm_source.covers(origin)
        level = coverage_level(country, country_row, legacy_osm_covers=legacy_covered)
        zones = self._zones
        around, imported = (
            run_together(lambda: zones.zones_at(origin), lambda: zones.country_at(origin))
            if zones is not None
            else ([], None)
        )
        if imported is not None and imported.osm_complete:
            # Told by the places themselves: any country, also outside the registry.
            country_row, level = imported, "complete"
        up_to_date = imported is not None and imported.up_to_date(datetime.now(UTC))
        # Kept up to date from Overture alone: complete, without any OpenStreetMap place.
        overture_only = imported is not None and imported.scheduled and not imported.osm_complete
        if overture_only:
            level = "complete"
        osm_from_catalog = osm_source is not None and level == "complete" and not overture_only
        # The circle that has everything the farthest around the point.
        zone = max(around, key=lambda item: item.reach_km(origin), default=None)

        # The reads that do not depend on each other go out together: from
        # a server far from the database each one is a long round trip.
        community = self._community
        all_open_places, catalog_osm_places, snapshot = run_together(
            lambda: self._catalog.list_open_places(box) if has_open_sources else [],
            lambda: self._catalog.list_osm_places(box) if osm_from_catalog or zone else [],
            lambda: community.snapshot(box) if community is not None else None,
        )
        open_places = [
            place
            for place in all_open_places
            if self._open_sources is None or place.source_name in self._open_sources
        ]
        # A country's rectangle also holds bits of its neighbours (Dublin
        # lies in the one of Great Britain), where its catalog has nothing:
        # an area with no place at all is looked up in the per-cell cache.
        if osm_from_catalog and not legacy_covered and not catalog_osm_places and not open_places:
            osm_from_catalog = False

        if zone is not None and not up_to_date:
            whole = zone.reach_km(origin) >= search_radius_km
            if whole:
                level = "complete"
            elif not osm_from_catalog:
                level = "partial"
            osm = _from_zone(
                zone,
                catalog_osm_places,
                # A country imported before the zones fills what is beyond the circle.
                search_radius_km
                if whole or osm_from_catalog
                else min(search_radius_km, round(zone.reach_km(origin), 1)),
            )
            osm_from_catalog = True
        elif osm_source is not None and osm_from_catalog:
            osm = _OsmPlaces(
                places=catalog_osm_places,
                # Imported by hand in the past, or late: the app says it may be old.
                status="fresh" if zones is None or up_to_date else "stale",
                search_radius_km=search_radius_km,
                coverage_key=f"catalog:{osm_source.release}",
                refreshed_at=(
                    country_row.osm_complete_at.isoformat()
                    if country_row is not None and country_row.osm_complete_at is not None
                    else osm_source.imported_at.isoformat()
                ),
            )
        elif imported is not None and overture_only:
            osm = _OsmPlaces(
                places=catalog_osm_places,
                status="fresh" if up_to_date else "stale",
                search_radius_km=search_radius_km,
                coverage_key="catalog:overture",
                refreshed_at=(
                    imported.overture_imported_at.isoformat()
                    if imported.overture_imported_at is not None
                    else None
                ),
            )
        else:
            try:
                osm = self._osm_from_cells(data, tier, search_radius_km)
            except ProviderError:
                if not open_places:
                    raise
                # The other source still answers: better its clinics alone
                # than an error. Marked partial so the app can say so.
                osm = _OsmPlaces(
                    places=[],
                    status="partial",
                    search_radius_km=search_radius_km,
                    coverage_key="catalog:open-only",
                    refreshed_at=None,
                )

        places = merge_radar_places(osm.places, open_places)
        if self._community is not None:
            # Places users reported as missing join the others (a report of
            # something already listed collapses into it); places confirmed
            # closed or duplicate drop out.
            places = merge_radar_places(places, self._community.user_places(box, snapshot))
            places = self._community.without_excluded(places, snapshot)
        # Rows imported or cached before the rule existed: a person is never
        # served, whatever table it comes from.
        places = [place for place in places if not is_hidden_person(place.name, place.place_type)]
        places = self._with_competences(
            places, snapshot.confirmed_claims if snapshot is not None else []
        )
        nearest = _nearest(places, origin, data, search_radius_km)
        return ListNearbyRadarPlacesOutput(
            places=nearest,
            extras=(
                self._community.extras(
                    [item.place for item in nearest],
                    box,
                    viewer_id=data.viewer_id,
                    snapshot=snapshot,
                )
                if self._community is not None
                else {}
            ),
            coverage_key=osm.coverage_key,
            coverage_status=osm.status,
            refreshed_at=osm.refreshed_at,
            # The open catalog always reaches the full radius; a narrower
            # OSM answer only means dog parks and the like stop earlier.
            search_radius_km=search_radius_km if open_places else osm.search_radius_km,
            country=(
                imported.country
                if imported is not None
                else country.code
                if country is not None
                else None
            ),
            coverage_level=level,
            sources=[
                source
                for name, source in sources.items()
                if name != OSM_SOURCE_NAME or osm_from_catalog or catalog_osm_places
            ],
        )

    def _osm_from_cells(
        self, data: ListNearbyRadarPlacesInput, tier: RadarCoverageTier, search_radius_km: float
    ) -> _OsmPlaces:
        """OSM places from the per-cell cache. With `live_search`, the cell is
        imported from the live provider when nothing cached covers the request."""
        tiers = [
            item
            for item in RADAR_COVERAGE_TIERS
            if item.search_radius_km <= max(self._max_search_radius_km, tier.search_radius_km)
        ]
        wider = [item for item in tiers if item.search_radius_km > tier.search_radius_km]
        narrower = [item for item in tiers if item.search_radius_km < tier.search_radius_km]

        own_request = self._ingestion_request(tier, data)
        own_coverage = self._repository.get_coverage(own_request.coverage_window().coverage_key)
        if own_coverage is not None and own_coverage.is_fresh():
            return self._cached(own_coverage, "fresh", search_radius_km)

        # A wider import of the same area already contains everything a
        # narrower search needs: no reason to call the provider again.
        wider_coverages = [self._cached_coverage(item, data) for item in wider]
        for coverage in wider_coverages:
            if coverage is not None and coverage.is_fresh():
                return self._cached(coverage, "fresh", search_radius_km)

        failure: ProviderError | None = None
        if self._live_search:
            try:
                return self._imported_now(own_request, search_radius_km)
            except ProviderError as error:
                failure = error
        for coverage in (own_coverage, *wider_coverages):
            if coverage is not None:
                return self._cached(coverage, "stale", search_radius_km)
        for item in reversed(narrower):
            coverage = self._cached_coverage(item, data)
            if coverage is not None:
                return self._cached(
                    coverage, "partial", min(search_radius_km, item.search_radius_km)
                )
        if failure is not None:
            raise failure
        return _OsmPlaces(
            places=[],
            status="partial",
            search_radius_km=search_radius_km,
            coverage_key="catalog:none",
            refreshed_at=None,
        )

    def _imported_now(
        self, request: RequestRadarPlacesIngestionInput, search_radius_km: float
    ) -> _OsmPlaces:
        result = self._ingestion_service.execute(request)
        return _OsmPlaces(
            places=result.places,
            status="refreshed",
            search_radius_km=search_radius_km,
            coverage_key=result.coverage.coverage_key,
            refreshed_at=result.coverage.refreshed_at.isoformat(),
        )

    def _cached(
        self, coverage: RadarCoverage, status: CoverageStatus, search_radius_km: float
    ) -> _OsmPlaces:
        return _OsmPlaces(
            places=self._repository.list_places(coverage.coverage_key),
            status=status,
            search_radius_km=search_radius_km,
            coverage_key=coverage.coverage_key,
            refreshed_at=coverage.refreshed_at.isoformat(),
        )

    def _ingestion_request(
        self, tier: RadarCoverageTier, data: ListNearbyRadarPlacesInput
    ) -> RequestRadarPlacesIngestionInput:
        """Import request for the cell of `tier` that contains the user.
        Centered on the cell, never on the user's exact position: that is
        what makes the cache shareable, and it also means the external
        provider never sees where a specific user is."""
        located = RequestRadarPlacesIngestionInput(
            owner_id=SHARED_RADAR_OWNER_ID,
            center_latitude=data.latitude,
            center_longitude=data.longitude,
            radius_km=ingestion_radius_km(tier, latitude=data.latitude, longitude=data.longitude),
            freshness_ttl_hours=self._freshness_ttl_hours,
            cell_size_degrees=tier.cell_size_degrees,
        )
        cell_center = located.coverage_window().cell_center
        return located.model_copy(
            update={
                "center_latitude": cell_center.latitude,
                "center_longitude": cell_center.longitude,
            }
        )

    def _cached_coverage(
        self, tier: RadarCoverageTier, data: ListNearbyRadarPlacesInput
    ) -> RadarCoverage | None:
        window = self._ingestion_request(tier, data).coverage_window()
        return self._repository.get_coverage(window.coverage_key)


def _from_zone(zone: PlaceZone, places: list[RadarPlace], search_radius_km: float) -> _OsmPlaces:
    return _OsmPlaces(
        places=places,
        status="stale" if zone.expired(datetime.now(UTC)) else "fresh",
        search_radius_km=search_radius_km,
        coverage_key=f"catalog:{zone.origin}",
        refreshed_at=zone.imported_at.isoformat(),
    )


def bounding_box(origin: Coordinates, radius_km: float) -> BoundingBox:
    """Square that contains the search circle; the exact distance filter
    runs afterwards on the rows it returns."""
    latitude_delta = radius_km / KM_PER_DEGREE_LATITUDE
    longitude_delta = radius_km / (
        KM_PER_DEGREE_LATITUDE * max(0.1, math.cos(math.radians(origin.latitude)))
    )
    return BoundingBox(
        min_latitude=origin.latitude - latitude_delta,
        max_latitude=origin.latitude + latitude_delta,
        min_longitude=origin.longitude - longitude_delta,
        max_longitude=origin.longitude + longitude_delta,
    )


def _claims_by_place(
    claims: list[RadarCompetenceClaim],
) -> dict[tuple[str, str], list[RadarCompetenceClaim]]:
    by_place: dict[tuple[str, str], list[RadarCompetenceClaim]] = {}
    for claim in claims:
        by_place.setdefault((claim.target_source, claim.target_source_id), []).append(claim)
    return by_place


def _nearest(
    places: list[RadarPlace],
    origin: Coordinates,
    data: ListNearbyRadarPlacesInput,
    search_radius_km: float,
) -> list[NearbyRadarPlace]:
    wanted_types = set(data.place_types)
    in_range = sorted(
        (
            NearbyRadarPlace(place=place, distance_km=haversine_distance_km(origin, place.location))
            for place in places
            if place.status == "active" and (not wanted_types or place.place_type in wanted_types)
        ),
        key=lambda item: item.distance_km,
    )
    taken: Counter[str] = Counter()
    nearby: list[NearbyRadarPlace] = []
    for item in in_range:
        if item.distance_km > search_radius_km:
            break
        if (
            item.place.place_type not in UNCAPPED_PLACE_TYPES
            and taken[item.place.place_type] >= data.per_type_limit
        ):
            continue
        taken[item.place.place_type] += 1
        nearby.append(item)
    return nearby
