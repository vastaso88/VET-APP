"""robots.txt read by the importers themselves, before any address of a host.

Project rule (CLAUDE.md, "Richieste a siti esterni", "Ordine"): robots.txt
first, for our name and for `*`, with `Content-Signal` counting too; if it
forbids, the address is not read. This module reads robots.txt once per host
and per run (with the same pauses, log and stop as every other request, see
request_log.py) and answers, for each address, whether it may be read.

Rules follow RFC 9309:
- the group of our product token (e.g. `QuokkaImport`) if there is one,
  otherwise the `*` group (several groups with the same name are merged);
- the longest matching rule wins, `Allow` on a tie; `*` and `$` work;
- robots.txt answering 404 or another 4xx means no rules (RFC 9309
  §2.3.1.3), except 403 and 429, which stop the host for good like any
  other request; 5xx or no answer means "do not read this run".

`Content-Signal` lines in our group (`ai-train=no`, `ai-input=no`) count as
a refusal: the project reads them as an express reservation.

The terms of use and `/.well-known/tdmrep.json` are read by a person before
a host is added to a script: this module does not replace that step.
"""

from __future__ import annotations

import re
import time
from collections.abc import Callable
from dataclasses import dataclass, field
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

MAX_ROBOTS_BYTES = 500_000
_REFUSED_SIGNALS = ("ai-train", "ai-input")


class RobotsRefusedError(Exception):
    """The host's robots.txt (or its Content-Signal) forbids this address."""

    def __init__(self, url: str, reason: str) -> None:
        super().__init__(f"{urlsplit(url).netloc}: {reason}")
        self.reason = reason


@dataclass(frozen=True)
class _Rule:
    allow: bool
    pattern: str

    def matches(self, path: str) -> bool:
        regex = "".join(
            ".*"
            if char == "*"
            else "$"
            if char == "$" and index == len(self.pattern) - 1
            else re.escape(char)
            for index, char in enumerate(self.pattern)
        )
        return re.match(regex, path) is not None


@dataclass(frozen=True)
class RobotsRules:
    rules: tuple[_Rule, ...] = ()
    signals: tuple[str, ...] = field(default=())

    def allows(self, path: str) -> bool:
        best: _Rule | None = None
        for rule in self.rules:
            if not rule.matches(path):
                continue
            longer = best is None or len(rule.pattern) > len(best.pattern)
            tie_allow = best is not None and len(rule.pattern) == len(best.pattern) and rule.allow
            if longer or tie_allow:
                best = rule
        return best is None or best.allow

    def signal_refusal(self) -> str | None:
        for signal in self.signals:
            for part in signal.split(","):
                key, _, value = part.strip().lower().partition("=")
                if key.strip() in _REFUSED_SIGNALS and value.strip() == "no":
                    return f"Content-Signal {key.strip()}=no"
        return None


def product_token(user_agent: str) -> str:
    """`QuokkaImport/1.0 (+...)` -> `quokkaimport` (RFC 9309 §2.2.1)."""
    return re.split(r"[/\s]", user_agent.strip(), maxsplit=1)[0].lower()


def parse_robots(text: str, token: str) -> RobotsRules:
    """The rules that apply to `token` (lower case): its own groups, or `*`."""
    groups: dict[str, list[tuple[str, str]]] = {}
    agents: list[str] = []
    in_rules = False
    for raw_line in text.splitlines():
        line = raw_line.split("#", 1)[0].strip()
        if ":" not in line:
            continue
        key, _, value = line.partition(":")
        key, value = key.strip().lower(), value.strip()
        if key == "user-agent":
            if in_rules:
                agents, in_rules = [], False
            agents.append(value.lower())
        elif key in ("allow", "disallow", "content-signal") and agents:
            in_rules = True
            for agent in agents:
                groups.setdefault(agent, []).append((key, value))
    lines = groups.get(token) or groups.get("*") or []
    return RobotsRules(
        rules=tuple(
            _Rule(allow=key == "allow", pattern=value)
            for key, value in lines
            if key in ("allow", "disallow") and value
        ),
        signals=tuple(value for key, value in lines if key == "content-signal"),
    )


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
        parts = urlsplit(url)
        origin = f"{parts.scheme}://{parts.netloc}"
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
        self._sleep(turns.seconds_to_wait(host))
        status, text = self._fetch(f"{origin}/robots.txt")
        turns.record(host)
        if status in STOP_STATUSES:
            turns.stop(host, f"HTTP {status} su robots.txt")
            raise HostStoppedError(host, f"HTTP {status} su robots.txt")
        if 200 <= status < 300:
            return parse_robots(text, self._token)
        if 400 <= status < 500:
            return RobotsRules()
        return f"robots.txt non leggibile (esito {status}): niente letture in questo giro"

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
