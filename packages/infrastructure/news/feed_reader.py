"""Reads the feeds one request at a time (CLAUDE.md, «Richieste a siti esterni»).

Each call of `read_next` makes at most ONE external request, the next one due: the
robots.txt of a site, its tdmrep.json, or a feed. The queue, the pauses, the robots.txt of
the day and the blocks live in the state store, so they hold across restarts and instances.
Two callers: the scheduled job (scripts/news/read_feeds.py, every 3 hours) and, in reserve,
the server after its answer to a request for the news."""

from __future__ import annotations

import logging
import random
import time
import urllib.parse
import uuid
from collections.abc import Callable, Sequence
from dataclasses import dataclass
from datetime import datetime, timedelta
from typing import Any

from packages.core.domain.common.entity import utc_now
from packages.core.domain.pet_news.models import RawNewsEntry
from packages.infrastructure.news.feeds import FEEDS, NewsFeed, feeds_of
from packages.infrastructure.news.rss import MAX_FEED_BYTES, FeedError, parse_feed
from packages.infrastructure.web.fetch_state import (
    GLOBAL_KEY,
    FetchStateStore,
    FetchStateUnavailableError,
    StateRow,
)
from packages.infrastructure.web.http import Response, Transport, get_within
from packages.infrastructure.web.refusals import (
    BLOCK_STATUSES,
    CHALLENGE,
    EXPRESS_BAN,
    RETRY_AFTER_DAYS,
    RobotsInfo,
    page_reserves_mining,
    read_robots,
    tdmrep_reserves,
)
from packages.shared.config.external_hosts import (
    forbidden_path_reason,
    forbidden_reason,
    paused_reason,
)

logger = logging.getLogger(__name__)

# Identifies us to the publishers so they can tell what is reading their feed.
USER_AGENT = "QuokkaNews/1.0 (+headlines and links only; https://quokkapet.net)"
ROBOT_NAME = "QuokkaNews"
# The whole of one request. The user may wait for it (see routes/news.py), so it stays short.
REQUEST_DEADLINE_SECONDS = 4.0
HOST_PAUSE_SECONDS = 30.0
JITTER_SECONDS = 15.0
GLOBAL_PAUSE_SECONDS = 5.0
# The step's share of time for claim and request (GetPetNewsService bounds the whole step):
# what is left after it is for writing the outcome.
STEP_SECONDS = 5.0
_WRITE_MARGIN_SECONDS = 0.5
# How long a claim holds if the instance dies before releasing it.
LEASE_SECONDS = 15.0
_DAY = timedelta(hours=24)
# How long this instance stops asking the store when nothing is due.
_IDLE = timedelta(seconds=60)
# Tables missing (SQL not run yet): how long this instance stops trying.
_UNAVAILABLE_PAUSE = timedelta(minutes=10)
# A feed read but not (yet) saved in the shared copy: when it is read again. Not at the next
# step, or a database in trouble would make us ask the same site every 30 seconds.
_UNSAVED_WAIT = timedelta(minutes=15)
_MAX_ENTRIES_PER_FEED = 40
# Cleaning of the register: rows per round, and when this instance asks again.
_PRUNE_MAX_ROWS = 5000
_PRUNE_ASK_AGAIN = timedelta(hours=1)  # the store grants it once a day
_PRUNE_AFTER_ERROR = timedelta(days=1)
_MAX_REDIRECTS = 3
_TDMREP_PATH = "/.well-known/tdmrep.json"


def _host_of(url: str) -> str:
    """«www.x» and «x» are the same server: one pause and one block for both."""
    return urllib.parse.urlsplit(url).netloc.lower().removeprefix("www.")


def _when(value: object) -> datetime | None:
    return datetime.fromisoformat(value) if isinstance(value, str) else None


@dataclass
class _Step:
    feed: NewsFeed
    kind: str  # "robots", "tdmrep" or "feed"
    url: str
    host: str
    host_data: dict[str, Any]
    feed_data: dict[str, Any]
    crawl_delay: float = 0.0


