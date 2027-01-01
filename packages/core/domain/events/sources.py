"""The library of event sources and the rules that decide which events are worth importing.

Every value the team may want to change lives in the admin portal, never here: the sources, how
often each is read and the excluded words in `event_sources` / `event_import_settings`; the area
and its radius in the geographic schedules the portal already has (`admin_ingestion_schedules`),
the same for the places and for the events. Nothing here contacts a site.
"""

from __future__ import annotations

import re
from collections.abc import Iterable, Sequence
from datetime import date
from typing import Literal
from urllib.parse import urlsplit

from pydantic import BaseModel, Field, model_validator

from packages.core.domain.events.rules import BLOCKED_SOURCE_DOMAINS, EVENT_TYPES
from packages.core.domain.geo.models import Coordinates, haversine_distance_km

SourceKind = Literal[
    "federation", "fair", "municipality", "tourism_board", "open_data", "association", "other"
]
SourceFormat = Literal["ical", "json", "csv", "manual"]
TermsStatus = Literal["to_check", "allowed", "denied"]

# What `mapping` may say of a JSON or CSV source: our field -> the column, or the path in the
# JSON ("name.fi", "position.coordinates.0"). `items` is the path of the list itself.
MAPPING_KEYS = frozenset(
    {
        "items", "id", "title", "description", "starts_on", "ends_on", "url", "city", "venue",
        "latitude", "longitude",
    }
)  # fmt: skip
# What every event of the source has when the feed does not say it.
DEFAULT_KEYS = frozenset(
    {
        "event_type", "city", "region", "province_code", "organizer_name", "page_url",
        "latitude", "longitude",
    }
)  # fmt: skip


def contains_word(text: str, words: Iterable[str]) -> bool:
    """Whether one of [words] is in [text] as a whole word: "cani" is not in "meccanici". A star
    stands for the rest of the word, for the languages that join them: "hond*", "*hund"."""
    for word in words:
        pattern = re.escape(word.strip().casefold()).replace(r"\*", r"\w*")
        if pattern and re.search(rf"(?<!\w){pattern}(?!\w)", text.casefold()):
            return True
    return False


class ImportSettings(BaseModel):
    excluded_words: list[str] = Field(default_factory=list, max_length=100)

    @model_validator(mode="after")
    def _words(self) -> ImportSettings:
        self.excluded_words = clean_words(self.excluded_words)
        return self


class ImportZone(BaseModel):
    """An enabled geographic schedule of the portal: its centre and its radius."""

    name: str = ""
    latitude: float
    longitude: float
    radius_km: float = Field(gt=0)
    # At least one owner lives inside it (SQL function `event_import_zones`).
    has_users: bool

    def contains(self, place: Coordinates) -> bool:
        centre = Coordinates(latitude=self.latitude, longitude=self.longitude)
        return haversine_distance_km(centre, place) <= self.radius_km


def clean_words(words: Iterable[str]) -> list[str]:
    cleaned = dict.fromkeys(word.strip().casefold() for word in words if word.strip(" *"))
    if any(len(word) > 60 for word in cleaned):
        raise ValueError("una parola supera i 60 caratteri")
    return list(cleaned)


def is_wanted(place: Coordinates, zones: Sequence[ImportZone]) -> bool:
    """Whether [place] is in a zone of the portal where at least one owner lives."""
    return any(zone.has_users and zone.contains(place) for zone in zones)


def _https_host(url: str) -> str | None:
    parts = urlsplit(url)
    return parts.hostname.lower() if parts.scheme == "https" and parts.hostname else None


