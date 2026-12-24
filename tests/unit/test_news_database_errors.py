"""A passing error of the database must not lose headlines: neither those already in the
shared copy nor those just read. Fake sites and a fake clock: no request leaves."""

from __future__ import annotations

from collections.abc import Callable
from datetime import timedelta
from typing import Any

import pytest
from test_news_polite_reading import START, A, B, World

from packages.core.application.services.get_pet_news import GetPetNewsService
from packages.core.domain.pet_news.models import PetNewsEntry, PetNewsSnapshot, RawNewsEntry
from packages.infrastructure.persistence.in_memory_pet_news import InMemoryPetNewsCacheRepository
from packages.infrastructure.persistence.supabase.supabase_pet_news import (
    SupabasePetNewsCacheRepository,
)
from packages.infrastructure.web.http import Response

OTHER = "Il gatto dorme"


class FlakyCache(InMemoryPetNewsCacheRepository):
    """The next call of the named operation fails, once."""

    failing: str | None = None

    def _fail(self, operation: str) -> None:
        if self.failing == operation:
            self.failing = None
            raise RuntimeError("database away for a moment")

    def get(self, key: str) -> PetNewsSnapshot | None:
        self._fail("get")
        return super().get(key)

    def put(self, snapshot: PetNewsSnapshot) -> None:
        self._fail("put")
        super().put(snapshot)


class Newsroom:
    """One feed ready to be read, and a copy that holds a headline of another one."""

    def __init__(self) -> None:
        self.world = World()
        self.cache = FlakyCache()
        self.cache.put(
            PetNewsSnapshot(
                key="it",
                fetched_at=START,
                items=[
                    PetNewsEntry(
                        category="Gatto",
                        title=OTHER,
                        source="Altra",
                        url="https://other.test/1",
                        published_at=START - timedelta(days=1),
                    )
                ],
            )
        )
        self.service = GetPetNewsService(
            self.cache, self.world.reader(), ttl=timedelta(hours=2), clock=self.world.clock
        )
        self.steps(2)  # robots.txt and tdmrep.json: the feed is next

    def steps(self, count: int) -> None:
        for _ in range(count):
            self.service.refresh_step()
            self.world.clock.pass_(seconds=61)

    @property
    def titles(self) -> set[str]:
        copy = self.cache.get("it")
        return {item.title for item in copy.items} if copy else set()

    @property
    def feed_requests(self) -> int:
        return self.world.sites.urls.count(A.url)


@pytest.mark.parametrize("operation", ["get", "put"])
def test_a_passing_error_loses_no_headline_and_the_feed_is_read_again_soon(
    operation: str,
) -> None:
    room = Newsroom()
    room.cache.failing = operation
    room.steps(1)
    assert room.feed_requests == 1
    assert room.titles == {OTHER}  # the copy of the other feeds is still whole

    room.steps(10)  # not hammered while the database may still be away
    assert room.feed_requests == 1
    room.steps(6)
    assert room.feed_requests == 2  # after minutes, not at the next round two hours later
    assert room.titles == {OTHER, "Il cane corre"}
    room.steps(60)
    assert room.feed_requests == 2  # saved: nothing more until the TTL


def test_a_feed_with_nothing_for_us_counts_as_read() -> None:
    room = Newsroom()
    room.world.sites.answers[A.url] = Response(
        200,
        b"""<?xml version="1.0"?><rss version="2.0"><channel><item><title>Borsa in rialzo</title>
        <link>https://a.test/2</link></item></channel></rss>""",
    )
    room.steps(60)
    assert room.feed_requests == 1


def test_a_row_this_version_cannot_read_does_not_block_the_copy_for_good() -> None:
    """An error of the database is passing, a row of another shape is not: that one still
    counts as no copy, and the next write replaces it."""

    class Query:
        def __getattr__(self, name: str) -> Callable[..., Any]:
            return lambda *args, **kwargs: self

        data = [{"key": "it", "items": "not a list"}]

    class Client:
        def table(self, name: str) -> Query:
            return Query()

    assert SupabasePetNewsCacheRepository(Client()).get("it") is None  # type: ignore[arg-type]


def test_the_confirmation_of_a_feed_does_not_touch_another() -> None:
    world = World(A, B)
    reader = world.reader()
    entries: list[RawNewsEntry] = []
    while not entries:
        entries = reader.read_next("IT")
        world.clock.pass_(seconds=16)
    reader.mark_saved([entry.model_copy(update={"source": "Sconosciuta"}) for entry in entries])
    [read] = [row for key, row in world.store.rows.items() if key.startswith("feed:")]
    assert "last_ok_at" not in read.data and read.data["retry_after"]
    reader.mark_saved(entries)
    [read] = [row for key, row in world.store.rows.items() if key.startswith("feed:")]
    assert read.data["last_ok_at"] and not read.data["retry_after"]
