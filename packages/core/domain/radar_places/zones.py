"""Where places are imported: whole countries, each with its own day, hour and frequency (owner,
30/12/2026: the whole of Europe once, then refreshed), and circles.

Two kinds of circle: the zones the team sets in the admin portal (the geographic schedules) and
the «bubbles», opened when an owner signs in or opens the app where nothing was imported. Every
radius, wait and source is a value of the portal: none is written here.
"""

from __future__ import annotations

import re
from collections.abc import Sequence
from datetime import date, datetime
from typing import Literal
from urllib.parse import urlsplit

from pydantic import BaseModel, Field, model_validator

from packages.core.domain.geo.models import Coordinates, haversine_distance_km


class PlaceSource(BaseModel):
    """`file`: an OpenStreetMap extract. `overture`: one country of the Overture release in the
    bucket at `url`. Both are read by the job. `live`: a server with the Overpass interface
    asked by the backend, for the bubbles."""

    key: str = Field(pattern=r"^[a-z0-9]+(?:-[a-z0-9]+)*$", min_length=3, max_length=60)
    name: str = Field(min_length=2, max_length=160)
    kind: Literal["file", "overture", "live"]
    country: str | None = None
    # The file holds the whole country, not one region of it.
    whole_country: bool = False
    url: str = Field(min_length=12, max_length=1000)
    license: str = Field(default="", max_length=200)
    terms_url: str | None = Field(default=None, max_length=500)
    terms_status: Literal["to_check", "allowed", "denied"] = "to_check"
    checked_on: date | None = None
    notes: str = Field(default="", max_length=1000)
    enabled: bool = False

    @model_validator(mode="after")
    def _check(self) -> PlaceSource:
        self.country = (self.country or "").strip().upper() or None
        if self.country and not re.fullmatch(r"[A-Z]{2}", self.country):
            raise ValueError("sigla di paese non valida")
        for url in filter(None, (self.url, self.terms_url)):
            parts = urlsplit(url)
            if parts.scheme != "https" or not parts.hostname:
                raise ValueError("gli indirizzi devono iniziare con https://")
        if self.kind != "live" and self.country is None:
            raise ValueError("indicare il paese")
        if self.kind == "overture":
            self.whole_country = True
            self.url = self.url.rstrip("/")
        if self.kind == "file":
            if not urlsplit(self.url).path.endswith(".osm.pbf"):
                raise ValueError("il file deve finire con .osm.pbf")
        if self.enabled and not (
            self.terms_status == "allowed" and self.checked_on and self.terms_url and self.license
        ):
            raise ValueError(
                "per attivare la fonte: leggere robots.txt e termini, e registrare esito, data, "
                "indirizzo e licenza"
            )
        return self


class PlaceImportSettings(BaseModel):
    """The import and the bubble, as the portal sets them. The bubble is off and without
    values until someone writes them."""

    bubble_enabled: bool = False
    # From the nearest to the widest: the first answer comes quickly, then it widens.
    bubble_radii_km: list[float] = Field(default_factory=list, max_length=10)
    bubble_valid_days: int | None = Field(default=None, gt=0)
    # Between two bubbles of the same owner: whoever opens the app along a journey starts one.
    bubble_wait_hours: int | None = Field(default=None, gt=0)
    # Overture says how sure it is of each place: below this one it is not imported.
    min_confidence: float | None = Field(default=None, ge=0, le=1)

    @model_validator(mode="after")
    def _check(self) -> PlaceImportSettings:
        self.bubble_radii_km = sorted(set(self.bubble_radii_km))
        if any(radius <= 0 for radius in self.bubble_radii_km):
            raise ValueError("i raggi devono essere maggiori di zero")
        if self.bubble_enabled and not (
            self.bubble_radii_km and self.bubble_valid_days and self.bubble_wait_hours
        ):
            raise ValueError("per attivare la bolla servono raggi, durata e attesa")
        return self


class PlaceZone(BaseModel):
    """A circle already imported."""

    id: str
    origin: Literal["zone", "bubble"]
    name: str = ""
    latitude: float
    longitude: float
    radius_km: float = Field(gt=0)
    source_key: str
    place_count: int = 0
    imported_at: datetime
    expires_at: datetime | None = None

    def distance_km(self, point: Coordinates) -> float:
        return haversine_distance_km(
            Coordinates(latitude=self.latitude, longitude=self.longitude), point
        )

    def contains(self, point: Coordinates) -> bool:
        return self.distance_km(point) <= self.radius_km

    def reach_km(self, point: Coordinates) -> float:
        """How far around [point] this circle has everything."""
        return max(0.0, self.radius_km - self.distance_km(point))

    def expired(self, now: datetime) -> bool:
        return self.expires_at is not None and self.expires_at <= now


def next_bubble_radius(
    radii_km: Sequence[float], zones: Sequence[PlaceZone], *, now: datetime
) -> float | None:
    """The radius to import next, given the circles around the owner; None when there is nothing
    left: a zone of the portal is there, or a bubble has reached the widest radius."""
    current = [zone for zone in zones if not zone.expired(now)]
    if any(zone.origin == "zone" for zone in current):
        return None
    reached = max((zone.radius_km for zone in current), default=0.0)
    return next((radius for radius in sorted(radii_km) if radius > reached), None)
