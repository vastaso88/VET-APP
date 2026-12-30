"""The library of event sources: what may be switched on, what the open data files give, and
which events are in a zone of the portal. No request leaves: the database is a stub."""

from __future__ import annotations

import json
import re
import sys
from datetime import UTC, date, datetime, timedelta
from pathlib import Path
from types import SimpleNamespace
from typing import Any
from unittest.mock import Mock

import pytest
from fastapi.testclient import TestClient
from pydantic import ValidationError

from apps.api.main import app
from packages.bootstrap.container import get_container
from packages.core.application.ports.auth_provider import AuthenticatedUser
from packages.core.domain.events.sources import (
    EventSource,
    ImportSettings,
    ImportZone,
    contains_word,
    is_wanted,
)
from packages.core.domain.geo.models import Coordinates
from packages.infrastructure.events.curated_events import CuratedEvent, validate_curated_event
from packages.infrastructure.events.ical_source import ical_event_to_raw
from packages.infrastructure.events.tabular_source import (
    SourceShapeError,
    parse_day,
    parse_table,
)

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts/events"))
import import_feeds  # type: ignore[import-not-found]  # noqa: E402

TODAY = date(2026, 12, 30)
COPENHAGEN = Coordinates(latitude=55.68, longitude=12.57)
UTRECHT = Coordinates(latitude=52.09, longitude=5.12)


def _source(**values: Any) -> dict[str, Any]:
    return {
        "key": "nl-esempio",
        "name": "Comune di Esempio",
        "kind": "municipality",
        "format": "csv",
        "countries": ["NL"],
        "page_url": "https://www.example.org/eventi",
        "feed_url": "https://www.example.org/eventi.csv",
        "license": "CC0 1.0",
        "terms_url": "https://www.example.org/termini",
        "terms_status": "allowed",
        "checked_on": "2026-12-30",
        "keywords": ["hond*"],
        "mapping": {"title": "naam", "starts_on": "datum", "url": "link"},
        "defaults": {"city": "Utrecht", "latitude": "52.09", "longitude": "5.12"},
        "interval_hours": 168,
        "enabled": True,
        **values,
    }


def _zone(radius_km: float, *, has_users: bool = True) -> dict[str, Any]:
    """Around Amsterdam, about 38 km from Utrecht."""
    return {
        "name": "Amsterdam",
        "latitude": 52.4,
        "longitude": 4.9,
        "radius_km": radius_km,
        "has_users": has_users,
    }


def _event(**values: Any) -> CuratedEvent:
    raw = {
        "slug": "prova",
        "title": "Hondenshow",
        "event_type": "other",
        "level": "local",
        "level_basis": "default",
        "starts_on": "2027-02-01",
        "ends_on": "2027-02-01",
        "source_url": "https://www.example.org/x",
        "verified_on": "2026-12-30",
        "country": "NL",
        "city": "Utrecht",
        **values,
    }
    return validate_curated_event(raw, today=TODAY, more_countries=("NL", "DK"))


# -- words


@pytest.mark.parametrize(
    ("text", "word", "found"),
    [
        ("Raduno di cani", "cani", True),
        ("Corso per meccanici americani", "cani", False),
        ("Grote Hondenshow", "hond*", True),
        ("Der Schäferhund", "*hund", True),
        ("Hundert Jahre", "*hund", False),
        ("Il gran CIRCO", "circo", True),
        ("Circolo cinofilo", "circo", False),
    ],
)
def test_a_word_is_a_whole_word_unless_it_has_a_star(text: str, word: str, found: bool) -> None:
    assert contains_word(text, [word]) is found


# -- the library


def test_a_complete_source_may_be_switched_on() -> None:
    assert EventSource.model_validate(_source()).missing_to_enable() == []


@pytest.mark.parametrize(
    "wrong",
    [
        {"terms_status": "to_check"},
        {"terms_status": "denied"},
        {"checked_on": None},
        {"terms_url": None},
        {"license": ""},
        {"feed_url": None},
        {"format": "manual"},
        {"mapping": {"title": "naam"}},
        {"keywords": []},
        {"countries": ["NL", "BE"]},
        {"defaults": {}},
    ],
)
def test_an_incomplete_source_stays_off(wrong: dict[str, Any]) -> None:
    with pytest.raises(ValidationError, match="per attivare"):
        EventSource.model_validate(_source(**wrong))
    EventSource.model_validate(_source(**wrong, enabled=False))


