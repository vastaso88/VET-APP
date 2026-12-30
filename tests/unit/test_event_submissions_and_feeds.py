from datetime import UTC, date, datetime, timedelta
from typing import Any

import pytest

from packages.core.application.services.submit_event import (
    SubmissionLimitReachedError,
    SubmitEventInput,
    SubmitEventService,
)
from packages.core.domain.events.submission import build_submission
from packages.core.domain.localized_errors import LocalizedValidationError
from packages.infrastructure.events import submission_events
from packages.infrastructure.events.curated_events import (
    CuratedEventError,
    UnusableSourceError,
    curated_event_to_row,
    is_blocked_source_host,
)
from packages.infrastructure.events.ical_source import (
    FeedSource,
    ical_event_to_raw,
    is_current,
    matches_keywords,
    parse_ical,
)
from packages.infrastructure.events.submission_events import (
    SUBMISSION_LICENSE,
    SUBMISSION_SOURCE_KEY,
    already_present,
    precheck_submission,
    submission_to_curated,
)
from packages.infrastructure.persistence.in_memory_event_submissions import (
    InMemoryEventSubmissionRepository,
)
from packages.shared.errors.base import ValidationError

TODAY = date(2026, 10, 21)


def _fields(**overrides: Any) -> dict[str, Any]:
    base: dict[str, Any] = {
        "owner_id": "user-1",
        "title": "Giornata dell'adozione",
        "event_type": "adoption_day",
        "starts_on": date(2026, 11, 14),
        "ends_on": date(2026, 11, 14),
        "city": "Modena",
        "province_code": "mo",
        "region": "Emilia-Romagna",
        "venue_name": "Parco Ferrari",
        "source_url": "https://www.example.org/adozioni",
    }
    base.update(overrides)
    return base


def test_a_valid_suggestion_becomes_a_pending_submission() -> None:
    submission = build_submission(**_fields(), today=TODAY)

    assert submission.status == "pending"
    assert submission.province_code == "MO"
    assert submission.submitted_by == "user-1"


@pytest.mark.parametrize(
    "overrides",
    [
        {"title": ""},
        {"title": "Chiamami al 333 1234567"},
        {"venue_name": "scrivi a mario@example.org"},
        {"event_type": "rave_party"},
        {"ends_on": date(2026, 11, 1)},
        {"starts_on": date(2026, 1, 1), "ends_on": date(2026, 1, 2)},
        {"starts_on": date(2030, 1, 1), "ends_on": date(2030, 1, 2)},
        {"ends_on": date(2026, 12, 31)},
        {"province_code": "MOD"},
        {"region": "Atlantide"},
        {"source_url": "ftp://example.org/x"},
        {"source_url": ""},
        {"city": ""},
    ],
)
def test_invalid_suggestions_are_refused(overrides: dict[str, Any]) -> None:
    with pytest.raises(ValidationError):
        build_submission(**_fields(**overrides), today=TODAY)


def test_daily_limit_per_owner() -> None:
    repository = InMemoryEventSubmissionRepository()
    service = SubmitEventService(repository, precheck_submission)
    payload = {k: v for k, v in _fields().items()}
    payload["starts_on"] = date.today() + timedelta(days=30)
    payload["ends_on"] = date.today() + timedelta(days=30)

    for _ in range(3):
        service.execute(SubmitEventInput(**payload))
    with pytest.raises(SubmissionLimitReachedError):
        service.execute(SubmitEventInput(**payload))

    other = dict(payload, owner_id="user-2")
    service.execute(SubmitEventInput(**other))
    assert len(repository.list_pending()) == 4


def test_approved_submission_is_a_local_event_with_its_own_source() -> None:
    submission = build_submission(**_fields(), today=TODAY)

    event = submission_to_curated(submission, today=TODAY)
    row = curated_event_to_row(
        event,
        now_iso="2026-10-21T00:00:00+00:00",
        source=SUBMISSION_SOURCE_KEY,
        license_text=SUBMISSION_LICENSE,
    )

    assert event.slug == "giornata-dell-adozione-modena-2026"
    assert (row["level"], row["level_basis"]) == ("local", "default")
    assert row["source"] == "user_submission"
    assert "user-1" not in str(row.values())


def test_a_suggestion_without_a_country_is_italian_as_before() -> None:
    submission = build_submission(**_fields(), today=TODAY)

    assert submission.country == "IT"
    assert submission_to_curated(submission, today=TODAY).country == "IT"


def test_a_suggestion_of_another_country_keeps_it_up_to_the_public_event() -> None:
    submission = build_submission(
        **_fields(country="fr", city="Nice", province_code="06", region="Occitanie"),
        today=TODAY,
    )

    event = submission_to_curated(submission, today=TODAY)
    row = curated_event_to_row(event, now_iso="2026-10-21T00:00:00+00:00")

    assert (row["country"], row["region"], row["province_code"]) == ("FR", "Occitanie", "06")
    assert "latitude" not in row and "longitude" not in row


