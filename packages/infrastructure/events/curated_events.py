"""Validation and loading of the hand-curated events file(s).

Events of the "Eventi" section come from `data/events/curated/*.json`, written
by a person who checked date and link on the organizer's official site. This
module is the gate between those files and the database: it refuses anything
the project's rules (docs/features/events_engine.md) do not allow, so a typo or
a shortcut can never reach production. `scripts/events/import_curated.py` is
the thin command-line wrapper around it.
"""

from __future__ import annotations

import json
import re
from collections.abc import Collection, Sequence
from dataclasses import dataclass
from datetime import UTC, date, datetime
from pathlib import Path
from typing import Any
from urllib.parse import urlparse

from pydantic import ValidationError

from packages.core.domain.events.regions import COUNTRIES, DEFAULT_COUNTRY, regions_of
from packages.core.domain.events.rules import (
    BLOCKED_SOURCE_DOMAINS,
    EVENT_TYPES,
    bridge_expired,
    contains_personal_data,
    is_valid_subdivision,
)
from packages.core.domain.geo.models import Coordinates

LEVELS = ("local", "provincial", "regional", "national", "international")

# How the level was decided (docs/features/events_engine.md, section 2.2).
LEVEL_BASES = frozenset(
    {
        "official_qualification",
        "federation_title",
        "declared_metrics",
        "organizer_claim",
        "curated",
        "default",
    }
)

# Rule 2 of the document: an organizer calling its own event "international" is
# marketing, not a document - without a documented basis the level never goes
# above "regional", and "default" means "local" by definition.
_LEVEL_CAP_WITHOUT_DOCUMENT = {"organizer_claim": "regional", "default": "local"}

STATUSES = frozenset({"published", "cancelled", "postponed", "rejected", "draft"})

_SLUG = re.compile(r"^[a-z0-9]+(-[a-z0-9]+)*$")

DEFAULT_LICENSE = "fatti pubblici verificati sul sito dell'organizzatore"
SOURCE_KEY = "curated"


class CuratedEventError(ValueError):
    """A curated event that must not be imported, with the reason in clear."""


class UnusableSourceError(CuratedEventError):
    """The link is a social network or an aggregator (`BLOCKED_SOURCE_DOMAINS`), never an
    organizer's own page. The pre-check of "Segnala un evento" tells the user at once
    (`precheck_submission`). A bridge host after the bridge is a plain `CuratedEventError`:
    it may well be the organizer's own site, so the moderator decides, not the user's form."""


class BridgeEndedError(CuratedEventError):
    """The link is on a bridge host and the bridge is over. The message is for the curated
    files (the event must leave them); `submission_to_curated` says it in its own words."""


def is_blocked_source_host(host: str) -> bool:
    """Whether [host] belongs to a blocked domain, matched on whole labels: `x.com` refuses
    `x.com` and `www.x.com`, not `box.com`; an entry ending with a dot (`eventbrite.`) is a
    brand under any top-level domain (`eventbrite.it`, `www.eventbrite.co.uk`)."""
    host = host.lower().rstrip(".")
    for blocked in BLOCKED_SOURCE_DOMAINS:
        if blocked.endswith("."):
            if host.startswith(blocked) or f".{blocked}" in host:
                return True
        elif host == blocked or host.endswith(f".{blocked}"):
            return True
    return False


@dataclass(frozen=True)
class CuratedEvent:
    slug: str
    title: str
    event_type: str
    level: str
    level_basis: str
    starts_on: date
    ends_on: date
    source_url: str
    verified_on: date
    status: str
    country: str = DEFAULT_COUNTRY
    region: str | None = None
    city: str | None = None
    province_code: str | None = None
    venue_name: str | None = None
    organizer_name: str | None = None
    description: str | None = None
    # Where it takes place, for the owners just over the border (rule of `abroad.py`). Optional:
    # an event without it is never shown in another country, unless it is international.
    place: Coordinates | None = None


def _text(raw: dict[str, Any], key: str, *, required: bool = False) -> str | None:
    value = raw.get(key)
    if value is None or (isinstance(value, str) and not value.strip()):
        if required:
            raise CuratedEventError(f"campo obbligatorio mancante: {key}")
        return None
    if not isinstance(value, str):
        raise CuratedEventError(f"{key} deve essere un testo")
    return value.strip()


def _date(raw: dict[str, Any], key: str) -> date:
    value = _text(raw, key, required=True)
    assert value is not None
    try:
        return date.fromisoformat(value)
    except ValueError as exc:
        raise CuratedEventError(f"{key} non è una data ISO (AAAA-MM-GG): {value!r}") from exc


