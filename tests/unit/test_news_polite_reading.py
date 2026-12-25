"""The feeds are read one request at a time, after the answer, following CLAUDE.md
«Richieste a siti esterni». Fake sites and a fake clock: no request leaves, nothing waits."""

from __future__ import annotations

import io
import logging
import threading
import time
import urllib.error
import urllib.request
from datetime import UTC, datetime, timedelta
from email.message import Message

import pytest
from fastapi.testclient import TestClient

from packages.bootstrap.container import get_container, reset_container
from packages.core.application.services.get_pet_news import (
    STEP_BUDGET_SECONDS,
    GetPetNewsService,
)
from packages.core.domain.pet_news.models import PetNewsEntry, PetNewsSnapshot
from packages.infrastructure.news.feed_reader import (
    REQUEST_DEADLINE_SECONDS,
    USER_AGENT,
    HttpPetNewsFeedReader,
)
from packages.infrastructure.news.feeds import FEEDS, NewsFeed
from packages.infrastructure.persistence.in_memory_pet_news import InMemoryPetNewsCacheRepository
from packages.infrastructure.persistence.supabase.supabase_fetch_state import (
    SupabaseFetchStateStore,
)
from packages.infrastructure.web.fetch_state import (
    FetchStateUnavailableError,
    InMemoryFetchStateStore,
    StateRow,
)
from packages.infrastructure.web.http import Response, _urllib_get
from packages.shared.config.settings import reset_settings

START = datetime(2026, 12, 22, 8, 0, tzinfo=UTC)
RSS = b"""<?xml version="1.0"?><rss version="2.0"><channel>
<item><title>Il cane corre</title><link>https://a.test/1</link></item></channel></rss>"""
ALLOW = Response(200, b"User-agent: *\nAllow: /\n")
FEED = Response(200, RSS, {"content-type": "application/rss+xml"})
A = NewsFeed("a", "A", "https://www.a.test/feed", "t", "IT")
B = NewsFeed("b", "B", "https://b.test/feed", "t", "IT")


class Clock:
    def __init__(self) -> None:
        self.now = START

    def __call__(self) -> datetime:
        return self.now

    def pass_(self, **delta: float) -> None:
        self.now += timedelta(**delta)


class Sites:
    """Answers by URL; an unknown tdmrep.json is a 404, robots.txt allows, the feed is good."""

    def __init__(self, clock: Clock) -> None:
        self.clock = clock
        self.answers: dict[str, Response | Exception] = {}
        self.seen: list[tuple[datetime, str, str]] = []

    def __call__(self, url: str, agent: str, accept: str) -> Response:
        self.seen.append((self.clock.now, url, agent))
        if url in self.answers:
            answer = self.answers[url]
            if isinstance(answer, Exception):
                raise answer
            return answer
        if url.endswith("/robots.txt"):
            return ALLOW
        return Response(404) if url.endswith("tdmrep.json") else FEED

    @property
    def urls(self) -> list[str]:
        return [url for _, url, _ in self.seen]


class World:
    def __init__(self, *feeds: NewsFeed) -> None:
        self.clock = Clock()
        self.sites = Sites(self.clock)
        self.store = InMemoryFetchStateStore(self.clock)
        self.feeds = feeds or (A,)

    def reader(self) -> HttpPetNewsFeedReader:
        """A new one each time: nothing but the store survives a restart."""
        return HttpPetNewsFeedReader(
            self.store,
            transport=self.sites,
            feeds=self.feeds,
            clock=self.clock,
            jitter=lambda: 0.0,
        )

    def steps(self, count: int, *, every: float = 31) -> list[str]:
        titles = []
        for _ in range(count):
            reader = self.reader()
            entries = reader.read_next("IT")
            reader.mark_saved(entries)
            titles += [entry.title for entry in entries]
            self.clock.pass_(seconds=every)
        return titles


def test_robots_then_tdmrep_then_feed_one_request_per_call_with_our_name() -> None:
    world = World()
    assert world.steps(1) == [] and world.sites.urls == ["https://www.a.test/robots.txt"]
    assert world.steps(1) == []
    assert world.steps(1) == ["Il cane corre"]
    assert world.sites.urls[1:] == [
        "https://www.a.test/.well-known/tdmrep.json",
        "https://www.a.test/feed",
    ]
    assert {agent for *_, agent in world.sites.seen} == {USER_AGENT}
    assert USER_AGENT.startswith("Quokka")
    assert [r["path"] for r in world.store.requests][-1] == "/feed"
    assert all(set(r) == {"host", "path", "outcome", "agent"} for r in world.store.requests)
    world.steps(3)
    assert len(world.sites.seen) == 3  # read: nothing more until the TTL


