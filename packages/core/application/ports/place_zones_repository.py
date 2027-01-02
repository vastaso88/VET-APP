from typing import Protocol

from packages.core.domain.geo.models import Coordinates
from packages.core.domain.radar_places.models import RadarCountryCoverage, RadarPlace
from packages.core.domain.radar_places.zones import PlaceImportSettings, PlaceSource, PlaceZone


class PlaceZonesRepository(Protocol):
    """The circles already imported and what the admin portal says about the bubble."""

    def zones_at(self, point: Coordinates) -> list[PlaceZone]:
        """The circles that contain the point."""
        ...

    def country_at(self, point: Coordinates) -> RadarCountryCoverage | None:
        """What is imported for the country of the point, told by the nearest place."""
        ...

    def settings(self) -> PlaceImportSettings: ...

    def live_source(self) -> PlaceSource | None:
        """The one live source switched on, if any."""
        ...

    def claim_bubble(self, owner_id: str, *, wait_hours: int) -> bool:
        """Books a new bubble for the owner; False within the wait since their last one."""
        ...

    def save_bubble(
        self, zone: PlaceZone, places: list[RadarPlace], *, overture_country: str | None = None
    ) -> None:
        """Writes the places, drops the ones of the same source that are gone from the circle."""
        ...

    def stop_source(self, key: str, reason: str) -> None:
        """The source said no: it goes off until a person decides."""
        ...