class HttpPetNewsFeedReader:
    def __init__(
        self,
        state: FetchStateStore,
        *,
        transport: Transport | None = None,  # None: the real network
        disabled_feed_keys: frozenset[str] = frozenset(),
        # NEWS_DISABLED_FEEDS is a variable of the server. The server notes it in the state;
        # with this on (the job) the note is obeyed and never written.
        obey_noted_switches: bool = False,
        feeds: Sequence[NewsFeed] = FEEDS,
        ttl: timedelta = timedelta(hours=2),
        clock: Callable[[], datetime] = utc_now,
        jitter: Callable[[], float] = lambda: random.uniform(0.0, JITTER_SECONDS),
        deadline_seconds: float = REQUEST_DEADLINE_SECONDS,
        step_seconds: float = STEP_SECONDS,
    ) -> None:
        self._state = state
        self._transport = transport
        self._disabled = disabled_feed_keys
        self._obey_noted_switches = obey_noted_switches
        self._feeds = feeds
        self._ttl = ttl
        self._clock = clock
        self._jitter = jitter
        self._deadline = deadline_seconds
        self._step_seconds = step_seconds
        self._idle_until: dict[str, datetime] = {}
        self._unavailable_until: datetime | None = None
        self._prune_after: datetime | None = None
        # name of the feed -> the row that says it was read, written by `mark_saved`
        self._unsaved: dict[str, tuple[str, dict[str, Any]]] = {}

    def has_feeds(self, country: str) -> bool:
        return bool(feeds_of(country, self._feeds))

    def read_next(self, country: str) -> list[RawNewsEntry]:
        """One step of the queue. The entries, when the step was a feed that answered."""
        if self._unavailable_until and self._clock() < self._unavailable_until:
            return []
        try:
            return self._next(country)
        except FetchStateUnavailableError:
            self._unavailable_until = self._clock() + _UNAVAILABLE_PAUSE
            logger.warning(
                "pet_news: the state and register tables are missing (SQL not run?): "
                "no feed is read, trying again in %s minutes",
                int(_UNAVAILABLE_PAUSE.total_seconds() // 60),
            )
            return []

    def seconds_to_next(self, country: str) -> float | None:
        """How long before the next request of the queue may leave; None: nothing is due.
        For the job: unlike `read_next` it raises when the state cannot be used."""
        now = self._clock()
        if self._unavailable_until and now < self._unavailable_until:
            raise FetchStateUnavailableError
        rows = self._state.load()
        due = self._due(country, rows, now)
        if not due:
            return None
        sites = (rows.get(f"host:{step.host}", StateRow()).next_at or now for step in due)
        ready = max(rows.get(GLOBAL_KEY, StateRow()).next_at or now, min(sites))
        return max(0.0, (ready - now).total_seconds())

    def mark_saved(self, entries: list[RawNewsEntry]) -> None:
        for name in {entry.source for entry in entries}:
            row = self._unsaved.pop(name, None)
            if row is not None:
                self._state.save(*row)

    def prune_register(self) -> None:
        """Once a day, across all instances: drops the lines of the register older than
        90 days, a block at a time. An error is raised and not tried again before tomorrow;
        it never stops the reading of the feeds."""
        now = self._clock()
        if (self._unavailable_until and now < self._unavailable_until) or (
            self._prune_after and now < self._prune_after
        ):
            return
        # set before trying: whatever happens, not asked again at every request
        self._prune_after = now + _PRUNE_AFTER_ERROR
        try:
            if self._state.claim_prune():
                self._state.prune_log(_PRUNE_MAX_ROWS)
            else:
                self._prune_after = now + _PRUNE_ASK_AGAIN
        except FetchStateUnavailableError:
            logger.warning(
                "pet_news: the cleaning of the request register is not there (SQL not run?): "
                "skipped until tomorrow"
            )

    def _next(self, country: str) -> list[RawNewsEntry]:
        started = time.monotonic()
        now = self._clock()
        if (idle := self._idle_until.get(country)) is not None and now < idle:
            return []
        rows = self._state.load()
        due = self._due(country, rows, now)
        if not due:
            self._idle_until[country] = now + _IDLE
        busy = rows.get(GLOBAL_KEY, StateRow()).next_at
        if busy is not None and busy > now:
            return []
        for step in due:
            next_at = rows.get(f"host:{step.host}", StateRow()).next_at
            if next_at is not None and next_at > now:
                continue  # this site has to rest: the next in the queue
            gap = max(HOST_PAUSE_SECONDS, step.crawl_delay) + max(0.0, self._jitter())
            token = uuid.uuid4().hex
            if not self._state.claim(
                step.host, token, lease_seconds=LEASE_SECONDS, host_gap_seconds=gap
            ):
                return []  # another instance got there first
            try:
                left = self._step_seconds - (time.monotonic() - started) - _WRITE_MARGIN_SECONDS
                if left <= 0:  # the store was too slow: nothing leaves this time
                    return []
                return self._run(step, min(self._deadline, left))
            finally:
                self._state.release(
                    step.host,
                    token,
                    host_gap_seconds=gap,
                    global_gap_seconds=GLOBAL_PAUSE_SECONDS,
                )
        return []

    # -- the queue ------------------------------------------------------------------------
    def _due(self, country: str, rows: dict[str, StateRow], now: datetime) -> list[_Step]:
        """The next request of every feed that wants one, the longest unread first."""
        steps: list[tuple[str, _Step]] = []
        for feed in feeds_of(country, self._feeds):
            feed_data = rows.get(f"feed:{feed.key}", StateRow()).data
            disabled, noted = feed.key in self._disabled, bool(feed_data.get("disabled"))
            if self._obey_noted_switches:
                disabled = disabled or noted
            elif disabled != noted:
                feed_data = {**feed_data, "disabled": disabled}
                self._state.save(f"feed:{feed.key}", feed_data)
            if disabled:
                continue
            url = str(feed_data.get("url") or feed.url)
            host = _host_of(url)
            host_data = rows.get(f"host:{host}", StateRow()).data
            last_ok = _when(feed_data.get("last_ok_at"))
            if feed_data.get("off") or host_data.get("final"):
                continue
            listed = (
                forbidden_reason(url)
                or forbidden_path_reason(url)
                or paused_reason(url, now.date())
            )
            if listed:  # before anything, robots.txt included; noted once
                if feed_data.get("skipped") != listed:
                    self._state.save(f"feed:{feed.key}", {**feed_data, "skipped": listed})
                    self._log(url, f"saltato: {listed}")
                continue
            blocked_at = _when(host_data.get("blocked_at"))
            if blocked_at and now < blocked_at + timedelta(days=RETRY_AFTER_DAYS):
                continue
            if last_ok and now - last_ok < self._ttl:
                continue
            waits = (_when(feed_data.get("retry_after")), _when(host_data.get("retry_after")))
            if any(wait and now < wait for wait in waits):
                continue
            step = self._next_request(feed, url, host, host_data, feed_data, now)
            if step is not None:
                steps.append((str(feed_data.get("last_ok_at") or ""), step))
        return [step for _, step in sorted(steps, key=lambda pair: pair[0])]

    def _next_request(
        self,
        feed: NewsFeed,
        url: str,
        host: str,
        host_data: dict[str, Any],
        feed_data: dict[str, Any],
        now: datetime,
    ) -> _Step | None:
        parts = urllib.parse.urlsplit(url)
        base = f"{parts.scheme}://{parts.netloc}"

        def step(kind: str, target: str, delay: float = 0.0) -> _Step:
            return _Step(feed, kind, target, host, host_data, feed_data, delay)

        robots = self._fresh(host_data.get("robots"), now)
        if robots is None:
            return step("robots", str(host_data.get("robots_url") or f"{base}/robots.txt"))
        info = self._robots_info(robots)
        if info is None or not info.allowed_parser.can_fetch(ROBOT_NAME, url):
            self._off(feed, url, feed_data, "robots.txt vieta il percorso del feed")
            return None
        # both, as CLAUDE.md says; checked on 25/12/2026: no feed of the list declares either
        for refused, signal in ((info.ai_input_no, "ai-input"), (info.ai_train_no, "ai-train")):
            if refused:
                self._off(feed, url, feed_data, f"Content-Signal {signal}=no")
                return None
        tdmrep = self._fresh(host_data.get("tdmrep"), now)
        if tdmrep is None:
            return step("tdmrep", base + _TDMREP_PATH, info.crawl_delay)
        if tdmrep["status"] == 200 and tdmrep_reserves(tdmrep["text"], parts.path or "/"):
            self._off(feed, url, feed_data, "tdmrep.json riserva l'estrazione di testi e dati")
            return None
        return step("feed", url, info.crawl_delay)

    @staticmethod
    def _fresh(entry: object, now: datetime) -> dict[str, Any] | None:
        if not isinstance(entry, dict):
            return None
        at = _when(entry.get("at"))
        return entry if at and now - at < _DAY else None

    @staticmethod
    def _robots_info(entry: dict[str, Any]) -> RobotsInfo | None:
        return read_robots(entry["status"], entry["text"], exact_token=True).info

    def _off(self, feed: NewsFeed, url: str, feed_data: dict[str, Any], reason: str) -> None:
        """An express ban: never tried again (owner, 10 Dec 2026)."""
        self._state.save(f"feed:{feed.key}", {**feed_data, "off": reason})
        self._log(url, f"feed spento: {reason}")
        logger.warning("pet_news feed %s spento: %s", feed.key, reason)

    # -- one request ----------------------------------------------------------------------
    def _run(self, step: _Step, seconds: float) -> list[RawNewsEntry]:
        accept = {
            "robots": "text/plain",
            "tdmrep": "application/json",
            "feed": "application/rss+xml, text/xml, */*",
        }[step.kind]
        try:
            response = get_within(
                step.url,
                USER_AGENT,
                accept,
                seconds=seconds,
                max_bytes=MAX_FEED_BYTES,
                transport=self._transport,
            )
        except TimeoutError:
            self._log(step.url, "errore: timeout")
            self._failed(step)
            return []
        except OSError as exc:
            self._log(step.url, f"errore: {type(exc).__name__}")
            self._failed(step)
            return []
        self._log(step.url, str(response.status))
        if step.kind == "robots":
            self._on_robots(step, response)
        elif step.kind == "tdmrep":
            self._on_tdmrep(step, response)
        else:
            return self._on_feed(step, response)
        return []

    def _on_robots(self, step: _Step, response: Response) -> None:
        if 300 <= response.status < 400:
            target = self._same_host_target(step, response)
            if target is None or step.host_data.get("robots_url"):
                self._failed(step, wait=_DAY)
            else:
                self._save_host(step, robots_url=target)
            return
        text = response.body.decode("utf-8", "replace")
        reading = read_robots(response.status, text, exact_token=True)
        if reading.kind == "unreachable":
            self._failed(step)  # RFC 9309: unreachable means nothing is allowed for now
        elif reading.kind != "ok":
            self._block(step, reading.reason, text)
        elif page_reserves_mining(response.headers, ""):
            self._final(step, "riserva TDM o noai nelle intestazioni")
        else:
            entry = {"at": self._clock().isoformat(), "status": response.status}
            entry["text"] = text[:60_000]
            self._save_host(step, robots=entry)

    def _on_tdmrep(self, step: _Step, response: Response) -> None:
        # 401/403 on a missing file are common (static hosting answers 403 for any unknown
        # path): the file counts as absent. Only «too many requests» stops.
        if response.status == 429:
            self._block(step, "tdmrep.json 429", response.body.decode("utf-8", "replace"))
            return
        entry = {"at": self._clock().isoformat(), "status": response.status}
        entry["text"] = response.body.decode("utf-8", "replace")[:20_000]
        self._save_host(step, tdmrep=entry)

    def _on_feed(self, step: _Step, response: Response) -> list[RawNewsEntry]:
        key = f"feed:{step.feed.key}"
        head = response.body[:6000].decode("utf-8", "ignore")
        if 300 <= response.status < 400:
            target = self._same_host_target(step, response)
            hops = int(step.feed_data.get("hops", 0)) + 1
            if target is None or hops > _MAX_REDIRECTS:
                self._log(step.url, "reindirizzamento non seguito")
                self._failed(step, wait=_DAY)
            else:  # followed at the next step, with its own robots check and pause
                self._state.save(key, {**step.feed_data, "url": target, "hops": hops})
            return []
        challenged = bool(CHALLENGE.search(head[:3000]))
        if response.status in BLOCK_STATUSES or (response.status >= 500 and challenged):
            self._block(step, f"risposta {response.status}", head)
            return []
        is_html = head.lstrip().lower().startswith(("<!doctype html", "<html"))
        if page_reserves_mining(
            response.headers, response.body[:200_000].decode("utf-8", "ignore") if is_html else ""
        ):
            self._final(step, "riserva TDM o noai")
            return []
        if response.status != 200:
            self._failed(step)
            return []
        try:
            parsed = parse_feed(response.body)
        except (FeedError, ValueError):
            parsed = []
        if not parsed:
            if challenged:  # a verification page where the feed was
                self._block(step, "pagina di verifica", head)
            else:
                self._log(step.url, "errore: non è un feed")
                self._failed(step)
            return []
        now = self._clock()
        read = {**step.feed_data, "hops": 0}
        self._unsaved[step.feed.name] = (
            key,
            {**read, "last_ok_at": now.isoformat(), "retry_after": None},
        )
        self._state.save(key, {**read, "retry_after": (now + _UNSAVED_WAIT).isoformat()})
        if step.host_data.get("blocked_at"):  # the one retry worked; the count stays
            self._save_host(step, blocked_at=None)
        return [
            RawNewsEntry(
                title=entry.title,
                summary=entry.summary,
                source=step.feed.name,
                url=entry.url,
                published_at=entry.published_at,
                pet_source=step.feed.pets_only,
                general_press=step.feed.general_press,
            )
            for entry in parsed[:_MAX_ENTRIES_PER_FEED]
        ]

    # -- outcomes -------------------------------------------------------------------------
    def _save_host(self, step: _Step, **changes: Any) -> None:
        step.host_data.update(changes)
        self._state.save(f"host:{step.host}", step.host_data)

    def _failed(self, step: _Step, *, wait: timedelta | None = None) -> None:
        """No usable answer, and no refusal either: nothing is switched off, and the same
        thing is not asked again before the next round."""
        until = (self._clock() + (wait or self._ttl)).isoformat()
        if step.host_data.get("blocked_at"):  # it was the one retry: another 30 days
            self._save_host(step, blocked_at=self._clock().isoformat())
        if step.kind == "feed":
            step.feed_data.update(retry_after=until, url=None, hops=0)
            self._state.save(f"feed:{step.feed.key}", step.feed_data)
        else:
            self._save_host(step, retry_after=until, robots_url=None)

    def _block(self, step: _Step, reason: str, page: str) -> None:
        """403, 429, challenge: one retry after 30 days, a second block is for good. The
        robots.txt is read again before anything else."""
        blocks = int(step.host_data.get("blocks", 0)) + 1
        final = reason if blocks >= 2 else None
        if EXPRESS_BAN.search(page):
            final = f"{reason}; divieto espresso nella pagina"
        self._save_host(
            step,
            blocks=blocks,
            blocked_at=self._clock().isoformat(),
            final=final,
            robots=None,
            tdmrep=None,
        )
        logger.warning("pet_news host %s fermato: %s", step.host, final or reason)

    def _final(self, step: _Step, reason: str) -> None:
        self._save_host(step, final=reason)
        logger.warning("pet_news host %s fermato per sempre: %s", step.host, reason)

    @staticmethod
    def _same_host_target(step: _Step, response: Response) -> str | None:
        location = response.headers.get("location", "")
        target = urllib.parse.urljoin(step.url, location)
        if not location or _host_of(target) != step.host or not target.startswith("https://"):
            return None
        return target

    def _log(self, url: str, outcome: str) -> None:
        """Metadata only: never a query string, a headline or a page."""
        parts = urllib.parse.urlsplit(url)
        self._state.log(
            host=parts.netloc.lower(), path=parts.path or "/", outcome=outcome, agent=USER_AGENT
        )
