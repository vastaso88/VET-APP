"""The scheduled reading of the feeds (scripts/news/read_feeds.py, news-feeds.yml). Fake sites,
a fake clock that `sleep` moves forward, no database: no request leaves, nothing waits."""

from __future__ import annotations

import importlib.util
import re
import sys
from datetime import timedelta
from pathlib import Path
from typing import Any

import pytest
from test_news_polite_reading import A, B, World

from packages.core.application.services.get_pet_news import GetPetNewsService
from packages.infrastructure.news.feed_reader import USER_AGENT, HttpPetNewsFeedReader
from packages.infrastructure.news.feeds import FEEDS, NewsFeed
from packages.infrastructure.persistence.in_memory_pet_news import InMemoryPetNewsCacheRepository
from packages.infrastructure.web.fetch_state import (
    FetchStateUnavailableError,
    InMemoryFetchStateStore,
    StateRow,
)
from packages.infrastructure.web.http import Response
from packages.shared.config.settings import reset_settings

ROOT = Path(__file__).resolve().parents[2]
WORKFLOWS = ROOT / ".github/workflows"


def _load_script() -> Any:
    spec = importlib.util.spec_from_file_location(
        "news_read_feeds", ROOT / "scripts/news/read_feeds.py"
    )
    assert spec and spec.loader
    module = importlib.util.module_from_spec(spec)
    sys.modules["news_read_feeds"] = module
    spec.loader.exec_module(module)
    return module


job = _load_script()


class Job:
    def __init__(self, world: World, **reader: Any) -> None:
        self.world = world
        self.cache = InMemoryPetNewsCacheRepository()
        self.reader = HttpPetNewsFeedReader(
            world.store,
            transport=world.sites,
            feeds=world.feeds,
            clock=world.clock,
            obey_noted_switches=True,
            **reader,
        )
        self.service = GetPetNewsService(
            self.cache, self.reader, ttl=timedelta(hours=2), clock=world.clock
        )

    def run(self) -> int:
        result = job.run(
            self.service,
            self.reader,
            self.world.store,
            sleep=lambda seconds: self.world.clock.pass_(seconds=seconds),
            monotonic=lambda: self.world.clock.now.timestamp(),
        )
        assert isinstance(result, int)
        return result


def test_one_run_reads_every_feed_with_the_pauses_the_name_and_the_register() -> None:
    world = World(A, B)
    run = Job(world)
    started = world.clock.now
    assert run.run() == 0

    assert sorted(world.sites.urls) == sorted(
        f"https://{host}{path}"
        for host in ("www.a.test", "b.test")
        for path in ("/robots.txt", "/.well-known/tdmrep.json", "/feed")
    )
    assert {agent for *_, agent in world.sites.seen} == {USER_AGENT}
    assert len(world.store.requests) == 6
    times = [(at, url.split("/")[2]) for at, url, _ in world.sites.seen]
    pairs = list(zip(times, times[1:], strict=False))
    assert all(later[0] - first[0] >= timedelta(seconds=5) for first, later in pairs)
    for host in ("www.a.test", "b.test"):
        own = [at for at, name in times if name == host]
        gaps = [later - first for first, later in zip(own, own[1:], strict=False)]
        assert gaps and all(gap >= timedelta(seconds=30) for gap in gaps)
    assert world.clock.now - started < timedelta(minutes=3)
    copy = run.cache.get("it")
    assert copy and copy.items

    assert Job(world).run() == 0
    assert len(world.sites.seen) == 6  # nothing due: a second run asks nothing
    world.clock.pass_(hours=3)
    assert Job(world).run() == 0
    assert len(world.sites.seen) == 8  # the feeds only: robots.txt is of the day


def test_the_job_waits_for_a_request_of_the_server_and_never_overlaps() -> None:
    world = World()
    world.store.claim("a.test", "the server", lease_seconds=15, host_gap_seconds=30)
    asked_after = world.clock.now + timedelta(seconds=45)
    assert Job(world).run() == 0
    assert world.sites.seen[0][0] >= asked_after


def test_a_feed_switched_off_on_the_server_is_off_for_the_job_and_back_on_with_it() -> None:
    world = World(A, B)

    def server(*disabled: str) -> None:
        HttpPetNewsFeedReader(
            world.store,
            transport=world.sites,
            feeds=world.feeds,
            clock=world.clock,
            disabled_feed_keys=frozenset(disabled),
        ).read_next("IT")
        world.clock.pass_(minutes=1)

    server("a")
    assert Job(world).run() == 0  # its own environment says nothing about «a»
    assert {url.split("/")[2] for url in world.sites.urls} == {"b.test"}
    server()
    assert Job(world).run() == 0
    assert "https://www.a.test/feed" in world.sites.urls


def test_the_variable_of_the_job_switches_a_feed_off_too() -> None:
    world = World(A)
    assert Job(world, disabled_feed_keys=frozenset({"a"})).run() == 0
    assert world.sites.seen == []


@pytest.mark.parametrize("url", ["https://www.garanteprivacy.it/feed", "https://www.akc.org/feed"])
def test_a_paused_or_forbidden_host_is_never_asked(url: str) -> None:
    world = World(NewsFeed("x", "X", url, "t", "IT"))
    assert Job(world).run() == 0
    assert world.sites.seen == []


