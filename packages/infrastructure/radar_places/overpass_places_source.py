from __future__ import annotations

import json
import logging
import math
import re
import time
from datetime import UTC, datetime
from urllib import error, parse, request

from packages.core.application.services.request_radar_places_ingestion import (
    RequestRadarPlacesIngestionInput,
)
from packages.core.domain.geo.address_format import AddressParts, format_address
from packages.core.domain.geo.countries import get_radar_country, radar_country_for_point
from packages.core.domain.geo.models import Coordinates
from packages.core.domain.radar_places.competences import OSM_TREATS_PREFIX
from packages.core.domain.radar_places.labels import FALLBACK_LANGUAGE, default_place_name
from packages.core.domain.radar_places.models import OSM_SOURCE_NAME, RadarPlace
from packages.core.domain.radar_places.person_names import is_person_only
from packages.shared.config.settings import Settings
from packages.shared.errors.base import ProviderError

_OSM_SPECIES = {
    "dog": "dog",
    "dogs": "dog",
    "cat": "cat",
    "cats": "cat",
    "bird": "bird",
    "birds": "bird",
    "fish": "fish",
    "reptile": "reptile_amphibian",
    "reptiles": "reptile_amphibian",
    "rabbit": "small_mammal",
    "rodent": "small_mammal",
    "rodents": "small_mammal",
    "horse": "other",
    "horses": "other",
}

_logger = logging.getLogger(__name__)

# Tag filters of the pet categories, one Overpass statement each.
# Words that make an association, NGO or club one "of the animal world":
# protection groups (ENPA, LAV, OIPA, LIDA as whole words: "lida" alone
# is inside "solidarietà"), dog and cat clubs, shelter volunteers. POSIX
# syntax, shared by the Overpass query and by `_classify_tags`. "Rifugio"
# is left out on purpose: in Italy most associations named so run
# mountain huts.
ASSOCIATION_NAME_PATTERN = (
    "(^|[^a-z])(enpa|lav|oipa|lida)([^a-z]|$)|animal|cinofil|felin|zoofil|"
    "protezione animali|difesa del cane|kennel|canil|gattil|randagi"
)

OSM_SELECTORS = (
    '["amenity"="veterinary"]',
    '["shop"="pet"]',
    '["shop"="pet_grooming"]',
    '["amenity"="animal_boarding"]',
    '["amenity"="animal_training"]',
    '["amenity"="animal_breeding"]',
    '["office"="pet_sitting"]',
    '["craft"="dog_walker"]',
    '["leisure"="dog_park"]',
    '["amenity"="animal_shelter"]',
    # Associations have no animal-specific tag of their own in OSM: an
    # association, NGO or club counts when its `association` tag or its
    # name says it is about animals (ASSOCIATION_NAME_PATTERN).
    '["office"~"^(association|ngo|charity|foundation)$"]["association"~"animal",i]',
    f'["office"~"^(association|ngo|charity|foundation)$"]["name"~"{ASSOCIATION_NAME_PATTERN}",i]',
    f'["club"]["name"~"{ASSOCIATION_NAME_PATTERN}",i]',
    '["club"~"^(dog|cat|animal)$"]',
)

# Tags worth showing on a place card when the mapper recorded them. Only
# what OSM states is passed on: an absent key means "unknown", never "no".
_DETAIL_TAGS = (
    "barrier",
    "lit",
    "surface",
    "access",
    "drinking_water",
    "wheelchair",
    "dog",
    "fee",
    "emergency",
    "animal_shelter:adoption",
)

# Whole import, retries included. Kept well under a minute: the caller is
# an HTTP request with a person waiting, and the app retries on its own.
_TOTAL_TIME_BUDGET_SECONDS = 40.0
_MIN_ATTEMPT_SECONDS = 8.0
_MIN_QUERY_TIMEOUT_SECONDS = 15
# CLAUDE.md "Richieste a siti esterni": a 403 or 429 is a stop, with no retry
# in the same round and no other server "to get through".
_STOP_STATUSES = frozenset({403, 429})
# Hosts that answered 403/429 since this process started: not asked again.
# The lasting record is STOPPED_HOSTS in packages/shared/config/external_hosts.py,
# which a person updates after the warning in the logs.
_stopped_hosts: set[str] = set()


class _BlockedError(ProviderError):
    """HTTP 403 or 429: the server said no; the round stops here."""


