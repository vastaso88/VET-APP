"""The register of the requests keeps 90 days: the refresh step of the news cleans it at
most once a day, in blocks, inside its time budget. Fake clock and stores, no request."""

from __future__ import annotations

import logging
import threading
import time
from datetime import UTC, datetime, timedelta

import pytest

from packages.core.application.services.get_pet_news import GetPetNewsService
from packages.core.domain.pet_news.models import RawNewsEntry
from packages.infrastructure.news import feed_reader
from packages.infrastructure.news.feed_reader import HttpPetNewsFeedReader
from packages.infrastructure.persistence.in_memory_pet_news import InMemoryPetNewsCacheRepository
from packages.infrastructure.persistence.supabase.supabase_fetch_state import (
    SupabaseFetchStateStore,
)
from packages.infrastructure.web.fetch_state import InMemoryFetchStateStore

START = datetime(2026, 12, 23, 8, 0, tzinfo=UTC)


class Clock:
    def __init__(self) -> None:
        self.now = START

    def __call__(self) -> datetime:
        return self.now

    def pass_(self, **delta: float) -> None:
        self.now += timedelta(**delta)


class Store(InMemoryFetchStateStore):
    def __init__(self, clock: Clock) -> None:
        super().__init__(clock)
        self.claims = 0
        self.prunes: list[int] = []

    def claim_prune(self) -> bool:
        self.claims += 1
        return super().claim_prune()

    def prune_log(self, max_rows: int) -> int:
        deleted = super().prune_log(max_rows)
        self.prunes.append(deleted)
        return deleted

    def age(self, days: int, rows: int) -> None:
        for _ in range(rows):
            self.log(host="a.test", path="/feed", outcome="200", agent="Quokka")
            self.logged_at[-1] -= timedelta(days=days)


class News:
    """A reading step with nothing to do."""

    def has_feeds(self, country: str) -> bool:
        return True

    def read_next(self, country: str) -> list[RawNewsEntry]:
        return []

    def mark_saved(self, entries: list[RawNewsEntry]) -> None:
        return None


def _reader(store: InMemoryFetchStateStore, clock: Clock) -> HttpPetNewsFeedReader:
    return HttpPetNewsFeedReader(store, feeds=(), clock=clock)


def _service(reader: HttpPetNewsFeedReader, budget: float = 5.0) -> GetPetNewsService:
    return GetPetNewsService(
        InMemoryPetNewsCacheRepository(),
        News(),
        ttl=timedelta(hours=2),
        housekeeping=reader.prune_register,
        step_budget_seconds=budget,
    )


def test_the_refresh_step_drops_old_lines_and_keeps_recent_ones() -> None:
    clock = Clock()
    store = Store(clock)
    store.age(91, 3)
    store.age(89, 2)
    _service(_reader(store, clock)).refresh_step()
    assert store.prunes == [3] and len(store.requests) == 2 == len(store.logged_at)


def test_one_cleaning_a_day_whatever_the_number_of_instances() -> None:
    clock = Clock()
    store = Store(clock)
    first, second = _reader(store, clock), _reader(store, clock)

    def rounds() -> None:
        for _ in range(20):
            first.prune_register()
            second.prune_register()

    rounds()
    assert len(store.prunes) == 1 and store.claims == 2  # each instance asked once
    clock.pass_(hours=23)
    rounds()
    assert len(store.prunes) == 1
    clock.pass_(hours=2)
    rounds()
    assert len(store.prunes) == 2


def test_a_round_never_deletes_more_than_the_cap(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setattr(feed_reader, "_PRUNE_MAX_ROWS", 4)
    clock = Clock()
    store = Store(clock)
    store.age(120, 10)
    _reader(store, clock).prune_register()
    assert store.prunes == [4] and len(store.requests) == 6


def test_a_failed_cleaning_stays_in_the_log_and_waits_for_tomorrow(
    caplog: pytest.LogCaptureFixture,
) -> None:
    class Broken(Store):
        def prune_log(self, max_rows: int) -> int:
            self.prunes.append(0)
            raise RuntimeError("secret detail")

    clock = Clock()
    store = Broken(clock)
    service = _service(_reader(store, clock))
    with caplog.at_level(logging.WARNING):
        for _ in range(5):
            service.refresh_step()
    assert store.claims == 1 and len(store.prunes) == 1
    assert "RuntimeError" in caplog.text and "secret detail" not in caplog.text
    _reader(store, clock).prune_register()  # another instance: the day is already taken
    assert len(store.prunes) == 1
    clock.pass_(days=1, seconds=1)
    service.refresh_step()
    assert len(store.prunes) == 2


def test_a_slow_cleaning_cannot_hold_the_step_beyond_its_budget() -> None:
    never = threading.Event()

    class Slow(Store):
        def prune_log(self, max_rows: int) -> int:
            never.wait(30)
            return 0

    clock = Clock()
    store = Slow(clock)
    service = _service(_reader(store, clock), budget=0.1)
    started = time.monotonic()
    try:
        service.refresh_step()
        service.refresh_step()  # and the next one is neither blocked nor repeats it
        assert time.monotonic() - started < 5
        assert store.claims == 1
    finally:
        never.set()


def test_no_time_left_no_cleaning() -> None:
    class Slow(News):
        def read_next(self, country: str) -> list[RawNewsEntry]:
            time.sleep(0.15)
            return []

        def mark_saved(self, entries: list[RawNewsEntry]) -> None:
            return None

    cleaned: list[int] = []
    service = GetPetNewsService(
        InMemoryPetNewsCacheRepository(),
        Slow(),
        ttl=timedelta(hours=2),
        housekeeping=lambda: cleaned.append(1),
        step_budget_seconds=0.2,
    )
    service._step("IT")
    assert cleaned == []


@pytest.mark.parametrize("code", ["PGRST202", "PGRST205", "42883", "404"])
def test_without_the_new_sql_the_news_go_on_and_it_is_not_asked_again(
    caplog: pytest.LogCaptureFixture, code: str
) -> None:
    calls: list[str] = []

    class Missing(Exception):
        def __init__(self) -> None:
            super().__init__("not found")
            self.code = code

    class Client:
        def rpc(self, name: str, params: object) -> object:
            calls.append(name)
            raise Missing

    reader = _reader(SupabaseFetchStateStore(Client()), Clock())  # type: ignore[arg-type]
    with caplog.at_level(logging.WARNING):
        for _ in range(4):
            reader.prune_register()
    assert calls == ["external_request_log_prune_claim"]
    assert caplog.text.count("not there") == 1
    assert reader._unavailable_until is None  # the feeds are still read