@pytest.mark.parametrize(
    "wrong",
    [
        {"countries": ["Olanda"]},
        {"interval_hours": 0},
        {"page_url": "http://www.example.org"},
        {"feed_url": "https://www.eventbrite.nl/x.ics"},
        {"page_url": "https://facebook.com/x"},
        {"mapping": {"password": "x"}},
        {"defaults": {"event_type": "circo"}},
        {"defaults": {"latitude": "52"}},
        {"defaults": {"latitude": "nord", "longitude": "5"}},
    ],
)
def test_a_wrong_source_is_refused_even_when_off(wrong: dict[str, Any]) -> None:
    with pytest.raises(ValidationError):
        EventSource.model_validate(_source(**wrong, enabled=False))


def test_no_value_of_the_portal_is_written_in_the_code() -> None:
    """Owner's rule of 30/12/2026: the admin portal comes first. A radius, a source or a word
    fixed in the code would silently disagree with what the team sets there."""
    files = [
        "packages/core/domain/events/sources.py",
        "scripts/events/import_feeds.py",
        "apps/api/routes/admin_event_sources.py",
    ]
    code = "\n".join((ROOT / name).read_text("utf-8") for name in files)
    assert not re.search(r"(?i)(radius|raggio)\w*\s*(:\s*\w+\s*)?=\s*[\d.]+", code)
    migration = (ROOT / "supabase/migrations/20261230190000_event_sources.sql").read_text("utf-8")
    assert "radius_km double precision not null" not in migration
    sources = re.findall(r"^    \('([a-z0-9-]+)', '", migration, re.MULTILINE)
    assert len(sources) > 20
    assert not [key for key in sources if key in code]
    assert "circ" not in code
    assert migration in (ROOT / "scripts/setup/supabase_schema.sql").read_text("utf-8")


# -- open data files


@pytest.mark.parametrize(
    ("text", "day"),
    [
        ("2027-03-05T10:00:00Z", date(2027, 3, 5)),
        ("2027-03-05 00:00:00.0", date(2027, 3, 5)),
        ("20270305", date(2027, 3, 5)),
        ("05/03/2027", date(2027, 3, 5)),
        ("5.3.2027 10:00", date(2027, 3, 5)),
        ("31/02/2027", None),
        ("domani", None),
        ("", None),
    ],
)
def test_the_dates_of_the_open_data_files(text: str, day: date | None) -> None:
    assert parse_day(text) == day


def test_a_csv_becomes_events_the_app_accepts() -> None:
    source = import_feeds.feed_source(EventSource.model_validate(_source()))
    text = "\ufeffnaam;datum;link\nHondenshow;05-03-2027;https://www.example.org/1\n;05-03-2027;\n"
    (found,) = parse_table(text, source.format, source.mapping)
    event = validate_curated_event(
        ical_event_to_raw(found, source, today=TODAY),
        today=TODAY,
        more_countries=("NL",),
    )
    assert (event.country, event.city, event.starts_on) == ("NL", "Utrecht", date(2027, 3, 5))
    assert event.place == UTRECHT
    assert event.source_url == "https://www.example.org/1"


def test_a_json_is_read_by_path() -> None:
    mapping = {
        "items": "data",
        "title": "name.fi",
        "starts_on": "start_time",
        "city": "location.city",
        "longitude": "location.position.0",
        "latitude": "location.position.1",
    }
    item = {
        "name": {"fi": "Koiranäyttely"},
        "start_time": "2027-05-01T07:00:00Z",
        "location": {"city": "Helsinki", "position": [24.9, 60.2]},
    }
    (event,) = parse_table(json.dumps({"data": [item, {"name": None}]}), "json", mapping)
    assert (event.summary, event.city) == ("Koiranäyttely", "Helsinki")
    assert (event.latitude, event.longitude) == (60.2, 24.9)


@pytest.mark.parametrize(
    ("text", "source_format"),
    [
        ("titolo;giorno\nx;2027-01-01\n", "csv"),
        ("naam;datum\nx;domani\n", "csv"),
        ("<html>", "json"),
        ('{"errore": 1}', "json"),
    ],
)
def test_a_changed_file_is_an_error_not_a_quiet_week(text: str, source_format: str) -> None:
    with pytest.raises(SourceShapeError):
        parse_table(text, source_format, {"title": "naam", "starts_on": "datum"})


# -- coverage


@pytest.mark.parametrize(("radius_km", "wanted"), [(20, False), (45, True)])
def test_the_radius_is_the_one_of_the_zone(radius_km: float, wanted: bool) -> None:
    zones = [ImportZone.model_validate(_zone(radius_km))]
    assert is_wanted(UTRECHT, zones) is wanted
    assert not is_wanted(COPENHAGEN, zones)