class OverpassRadarPlacesSource:
    """OpenStreetMap place source backed by an Overpass API interpreter."""

    name = "openstreetmap_overpass"

    def __init__(self, settings: Settings) -> None:
        self._settings = settings

    def fetch_places(
        self,
        request_data: RequestRadarPlacesIngestionInput,
    ) -> list[RadarPlace]:
        radius_km = min(
            request_data.radius_km,
            self._settings.overpass_max_radius_km,
        )
        radius_meters = max(1, int(round(radius_km * 1000)))
        # Overpass admits a query only if the time it declares fits the
        # server's current load, so asking for the configured maximum on a
        # small area gets it rejected (429/504) when a modest request
        # would pass. Declare what the radius actually needs.
        query_timeout = min(
            self._settings.overpass_timeout_seconds,
            max(_MIN_QUERY_TIMEOUT_SECONDS, math.ceil(radius_km * 0.6)),
        )
        query = _build_overpass_query(
            latitude=request_data.center_latitude,
            longitude=request_data.center_longitude,
            radius_meters=radius_meters,
            timeout_seconds=query_timeout,
        )
        body = parse.urlencode({"data": query}).encode("utf-8")
        elements = self._fetch_elements(body, query_timeout=query_timeout)

        window = request_data.coverage_window()
        fetched_at = datetime.now(UTC)
        return [
            place
            for element in elements
            if isinstance(element, dict)
            for place in [
                self._map_element(
                    element,
                    request_data=request_data,
                    coverage_key=window.coverage_key,
                    fetched_at=fetched_at,
                )
            ]
            if place is not None
        ]

    def _fetch_elements(self, body: bytes, *, query_timeout: int) -> list[object]:
        """Tries the main interpreter, then each fallback mirror, once each,
        but only when a server is overloaded or unreachable (5xx, network).
        A 403 or 429 is a stop: the host is not asked again by this process,
        no other server is tried in the same round, and the error goes back.
        Bounded by one overall time budget so a slow chain cannot outlive
        the client's own timeout."""
        urls = [
            url
            for url in self._settings.overpass_urls
            if parse.urlsplit(url).netloc not in _stopped_hosts
        ]
        if not urls:
            raise ProviderError("No Overpass server is configured or available.")
        deadline = time.monotonic() + _TOTAL_TIME_BUDGET_SECONDS
        last_error: ProviderError | None = None
        for url in urls:
            host = parse.urlsplit(url).netloc
            remaining = deadline - time.monotonic()
            if last_error is not None and remaining < _MIN_ATTEMPT_SECONDS:
                raise last_error
            try:
                return self._request_elements(
                    url,
                    body,
                    timeout=min(query_timeout + 5, remaining),
                )
            except _BlockedError:
                _stopped_hosts.add(host)
                _logger.warning(
                    "Overpass host %s answered 403/429: stopped, no retry and no other "
                    "server in this round; add it to STOPPED_HOSTS",
                    host,
                )
                raise
            except ProviderError as exc:
                last_error = exc
                _logger.warning("Overpass attempt failed on %s: %s", host, str(exc)[:200])
        assert last_error is not None
        raise last_error

    def _request_elements(self, url: str, body: bytes, *, timeout: float) -> list[object]:
        http_request = request.Request(
            url=url,
            data=body,
            headers={
                "Content-Type": "application/x-www-form-urlencoded; charset=utf-8",
                "Accept": "application/json",
                "User-Agent": self._settings.overpass_user_agent,
            },
            method="POST",
        )

        try:
            with request.urlopen(http_request, timeout=timeout) as response:
                payload = json.loads(response.read().decode("utf-8"))
        except error.HTTPError as exc:
            detail = exc.read().decode("utf-8", errors="ignore")[:500]
            error_type = _BlockedError if exc.code in _STOP_STATUSES else ProviderError
            raise error_type(f"Overpass request failed with status {exc.code}: {detail}") from exc
        except error.URLError as exc:
            raise ProviderError(f"Unable to reach Overpass API: {exc.reason}") from exc
        except TimeoutError as exc:
            raise ProviderError("Overpass request timed out") from exc
        except json.JSONDecodeError as exc:
            raise ProviderError("Overpass response was not valid JSON") from exc

        elements = payload.get("elements", []) if isinstance(payload, dict) else None
        if not isinstance(elements, list):
            raise ProviderError("Overpass response did not contain an elements list")
        return elements

    def _map_element(
        self,
        element: dict[str, object],
        *,
        request_data: RequestRadarPlacesIngestionInput,
        coverage_key: str,
        fetched_at: datetime,
    ) -> RadarPlace | None:
        return map_osm_element(
            element,
            owner_id=request_data.owner_id,
            coverage_key=coverage_key,
            fetched_at=fetched_at,
            source_name=self.name,
        )


