"""The «bubble»: places around an owner who signs in, or opens the app, where nothing has been
imported (a new owner, a journey, a move).

One call imports one radius and says whether there is another: the app calls again until there is
none, so the nearest places are there first. It starts from the opening of the app, never from
the movements: a new bubble starts only once per owner in the hours set in the admin portal."""

from __future__ import annotations

from collections.abc import Callable
from datetime import UTC, datetime, timedelta
from typing import Literal

from pydantic import BaseModel

from packages.core.application.ports.place_zones_repository import PlaceZonesRepository
from packages.core.application.ports.radar_catalog_repository import RadarCatalogRepository
from packages.core.application.ports.radar_places_source import RadarPlacesSource
from packages.core.application.services.list_nearby_radar_places import (
    SHARED_RADAR_OWNER_ID,
    bounding_box,
)
from packages.core.application.services.request_radar_places_ingestion import (
    RequestRadarPlacesIngestionInput,
)
from packages.core.domain.geo.models import Coordinates, approximate_coordinates
from packages.core.domain.radar_places.models import OVERTURE_SOURCE_NAME
from packages.core.domain.radar_places.zones import (
    PlaceImportSettings,
    PlaceSource,
    PlaceZone,
    next_bubble_radius,
)
from packages.shared.errors.base import ProviderBlockedError, ProviderError

# off: not switched on in the portal. covered: nothing to do. wait: this owner had one recently.
# imported: this radius is in. unavailable: the source did not answer.
BubbleStatus = Literal["off", "covered", "wait", "imported", "unavailable"]


class OpenPlaceBubbleOutput(BaseModel):
    status: BubbleStatus
    radius_km: float | None = None
    place_count: int = 0
    # There is a wider radius to ask for.
    more: bool = False


class OpenPlaceBubbleService:
    def __init__(
        self,
        zones: PlaceZonesRepository,
        catalog: RadarCatalogRepository,
        live_source: Callable[[PlaceSource, PlaceImportSettings], RadarPlacesSource],
    ) -> None:
        self._zones = zones
        self._catalog = catalog
        self._live_source = live_source

    def execute(self, *, owner_id: str, point: Coordinates) -> OpenPlaceBubbleOutput:
        settings = self._zones.settings()
        source = self._zones.live_source() if settings.bubble_enabled else None
        if source is None or not settings.bubble_valid_days or not settings.bubble_wait_hours:
            return OpenPlaceBubbleOutput(status="off")

        now = datetime.now(UTC)
        around = self._zones.zones_at(point)
        radius = next_bubble_radius(settings.bubble_radii_km, around, now=now)
        if radius is None:
            return OpenPlaceBubbleOutput(status="covered")
        started = any(not zone.expired(now) for zone in around)
        if not started:
            # Places imported before the zones existed (a whole country) still count.
            widest = max(settings.bubble_radii_km)
            box = bounding_box(point, widest)
            if self._catalog.list_osm_places(box) or self._catalog.list_open_places(box):
                return OpenPlaceBubbleOutput(status="covered")
            if not self._zones.claim_bubble(owner_id, wait_hours=settings.bubble_wait_hours):
                return OpenPlaceBubbleOutput(status="wait")

        # Rounded to about a kilometre: the provider never learns where someone is.
        centre = approximate_coordinates(point)
        try:
            places = self._live_source(source, settings).fetch_places(
                RequestRadarPlacesIngestionInput(
                    owner_id=SHARED_RADAR_OWNER_ID,
                    center_latitude=centre.latitude,
                    center_longitude=centre.longitude,
                    radius_km=radius,
                    freshness_ttl_hours=settings.bubble_valid_days * 24,
                )
            )
        except ProviderBlockedError:
            self._zones.stop_source(source.key, "il sito ha risposto 403 o 429")
            return OpenPlaceBubbleOutput(status="unavailable")
        except ProviderError:
            return OpenPlaceBubbleOutput(status="unavailable")

        self._zones.save_bubble(
            PlaceZone(
                id=f"bubble:{centre.latitude:.2f}:{centre.longitude:.2f}",
                origin="bubble",
                latitude=centre.latitude,
                longitude=centre.longitude,
                radius_km=radius,
                source_key=source.key,
                place_count=len(places),
                imported_at=now,
                expires_at=now + timedelta(days=settings.bubble_valid_days),
            ),
            places,
            overture_country=(
                source.country if places and places[0].source_name == OVERTURE_SOURCE_NAME else None
            ),
        )
        return OpenPlaceBubbleOutput(
            status="imported",
            radius_km=radius,
            place_count=len(places),
            more=radius < max(settings.bubble_radii_km),
        )