def test_a_zone_without_owners_brings_nothing() -> None:
    assert not is_wanted(UTRECHT, [ImportZone.model_validate(_zone(45, has_users=False))])
    assert not is_wanted(UTRECHT, [])


def test_the_import_keeps_only_what_is_in_a_zone_known_and_about_pets() -> None:
    near = _event(latitude=52.09, longitude=5.12)
    far = _event(slug="lontano", latitude=55.68, longitude=12.57, country="DK", city="København")
    nowhere = _event(slug="ignoto")
    circus = _event(slug="circo", title="Circus met honden", latitude=52.09, longitude=5.12)

    kept, left = import_feeds.select_wanted(
        [near, far, nowhere, circus],
        ImportSettings(excluded_words=["circus"]),
        [ImportZone.model_validate(_zone(45))],
    )

    assert kept == [near]
    assert left == {"parole escluse": 1, "luogo sconosciuto": 1, "fuori dalle zone": 1}


# -- the weekly import, whole


def _database(source: dict[str, Any], zones: list[dict[str, Any]]) -> Mock:
    client = Mock()
    client.written = []
    rows = {
        "event_sources": [source],
        "event_import_settings": [{"excluded_words": ["circ*"]}],
    }

    def table(name: str) -> Mock:
        query = Mock()

        def write(values: Any, **_: Any) -> Mock:
            client.written.append((name, values))
            return query

        for step in ("select", "eq", "order", "limit"):
            getattr(query, step).return_value = query
        query.upsert.side_effect = write
        query.update.side_effect = write
        query.execute.return_value = SimpleNamespace(data=rows.get(name, []))
        return query

    client.table.side_effect = table
    client.rpc.return_value.execute.return_value = SimpleNamespace(data=zones)
    return client


def _run(
    monkeypatch: pytest.MonkeyPatch, client: Mock, answer: str | Exception, *flags: str
) -> int:
    def fetch(*_: Any, **__: Any) -> str:
        if isinstance(answer, Exception):
            raise answer
        return answer

    monkeypatch.setenv("SUPABASE_URL", "https://example.supabase.co")
    monkeypatch.setenv("SUPABASE_SERVICE_ROLE_KEY", "chiave-finta")
    monkeypatch.setattr(import_feeds, "build_client", lambda **_: client)
    monkeypatch.setattr(import_feeds, "fetch", fetch)
    monkeypatch.setattr(sys, "argv", ["import_feeds.py", *flags])
    return int(import_feeds.main())


CSV = (
    "naam;datum;link\nHondenshow;05-03-2099;https://www.example.org/1\n"
    "Jazz;05-03-2099;https://www.example.org/2\n"
)


@pytest.fixture
def soon(monkeypatch: pytest.MonkeyPatch) -> str:
    return CSV.replace("05-03-2099", date.today().strftime("%d-%m-%Y"))


def test_a_source_of_the_portal_is_read_filtered_and_recorded(
    monkeypatch: pytest.MonkeyPatch, soon: str
) -> None:
    client = _database(_source(), [_zone(45)])
    assert _run(monkeypatch, client, soon) == 0
    (_, events), (_, outcome) = client.written
    assert [event["title"] for event in events] == ["Hondenshow"]
    assert events[0]["source"] == "nl-esempio"
    assert (outcome["last_status"], outcome["last_event_count"]) == ("completed", 1)


def test_a_source_is_read_when_the_portal_says_so(
    monkeypatch: pytest.MonkeyPatch, soon: str
) -> None:
    now = datetime.now(UTC)
    later = _source(next_run_at=(now + timedelta(hours=1)).isoformat())
    client = _database(later, [_zone(45)])
    assert _run(monkeypatch, client, soon) == 0
    assert client.written == []

    late = now - timedelta(hours=30)
    client = _database(_source(next_run_at=late.isoformat(), interval_hours=24), [_zone(45)])
    assert _run(monkeypatch, client, soon) == 0
    assert client.written[-1][1]["next_run_at"] == (late + timedelta(hours=48)).isoformat()


def test_no_site_is_asked_when_no_zone_has_owners(monkeypatch: pytest.MonkeyPatch) -> None:
    client = _database(_source(), [_zone(45, has_users=False)])
    assert _run(monkeypatch, client, AssertionError("il sito non va letto")) == 1
    assert client.written == []