def map_osm_element(
    element: dict[str, object],
    *,
    owner_id: str,
    coverage_key: str,
    fetched_at: datetime,
    source_name: str = OSM_SOURCE_NAME,
    country_code: str | None = None,
) -> RadarPlace | None:
    """One Overpass element as a radar place, or None when it is not one
    of the pet categories or has no usable position. Shared by the live
    source and by the offline importer (scripts/radar/). `country_code`
    (the importer knows it) decides the language of the generic name and
    the order of the address; without it the `addr:country` tag, then the
    position, tell."""
    element_type = _read_string(element.get("type"))
    element_id = element.get("id")
    if element_type not in {"node", "way", "relation"} or not isinstance(element_id, int):
        return None

    tags_raw = element.get("tags")
    tags = (
        {str(key): str(value) for key, value in tags_raw.items()}
        if isinstance(tags_raw, dict)
        else {}
    )
    classification = _classify_tags(tags)
    if classification is None:
        return None
    place_type, subtype = classification

    latitude, longitude = _read_coordinates(element)
    if latitude is None or longitude is None:
        return None

    country = _country_code(tags, country_code, latitude, longitude)
    radar_country = get_radar_country(country) if country else None
    name = _first_tag(tags, "name", "brand", "operator") or default_place_name(
        place_type, radar_country.language if radar_country else FALLBACK_LANGUAGE
    )
    # Only facilities, never a person (possibly at a home address).
    if not name or is_person_only(name):
        return None

    source_external_id = f"{element_type}/{element_id}"
    source_url = f"https://www.openstreetmap.org/{source_external_id}"
    return RadarPlace(
        owner_id=owner_id,
        coverage_key=coverage_key,
        place_type=place_type,
        subtype=subtype,
        name=name,
        summary=_first_tag(tags, "description"),
        opening_hours=_first_tag(tags, "opening_hours"),
        species=_read_species(tags, place_type=place_type, subtype=subtype),
        details=_read_details(tags),
        city=_first_tag(tags, "addr:city", "addr:town", "addr:village"),
        address_label=_build_address_label(tags, country),
        latitude=latitude,
        longitude=longitude,
        source_name=source_name,
        source_external_id=source_external_id,
        external_record_id=source_external_id,
        source_url=source_url,
        phone=_first_tag(tags, "contact:phone", "phone"),
        website_url=_first_tag(tags, "contact:website", "website") or source_url,
        is_pet_friendly=True,
        tags=_display_tags(tags, subtype=subtype),
        source_payload=element,
        source_fetched_at=fetched_at,
        freshness_status="fresh",
        status="active",
    )


def _build_overpass_query(
    *,
    latitude: float,
    longitude: float,
    radius_meters: int,
    timeout_seconds: int,
) -> str:
    around = f"around:{radius_meters},{latitude:.6f},{longitude:.6f}"
    statements = "\n".join(f"  nwr({around}){selector};" for selector in OSM_SELECTORS)
    return f"[out:json][timeout:{timeout_seconds}];\n(\n{statements}\n);\nout center tags qt;"


def build_overpass_area_query(*, iso_3166_2: str, timeout_seconds: int) -> str:
    """Every pet place inside one administrative area (an Italian region,
    e.g. "IT-25"), for the offline importer."""
    statements = "\n".join(f"  nwr(area.a){selector};" for selector in OSM_SELECTORS)
    return (
        f'[out:json][timeout:{timeout_seconds}];\narea["ISO3166-2"="{iso_3166_2}"]->.a;\n'
        f"(\n{statements}\n);\nout center tags qt;"
    )


def _read_details(tags: dict[str, str]) -> dict[str, str]:
    details = {key: tags[key].strip() for key in _DETAIL_TAGS if tags.get(key, "").strip()}
    # Animals a practice states it treats (veterinary:treats:rabbit=yes):
    # the source of the "Esperti in esotici" filter (competences.py).
    details.update(
        {
            key: value.strip()
            for key, value in tags.items()
            if key.startswith(OSM_TREATS_PREFIX) and value.strip()
        }
    )
    return details