def test_the_team_can_publish_a_suggestion_as_international_and_with_its_place() -> None:
    submission = build_submission(
        **_fields(country="CH", city="Lugano", province_code=None, region=None), today=TODAY
    )

    with pytest.raises(CuratedEventError):  # "international" needs a document
        submission_to_curated(submission, today=TODAY, level="international")
    with pytest.raises(CuratedEventError):  # both coordinates or none
        submission_to_curated(submission, today=TODAY, latitude=46.0)
    event = submission_to_curated(
        submission,
        today=TODAY,
        level="international",
        level_basis="federation_title",
        latitude=46.0,
        longitude=8.95,
    )
    row = curated_event_to_row(event, now_iso="2026-10-21T00:00:00+00:00")

    assert (row["level"], row["country"]) == ("international", "CH")
    assert (row["latitude"], row["longitude"]) == (46.0, 8.95)


@pytest.mark.parametrize(
    ("overrides", "key"),
    [
        ({"country": "ZZ"}, "event_country_invalid"),
        ({"country": "Francia"}, "event_country_invalid"),
        ({"country": "FR", "province_code": None}, "event_region_invalid"),
        ({"country": "CH", "province_code": None}, "event_region_invalid"),
        ({"country": "FR", "region": None, "province_code": "HAUT"}, "event_province_invalid"),
    ],
)
def test_country_region_and_province_must_agree(overrides: dict[str, Any], key: str) -> None:
    with pytest.raises(LocalizedValidationError) as refused:
        build_submission(**_fields(**overrides), today=TODAY)

    assert refused.value.key == key
    sentences = {refused.value.message(language) for language in ("it", "en", "de", "fr", "es")}
    assert len(sentences) == 5


def test_social_links_cannot_be_published_without_the_organizers_page() -> None:
    submission = build_submission(
        **_fields(source_url="https://www.facebook.com/events/123"),
        today=TODAY,
    )

    with pytest.raises(CuratedEventError):
        submission_to_curated(submission, today=TODAY)
    event = submission_to_curated(
        submission, today=TODAY, source_url="https://www.example.org/ufficiale"
    )
    assert event.source_url == "https://www.example.org/ufficiale"


@pytest.mark.parametrize(
    "link",
    [
        "https://www.facebook.com/events/123",
        "https://m.facebook.com/events/123",
        "https://www.instagram.com/p/abc",
        "https://www.eventbrite.it/e/raduno-123",
        "https://www.eventbrite.co.uk/e/show-123",
        "https://www.meetup.com/cani-modena/events/1",
        "https://x.com/organizzatore/status/1",
    ],
)
def test_a_social_or_aggregator_link_is_refused_at_submission(link: str) -> None:
    repository = InMemoryEventSubmissionRepository()
    service = SubmitEventService(repository, precheck_submission)
    payload = _fields(source_url=link)
    payload["starts_on"] = payload["ends_on"] = date.today() + timedelta(days=30)

    with pytest.raises(LocalizedValidationError) as refused:
        service.execute(SubmitEventInput(**payload))

    assert refused.value.key == "event_link_not_official"
    sentences = {refused.value.message(language) for language in ("it", "en", "de", "fr", "es")}
    assert len(sentences) == 5
    assert repository.list_pending() == []  # nothing waits, the daily limit is untouched


