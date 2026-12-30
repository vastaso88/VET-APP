"""How a site says no (CLAUDE.md, «Richieste a siti esterni»): robots.txt, block and
challenge pages, machine-readable reservations. Pure functions, no request is made here."""

from __future__ import annotations

import json
import re
from collections.abc import Iterable
from dataclasses import dataclass
from typing import Literal

from packages.infrastructure.web.robots9309 import Robots9309

# A blocked site gets one more try after this many days; a second block is final.
RETRY_AFTER_DAYS = 30
# Stop statuses of a page (and of robots.txt, where a 5xx is unreachable too).
BLOCK_STATUSES = (401, 403, 429)

CHALLENGE = re.compile(
    r"just a moment|captcha|are you human|verify you are|access denied|request unsuccessful"
    r"|enable javascript and cookies|incapsula|attention required|cf-chl|checking your browser"
    r"|pardon our interruption|bot detection"
    # Firewall pages that answer 200 (F5 and similar; a government site, 9 Dec 2026).
    r"|request rejected|the requested url was rejected",
    re.IGNORECASE,
)

# A block page that says programs are not allowed is an express ban: no retry.
EXPRESS_BAN = re.compile(
    r"programmi non (?:sono )?ammessi|accesso automatico (?:non (?:è )?consentito|vietato)"
    r"|automated (?:access|requests?|queries) (?:is |are )?(?:not (?:permitted|allowed)|prohibited)"
    r"|bots? (?:are |is )?not (?:permitted|allowed)|scraping is (?:not permitted|prohibited)",
    re.IGNORECASE,
)

_META_TAG = re.compile(r"<meta\b[^>]*>", re.IGNORECASE)
_META_ATTR = re.compile(r"""([a-z-]+)\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s>]+))""", re.IGNORECASE)
_NOAI = re.compile(r"\bnoai\b", re.IGNORECASE)


def page_reserves_mining(headers: dict[str, str], html: str) -> bool:
    """Express reservation in a page: `tdm-reservation: 1` or «noai» (header or meta).

    Meta attributes are read in any order, anywhere in the page's first 200 kB.
    """
    if headers.get("tdm-reservation", "").strip() == "1":
        return True
    if _NOAI.search(headers.get("x-robots-tag", "")):
        return True
    for tag in _META_TAG.findall(html):
        attrs = {m[0].lower(): (m[1] or m[2] or m[3]) for m in _META_ATTR.findall(tag)}
        name = attrs.get("name", "").strip().lower()
        content = attrs.get("content", "")
        if name == "tdm-reservation" and content.strip() == "1":
            return True
        if (name == "robots" or name.endswith("bot")) and _NOAI.search(content):
            return True
    return False


def tdmrep_reserves(text: str, path: str) -> bool:
    """True if this `/.well-known/tdmrep.json` reserves text and data mining for the path."""
    try:
        rules = json.loads(text)
    except ValueError:
        return False
    for rule in rules if isinstance(rules, list) else [rules]:
        if not isinstance(rule, dict) or str(rule.get("tdm-reservation", "0")).strip() != "1":
            continue
        location = str(rule.get("location", "/*")) or "/*"
        if re.match("^" + re.escape(location).replace(r"\*", ".*"), path):
            return True
    return False


@dataclass
class RobotsInfo:
    allowed_parser: Robots9309
    crawl_delay: float = 0.0
    ai_train_no: bool = False
    ai_input_no: bool = False
    signal_line: str = ""
    present: bool = True


@dataclass
class RobotsReading:
    """What the answer to a request for robots.txt means. `ok` is the only one that lets a
    page be read; `info` is filled only then."""

    kind: Literal["ok", "blocked", "unreachable", "challenge", "ambiguous"]
    info: RobotsInfo | None = None
    reason: str = ""


def product_token(user_agent: str) -> str:
    """`QuokkaImport/1.0 (+...)` -> `quokkaimport` (RFC 9309 §2.2.1)."""
    return re.split(r"[/\s]", user_agent.strip(), maxsplit=1)[0].lower()


def signal_refusal(signals: Iterable[str], keys: tuple[str, ...]) -> str | None:
    """The first `Content-Signal` that says «no» to one of `keys`, as `key=no`."""
    for signal in signals:
        for part in signal.split(","):
            key, _, value = part.strip().lower().partition("=")
            if key.strip() in keys and value.strip() == "no":
                return f"{key.strip()}=no"
    return None


def read_robots(
    status: int,
    text: str,
    *,
    exact_token: bool = False,
    block_statuses: Iterable[int] = BLOCK_STATUSES,
    follows_redirects: bool = False,
) -> RobotsReading:
    """`block_statuses`: the answers that stop the site. `follows_redirects`: the caller
    follows them itself, so a 3xx that is still there is a file that could not be read."""
    if status in block_statuses:
        return RobotsReading("blocked", reason=f"robots.txt {status}")
    if status >= 500 and CHALLENGE.search(text[:3000]):
        return RobotsReading("challenge", reason="robots.txt: pagina di blocco o di verifica")
    if status >= 500 or status < 200 or (follows_redirects and 300 <= status < 400):
        return RobotsReading("unreachable", reason=f"robots.txt {status}")
    is_file = 200 <= status < 300 and not re.search(r"<html|<!doctype", text[:300], re.IGNORECASE)
    # A block page served in place of robots.txt is a block, never «no robots.txt»
    # (a government site, 9 Dec 2026). A real file names its robots, so a line such as
    # «Disallow: /captcha» does not trip it.
    names_robots = re.search(r"(?im)^\s*user-agent\s*:", text)
    if 200 <= status < 300 and not names_robots and CHALLENGE.search(text[:3000]):
        return RobotsReading("challenge", reason="robots.txt: pagina di blocco o di verifica")
    parser = Robots9309(text if is_file else "", exact_token=exact_token)
    info = RobotsInfo(parser)
    if is_file:
        if parser.ambiguous:  # file ambiguo o illeggibile: stop (doc 20 §23.1)
            return RobotsReading("ambiguous", reason=parser.reason)
        delays = re.findall(r"(?im)^\s*crawl-delay:\s*(\d+(?:\.\d+)?)", text)
        info.crawl_delay = float(delays[0]) if delays else 0.0
        signals = re.findall(r"(?im)^\s*content-signal:\s*(.+)$", text)
        info.signal_line = signals[0].strip() if signals else ""
        info.ai_train_no = bool(re.search(r"ai-train\s*=\s*no", " ".join(signals), re.I))
        info.ai_input_no = bool(re.search(r"ai-input\s*=\s*no", " ".join(signals), re.I))
    else:  # nessun robots.txt (404 e simili): nessun divieto dichiarato
        info.present = False
    return RobotsReading("ok", info=info)