def _read_coordinates(element: dict[str, object]) -> tuple[float | None, float | None]:
    latitude = element.get("lat")
    longitude = element.get("lon")
    if isinstance(latitude, (int, float)) and isinstance(longitude, (int, float)):
        return float(latitude), float(longitude)

    center = element.get("center")
    if not isinstance(center, dict):
        return None, None
    center_lat = center.get("lat")
    center_lon = center.get("lon")
    if isinstance(center_lat, (int, float)) and isinstance(center_lon, (int, float)):
        return float(center_lat), float(center_lon)
    return None, None


_ASSOCIATION_NAME = re.compile(ASSOCIATION_NAME_PATTERN, re.IGNORECASE)


def is_pet_place(tags: dict[str, str]) -> bool:
    """Whether OSM tags describe a place the radar shows (the extract
    reader keeps only those, before any geometry is computed)."""
    return _classify_tags(tags) is not None


def _classify_tags(tags: dict[str, str]) -> tuple[str, str] | None:
    amenity = tags.get("amenity", "").strip().lower()
    shop = tags.get("shop", "").strip().lower()
    office = tags.get("office", "").strip().lower()
    craft = tags.get("craft", "").strip().lower()
    leisure = tags.get("leisure", "").strip().lower()

    if amenity == "animal_shelter":
        return "shelter", "amenity:animal_shelter"
    if amenity == "veterinary":
        return "veterinary", "amenity:veterinary"
    if shop == "pet_grooming":
        return "grooming", "shop:pet_grooming"
    if shop == "pet":
        return "shop", "shop:pet"
    if amenity == "animal_training":
        return "school", "amenity:animal_training"
    if amenity == "animal_breeding":
        return "breeder", "amenity:animal_breeding"
    if amenity == "animal_boarding":
        return "hotel", "amenity:animal_boarding"
    if office == "pet_sitting":
        return "pet_sitting", "office:pet_sitting"
    if craft == "dog_walker":
        return "pet_sitting", "craft:dog_walker"
    if leisure == "dog_park":
        return "dog_park", "leisure:dog_park"
    club = tags.get("club", "").strip().lower()
    if office in {"association", "ngo", "charity", "foundation"} or club:
        about_animals = (
            "animal" in tags.get("association", "").lower()
            or club in {"dog", "cat", "animal"}
            or _ASSOCIATION_NAME.search(tags.get("name", "")) is not None
        )
        if about_animals:
            return "association", f"office:{office}" if office else f"club:{club}"
    return None


def _read_species(tags: dict[str, str], *, place_type: str, subtype: str) -> list[str]:
    """Species a place is specifically for, in the app's canonical species
    keys (packages/core/domain/pet_profile/species.py). Empty means "not
    stated", which callers treat as relevant to every species."""
    if place_type == "dog_park" or subtype == "craft:dog_walker":
        return ["dog"]
    found: list[str] = []
    for key in ("animal_boarding", "animal_breeding", "animal_training", "animal_shelter", "pets"):
        for raw in tags.get(key, "").lower().replace(",", ";").split(";"):
            species = _OSM_SPECIES.get(raw.strip())
            if species and species not in found:
                found.append(species)
    return found


def _country_code(
    tags: dict[str, str], given: str | None, latitude: float, longitude: float
) -> str | None:
    if given:
        return given.strip().upper()
    tagged = tags.get("addr:country", "").strip().upper()
    if tagged:
        return tagged
    country = radar_country_for_point(Coordinates(latitude=latitude, longitude=longitude))
    return country.code if country else None


def _build_address_label(tags: dict[str, str], country_code: str | None = None) -> str | None:
    """The address as the country writes it (see geo/address_format.py)."""
    label = format_address(
        AddressParts(
            street=_first_tag(tags, "addr:street", "addr:place"),
            house_number=_first_tag(tags, "addr:housenumber"),
            postcode=_first_tag(tags, "addr:postcode"),
            city=_first_tag(tags, "addr:city", "addr:town", "addr:village"),
            state=_first_tag(tags, "addr:state"),
        ),
        country_code,
    )
    return label or None


def _display_tags(tags: dict[str, str], *, subtype: str) -> list[str]:
    values = [subtype]
    for key in ("opening_hours", "wheelchair", "operator", "brand"):
        value = tags.get(key, "").strip()
        if value:
            values.append(f"{key}={value}")
    return values


def _first_tag(tags: dict[str, str], *keys: str) -> str | None:
    for key in keys:
        value = tags.get(key, "").strip()
        if value:
            return value
    return None


def _read_string(value: object) -> str | None:
    text = value.strip() if isinstance(value, str) else None
    return text or None
