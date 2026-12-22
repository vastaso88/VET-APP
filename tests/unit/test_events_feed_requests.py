"""The iCal importer follows the same rules as the radar importers: robots.txt
first, pauses, a log line per request, stop on 403/429 (CLAUDE.md)."""

from __future__ import annotations

import importlib
import json
import sys
from pathlib import Path
from typing import Any

import pytest

ROOT = Path(__file__).resolve().parents[2]


def _load(name: str, folder: str) -> Any:
    path = str(ROOT / "scripts" / folder)
    if path not in sys.path:
        sys.path.insert(0, path)
    return importlib.import_module(name)


class _Answer:
    status = 200

    def read(self, _size: int = -1) -> bytes:
        return b"BEGIN:VCALENDAR\r\nEND:VCALENDAR\r\n"

    def __enter__(self) -> _Answer:
        return self

    def __exit__(self, *_: object) -> None:
        return None


def _gate(tmp_path: Path, status: int, text: str = "") -> Any:
    robots = _load("robots_gate", "radar")
    return robots.RobotsGate(
        tmp_path, "QuokkaEvents/1.0", fetch=lambda _u: (status, text), sleep=lambda _s: None
    )


def test_a_feed_is_read_after_robots_with_pauses_and_a_log_line(
    tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    feeds = _load("import_feeds", "events")
    slept: list[float] = []
    monkeypatch.setattr(feeds.time, "sleep", slept.append)
    monkeypatch.setattr(feeds.urllib.request, "urlopen", lambda *_a, **_k: _Answer())

    text = feeds.fetch(
        "https://calendar.example.org/events.ics", local_dir=tmp_path, gate=_gate(tmp_path, 404)
    )

    assert text.startswith("BEGIN:VCALENDAR")
    assert slept and slept[0] >= 29  # robots.txt took the host's first turn
    entry = json.loads((tmp_path / "requests.log").read_text(encoding="utf-8").splitlines()[0])
    assert entry["nome"].startswith("Quokka")
    assert entry["esito"] == 200


def test_a_feed_forbidden_by_robots_is_never_asked(
    tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    feeds = _load("import_feeds", "events")
    asked: list[object] = []
    monkeypatch.setattr(feeds.urllib.request, "urlopen", lambda *a, **_k: asked.append(a))
    gate = _gate(tmp_path, 200, "User-agent: *\nDisallow: /events\n")

    with pytest.raises(feeds.RobotsRefusedError):
        feeds.fetch("https://calendar.example.org/events.ics", local_dir=tmp_path, gate=gate)
    assert asked == []


def test_a_stopped_or_refused_source_makes_the_job_fail() -> None:
    feeds = _load("import_feeds", "events")
    assert feeds._exit_code(0, 1, 3) == 4
    assert feeds._exit_code(3, 0, 3) == 1
    assert feeds._exit_code(1, 0, 3) == 0