def _place(raw: dict[str, Any]) -> Coordinates | None:
    latitude, longitude = raw.get("latitude"), raw.get("longitude")
    if latitude is None and longitude is None:
        return None
    try:
        return Coordinates.model_validate({"latitude": latitude, "longitude": longitude})
    except ValidationError as exc:
        raise CuratedEventError(
            "latitude e longitude vanno date insieme, in gradi decimali "
            "(da -90 a 90 e da -180 a 180)"
        ) from exc


def _reject_personal_data(key: str, value: str | None) -> None:
    if value is None:
        return
    if contains_personal_data(value):
        raise CuratedEventError(
            f"{key} contiene un indirizzo email o un numero di telefono: "
            "nel repository pubblico vanno solo fatti sull'ente, mai contatti"
        )


def _validate_source_url(url: str) -> None:
    parsed = urlparse(url)
    if parsed.scheme not in ("http", "https") or not parsed.hostname:
        raise CuratedEventError(f"source_url non è un indirizzo http(s) valido: {url!r}")
    host = parsed.hostname.lower()
    if is_blocked_source_host(host):
        raise UnusableSourceError(
            f"source_url punta a {host}: social network e aggregatori non sono fonti ammesse; "
            "serve la pagina ufficiale dell'organizzatore"
        )


def validate_curated_event(
    raw: object, *, today: date | None = None, more_countries: Collection[str] = ()
) -> CuratedEvent:
    """Turns one JSON object into a `CuratedEvent` or raises `CuratedEventError`.
    [more_countries]: those of a source of the portal, beyond the variants of the app."""
    if not isinstance(raw, dict):
        raise CuratedEventError("ogni evento deve essere un oggetto JSON")
    reference_day = today or datetime.now(UTC).date()

    slug = _text(raw, "slug", required=True)
    title = _text(raw, "title", required=True)
    event_type = _text(raw, "event_type", required=True)
    level = _text(raw, "level", required=True)
    level_basis = _text(raw, "level_basis", required=True)
    source_url = _text(raw, "source_url", required=True)
    assert slug and title and event_type and level and level_basis and source_url

    if not _SLUG.match(slug):
        raise CuratedEventError(f"slug non valido (minuscole, cifre e trattini): {slug!r}")
    if event_type not in EVENT_TYPES:
        raise CuratedEventError(f"event_type sconosciuto: {event_type!r}")
    if level not in LEVELS:
        raise CuratedEventError(f"level sconosciuto: {level!r}")
    if level_basis not in LEVEL_BASES:
        raise CuratedEventError(f"level_basis sconosciuto: {level_basis!r}")
    cap = _LEVEL_CAP_WITHOUT_DOCUMENT.get(level_basis)
    if cap is not None and LEVELS.index(level) > LEVELS.index(cap):
        raise CuratedEventError(
            f"level {level!r} non è ammesso con level_basis {level_basis!r} "
            f"(senza un documento il massimo è {cap!r})"
        )

    starts_on = _date(raw, "starts_on")
    ends_on = _date(raw, "ends_on")
    if ends_on < starts_on:
        raise CuratedEventError("ends_on precede starts_on")

    verified_on = _date(raw, "verified_on")
    if verified_on > reference_day:
        raise CuratedEventError("verified_on è nel futuro")

    status = _text(raw, "status") or "published"
    if status not in STATUSES:
        raise CuratedEventError(f"status sconosciuto: {status!r}")

    _validate_source_url(source_url)
    if expired := bridge_expired(source_url, reference_day):
        raise BridgeEndedError(expired)

    # No "country" means Italy: files written before the column existed keep
    # working unchanged.
    country = (_text(raw, "country") or DEFAULT_COUNTRY).upper()
    if country not in COUNTRIES and country not in more_countries:
        raise CuratedEventError(
            f"country non gestito: {country!r} (ammessi: {', '.join(sorted(COUNTRIES))})"
        )

    region = _text(raw, "region")
    if region is not None and region not in regions_of(country):
        raise CuratedEventError(f"region non è una regione nota per il paese {country}: {region!r}")
    province_code = _text(raw, "province_code")
    if province_code is not None and not is_valid_subdivision(country, province_code):
        expected = (
            "una sigla di due lettere maiuscole"
            if country == DEFAULT_COUNTRY
            else "un codice di 1-3 lettere o cifre maiuscole"
        )
        raise CuratedEventError(f"province_code deve essere {expected}: {province_code!r}")
    city = _text(raw, "city")
    if status in ("published", "cancelled", "postponed") and not (city or region):
        raise CuratedEventError("serve almeno city o region per mostrare dove si svolge")

    venue_name = _text(raw, "venue_name")
    organizer_name = _text(raw, "organizer_name")
    description = _text(raw, "description")
    for key, value in (
        ("title", title),
        ("venue_name", venue_name),
        ("organizer_name", organizer_name),
        ("description", description),
    ):
        _reject_personal_data(key, value)

    return CuratedEvent(
        slug=slug,
        title=title,
        event_type=event_type,
        level=level,
        level_basis=level_basis,
        starts_on=starts_on,
        ends_on=ends_on,
        source_url=source_url,
        verified_on=verified_on,
        status=status,
        country=country,
        region=region,
        city=city,
        province_code=province_code,
        venue_name=venue_name,
        organizer_name=organizer_name,
        description=description,
        place=_place(raw),
    )


