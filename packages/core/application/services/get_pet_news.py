from __future__ import annotations

import logging
import threading
from collections.abc import Callable
from dataclasses import dataclass
from datetime import date, datetime, timedelta

from packages.core.application.ports.pet_news import (
    PetNewsCacheRepository,
    PetNewsFeedReader,
    PetNewsUnavailableError,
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
    is_professional,
    tone_for,
)

logger = logging.getLogger(__name__)

DEFAULT_COUNTRY = "IT"
# After a failed read of the feeds, do not try again for this long: a dead
# source must not make every request wait for its timeout.
_RETRY_AFTER_FAILURE = timedelta(minutes=5)
# With no copy at all to serve (the first request after a cold start, or after the
# cache was emptied) a failed read is repeated much sooner: five minutes of empty
# answers is five minutes of an empty "Curiosità" section on the Home.
_RETRY_AFTER_FAILURE_NO_COPY = timedelta(seconds=20)


@dataclass(frozen=True)
class PetNewsResult:
    categories: dict[str, list[PetNewsEntry]]
    updated_at: datetime | None
    # True when the feeds could not be read and an older copy is served.
    stale: bool
    # False: there is no feed of that country. The news of another one are never a fallback.
    country_has_news: bool = True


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
        for category in categories_for(title, raw.summary):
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
        if tone != CRUDE and not categories_for(title, raw.summary):
            continue  # off topic: never a headline, whatever its tone
        seen.add(raw.url)
        counts[tone] += 1
    return counts


class GetPetNewsService:
    """Serves the headlines of one country from a shared cache, refreshing it
    from the feeds when it is older than `ttl`. If the feeds do not answer, the
    last good snapshot keeps being served."""

    def __init__(
        self,
        cache: PetNewsCacheRepository,
        reader: PetNewsFeedReader,
        *,
        ttl: timedelta,
        clock: Callable[[], datetime] = utc_now,
        count_tones: bool = False,
    ) -> None:
        self._cache = cache
        self._reader = reader
        self._ttl = ttl
        self._clock = clock
        self._count_tones = count_tones
        self._lock = threading.Lock()
        self._last_failure: dict[str, datetime] = {}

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
        snapshot, stale = self._current(country)
        if snapshot is not None:
            # collaudo 14/12/2026: «Mercatini di Natale – Padova – 11/13 dicembre» after the 13th.
            # Read on every request: a day passes while the snapshot lasts.
            snapshot = _without_past_events(snapshot, italian_date(self._clock()))
        return PetNewsResult(
            categories={c: snapshot.for_category(c, limit) for c in wanted} if snapshot else {},
            updated_at=snapshot.fetched_at if snapshot else None,
            stale=stale,
        )

    def _current(self, country: str) -> tuple[PetNewsSnapshot | None, bool]:
        now = self._clock()
        key = country.lower()  # of the snapshot ("it" since before there were countries)
        snapshot = self._load(key)
        if snapshot is not None and now - snapshot.fetched_at < self._ttl:
            return snapshot, False
        failed_at = self._last_failure.get(key)
        pause = _RETRY_AFTER_FAILURE if snapshot is not None else _RETRY_AFTER_FAILURE_NO_COPY
        if failed_at is not None and now - failed_at < pause:
            return snapshot, snapshot is not None

        with self._lock:
            # Another request may have refreshed it while this one waited.
            snapshot = self._load(key) or snapshot
            if snapshot is not None and now - snapshot.fetched_at < self._ttl:
                return snapshot, False
            try:
                raw_entries = self._reader.read_all(country)
                if self._count_tones:
                    counts = tone_counts(raw_entries, since=now - timedelta(hours=24))
                    # numbers only: no headline, no link
                    logger.info(
                        "pet_news headlines of the last 24 h by tone (%s): %s",
                        key,
                        " ".join(f"{tone}={n}" for tone, n in counts.items()),
                    )
                fresh = classify_entries(raw_entries)
                if not fresh:
                    raise PetNewsUnavailableError("i feed non hanno restituito notizie utili")
            except PetNewsUnavailableError as exc:
                logger.warning("pet_news refresh failed (%s): serving the last snapshot", exc)
                self._last_failure[key] = now
                return snapshot, snapshot is not None
            self._last_failure.pop(key, None)
            rebuilt = PetNewsSnapshot(
                key=key,
                fetched_at=now,
                items=merge_entries(fresh, snapshot.items if snapshot else [], now=now),
            )
            try:
                self._cache.put(rebuilt)
            except Exception:  # noqa: BLE001 - a cache outage must not hide good headlines
                logger.exception("pet_news snapshot could not be saved")
            return rebuilt, False

    def _load(self, key: str) -> PetNewsSnapshot | None:
        try:
            snapshot = self._cache.get(key)
        except Exception:  # noqa: BLE001 - treat an unreadable cache as an empty one
            logger.exception("pet_news snapshot could not be read")
            return None
        return _without_professional_news(snapshot) if snapshot is not None else None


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
        if not is_professional(f"{item.title} {item.source}")
        and not (item.category == "Generale" and is_food_or_farming(item.title))
        # a raw account of cruelty saved before the tones (owner, 13/12/2026)
        and tone_for(item.title, "", item.source) != CRUDE
    ]
    if len(items) == len(snapshot.items):
        return snapshot
    return snapshot.model_copy(update={"items": items})
