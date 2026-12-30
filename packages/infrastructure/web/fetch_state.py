"""What must survive a restart to read sites politely: when the next request is allowed, the
robots.txt read today, the blocks, and the register of requests (metadata only).

One row per key: `global`, `host:<name>`, `feed:<key>`. `claim` is the atomic step that lets
one request at a time leave, whatever the number of server instances."""

from __future__ import annotations

import threading
from collections.abc import Callable
from dataclasses import dataclass, field
from datetime import datetime, timedelta
from typing import Any, Protocol

from packages.core.domain.common.entity import utc_now

GLOBAL_KEY = "global"
PRUNE_KEY = "prune"
LOG_RETENTION_DAYS = 90


class FetchStateUnavailableError(RuntimeError):
    """The tables (or functions) of the state and of the register are not there."""


@dataclass
class StateRow:
    data: dict[str, Any] = field(default_factory=dict)
    next_at: datetime | None = None


class FetchStateStore(Protocol):
    def load(self) -> dict[str, StateRow]: ...

    def claim(
        self, host: str, token: str, *, lease_seconds: float, host_gap_seconds: float
    ) -> bool:
        """True only if no request is under way and both the site's and the any-site
        pauses are over. The pauses are written before the request leaves."""
        ...

    def release(
        self, host: str, token: str, *, host_gap_seconds: float, global_gap_seconds: float
    ) -> None:
        """The request is over: the pauses count from now."""
        ...

    def save(self, key: str, data: dict[str, Any]) -> None: ...

    def log(self, *, host: str, path: str, outcome: str, agent: str) -> None: ...

    def claim_prune(self) -> bool:
        """True once a day, for one caller only: whoever gets it cleans the register."""
        ...

    def prune_log(self, max_rows: int) -> int:
        """Deletes at most `max_rows` lines older than LOG_RETENTION_DAYS."""
        ...


class InMemoryFetchStateStore:
    def __init__(self, clock: Callable[[], datetime] = utc_now) -> None:
        self._clock = clock
        self._lock = threading.Lock()
        self.rows: dict[str, StateRow] = {}
        self.holder: str | None = None
        self.requests: list[dict[str, str]] = []
        self.logged_at: list[datetime] = []  # one for each of `requests`

    def load(self) -> dict[str, StateRow]:
        with self._lock:
            return {key: StateRow(dict(row.data), row.next_at) for key, row in self.rows.items()}

    def _row(self, key: str) -> StateRow:
        return self.rows.setdefault(key, StateRow())

    def claim(
        self, host: str, token: str, *, lease_seconds: float, host_gap_seconds: float
    ) -> bool:
        with self._lock:
            now = self._clock()
            rows = (self._row(GLOBAL_KEY), self._row(f"host:{host}"))
            if any(row.next_at is not None and row.next_at > now for row in rows):
                return False
            rows[0].next_at = now + timedelta(seconds=lease_seconds)
            rows[1].next_at = now + timedelta(seconds=lease_seconds + host_gap_seconds)
            self.holder = token
            return True

    def release(
        self, host: str, token: str, *, host_gap_seconds: float, global_gap_seconds: float
    ) -> None:
        with self._lock:
            if self.holder != token:
                return
            now = self._clock()
            self._row(GLOBAL_KEY).next_at = now + timedelta(seconds=global_gap_seconds)
            self._row(f"host:{host}").next_at = now + timedelta(seconds=host_gap_seconds)
            self.holder = None

    def save(self, key: str, data: dict[str, Any]) -> None:
        with self._lock:
            self._row(key).data = dict(data)

    def log(self, *, host: str, path: str, outcome: str, agent: str) -> None:
        with self._lock:
            self.requests.append({"host": host, "path": path, "outcome": outcome, "agent": agent})
            self.logged_at.append(self._clock())

    def claim_prune(self) -> bool:
        with self._lock:
            now = self._clock()
            row = self._row(PRUNE_KEY)
            if row.next_at is not None and row.next_at > now:
                return False
            row.next_at = now + timedelta(days=1)
            return True

    def prune_log(self, max_rows: int) -> int:
        with self._lock:
            limit = self._clock() - timedelta(days=LOG_RETENTION_DAYS)
            old = [i for i, at in enumerate(self.logged_at) if at < limit][:max_rows]
            for i in reversed(old):
                del self.requests[i], self.logged_at[i]
            return len(old)