def test_a_refusal_turns_the_job_red_once_and_is_not_tried_again(
    capsys: pytest.CaptureFixture[str],
) -> None:
    world = World(A, B)
    world.sites.answers[A.url] = Response(403)
    assert Job(world).run() == 4
    assert B.url in world.sites.urls  # the other site is read all the same
    assert "a.test" not in capsys.readouterr().out  # the log is public
    asked = world.sites.urls.count(A.url)
    world.clock.pass_(hours=3)
    assert Job(world).run() == 0
    assert world.sites.urls.count(A.url) == asked == 1


def test_without_the_tables_no_request_leaves_and_the_job_is_green(
    capsys: pytest.CaptureFixture[str],
) -> None:
    class NoTables(InMemoryFetchStateStore):
        def load(self) -> dict[str, StateRow]:
            raise FetchStateUnavailableError

    class NoFunctions(InMemoryFetchStateStore):
        def claim(self, *args: object, **kwargs: object) -> bool:  # type: ignore[override]
            raise FetchStateUnavailableError

    for missing in (NoTables, NoFunctions):
        world = World()
        world.store = missing(world.clock)
        assert Job(world).run() == 0
        assert world.sites.seen == []
        assert "tabelle di stato" in capsys.readouterr().out


def test_an_error_of_the_database_stops_the_job_without_asking_the_site_again() -> None:
    class CannotSave(InMemoryFetchStateStore):
        def save(self, key: str, data: dict[str, Any]) -> None:
            raise RuntimeError("away")

    world = World()
    world.store = CannotSave(world.clock)
    assert Job(world).run() == 1
    assert len(world.sites.seen) == 1


def test_a_whole_round_of_the_real_list_stays_well_inside_the_time_of_the_job() -> None:
    """Fake sites, the slowest day: robots.txt, tdmrep.json and feed of every site, the longest
    random wait and three seconds for each answer. More feeds fit without raising the limit."""
    world = World(*FEEDS)
    answer = world.sites.__call__

    def slow(url: str, agent: str, accept: str) -> Response:
        world.clock.pass_(seconds=3)
        return answer(url, agent, accept)

    run = Job(world, jitter=lambda: 15.0)
    run.reader._transport = slow
    started = world.clock.now
    assert run.run() == 0
    assert {url for url in world.sites.urls if "robots" not in url and "tdmrep" not in url} == {
        feed.url for feed in FEEDS
    }
    assert len(world.sites.urls) == 3 * len(FEEDS)
    assert world.clock.now - started <= timedelta(seconds=job.MAX_SECONDS / 2)


def test_the_job_ends_by_itself_when_a_site_asks_for_long_pauses() -> None:
    world = World()
    world.sites.answers["https://www.a.test/robots.txt"] = Response(
        200, b"User-agent: *\nCrawl-delay: 3000\nAllow: /\n"
    )
    started = world.clock.now
    assert Job(world).run() == 0
    assert world.clock.now - started <= timedelta(seconds=job.MAX_SECONDS)


@pytest.mark.parametrize("missing", ["SUPABASE_URL", "SUPABASE_SERVICE_ROLE_KEY"])
def test_without_the_secrets_the_job_ends_clean_and_says_so(
    monkeypatch: pytest.MonkeyPatch, capsys: pytest.CaptureFixture[str], missing: str
) -> None:
    monkeypatch.setenv("SUPABASE_URL", "https://example.test")
    monkeypatch.setenv("SUPABASE_SERVICE_ROLE_KEY", "synthetic")
    monkeypatch.setenv(missing, "")  # what GitHub passes for a secret that is not there
    monkeypatch.setattr(job, "_database_run", lambda settings: pytest.fail("no database"))
    reset_settings()
    assert job.main(["--allow-production"]) == 0
    assert "RADAR_SUPABASE_URL" in capsys.readouterr().out
    reset_settings()


def test_the_production_database_needs_the_explicit_flag(monkeypatch: pytest.MonkeyPatch) -> None:
    from common import PRODUCTION_SUPABASE_REF  # type: ignore[import-not-found]

    monkeypatch.setenv("SUPABASE_URL", f"https://{PRODUCTION_SUPABASE_REF}.supabase.co")
    monkeypatch.setenv("SUPABASE_SERVICE_ROLE_KEY", "synthetic")
    monkeypatch.setattr(job, "_database_run", lambda settings: 0)
    reset_settings()
    with pytest.raises(SystemExit):
        job.main([])
    assert job.main(["--allow-production"]) == 0
    reset_settings()


def test_the_workflow_runs_every_three_hours_alone_and_can_only_read() -> None:
    text = (WORKFLOWS / "news-feeds.yml").read_text(encoding="utf-8")
    [minute] = re.findall(r'- cron: "(\d+) \*/3 \* \* \*"\n', text)
    assert int(minute) % 5 != 0
    assert "concurrency:\n  group: news-feeds\n  cancel-in-progress: false\n" in text
    assert "permissions:\n  contents: read\n\n" in text
    assert text.count("permissions:") == 1 and ": write" not in text
    assert "if: github.ref == 'refs/heads/main'\n" in text
    assert "only from the default branch" in text
    assert "scripts/news/read_feeds.py --allow-production" in text
    # the same secrets and the same pinned actions as the other scheduled imports
    other = (WORKFLOWS / "events-import.yml").read_text(encoding="utf-8")
    actions = re.findall(r"uses: (\S+)", text)
    assert actions and all(re.search(r"@[0-9a-f]{40}$", action) for action in actions)
    assert set(actions) <= set(re.findall(r"uses: (\S+)", other))
    assert set(re.findall(r"secrets\.\w+", text)) == set(re.findall(r"secrets\.\w+", other))
