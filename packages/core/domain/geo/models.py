import math
from datetime import datetime
from typing import Literal

from pydantic import BaseModel, Field, field_validator

from packages.core.domain.common.entity import utc_now

EARTH_RADIUS_KM = 6371.0088


class Coordinates(BaseModel):
    latitude: float
    longitude: float

    @field_validator("latitude")
    @classmethod
    def _validate_latitude(cls, value: float) -> float:
        if not -90 <= value <= 90:
            raise ValueError("latitude must be between -90 and 90")
        return value

    @field_validator("longitude")
    @classmethod
    def _validate_longitude(cls, value: float) -> float:
        if not -180 <= value <= 180:
            raise ValueError("longitude must be between -180 and 180")
        return value


def haversine_distance_km(a: Coordinates, b: Coordinates) -> float:
    """Great-circle distance between two points. The single distance
    primitive every "nearby" filter (marketplace, local activities) reuses,
    so the notion of "close" stays consistent across features."""
    lat1, lon1, lat2, lon2 = (
        math.radians(a.latitude),
        math.radians(a.longitude),
        math.radians(b.latitude),
        math.radians(b.longitude),
    )
    delta_lat = lat2 - lat1
    delta_lon = lon2 - lon1
    h = (
        math.sin(delta_lat / 2) ** 2
        + math.cos(lat1) * math.cos(lat2) * math.sin(delta_lon / 2) ** 2
    )
    return 2 * EARTH_RADIUS_KM * math.asin(math.sqrt(h))


LISTING_GRID_STEPS_PER_DEGREE = 100


def _snap_to_grid(value: float) -> float:
    # Half away from zero, like Dart's round() and Postgres' round(numeric):
    # Python's round() is banker's rounding and would disagree on exact halves.
    steps = math.floor(abs(value) * LISTING_GRID_STEPS_PER_DEGREE + 0.5)
    return math.copysign(steps, value) / LISTING_GRID_STEPS_PER_DEGREE


def approximate_coordinates(exact: Coordinates) -> Coordinates:
    """Snaps a coordinate to a fixed 0.01-degree grid (~1.1 km north-south,
    ~0.8 km east-west in Italy). Used for marketplace listings since
    2026-10-07 instead of a per-listing random offset: that one is
    centred on the real address, so averaging one seller's listings walks
    back to it, while a grid point is shared by everyone in the cell and
    never reveals more than the cell. Mirrors the app's
    marketplace/domain/listing_location.dart and the database's
    guard_marketplace_listing trigger."""
    return Coordinates(
        latitude=max(-90.0, min(90.0, _snap_to_grid(exact.latitude))),
        longitude=max(-180.0, min(180.0, _snap_to_grid(exact.longitude))),
    )


LocationSource = Literal["device_gps", "manual"]
LocationMode = Literal["current_position", "home_residence"]


class UserLocation(BaseModel):
    """One record per owner (mirrors AccountConsents' single-row-per-owner
    shape). `mode` picks which of `home`/`current` other features should
    read; the UI's exact toggle label is a presentation-layer decision, not
    modeled here (see docs/settings/01_brainstorm.md)."""

    owner_id: str
    mode: LocationMode = "current_position"
    home: Coordinates | None = None
    home_label: str | None = None
    home_country_code: str | None = Field(default=None, pattern=r"^[A-Z]{2}$")
    home_city: str | None = Field(default=None, max_length=200)
    home_saved_at: datetime | None = None
    current: Coordinates | None = None
    current_label: str | None = None
    current_source: LocationSource | None = None
    current_captured_at: datetime | None = None
    updated_at: datetime = Field(default_factory=utc_now)

    @property
    def reference(self) -> Coordinates | None:
        """The point distances are measured from: the one `mode` picks, else whichever is
        saved (the app's `resolveReferenceLocation`). None: no Località."""
        preferred = self.home if self.mode == "home_residence" else self.current
        return preferred or self.current or self.home