def test_thirty_seconds_for_the_same_site_and_five_between_any_two() -> None:
    world = World(A, B)
    world.steps(120, every=1)
    times = [(at, url.split("/")[2]) for at, url, _ in world.sites.seen]
    assert len(times) == 6
    assert all(
        later[0] - first[0] >= timedelta(seconds=5)
        for first, later in zip(times, times[1:], strict=False)
    )
    for host in ("www.a.test", "b.test"):
        own = [at for at, name in times if name == host]
        assert all(
            later - first >= timedelta(seconds=30)
            for first, later in zip(own, own[1:], strict=False)
        )


def test_the_jitter_is_added_to_the_pause_of_the_site() -> None:
    world = World()
    reader = HttpPetNewsFeedReader(
        world.store,
        transport=world.sites,
        feeds=world.feeds,
        clock=world.clock,
        jitter=lambda: 10.0,
    )
    reader.read_next("IT")
    world.clock.pass_(seconds=39)
    reader.read_next("IT")
    assert len(world.sites.seen) == 1
    world.clock.pass_(seconds=1)
    reader.read_next("IT")
    assert len(world.sites.seen) == 2


def test_no_second_step_while_one_is_in_flight() -> None:
    world = World(A, B)

    def while_in_flight(url: str, agent: str, accept: str) -> Response:
        world.reader().read_next("IT")  # another instance, mid-request
        return world.sites(url, agent, accept)

    HttpPetNewsFeedReader(
        world.store, transport=while_in_flight, feeds=world.feeds, clock=world.clock
    ).read_next("IT")
    assert len(world.sites.seen) == 1


def test_robots_that_forbids_the_feed_switches_it_off_for_good() -> None:
    world = World()
    world.sites.answers["https://www.a.test/robots.txt"] = Response(
        200, b"User-agent: *\nDisallow: /feed\n"
    )
    world.steps(3)
    world.clock.pass_(days=90)
    world.steps(3)
    assert world.sites.urls == ["https://www.a.test/robots.txt"]
    assert "robots.txt" in world.store.rows["feed:a"].data["off"]


def test_the_most_specific_robots_rule_wins() -> None:
    world = World()
    world.sites.answers["https://www.a.test/robots.txt"] = Response(
        200, b"User-agent: *\nDisallow: /\nAllow: /feed\n"
    )
    assert world.steps(3) == ["Il cane corre"]


@pytest.mark.parametrize("refusal", [403, 429])
def test_a_block_means_one_retry_after_30_days_then_never(refusal: int) -> None:
    world = World()
    world.sites.answers[A.url] = Response(refusal)
    world.steps(5)
    assert len(world.sites.seen) == 3
    world.clock.pass_(days=29)
    world.steps(5)
    assert len(world.sites.seen) == 3  # not before
    world.clock.pass_(days=1)
    world.steps(8)
    # one retry: robots.txt again first, then the feed, once
    assert world.sites.urls[3:] == [
        "https://www.a.test/robots.txt",
        "https://www.a.test/.well-known/tdmrep.json",
        A.url,
    ]
    world.clock.pass_(days=400)
    world.steps(5)
    assert len(world.sites.seen) == 6


def test_a_retry_that_works_brings_the_feed_back_and_a_new_block_is_final() -> None:
    world = World()
    world.sites.answers[A.url] = Response(403)
    world.steps(3)
    del world.sites.answers[A.url]
    world.clock.pass_(days=31)
    assert world.steps(3) == ["Il cane corre"]
    world.sites.answers[A.url] = Response(429)
    world.clock.pass_(hours=25)
    world.steps(3)
    assert world.store.rows["host:a.test"].data["final"]


def test_a_blocked_robots_stops_the_site() -> None:
    world = World()
    world.sites.answers["https://www.a.test/robots.txt"] = Response(403)
    world.steps(5)
    assert len(world.sites.seen) == 1


def test_a_verification_page_in_place_of_the_feed_is_a_block() -> None:
    world = World()
    world.sites.answers[A.url] = Response(200, b"<html><title>Just a moment...</title></html>")
    world.steps(5)
    assert world.store.rows["host:a.test"].data["blocked_at"]