def curated_event_to_row(
    event: CuratedEvent,
    *,
    now_iso: str,
    source: str = SOURCE_KEY,
    license_text: str = DEFAULT_LICENSE,
) -> dict[str, Any]:
    """The `events` row for an event. The verification date is the curator's
    (`verified_on`, the day the date and link were checked on the official
    site), not the day the import ran. `source` and `license_text` name where
    the event came from when it is not a hand-curated file (feed importers,
    suggestions of the users). The coordinates are written only when known, so
    an import works on a database without their columns
    (scripts/setup/events_abroad.sql)."""
    place = event.place
    return {
        **({"latitude": place.latitude, "longitude": place.longitude} if place else {}),
        "slug": event.slug,
        "title": event.title,
        "description": event.description,
        "event_type": event.event_type,
        "level": event.level,
        "level_basis": event.level_basis,
        "audience": "public",
        "country": event.country,
        "starts_on": event.starts_on.isoformat(),
        "ends_on": event.ends_on.isoformat(),
        "city": event.city,
        "province_code": event.province_code,
        "region": event.region,
        "venue_name": event.venue_name,
        "organizer_name": event.organizer_name,
        "source_url": event.source_url,
        "source": source,
        "license": license_text,
        "status": event.status,
        "verification_status": "verified",
        "last_verified_at": datetime.combine(
            event.verified_on, datetime.min.time(), tzinfo=UTC
        ).isoformat(),
        "updated_at": now_iso,
    }


def with_the_same_columns(rows: Sequence[dict[str, Any]]) -> list[dict[str, Any]]:
    """The rows of one import, written together: a list whose rows have different keys is not a
    valid bulk write. When one event has coordinates the others say they have none; when nobody
    has them the columns are not named at all."""
    columns = list(dict.fromkeys(column for row in rows for column in row))
    return [{column: row.get(column) for column in columns} for row in rows]


def load_curated_events(
    directory: Path | Sequence[Path], *, today: date | None = None
) -> tuple[list[CuratedEvent], list[str]]:
    """Reads every `*.json` file in `directory` (one folder or several; a
    folder that does not exist is skipped; each file an object with an
    `events` list, or a bare list). Returns the valid events and a readable
    problem per rejected event: one bad entry never hides the others, but the
    caller decides whether any problem stops the import."""
    events: list[CuratedEvent] = []
    problems: list[str] = []
    seen_slugs: dict[str, str] = {}

    directories = [directory] if isinstance(directory, Path) else list(directory)
    paths = [path for folder in directories for path in sorted(folder.glob("*.json"))]
    for path in paths:
        try:
            document = json.loads(path.read_text(encoding="utf-8"))
        except (OSError, json.JSONDecodeError) as exc:
            problems.append(f"{path.name}: file illeggibile ({exc})")
            continue

        entries = document.get("events") if isinstance(document, dict) else document
        if not isinstance(entries, list):
            problems.append(f"{path.name}: atteso un elenco di eventi (chiave 'events')")
            continue

        for index, raw in enumerate(entries, start=1):
            label = f"{path.name} #{index}"
            try:
                event = validate_curated_event(raw, today=today)
            except CuratedEventError as exc:
                problems.append(f"{label}: {exc}")
                continue
            if event.slug in seen_slugs:
                problems.append(
                    f"{label}: slug duplicato (già in {seen_slugs[event.slug]}): {event.slug}"
                )
                continue
            seen_slugs[event.slug] = label
            events.append(event)

    return events, problems
