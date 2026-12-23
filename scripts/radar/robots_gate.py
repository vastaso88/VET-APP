"""robots.txt read by the importers themselves, before any address of a host.

Project rule (CLAUDE.md, "Richieste a siti esterni", "Ordine"): robots.txt
first, for our name and for `*`, with `Content-Signal` counting too; if it
forbids, the address is not read. This module reads robots.txt once per host
and per run (with the same pauses, log and stop as every other request, see
request_log.py) and answers, for each address, whether it may be read.

The rules are the shared ones (packages/infrastructure/web), the same as the news, the
legislative watch and Cercafonti; only the pauses, the log and the stops are here.
They follow RFC 9309:
- the group of our product token (e.g. `QuokkaImport`) if there is one,
  otherwise the `*` group (several groups with the same name are merged);
- the longest matching rule wins, `Allow` on a tie; `*` and `$` work;
- robots.txt answering 404 or another 4xx means no rules (RFC 9309
  §2.3.1.3), except 403 and 429, which stop the host for good like any
  other request; 5xx or no answer means "do not read this run";
- a block or challenge page served as robots.txt stops the host; an ambiguous file
  means "do not read this run".

`Content-Signal` lines in our group (`ai-train=no`, `ai-input=no`) count as
a refusal: the project reads them as an express reservation.

The terms of use and `/.well-known/tdmrep.json` are read by a person before
a host is added to a script: this module does not replace that step.
"""

from __future__ import annotations

import time
from collections.abc import Callable
from dataclasses import dataclass
from pathlib import Path
from urllib.error import HTTPError, URLError
from urllib.parse import urlsplit
from urllib.request import Request, urlopen

from request_log import (
    LOG_NAME,
    STOP_STATUSES,
    HostStoppedError,
    HostTurns,
    log_request,
)

from packages.infrastructure.web.refusals import product_token, read_robots, signal_refusal
from packages.infrastructure.web.robots9309 import Robots9309
from packages.shared.config.external_hosts import forbidden_path_reason

MAX_ROBOTS_BYTES = 500_000
_REFUSED_SIGNALS = ("ai-train", "ai-input")


class RobotsRefusedError(Exception):
    """The host's robots.txt (or its Content-Signal) forbids this address."""

    def __init__(self, url: str, reason: str) -> None:
        super().__init__(f"{urlsplit(url).netloc}: {reason}")
        self.reason = reason


@dataclass(frozen=True)
class RobotsRules:
    """The rules of one robots.txt for our product token."""

    parser: Robots9309
    token: str

    def allows(self, path: str) -> bool:
        return self.parser.allows_path(self.token, path)

    def signal_refusal(self) -> str | None:
        refusal = signal_refusal(self.parser.signals_for(self.token), _REFUSED_SIGNALS)
        return f"Content-Signal {refusal}" if refusal else None


def parse_robots(text: str, token: str) -> RobotsRules:
    """The rules that apply to `token` (lower case): its own groups, or `*`."""
    return RobotsRules(Robots9309(text, exact_token=True), token)


Fetch = Callable[[str], tuple[int, str]]


class RobotsGate:
    """Reads each host's robots.txt once per run and checks addresses."""

    def __init__(
        self,
        local_dir: Path,
        user_agent: str,
        *,
        fetch: Fetch | None = None,
        sleep: Callable[[float], None] = time.sleep,
    ) -> None:
        self._local_dir = local_dir
        self._user_agent = user_agent
        self._token = product_token(user_agent)
        self._fetch = fetch or self._fetch_robots
        self._sleep = sleep
        self._rules: dict[str, RobotsRules | str] = {}

    def check(self, url: str) -> None:
        """Raises RobotsRefusedError if `url` may not be read, HostStoppedError
        if the host is stopped (or robots.txt answered 403/429)."""
        if refused := forbidden_path_reason(url):
            raise RobotsRefusedError(url, refused)
        parts = urlsplit(url)
        origin = f"{parts.scheme}://{parts.netloc}"
        # the lists of the repository and the local stops, before anything, at every address
        if reason := HostTurns(self._local_dir).stopped_reason(parts.hostname or ""):
            raise HostStoppedError(parts.hostname or "", reason)
        if origin not in self._rules:
            self._rules[origin] = self._load(origin, parts.netloc)
        rules = self._rules[origin]
        if isinstance(rules, str):
            raise RobotsRefusedError(url, rules)
        if refusal := rules.signal_refusal():
            raise RobotsRefusedError(url, refusal)
        path = (parts.path or "/") + (f"?{parts.query}" if parts.query else "")
        if not rules.allows(path):
            raise RobotsRefusedError(url, "robots.txt vieta questo indirizzo")

    def _load(self, origin: str, host: str) -> RobotsRules | str:
        turns = HostTurns(self._local_dir)
        if reason := turns.stopped_reason(host):
            raise HostStoppedError(host, reason)
        self._sleep(turns.reserve(host))
        status, text = self._fetch(f"{origin}/robots.txt")
        turns.record(host)
        reading = read_robots(
            status,
            text,
            exact_token=True,
            block_statuses=STOP_STATUSES,
            follows_redirects=True,
        )
        if reading.kind in ("blocked", "challenge"):
            reason = f"HTTP {status} su robots.txt" if reading.kind == "blocked" else reading.reason
            turns.stop(host, reason)
            raise HostStoppedError(host, reason)
        if reading.info is None:
            return (
                f"robots.txt non leggibile (esito {status}, {reading.reason}): "
                "niente letture in questo giro"
            )
        return RobotsRules(reading.info.allowed_parser, self._token)

    def _fetch_robots(self, url: str) -> tuple[int, str]:
        started = time.strftime("%Y-%m-%dT%H:%M:%S+00:00", time.gmtime())
        outcome: object = "errore"
        status, text = 0, ""
        try:
            request = Request(url, headers={"User-Agent": self._user_agent})
            with urlopen(request, timeout=30) as response:  # noqa: S310
                status = outcome = response.status
                text = response.read(MAX_ROBOTS_BYTES).decode("utf-8", errors="replace")
        except HTTPError as exc:
            status = outcome = exc.code
            if exc.fp is not None:  # a verification page says so in its body
                text = exc.read(20_000).decode("utf-8", errors="replace")
        except (URLError, TimeoutError, OSError) as exc:
            outcome = f"errore {type(exc).__name__}"
        finally:
            log_request(
                self._local_dir / LOG_NAME,
                user_agent=self._user_agent,
                url=url,
                outcome=outcome,
                started=started,
            )
        return status, text
