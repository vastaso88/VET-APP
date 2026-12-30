from __future__ import annotations

import logging
import threading
import time
from collections.abc import Callable
from dataclasses import dataclass
from datetime import date, datetime, timedelta

from packages.core.application.ports.pet_news import (
    PetNewsCacheRepository,
    PetNewsFeedReader,
)
from packages.core.domain.common.entity import utc_now
from packages.core.domain.pet_news.event_dates import event_ends_on, italian_date
from packages.core.domain.pet_news.models import (
    NEWS_CATEGORIES,
    PetNewsEntry,
    PetNewsSnapshot,
    RawNewsEntry,
    clean_source,
    clean_title,
    is_http_url,
    merge_entries,
)
from packages.core.domain.pet_news.relevance import (
    CRUDE,
    TONE_ORDER,
    categories_for,
    is_food_or_farming,
    is_for_all_animals,
    is_professional,
    tone_for,
)

logger = logging.getLogger(__name__)

DEFAULT_COUNTRY = "IT"
# The whole background step (claim, request, writes): a user may be waiting for it.
STEP_BUDGET_SECONDS = 5.0
# Housekeeping starts only if at least this much of the budget is left (or half of it).
_HOUSEKEEPING_MARGIN_SECONDS = 1.0
# A headline of a feed we stopped reading is not served from an older copy either.
_REMOVED_SOURCES = frozenset({"IZS delle Venezie", "Dogalize"})


@dataclass(frozen=True)
class PetNewsResult:
    categories: dict[str, list[PetNewsEntry]]
    updated_at: datetime | None
    # True when the copy served is older than it should be (the feeds are read after the
    # answer, one request at a time).
    stale: bool
    # False: there is no feed of that country. The news of another one are never a fallback.
    country_has_news: bool = True


def _categories_of(raw: RawNewsEntry, title: str) -> list[str]:
    return categories_for(
        title, raw.summary, pet_source=raw.pet_source, general_press=raw.general_press
    )


def classify_entries(raw_entries: list[RawNewsEntry]) -> list[PetNewsEntry]:
    """Raw feed entries -> headlines, one per category they belong to.
    Off-topic, recipe-like and link-less entries disappear here."""
    classified: list[PetNewsEntry] = []
    for raw in raw_entries:
        title = clean_title(raw.title)
        if not title or not is_http_url(raw.url):
            continue
        tone = tone_for(title, raw.summary, raw.source)
        if tone == CRUDE:
            # owner, 13/12/2026: no raw accounts of cruelty on the Home
            continue
        anchor = (raw.published_at or utc_now()).date()
        ends_on = event_ends_on(title, raw.summary, anchor)
        for category in _categories_of(raw, title):
            classified.append(
                PetNewsEntry(
                    category=category,
                    title=title,
                    source=clean_source(raw.source),
                    url=raw.url,
                    published_at=raw.published_at,
                    tone=tone,
                    event_ends_on=ends_on,
                )
            )
    return classified


def tone_counts(raw_entries: list[RawNewsEntry], *, since: datetime) -> dict[str, int]:
    """How many headlines published since [since] the feeds hold, by tone (CRUDE: left out), one
    per link. A refresh every 2 hours counts the last 24 hours each time: one line a day is the
    count of that day (counting «new» ones would count the left-out ones again at every read)."""
    counts = dict.fromkeys((*TONE_ORDER, CRUDE), 0)
    seen: set[str] = set()
    for raw in raw_entries:
        title = clean_title(raw.title)
        if (
            not title
            or raw.url in seen
            or not is_http_url(raw.url)
            or raw.published_at is None
            or raw.published_at < since
        ):
            continue
        tone = tone_for(title, raw.summary, raw.source)
        if tone != CRUDE and not _categories_of(raw, title):
            continue  # off topic: never a headline, whatever its tone
        seen.add(raw.url)
        counts[tone] += 1
    return counts


