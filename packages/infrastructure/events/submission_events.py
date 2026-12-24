"""From a user's suggestion to a public event, once the team has checked it."""

from __future__ import annotations

import re
import unicodedata
from collections.abc import Iterable, Mapping
from datetime import UTC, date, datetime, timedelta
from typing import Any

from packages.core.domain.events.rules import EVENTS_BRIDGE_LAST_DAY, bridge_host_of
from packages.core.domain.events.submission import EventSubmission
from packages.core.domain.localized_errors import LocalizedValidationError
from packages.infrastructure.events.curated_events import (
    BridgeEndedError,
    CuratedEvent,
    CuratedEventError,
    UnusableSourceError,
    validate_curated_event,
)

SUBMISSION_SOURCE_KEY = "user_submission"
SUBMISSION_LICENSE = (
    "segnalazione di un utente, verificata dal team sulla pagina dell'organizzatore"
)


def slugify(text: str) -> str:
    folded = unicodedata.normalize("NFKD", text).encode("ascii", "ignore").decode("ascii")
    return re.sub(r"[^a-z0-9]+", "-", folded.lower()).strip("-")


def submission_slug(submission: EventSubmission) -> str:
    parts = [slugify(submission.title), slugify(submission.city), str(submission.starts_on.year)]
    slug = "-".join(part for part in parts if part)
    # Keeps the slug readable and unique-enough: two editions of one event in
    # the same year and place would have been one suggestion anyway.
    return slug[:90].rstrip("-")


def submission_to_curated(
    submission: EventSubmission,
    *,
    today: date | None = None,
    source_url: str | None = None,
    slug: str | None = None,
    level: str = "local",
    level_basis: str = "default",
    latitude: float | None = None,
    longitude: float | None = None,
) -> CuratedEvent:
    """The submission as a validated event. Raises `CuratedEventError` when
    the project's rules refuse it (typically a social network as the link:
    pass the organizer's own page as `source_url`). New events from users are
    `local`/`default`: reach (`level="international"` included) and coordinates
    are decided by the team with a document, never by a suggestion."""
    checked_on = today or datetime.now(UTC).date()
    raw: dict[str, Any] = {
        "slug": slug or submission_slug(submission),
        "title": submission.title,
        "event_type": submission.event_type,
        "level": level,
        "level_basis": level_basis,
        "country": submission.country,
        "latitude": latitude,
        "longitude": longitude,
        "starts_on": submission.starts_on.isoformat(),
        "ends_on": submission.ends_on.isoformat(),
        "city": submission.city,
        "province_code": submission.province_code,
        "region": submission.region,
        "venue_name": submission.venue_name,
        "source_url": source_url or submission.source_url,
        "verified_on": checked_on.isoformat(),
        "status": "published",
    }
    try:
        return validate_curated_event(raw, today=checked_on)
    except BridgeEndedError as exc:
        # nothing to take down here: the event was never in a file or in the table
        raise BridgeEndedError(
            f"il collegamento è su {bridge_host_of(raw['source_url'])}, un calendario che il "
            f"progetto non usa più dal {EVENTS_BRIDGE_LAST_DAY + timedelta(days=1):%d/%m/%Y} senza "
            "un permesso scritto. Non c'è nulla da togliere: usa la pagina dell'organizzatore su "
            "un altro sito (--source-url), oppure chiedi a Normativa se questa segnalazione si "
            "può pubblicare"
        ) from exc


def precheck_submission(submission: EventSubmission, *, today: date | None = None) -> None:
    """The pre-check of "Segnala un evento": the same validation the moderator's approval runs
    (`submission_to_curated`), at once. A link the project can never publish (a social network,
    Eventbrite, Meetup) is refused now, in the language of the
    request, instead of waiting in the queue for a refusal nobody tells the author about. Any
    other refusal stays with the moderator, who can fix it (`--slug`, `--source-url`): the user
    could not, and `build_submission` has already checked what the user typed."""
    try:
        submission_to_curated(submission, today=today)
    except UnusableSourceError as exc:
        raise LocalizedValidationError("event_link_not_official") from exc
    except CuratedEventError:
        return


# One overlap of dates in the same place is enough to look twice: a two-day show suggested by
# its second day is still the same show.
_HELD_EVENT_FIELDS = ("slug", "title", "source", "city", "country", "starts_on", "ends_on")


def held_event_columns() -> str:
    """The columns of `events` that `already_present` reads (for the moderation script)."""
    return ",".join(_HELD_EVENT_FIELDS)


def already_present(
    submission: EventSubmission, held: Iterable[Mapping[str, Any]]
) -> list[Mapping[str, Any]]:
    """The events we already hold (rows of `events`: FCI, VDH, the bridge, curated files,
    earlier suggestions) that look like this suggestion: same country, same city (letters
    only, accents and case aside: "Reggio nell'Emilia" is "reggio-nell-emilia") and dates
    that overlap. A hint for the moderator ("già presente"), never a refusal: the same city
    may host two shows on one weekend. Rows without a city or with unreadable dates are
    skipped; a city written in another language (Milan, Milano) is not recognised."""
    city = slugify(submission.city)
    if not city:
        return []
    matches: list[Mapping[str, Any]] = []
    for row in held:
        if (row.get("country") or "").upper() != submission.country:
            continue
        if slugify(str(row.get("city") or "")) != city:
            continue
        try:
            starts_on = date.fromisoformat(str(row.get("starts_on"))[:10])
            ends_on = date.fromisoformat(str(row.get("ends_on") or row.get("starts_on"))[:10])
        except ValueError:
            continue
        if starts_on <= submission.ends_on and submission.starts_on <= ends_on:
            matches.append(row)
    return matches
