"""The hosts whose terms forbid automated reading are refused by every reader, from the same
list, before any request (robots.txt included). Fake transports: nothing leaves."""

from __future__ import annotations

import re
import sys
from datetime import UTC, date, datetime
from pathlib import Path
from typing import Any

import pytest

from packages.infrastructure.compliance import legislative_watch as watch
from packages.infrastructure.news.feed_reader import HttpPetNewsFeedReader
from packages.infrastructure.news.feeds import NewsFeed
from packages.infrastructure.web.fetch_state import InMemoryFetchStateStore
from packages.shared.config.external_hosts import FORBIDDEN_HOSTS, forbidden_reason
from scripts.requests import turno
from scripts.sources import fetcher as cercafonti

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts" / "radar"))

import request_log  # type: ignore[import-not-found]  # noqa: E402
import robots_gate  # type: ignore[import-not-found]  # noqa: E402

BANNED = [
    "royalkennelclub.com",
    "thekennelclub.org.uk",
    "crufts.org.uk",
    "westminsterkennelclub.org",
]
HOSTS = [*BANNED, *(f"www.{host}" for host in BANNED)]
REASON = "termini: vietano scraping o mezzi automatici"


def _never(*args: Any, **kwargs: Any) -> Any:
    raise AssertionError("a request left for a forbidden host")


class _Opener:
    open = staticmethod(_never)


@pytest.mark.parametrize("host", HOSTS)
def test_cercafonti_sends_nothing(host: str, tmp_path: Path) -> None:
    reader = cercafonti.Fetcher(tmp_path, opener=_Opener(), sleep=_never)  # type: ignore[arg-type]
    assert forbidden_reason(host) == REASON
    for ask in (lambda: reader.get(f"https://{host}/page"), lambda: reader.robots(host)):
        with pytest.raises(cercafonti.Blocked, match="vietano scraping"):
            ask()
    assert reader.requests_made == 0


@pytest.mark.parametrize("host", HOSTS)
def test_the_news_send_nothing(host: str) -> None:
    store = InMemoryFetchStateStore()
    feed = NewsFeed("x", "X", f"https://{host}/feed", "t", "IT")
    reader = HttpPetNewsFeedReader(store, transport=_never, feeds=(feed,))
    assert reader.read_next("IT") == []
    [row] = store.requests
    assert row["outcome"].startswith("saltato") and REASON in row["outcome"]


@pytest.mark.parametrize("host", HOSTS)
def test_the_legislative_watch_sends_nothing(host: str, tmp_path: Path) -> None:
    source = watch.LegislativeSource("x", "X", f"https://{host}/page")
    session = watch.PoliteSession(transport=_never, sleep=_never)
    state: dict[str, Any] = {"sources": {}, "hosts": {}}
    now = datetime(2027, 6, 1, tzinfo=UTC)
    assert watch.run(state, tmp_path, sources=[source], session=session, now=now) == []
    assert "saltata" in session.register[0]["outcome"]


@pytest.mark.parametrize("host", HOSTS)
def test_the_radar_scripts_and_the_shared_turn_send_nothing(host: str, tmp_path: Path) -> None:
    turns = request_log.HostTurns(tmp_path)
    with pytest.raises(request_log.HostStoppedError, match="vietano scraping"):
        turns.reserve(host)
    gate = robots_gate.RobotsGate(tmp_path, "QuokkaImport/1.0", fetch=_never, sleep=_never)
    with pytest.raises(request_log.HostStoppedError):
        gate.check(f"https://{host}/dataset.csv")
    with pytest.raises(turno.HostRefusedError):
        turno.Turns(sleep=_never).wait(host)
    assert turno.main(["--host", f"https://{host}/x"]) == 2


def test_a_paused_host_gets_no_turn_either() -> None:
    today = date(2026, 12, 28)
    clock = datetime(today.year, today.month, today.day, tzinfo=UTC).timestamp()
    with pytest.raises(turno.HostRefusedError):
        turno.Turns(clock=lambda: clock).reserve("www.garanteprivacy.it")


def test_there_is_one_list_only() -> None:
    assert set(BANNED) <= set(FORBIDDEN_HOSTS)
    definitions = [
        path.relative_to(ROOT).as_posix()
        for folder in ("apps/api", "packages", "scripts")
        for path in (ROOT / folder).rglob("*.py")
        if re.search(r"(?m)^(FORBIDDEN_HOSTS|PAUSED_HOSTS)\b[^=\n]*=", path.read_text("utf-8"))
    ]
    assert definitions == ["packages/shared/config/external_hosts.py"]
