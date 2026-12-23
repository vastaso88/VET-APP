"""The end of the events bridge (31/03/2027) is checked by the code, not by memory: after the
last day an event linked to a bridge host is refused by the import (so the weekly job fails
and opens its issue) and by `eventi-valida`."""

from __future__ import annotations

import json
from datetime import date, timedelta
from pathlib import Path
from typing import Any

import pytest

from packages.core.domain.events.rules import (
    EVENTS_BRIDGE_HOSTS,
    EVENTS_BRIDGE_LAST_DAY,
    bridge_expired,
    bridge_host_of,
)
from packages.infrastructure.events.curated_events import (
    CuratedEventError,
    load_curated_events,
    validate_curated_event,
)
from scripts.sources import events_bridge as B

LAST = EVENTS_BRIDGE_LAST_DAY
AFTER = LAST + timedelta(days=1)


def _raw(**overrides: Any) -> dict[str, Any]:
    base: dict[str, Any] = {
        "slug": "cfa-esempio-2027-01-09",
        "title": "Esempio Cat Club: CFA cat show",
        "event_type": "cat_show",
        "level": "regional",
        "level_basis": "official_qualification",
        "starts_on": "2027-01-09",
        "ends_on": "2027-01-10",
        "country": "US",
        "region": "Texas",
        "city": "Houston",
        "organizer_name": "Esempio Cat Club",
        "source_url": "https://cfa.org/event/esempio-cat-club/",
        "verified_on": "2026-12-23",
    }
    return {**base, **overrides}


def test_the_two_bridge_hosts_with_events_are_listed() -> None:
    assert {"cfa.org", "dogsaustralia.org.au"} <= EVENTS_BRIDGE_HOSTS
    assert date(2027, 3, 31) == LAST


@pytest.mark.parametrize(
    ("url", "host"),
    [
        ("https://cfa.org/event/x/", "cfa.org"),
        ("https://www.cfa.org/event/x/", "cfa.org"),
        ("https://DogsAustralia.org.au/members/events/", "dogsaustralia.org.au"),
        ("https://ecat.cfa.org/public/showcalendar.txt", "cfa.org"),
        ("https://notcfa.org/event/x/", None),
        ("https://cfa.org.example.net/", None),
        ("https://www.vdh.de/ausstellungen/", None),
    ],
)
def test_bridge_host_of(url: str, host: str | None) -> None:
    assert bridge_host_of(url) == host


def test_the_import_accepts_a_bridge_event_until_the_last_day_included() -> None:
    assert validate_curated_event(_raw(), today=LAST).source_url.startswith("https://cfa.org/")


def test_the_import_refuses_a_bridge_event_the_day_after() -> None:
    with pytest.raises(CuratedEventError, match="ponte per i calendari è finito il 31/03/2027"):
        validate_curated_event(_raw(), today=AFTER)


def test_a_host_outside_the_bridge_is_not_touched_by_the_end_date() -> None:
    event = validate_curated_event(
        _raw(source_url="https://www.vdh.de/ausstellungen/", country="DE", region="Bayern"),
        today=AFTER,
    )
    assert event.source_url == "https://www.vdh.de/ausstellungen/"
    assert bridge_expired("https://www.vdh.de/ausstellungen/", AFTER) is None


def test_after_the_end_the_whole_import_stops_with_the_reason(tmp_path: Path) -> None:
    other = _raw(slug="vdh-2027", source_url="https://www.vdh.de/x/", country="DE", region="Bayern")
    (tmp_path / "f.json").write_text(json.dumps({"events": [_raw(), other]}), "utf-8")
    events, problems = load_curated_events(tmp_path, today=AFTER)
    assert [e.slug for e in events] == ["vdh-2027"]
    assert len(problems) == 1 and "cfa.org" in problems[0] and "tabella events" in problems[0]
    # import_curated writes nothing when `problems` is not empty: the weekly job fails.
    assert load_curated_events(tmp_path, today=LAST)[1] == []


def _hosts(tmp_path: Path, bridge: dict[str, Any]) -> dict[str, dict[str, Any]]:
    (tmp_path / B.BRIDGE_FILE).write_text(json.dumps(bridge), "utf-8")
    (tmp_path / B.VF_FILE).write_text("{}", "utf-8")
    return B.load_hosts(tmp_path)


def _entry(**kw: Any) -> dict[str, Any]:
    base = {
        "uso": "fatti",
        "classe": "ponte",
        "scade_il": "2027-03-31",
        "collegamento": True,
        "campi": ["nome", "date", "citta_paese", "sede", "organizzatore", "collegamento"],
    }
    return {**base, **kw}


def test_eventi_valida_flags_a_bridge_event_after_its_end(tmp_path: Path) -> None:
    hosts = _hosts(tmp_path, {"cfa.org": _entry()})
    event = {"slug": "x", "title": "T", "source_url": "https://cfa.org/event/x/"}
    assert B.validate_events([event], hosts, today=LAST)["x"] == []
    assert "ponte scaduto (2027-03-31)" in B.validate_events([event], hosts, today=AFTER)["x"][0]
    # an earlier «scade_il» of the host wins over the end of the bridge
    early = _hosts(tmp_path, {"cfa.org": _entry(scade_il="2027-01-31")})
    assert B.validate_events([event], early, today=date(2027, 2, 1))["x"]
    # without `today` the old behaviour stays (the reader checks the date on its own)
    assert B.validate_events([event], hosts)["x"] == []


def test_eventi_valida_names_bridge_hosts_the_repository_does_not_know(tmp_path: Path) -> None:
    hosts = _hosts(
        tmp_path,
        {"cfa.org": _entry(), "nuovo.example.org": _entry(), "fuori.example.org": _entry(uso="no")},
    )
    assert B.unregistered_bridge_hosts(hosts) == ["nuovo.example.org"]
    assert B.BRIDGE_LAST_DAY == LAST


def test_show_enci_is_a_bridge_host_but_the_enci_portal_is_not() -> None:
    from packages.core.domain.events.rules import bridge_host_of

    assert bridge_host_of("https://show.enci.it/it-it/evento/1") == "show.enci.it"
    assert bridge_host_of("https://www.enci.it/calendario") is None