@pytest.mark.parametrize("failure", [TimeoutError("slow"), OSError("down"), Response(500)])
def test_a_failure_switches_nothing_off_and_waits_for_the_next_round(
    failure: Response | Exception,
) -> None:
    world = World()
    world.sites.answers[A.url] = failure
    world.steps(6)
    assert len(world.sites.seen) == 3  # no retry within the round
    assert "blocked_at" not in world.store.rows["host:a.test"].data
    del world.sites.answers[A.url]
    world.clock.pass_(hours=2)
    assert world.steps(1) == ["Il cane corre"]


def test_a_redirect_on_the_same_site_is_the_next_step_one_elsewhere_is_not_followed() -> None:
    world = World()
    world.sites.answers[A.url] = Response(301, headers={"location": "/feed/"})
    assert world.steps(4) == ["Il cane corre"]
    assert world.sites.urls[-1] == "https://www.a.test/feed/"

    other = World()
    other.sites.answers[A.url] = Response(301, headers={"location": "https://c.test/feed"})
    other.steps(8)
    assert len(other.sites.seen) == 3


def test_without_the_state_tables_no_request_leaves() -> None:
    class Missing(InMemoryFetchStateStore):
        def load(self) -> dict[str, StateRow]:
            raise RuntimeError("relation does not exist")

    clock = Clock()
    sites = Sites(clock)
    reader = HttpPetNewsFeedReader(Missing(), transport=sites, feeds=(A,), clock=clock)
    service = GetPetNewsService(
        InMemoryPetNewsCacheRepository(), reader, ttl=timedelta(hours=2), clock=clock
    )
    service.refresh_step()
    assert sites.seen == []


class _Container:
    def __init__(self, service: GetPetNewsService) -> None:
        self.service = service

    def pet_news_service(self) -> GetPetNewsService:
        return self.service


def _route(monkeypatch: pytest.MonkeyPatch, reader: HttpPetNewsFeedReader) -> TestClient:
    from apps.api.main import app
    from apps.api.routes import news

    service = GetPetNewsService(InMemoryPetNewsCacheRepository(), reader, ttl=timedelta(hours=2))
    monkeypatch.setattr(news, "get_container", lambda: _Container(service))
    return TestClient(app)