def test_the_precheck_is_the_approval_rule_and_lets_the_moderator_fix_the_rest(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    social = build_submission(**_fields(source_url="https://www.facebook.com/e/1"), today=TODAY)
    with pytest.raises(UnusableSourceError):  # what the approval would refuse ...
        submission_to_curated(social, today=TODAY)
    with pytest.raises(LocalizedValidationError):  # ... is refused at once
        precheck_submission(social, today=TODAY)
    precheck_submission(build_submission(**_fields(), today=TODAY), today=TODAY)

    # A refusal that is not about the link (a slug, say) is the moderator's to fix with
    # --slug: the user is not refused for it.
    def refuses_the_slug(*_: object, **__: object) -> None:
        raise CuratedEventError("slug non valido")

    monkeypatch.setattr(submission_events, "submission_to_curated", refuses_the_slug)
    precheck_submission(build_submission(**_fields(), today=TODAY), today=TODAY)


def test_a_bridge_host_after_the_bridge_is_left_to_the_moderator() -> None:
    after = date(2027, 4, 2)
    submission = build_submission(
        **_fields(
            source_url="https://cfa.org/shows-events/",
            starts_on=date(2027, 5, 1),
            ends_on=date(2027, 5, 1),
        ),
        today=after,
    )

    with pytest.raises(CuratedEventError) as refused:
        submission_to_curated(submission, today=after)
    assert not isinstance(refused.value, UnusableSourceError)
    # the moderator reads what to do with a suggestion, not the words for the curated files
    message = str(refused.value)
    assert "cfa.org" in message and "--source-url" in message and "Normativa" in message
    assert "tabella" not in message and "file" not in message
    organizer = "https://club.example.com/mostra"
    assert submission_to_curated(submission, today=after, source_url=organizer)
    precheck_submission(submission, today=after)  # not the "social network" sentence


@pytest.mark.parametrize(
    ("host", "blocked"),
    [
        ("x.com", True),
        ("www.twitter.com", True),
        ("eventbrite.com", True),
        ("www.eventbrite.de", True),
        ("box.com", False),
        ("www.dropbox.com", False),
        ("netflix.com", False),
        ("www.example.org", False),
        ("myeventbrite.example.org", False),
    ],
)
def test_blocked_hosts_are_matched_on_whole_labels(host: str, blocked: bool) -> None:
    assert is_blocked_source_host(host) is blocked


def _held(**overrides: Any) -> dict[str, Any]:
    row: dict[str, Any] = {
        "slug": "esposizione-internazionale-modena-2026",
        "title": "Esposizione internazionale canina",
        "source": "fci",
        "city": "Modena",
        "country": "IT",
        "starts_on": "2026-11-14",
        "ends_on": "2026-11-15",
    }
    row.update(overrides)
    return row


def test_a_suggestion_with_the_same_date_and_city_is_marked_already_present() -> None:
    submission = build_submission(**_fields(), today=TODAY)  # Modena, 14/11/2026
    rows = [
        _held(),
        _held(slug="vdh", source="vdh", city=" MODENA ", starts_on="2026-11-13"),
        _held(slug="other-city", city="Carpi"),
        _held(slug="other-dates", starts_on="2026-11-20", ends_on="2026-11-21"),
        _held(slug="other-country", country="CH"),
        _held(slug="no-city", city=None),
        _held(slug="bad-date", starts_on="not a date"),
    ]

    found = already_present(submission, rows)

    assert [row["slug"] for row in found] == ["esposizione-internazionale-modena-2026", "vdh"]


def test_the_city_is_compared_without_accents_case_or_punctuation() -> None:
    submission = build_submission(
        **_fields(city="Reggio nell'Emilia", province_code="RE"), today=TODAY
    )

    found = already_present(submission, [_held(city="reggio nell emilia")])

    assert len(found) == 1
    assert already_present(submission, [_held(city="Reggio Calabria")]) == []


ICS = """BEGIN:VCALENDAR
VERSION:2.0
BEGIN:VEVENT
UID:abc-1@example.org
SUMMARY:Raduno cani\\, razze da pastore
DTSTART;VALUE=DATE:20261128
DTEND;VALUE=DATE:20261130
LOCATION:Parco della Resistenza
URL:https://www.example.org/raduno
DESCRIPTION:Una giornata
  per i cani
END:VEVENT
BEGIN:VEVENT
UID:abc-2@example.org
SUMMARY:Concerto di Natale
DTSTART:20261220T210000Z
END:VEVENT
BEGIN:VEVENT
UID:old
SUMMARY:Gatti in mostra
DTSTART:20250101T100000Z
END:VEVENT
END:VCALENDAR
"""

SOURCE = FeedSource(
    key="comune-esempio",
    name="Comune di Esempio",
    url="https://www.example.org/eventi.ics",
    license="CC BY 4.0",
    terms_url="https://www.example.org/termini",
    checked_on="2026-10-21",
    keywords=("cani", "gatti"),
    defaults={"event_type": "dog_show", "city": "Esempio", "region": "Lombardia"},
    enabled=True,
)


def test_parse_ical_handles_folding_escapes_and_all_day_ends() -> None:
    events = parse_ical(ICS)

    assert [e.summary for e in events] == [
        "Raduno cani, razze da pastore",
        "Concerto di Natale",
        "Gatti in mostra",
    ]
    assert events[0].ends_on == date(2026, 11, 29)  # all-day DTEND is exclusive
    assert events[0].description == "Una giornata per i cani"
    assert events[1].ends_on == events[1].starts_on


def test_feed_events_are_filtered_and_converted() -> None:
    from packages.infrastructure.events.curated_events import validate_curated_event

    current = [e for e in parse_ical(ICS) if is_current(e, today=TODAY)]
    kept = [e for e in current if matches_keywords(e, SOURCE.keywords)]

    assert [e.uid for e in kept] == ["abc-1@example.org"]
    raw = ical_event_to_raw(kept[0], SOURCE, today=TODAY)
    event = validate_curated_event(raw, today=TODAY)
    assert event.level == "local" and event.region == "Lombardia"
    assert event.source_url == "https://www.example.org/raduno"
    assert datetime(2026, 10, 21, tzinfo=UTC).date() == TODAY