def test_a_site_that_blocks_us_switches_its_source_off(monkeypatch: pytest.MonkeyPatch) -> None:
    client = _database(_source(), [_zone(45)])
    blocked = import_feeds.HostStoppedError("www.example.org", "HTTP 403")
    assert _run(monkeypatch, client, blocked) == 4
    ((_, outcome),) = client.written
    assert (outcome["last_status"], outcome["enabled"]) == ("stopped", False)


def test_a_dry_run_writes_nothing(monkeypatch: pytest.MonkeyPatch, soon: str) -> None:
    client = _database(_source(), [_zone(45)])
    assert _run(monkeypatch, client, soon, "--dry-run") == 0
    assert client.written == []


def test_a_failure_is_recorded_without_the_raw_text(monkeypatch: pytest.MonkeyPatch) -> None:
    client = _database(_source(), [_zone(45)])
    assert _run(monkeypatch, client, RuntimeError("SEGRETO")) == 1
    ((_, outcome),) = client.written
    assert outcome["last_status"] == "failed"
    assert "SEGRETO" not in str(outcome)


def test_a_forbidden_host_is_never_asked(tmp_path: Path) -> None:
    gate = Mock()
    with pytest.raises(import_feeds.HostStoppedError):
        import_feeds.fetch("https://www.thekennelclub.org.uk/x", local_dir=tmp_path, gate=gate)
    gate.check.assert_not_called()


# -- the routes of the portal


@pytest.fixture
def portal(monkeypatch: pytest.MonkeyPatch) -> Mock:
    monkeypatch.setattr(
        "apps.api.routes.admin_common._configured_admin_emails",
        lambda: frozenset({"admin@example.com"}),
    )
    client = _database(_source(), [_zone(45)])
    monkeypatch.setattr("apps.api.routes.admin_event_sources._admin_client", lambda: client)
    monkeypatch.setattr(
        "apps.api.routes.admin_event_sources._upcoming_events",
        lambda _: [{"country": "NL", "level": "local", "latitude": 52.09, "longitude": 5.12}],
    )
    return client


def _sign_in(monkeypatch: pytest.MonkeyPatch, email: str) -> None:
    monkeypatch.setattr(
        get_container().auth_provider,
        "get_current_user",
        lambda: AuthenticatedUser(id="u", email=email),
    )


def test_only_an_administrator_sees_or_changes_the_library(
    portal: Mock, monkeypatch: pytest.MonkeyPatch
) -> None:
    _sign_in(monkeypatch, "utente-b@example.com")
    api = TestClient(app)
    assert api.get("/admin/event-sources").status_code == 403
    assert api.post("/admin/event-sources", json={"source": _source()}).status_code == 403
    body: dict[str, Any] = {"excluded_words": []}
    assert api.post("/admin/event-sources/settings", json=body).status_code == 403
    assert portal.written == []


def test_the_portal_sees_the_zones_it_already_has(
    portal: Mock, monkeypatch: pytest.MonkeyPatch
) -> None:
    _sign_in(monkeypatch, "admin@example.com")
    answer = TestClient(app).get("/admin/event-sources").json()
    countries = {item["code"]: item for item in answer["countries"]}
    assert countries["NL"] == {
        "code": "NL",
        "sources": 1,
        "active_sources": 1,
        "upcoming_events": 1,
    }
    assert countries["IT"]["upcoming_events"] == 0
    assert answer["zones"] == [
        {"name": "Amsterdam", "radius_km": 45, "has_users": True, "upcoming_events": 1}
    ]


def test_the_portal_saves_a_source_and_the_words(
    portal: Mock, monkeypatch: pytest.MonkeyPatch
) -> None:
    _sign_in(monkeypatch, "admin@example.com")
    api = TestClient(app)
    assert api.post("/admin/event-sources", json={"source": _source()}).status_code == 200
    body = {"excluded_words": ["Circo", "circo", " "]}
    assert api.post("/admin/event-sources/settings", json=body).status_code == 200
    assert portal.written[0][1]["key"] == "nl-esempio"
    assert portal.written[1][1]["excluded_words"] == ["circo"]


def test_a_refusal_says_why(portal: Mock, monkeypatch: pytest.MonkeyPatch) -> None:
    _sign_in(monkeypatch, "admin@example.com")
    api = TestClient(app)
    unread = api.post("/admin/event-sources", json={"source": _source(terms_status="to_check")})
    assert unread.status_code == 422 and "termini" in unread.json()["detail"]
    banned = _source(feed_url="https://www.thekennelclub.org.uk/x.csv")
    refused = api.post("/admin/event-sources", json={"source": banned})
    assert refused.status_code == 422 and "sito escluso" in refused.json()["detail"]
    assert portal.written == []
