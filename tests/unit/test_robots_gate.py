"""The importers read robots.txt themselves before any address of a host
(CLAUDE.md, "Richieste a siti esterni", "Ordine"), per RFC 9309."""

from __future__ import annotations

import importlib
import sys
from pathlib import Path
from typing import Any

import pytest

ROOT = Path(__file__).resolve().parents[2]

# The robots.txt of opendata.comune.bologna.it as read on 22/12/2026 (shortened).
BOLOGNA = """
User-agent: Twitterbot
Disallow:

User-agent: *
Disallow: /login
Disallow: /explore/dataset/*/download
Disallow: /api/

User-agent: Googlebot
Disallow: /api/v2/*/exports/
"""


def _gate_module() -> Any:
    scripts = str(ROOT / "scripts" / "radar")
    if scripts not in sys.path:
        sys.path.insert(0, scripts)
    return importlib.import_module("robots_gate")


def _gate(tmp_path: Path, status: int, text: str = "") -> tuple[Any, list[str]]:
    module = _gate_module()
    asked: list[str] = []

    def fetch(url: str) -> tuple[int, str]:
        asked.append(url)
        return status, text

    gate = module.RobotsGate(tmp_path, "QuokkaImport/1.0 (+x)", fetch=fetch, sleep=lambda _s: None)
    return gate, asked


def test_the_address_used_in_october_for_bologna_would_have_been_refused(
    tmp_path: Path,
) -> None:
    # The real host is in FORBIDDEN_HOSTS now; the same robots.txt on an example host.
    module = _gate_module()
    gate, asked = _gate(tmp_path, 200, BOLOGNA)
    with pytest.raises(module.RobotsRefusedError):
        gate.check(
            "https://opendata.example.org/api/explore/v2.1/catalog/datasets/"
            "sgambatura_cani/exports/json"
        )
    gate.check("https://opendata.example.org/explore/dataset/sgambatura_cani/")
    assert asked == ["https://opendata.example.org/robots.txt"]  # once per run


def test_our_own_group_wins_over_star_and_the_longest_rule_wins() -> None:
    module = _gate_module()
    text = """
User-agent: *
Disallow: /

User-agent: QuokkaImport
Disallow: /data/
Allow: /data/open/
"""
    rules = module.parse_robots(text, "quokkaimport")
    assert rules.allows("/news")
    assert not rules.allows("/data/private.csv")
    assert rules.allows("/data/open/parks.csv")
    star = module.parse_robots(text, "otherbot")
    assert not star.allows("/news")


def test_wildcards_and_end_anchor() -> None:
    module = _gate_module()
    rules = module.parse_robots("User-agent: *\nDisallow: /*.csv$\n", "quokkaimport")
    assert not rules.allows("/a/parks.csv")
    assert rules.allows("/a/parks.csv.html")


def test_a_content_signal_reserving_ai_counts_as_a_refusal(tmp_path: Path) -> None:
    module = _gate_module()
    gate, _ = _gate(tmp_path, 200, "User-agent: *\nContent-Signal: search=yes, ai-train=no\n")
    with pytest.raises(module.RobotsRefusedError, match="ai-train"):
        gate.check("https://site.example.org/feed.ics")


def test_missing_robots_means_no_rules_but_a_server_error_means_not_this_run(
    tmp_path: Path,
) -> None:
    module = _gate_module()
    missing, _ = _gate(tmp_path / "a", 404)
    missing.check("https://site.example.org/feed.ics")
    broken, _ = _gate(tmp_path / "b", 503)
    with pytest.raises(module.RobotsRefusedError, match="503"):
        broken.check("https://site.example.org/feed.ics")


@pytest.mark.parametrize("status", [403, 429])
def test_a_blocked_robots_txt_stops_the_host(tmp_path: Path, status: int) -> None:
    module = _gate_module()
    gate, asked = _gate(tmp_path, status)
    with pytest.raises(module.HostStoppedError):
        gate.check("https://site.example.org/feed.ics")
    again, asked_again = _gate(tmp_path, 200)
    with pytest.raises(module.HostStoppedError):
        again.check("https://site.example.org/other.ics")
    assert asked_again == []


def test_product_token() -> None:
    assert _gate_module().product_token("QuokkaEvents/1.0 (public feeds)") == "quokkaevents"


@pytest.mark.parametrize(
    ("status", "text"),
    [
        (200, "<html><title>Just a moment...</title></html>"),
        (503, "<html>checking your browser</html>"),
    ],
)
def test_a_verification_page_as_robots_txt_stops_the_host(
    tmp_path: Path, status: int, text: str
) -> None:
    module = _gate_module()
    gate, _ = _gate(tmp_path, status, text)
    with pytest.raises(module.HostStoppedError):
        gate.check("https://site.example.org/feed.ics")


@pytest.mark.parametrize(("status", "text"), [(301, ""), (0, ""), (200, "Disallow: /x\n")])
def test_an_unreadable_or_ambiguous_robots_txt_means_not_this_run(
    tmp_path: Path, status: int, text: str
) -> None:
    module = _gate_module()
    gate, _ = _gate(tmp_path, status, text)
    with pytest.raises(module.RobotsRefusedError):
        gate.check("https://site.example.org/feed.ics")


def test_a_401_means_no_rules_and_the_gate_uses_the_shared_engine(tmp_path: Path) -> None:
    from packages.infrastructure.web.robots9309 import Robots9309

    gate, _ = _gate(tmp_path, 401)
    gate.check("https://site.example.org/feed.ics")
    assert isinstance(_gate_module().parse_robots("", "quokkaimport").parser, Robots9309)