class GetPetNewsService:
    """Serves the headlines of one country from a shared cache: `get` never reads a feed.
    `refresh_step`, run after the answer, makes at most one external request and merges
    what a feed returned into the cache."""

    def __init__(
        self,
        cache: PetNewsCacheRepository,
        reader: PetNewsFeedReader,
        *,
        ttl: timedelta,
        clock: Callable[[], datetime] = utc_now,
        count_tones: bool = False,
        step_budget_seconds: float = STEP_BUDGET_SECONDS,
        housekeeping: Callable[[], None] | None = None,
    ) -> None:
        self._cache = cache
        self._reader = reader
        self._ttl = ttl
        self._clock = clock
        self._count_tones = count_tones
        self._step_budget = step_budget_seconds
        self._housekeeping = housekeeping

    def get(
        self,
        *,
        categories: list[str] | None = None,
        limit: int = 12,
        country: str = DEFAULT_COUNTRY,
    ) -> PetNewsResult:
        country = country.strip().upper()
        if not self._reader.has_feeds(country):
            return PetNewsResult(
                categories={}, updated_at=None, stale=False, country_has_news=False
            )
        wanted = [c for c in (categories or NEWS_CATEGORIES) if c in NEWS_CATEGORIES]
        now = self._clock()
        # the key of the snapshot ("it" since before there were countries)
        snapshot = self._load(country.lower())
        stale = snapshot is not None and now - snapshot.fetched_at >= self._ttl
        if snapshot is not None:
            # collaudo 14/12/2026: «Mercatini di Natale – Padova – 11/13 dicembre» after the 13th.
            # Read on every request: a day passes while the snapshot lasts.
            snapshot = _without_past_events(snapshot, italian_date(now))
        return PetNewsResult(
            categories={c: snapshot.for_category(c, limit) for c in wanted} if snapshot else {},
            updated_at=snapshot.fetched_at if snapshot else None,
            stale=stale,
        )

    def refresh_step(self, country: str = DEFAULT_COUNTRY) -> None:
        """One step of the reading of the feeds, never longer than the budget for the
        caller. What has not finished by then is left behind: the claim on the request
        expires by itself, so the following steps are not blocked."""
        worker = threading.Thread(target=self._step, args=(country,), daemon=True)
        worker.start()
        worker.join(self._step_budget)
        if worker.is_alive():
            logger.warning("pet_news refresh step over its time budget: left behind")

    def _step(self, country: str) -> None:
        started = time.monotonic()
        self._read_step(country)
        left = self._step_budget - (time.monotonic() - started)
        needed = min(_HOUSEKEEPING_MARGIN_SECONDS, self._step_budget / 2)
        if self._housekeeping is None or left < needed:
            return
        try:
            self._housekeeping()
        except Exception as exc:  # noqa: BLE001 - runs after the answer: log the type only
            logger.warning("pet_news housekeeping failed: %s", type(exc).__name__)

    def _read_step(self, country: str) -> None:
        """It never raises: if the state of the requests cannot be read, no request leaves
        and the cache is served as it is."""
        try:
            self.read_step(country)
        except Exception as exc:  # noqa: BLE001 - runs after the answer: log the type only
            logger.warning("pet_news refresh step failed: %s", type(exc).__name__)

    def read_step(self, country: str = DEFAULT_COUNTRY) -> None:
        """The step itself, in the caller's thread and with its errors: for the scheduled job
        (scripts/news/read_feeds.py), which has to stop at the first one."""
        country = country.strip().upper()
        if not self._reader.has_feeds(country):
            return
        key = country.lower()
        raw_entries = self._reader.read_next(country)
        if not raw_entries:
            return
        now = self._clock()
        if self._count_tones:
            counts = tone_counts(raw_entries, since=now - timedelta(hours=24))
            # numbers only: no headline, no link
            logger.info(
                "pet_news headlines of the last 24 h by tone (%s): %s",
                key,
                " ".join(f"{tone}={n}" for tone, n in counts.items()),
            )
        if fresh := classify_entries(raw_entries):
            # Not `_load`: a copy that cannot be read now is not an empty one, and writing
            # over it would lose the headlines of every other feed.
            snapshot = self._read_copy(key)
            self._cache.put(
                PetNewsSnapshot(
                    key=key,
                    fetched_at=now,
                    items=merge_entries(fresh, snapshot.items if snapshot else [], now=now),
                )
            )
        self._reader.mark_saved(raw_entries)

    def _load(self, key: str) -> PetNewsSnapshot | None:
        """The copy to serve: when it cannot be read, the answer has no headlines."""
        try:
            return self._read_copy(key)
        except Exception:  # noqa: BLE001 - treat an unreadable cache as an empty one
            logger.exception("pet_news snapshot could not be read")
            return None

    def _read_copy(self, key: str) -> PetNewsSnapshot | None:
        snapshot = self._cache.get(key)
        if snapshot is None:
            return None
        return _with_general_news(_without_professional_news(snapshot))


def _with_general_news(snapshot: PetNewsSnapshot) -> PetNewsSnapshot:
    """A copy saved before stories for every animal went to «Generale» too: they are added
    there, each next to the entry it comes from (the order, newest first, holds)."""
    general = {item.dedup_key for item in snapshot.items if item.category == "Generale"}
    items: list[PetNewsEntry] = []
    for item in snapshot.items:
        items.append(item)
        if item.dedup_key not in general and is_for_all_animals(item.title):
            general.add(item.dedup_key)
            items.append(item.model_copy(update={"category": "Generale"}))
    if len(items) == len(snapshot.items):
        return snapshot
    return snapshot.model_copy(update={"items": items})


def _without_past_events(snapshot: PetNewsSnapshot, today: date) -> PetNewsSnapshot:
    """Out: the headlines of an event whose dates have all passed by [today] (Italian time)."""

    def over(item: PetNewsEntry) -> bool:
        end = item.event_ends_on or event_ends_on(
            item.title, "", item.published_at.date() if item.published_at else today
        )
        return end is not None and end < today

    items = [item for item in snapshot.items if not over(item)]
    if len(items) == len(snapshot.items):
        return snapshot
    return snapshot.model_copy(update={"items": items})


def _without_professional_news(snapshot: PetNewsSnapshot) -> PetNewsSnapshot:
    """A copy saved before a headline counted as professional or off topic (or before its feed
    was dropped) must not keep serving it, nor carry it into the next merge, for the 21 days it
    would last."""
    items = [
        item
        for item in snapshot.items
        if item.source not in _REMOVED_SOURCES
        and not is_professional(f"{item.title} {item.source}")
        and not (item.category == "Generale" and is_food_or_farming(item.title))
        # a raw account of cruelty saved before the tones (owner, 13/12/2026)
        and tone_for(item.title, "", item.source) != CRUDE
    ]
    if len(items) == len(snapshot.items):
        return snapshot
    return snapshot.model_copy(update={"items": items})