def test_the_route_answers_from_the_cache_and_reads_afterwards(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    world = World()
    client = _route(monkeypatch, world.reader())
    assert client.get("/news").json()["categories"] == {}  # answered before reading
    assert world.sites.urls == ["https://www.a.test/robots.txt"]  # one request, afterwards


def test_a_slow_site_cannot_hold_the_route_beyond_the_deadline(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    assert REQUEST_DEADLINE_SECONDS <= 5
    never = threading.Event()

    def slow(url: str, agent: str, accept: str) -> Response:
        never.wait(30)
        return FEED

    store = InMemoryFetchStateStore()
    reader = HttpPetNewsFeedReader(
        store, transport=slow, feeds=(A,), deadline_seconds=0.05, jitter=lambda: 0.0
    )
    client = _route(monkeypatch, reader)
    started = time.monotonic()
    try:
        # TestClient returns after the background task: the worst case for a user
        assert client.get("/news").status_code == 200
        assert time.monotonic() - started < 5
    finally:
        never.set()
    assert [r["outcome"] for r in store.requests] == ["errore: timeout"]
    # recorded as failed by timeout; nothing switched off (a timeout is not a 403 or 429)
    host = store.rows["host:a.test"].data
    assert host["retry_after"] and "blocked_at" not in host and "final" not in host
    assert "feed:a" not in store.rows


def test_the_real_transport_names_itself_and_does_not_follow_redirects(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    asked: list[urllib.request.Request] = []
    handlers: list[object] = []

    class Opener:
        def open(self, request: urllib.request.Request, timeout: float) -> object:
            asked.append(request)
            headers = Message()
            headers["Location"] = "https://a.test/feed/"
            raise urllib.error.HTTPError(
                request.full_url, 301, "moved", headers, io.BytesIO(b"gone")
            )

    def build(*given: object) -> Opener:
        handlers.extend(given)
        return Opener()

    monkeypatch.setattr(urllib.request, "build_opener", build)
    response = _urllib_get("https://a.test/feed", USER_AGENT, "text/xml", 1.0, 100)
    assert (response.status, response.body) == (301, b"gone")
    assert response.headers["location"] == "https://a.test/feed/"
    assert asked[0].get_header("User-agent") == USER_AGENT and len(asked) == 1
    redirect = handlers[0]
    assert redirect().redirect_request() is None  # type: ignore[operator]


def test_a_feed_on_a_stopped_host_gets_no_request_at_all_and_one_line_in_the_register() -> None:
    feed = NewsFeed("g", "G", "https://www.garanteprivacy.it/feed", "t", "IT")
    world = World(feed)
    world.steps(5)
    assert world.sites.seen == []
    [row] = world.store.requests
    assert row["host"] == "www.garanteprivacy.it" and row["outcome"].startswith("saltato")


def test_izsve_and_dogalize_are_off_in_the_code_the_others_are_on() -> None:
    assert {feed.key for feed in FEEDS} == {
        "petsblog",
        "amoreaquattrozampe",
        "veterinari-it",
        "oipa",
        "danireef",
        "petfamily",
        "rivistanatura",
        "lentepubblica",
        "ilfattoalimentare",
    }


def test_news_disabled_feeds_switches_a_feed_off_without_a_release(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    monkeypatch.setenv("NEWS_DISABLED_FEEDS", "oipa, petsblog")
    reset_settings()
    reset_container()
    reader = get_container().pet_news_service()._reader
    assert isinstance(reader, HttpPetNewsFeedReader)
    assert reader._disabled == {"oipa", "petsblog"}

    world = World(A, B)
    off = HttpPetNewsFeedReader(
        world.store,
        transport=world.sites,
        feeds=world.feeds,
        clock=world.clock,
        disabled_feed_keys=frozenset({"a"}),
    )
    off.read_next("IT")
    assert world.sites.urls == ["https://b.test/robots.txt"]


@pytest.mark.parametrize(
    ("robots", "read"),
    [
        # our product token wins over «*», whatever the case or the version
        (b"User-agent: *\nDisallow: /\n\nUser-agent: quokkanews/1.0\nAllow: /\n", True),
        (b"User-agent: *\nAllow: /\n\nUser-agent: QuokkaNews\nDisallow: /\n", False),
        # a piece of our name is another robot: «*» applies (RFC 9309 §2.2.1)
        (b"User-agent: News\nDisallow: /\n\nUser-agent: *\nAllow: /\n", True),
    ],
)
def test_the_robots_group_is_chosen_by_our_product_token(robots: bytes, read: bool) -> None:
    world = World()
    world.sites.answers["https://www.a.test/robots.txt"] = Response(200, robots)
    assert bool(world.steps(3)) is read


@pytest.mark.parametrize("status", [401, 403, 301, 404])
def test_a_tdmrep_that_is_not_there_does_not_stop_the_feed(status: int) -> None:
    world = World()
    world.sites.answers["https://www.a.test/.well-known/tdmrep.json"] = Response(status)
    assert world.steps(3) == ["Il cane corre"]


def test_a_429_on_tdmrep_stops_the_host() -> None:
    world = World()
    world.sites.answers["https://www.a.test/.well-known/tdmrep.json"] = Response(429)
    assert world.steps(6) == [] and len(world.sites.seen) == 2
    assert world.store.rows["host:a.test"].data["blocked_at"]


@pytest.mark.parametrize(
    ("url", "answer"),
    [
        (
            "https://www.a.test/.well-known/tdmrep.json",
            Response(200, b'[{"location": "/", "tdm-reservation": 1}]'),
        ),
        (A.url, Response(200, RSS, {"tdm-reservation": "1"})),
        (A.url, Response(200, RSS, {"x-robots-tag": "noai"})),
        (A.url, Response(200, b'<html><meta name="tdm-reservation" content="1"></html>')),
        (A.url, Response(200, b'<html><meta name="robots" content="noai"></html>')),
        (
            "https://www.a.test/robots.txt",
            Response(200, b"User-agent: *\nContent-Signal: ai-input=no\nAllow: /\n"),
        ),
        (
            "https://www.a.test/robots.txt",
            Response(200, b"User-agent: *\nContent-Signal: search=yes, ai-train=no\nAllow: /\n"),
        ),
    ],
)
def test_a_reservation_switches_the_feed_off_for_good(url: str, answer: Response) -> None:
    world = World()
    world.sites.answers[url] = answer
    assert world.steps(4) == []
    sent = len(world.sites.seen)
    world.clock.pass_(days=400)
    assert world.steps(4) == [] and len(world.sites.seen) == sent


def test_a_slow_database_cannot_hold_the_route_and_the_claim_expires_by_itself(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    assert STEP_BUDGET_SECONDS <= 5
    never = threading.Event()

    class SlowToWrite(InMemoryFetchStateStore):
        slow = True

        def release(self, *args: object, **kwargs: object) -> None:  # type: ignore[override]
            if self.slow:
                never.wait(30)
            else:
                super().release(*args, **kwargs)  # type: ignore[arg-type]

    world = World()
    store = SlowToWrite(world.clock)
    world.store = store
    service = GetPetNewsService(
        InMemoryPetNewsCacheRepository(),
        world.reader(),
        ttl=timedelta(hours=2),
        step_budget_seconds=0.1,
    )
    from apps.api.main import app
    from apps.api.routes import news

    monkeypatch.setattr(news, "get_container", lambda: _Container(service))
    started = time.monotonic()
    try:
        assert TestClient(app).get("/news").status_code == 200
        assert time.monotonic() - started < 5
        assert len(world.sites.seen) == 1
        # never released: lease and pause run out and the next step goes on
        store.slow = False
        world.clock.pass_(seconds=61)
        world.reader().read_next("IT")
        assert len(world.sites.seen) == 2
    finally:
        never.set()


def test_when_the_database_used_up_the_time_no_request_leaves() -> None:
    world = World()

    class SlowToClaim(InMemoryFetchStateStore):
        def claim(self, *args: object, **kwargs: object) -> bool:  # type: ignore[override]
            time.sleep(0.05)
            return super().claim(*args, **kwargs)  # type: ignore[arg-type]

    store = SlowToClaim(world.clock)
    reader = HttpPetNewsFeedReader(
        store,
        transport=world.sites,
        feeds=world.feeds,
        clock=world.clock,
        step_seconds=0.52,  # 0.5 is kept for writing
    )
    assert reader.read_next("IT") == []
    assert world.sites.seen == [] and store.holder is None


class _Missing(Exception):
    def __init__(self, code: str) -> None:
        super().__init__("not found")
        self.code = code


@pytest.mark.parametrize("code", ["PGRST205", "42P01", "404"])
def test_without_the_tables_the_news_answer_from_the_copy_and_nothing_is_sent(
    monkeypatch: pytest.MonkeyPatch, caplog: pytest.LogCaptureFixture, code: str
) -> None:
    asked: list[str] = []

    class Client:
        def table(self, name: str) -> object:
            asked.append(name)
            raise _Missing(code)

        def rpc(self, name: str, params: object) -> object:
            raise AssertionError("no claim without the tables")

    world = World()
    reader = HttpPetNewsFeedReader(
        SupabaseFetchStateStore(Client()),  # type: ignore[arg-type]
        transport=world.sites,
        feeds=world.feeds,
        clock=world.clock,
    )
    client = _route(monkeypatch, reader)
    with caplog.at_level(logging.WARNING):
        answers = [client.get("/news") for _ in range(4)]
    assert [a.status_code for a in answers] == [200] * 4
    assert answers[0].json()["categories"] == {}
    assert world.sites.seen == []
    assert len(asked) == 1  # remembered by the process: not asked at every request
    warnings = [r.getMessage() for r in caplog.records if "tables are missing" in r.getMessage()]
    assert len(warnings) == 1
    world.clock.pass_(minutes=11)
    reader.read_next("IT")
    assert len(asked) == 2  # tried again later: the SQL may have been run


def test_an_old_copy_is_still_served_when_the_tables_are_missing(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    class Missing(InMemoryFetchStateStore):
        def load(self) -> dict[str, StateRow]:
            raise FetchStateUnavailableError

    from apps.api.main import app
    from apps.api.routes import news

    cache = InMemoryPetNewsCacheRepository()
    cache.put(
        PetNewsSnapshot(
            key="it",
            fetched_at=START - timedelta(days=3),
            items=[
                PetNewsEntry(
                    category="Cane",
                    title="Il cane corre",
                    source="A",
                    url="https://a.test/1",
                    published_at=datetime.now(UTC),
                )
            ],
        )
    )
    reader = HttpPetNewsFeedReader(Missing(), feeds=(A,))
    service = GetPetNewsService(cache, reader, ttl=timedelta(hours=2))
    monkeypatch.setattr(news, "get_container", lambda: _Container(service))
    body = TestClient(app).get("/news", params={"category": "Cane"}).json()
    assert [i["title"] for i in body["categories"]["Cane"]] == ["Il cane corre"]
    assert body["stale"] is True