class EventSource(BaseModel):
    """One entry of the library. It may be switched on only when a person has read the site's
    robots.txt and terms (`terms_status`, `checked_on`) and the import knows how to read it."""

    key: str = Field(pattern=r"^[a-z0-9]+(?:-[a-z0-9]+)*$", min_length=3, max_length=60)
    name: str = Field(min_length=2, max_length=160)
    kind: SourceKind
    format: SourceFormat = "manual"
    countries: list[str] = Field(min_length=1, max_length=40)
    page_url: str = Field(min_length=8, max_length=500)
    feed_url: str | None = Field(default=None, max_length=1000)
    license: str = Field(default="", max_length=200)
    terms_url: str | None = Field(default=None, max_length=500)
    terms_status: TermsStatus = "to_check"
    checked_on: date | None = None
    keywords: list[str] = Field(default_factory=list, max_length=60)
    # Every event of the source is about pets: no word is needed.
    only_pets: bool = False
    mapping: dict[str, str] = Field(default_factory=dict)
    defaults: dict[str, str] = Field(default_factory=dict)
    notes: str = Field(default="", max_length=1000)
    # How often it is read; the limits are those of the portal's schedules.
    interval_hours: int = Field(ge=1, le=8760)
    enabled: bool = False

    @model_validator(mode="after")
    def _check(self) -> EventSource:
        self.countries = list(dict.fromkeys(code.strip().upper() for code in self.countries))
        if wrong := [code for code in self.countries if not re.fullmatch(r"[A-Z]{2}", code)]:
            raise ValueError(f"sigla di paese non valida: {', '.join(wrong)}")
        self.keywords = clean_words(self.keywords)
        for url in filter(None, (self.page_url, self.feed_url, self.terms_url)):
            host = _https_host(url)
            if host is None:
                raise ValueError("gli indirizzi devono iniziare con https://")
            labels = f".{host}"
            for blocked in BLOCKED_SOURCE_DOMAINS:
                if (
                    f".{blocked}" in labels
                    if blocked.endswith(".")
                    else labels.endswith(f".{blocked}")
                ):
                    raise ValueError(f"{host}: social network e aggregatori non sono ammessi")
        self._check_details("mapping", self.mapping, MAPPING_KEYS)
        self._check_details("defaults", self.defaults, DEFAULT_KEYS)
        if self.defaults.get("event_type", "other") not in EVENT_TYPES:
            raise ValueError("tipo di evento sconosciuto")
        if ("latitude" in self.defaults) != ("longitude" in self.defaults):
            raise ValueError("latitudine e longitudine vanno date insieme")
        if "latitude" in self.defaults:
            Coordinates(
                latitude=float(self.defaults["latitude"]),
                longitude=float(self.defaults["longitude"]),
            )
        if self.enabled and (missing := self.missing_to_enable()):
            raise ValueError("per attivare la fonte: " + "; ".join(missing))
        return self

    @staticmethod
    def _check_details(name: str, values: dict[str, str], allowed: frozenset[str]) -> None:
        if unknown := sorted(set(values) - allowed):
            raise ValueError(f"{name}: campi sconosciuti {', '.join(unknown)}")
        if any(len(value) > 300 for value in values.values()):
            raise ValueError(f"{name}: valore troppo lungo")

    def missing_to_enable(self) -> list[str]:
        missing: list[str] = []
        if self.terms_status != "allowed" or self.checked_on is None or not self.terms_url:
            missing.append("leggere robots.txt e termini, e registrare esito, data e indirizzo")
        if not self.license:
            missing.append("indicare la licenza")
        if self.format == "manual" or not self.feed_url:
            missing.append("indicare un indirizzo leggibile dal programma (iCal, JSON o CSV)")
        if self.format in ("json", "csv") and not {"title", "starts_on"} <= self.mapping.keys():
            missing.append("dire quali campi hanno titolo e data")
        if len(self.countries) != 1:
            missing.append("un solo paese per indirizzo")
        if not (self.keywords or self.only_pets):
            missing.append("mettere le parole che riconoscono gli eventi per animali")
        if not ({"city", "region"} & self.defaults.keys() or "city" in self.mapping):
            missing.append("dire la città o la regione")
        return missing
