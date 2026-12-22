"""The radar importers' request log, host turns and stopped hosts
(scripts/radar/request_log.py; CLAUDE.md "Richieste a siti esterni")."""

from __future__ import annotations

import dataclasses
import importlib
import json
import sys
from pathlib import Path
from typing import Any

import pytest

ROOT = Path(__file__).resolve().parents[2]


def _load(name: str) -> Any:
    scripts = str(ROOT / "scripts" / "radar")
    if scripts not in sys.path:
        sys.path.insert(0, scripts)
    return importlib.import_module(name)


def test_log_lines_hold_only_time_name_address_and_outcome(tmp_path: Path) -> None:
    log = _load("request_log")
    path = tmp_path / "radar" / "requests.log"
    log.log_request(
        path,
        user_agent="QuokkaImport/1.0 (+https://quokkapet.net; import periodico)",
        url="https://mirror.example.org/api/interpreter",
        outcome=200,
        started="2026-11-26T10:00:00+00:00",
    )
    log.log_request(
        path,
        user_agent="QuokkaImport/1.0 (+https://quokkapet.net; import periodico)",
        url="https://bucket.example.com/?list-type=2&prefix=release/x/&token=abc#frag",
        outcome="GET 200",
        count=3,
    )
    first, second = (json.loads(line) for line in path.read_text("utf-8").splitlines())
    assert first == {
        "quando": "2026-11-26T10:00:00+00:00",
        "nome": "QuokkaImport/1.0",
        "indirizzo": "https://mirror.example.org/api/interpreter",
        "esito": 200,
    }
    # Query strings are dropped, except the folder of a bucket listing.
    assert second["indirizzo"] == "https://bucket.example.com/?prefix=release/x/"
    assert second["richieste"] == 3
    assert second["quando"].endswith("+00:00")
    assert second["nome"].startswith("Quokka")


def test_host_turns_keep_thirty_seconds_plus_the_random_wait_even_across_runs(
    tmp_path: Path,
) -> None:
    log = _load("request_log")
    now = [1000.0]
    turns = log.HostTurns(tmp_path, gap_seconds=3, clock=lambda: now[0], jitter=lambda: 7.0)
    assert turns.seconds_to_wait("mirror.example.org") == 0
    turns.record("mirror.example.org")
    now[0] += 4
    # A shorter pause is never accepted: 30 s is the floor, plus this turn's random wait.
    assert turns.seconds_to_wait("mirror.example.org") == pytest.approx(33)
    # Another host only waits for the 5 s between any two requests.
    assert turns.seconds_to_wait("other.example.com") == pytest.approx(1)
    # A new run (new object) reads the last turn from disk.
    again = log.HostTurns(tmp_path, clock=lambda: now[0])
    assert again.seconds_to_wait("mirror.example.org") == pytest.approx(33)


def test_any_two_requests_are_five_seconds_apart_whatever_the_host(tmp_path: Path) -> None:
    log = _load("request_log")
    now = [0.0]
    turns = log.HostTurns(tmp_path, clock=lambda: now[0], jitter=lambda: 0.0)
    turns.record("first.example.org")
    assert turns.seconds_to_wait("second.example.com") == pytest.approx(5)
    now[0] += 5
    assert turns.seconds_to_wait("second.example.com") == 0
    assert turns.seconds_to_wait("first.example.org") == pytest.approx(25)


def test_the_random_wait_stays_within_fifteen_seconds(tmp_path: Path) -> None:
    log = _load("request_log")
    turns = log.HostTurns(tmp_path, clock=lambda: 0.0)
    turns.record("mirror.example.org")
    assert 30 <= turns.seconds_to_wait("mirror.example.org") <= 45


def test_a_stopped_host_stays_stopped(tmp_path: Path) -> None:
    log = _load("request_log")
    turns = log.HostTurns(tmp_path)
    assert turns.stopped_reason("mirror.example.org") is None
    turns.stop("mirror.example.org", "HTTP 429")
    reason = log.HostTurns(tmp_path).stopped_reason("mirror.example.org")
    assert reason is not None and reason.endswith("HTTP 429")


@pytest.mark.parametrize("host", ["overpass-api.de", "z.overpass-api.de"])
def test_overpass_api_de_is_stopped_for_good(host: str, tmp_path: Path) -> None:
    log = _load("request_log")
    reason = log.HostTurns(tmp_path).stopped_reason(host)
    assert reason is not None and "robots.txt" in reason


def test_the_scripts_refuse_production_without_the_flag(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    common = _load("common")
    production = f"https://{common.PRODUCTION_SUPABASE_REF}.supabase.co"
    with pytest.raises(SystemExit, match="produzione"):
        common.check_production_target(production, allow_production=False)
    common.check_production_target(production, allow_production=True)
    common.check_production_target("https://twinproject.supabase.co", allow_production=False)
    # build_client stops before creating any client.
    monkeypatch.setattr(common, "_load_dotenv", lambda: None)
    monkeypatch.setenv("SUPABASE_URL", production.upper())
    monkeypatch.setenv("SUPABASE_SERVICE_ROLE_KEY", "test-only-not-a-key")
    with pytest.raises(SystemExit, match="produzione"):
        common.build_client()


class _Answer:
    def __init__(self, status: int, body: bytes) -> None:
        self.status = status
        self._body = body

    def read(self) -> bytes:
        return self._body

    def __enter__(self) -> _Answer:
        return self

    def __exit__(self, *_: object) -> None:
        return None


def _open_gate(tmp_path: Path) -> Any:
    """A robots.txt with no rules, without the network."""
    gate = _load("robots_gate")
    return gate.RobotsGate(
        tmp_path, "QuokkaImport/1.0", fetch=lambda _url: (404, ""), sleep=lambda _s: None
    )


def _dataset(municipal: Any) -> Any:
    csv_dataset = next(d for d in municipal.MUNICIPAL_DATASETS if d.file_format == "csv")
    return dataclasses.replace(csv_dataset, download_url="https://open.example.org/parks.csv")


def test_municipal_dog_parks_log_each_request_and_wait_their_turn(
    tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    script = _load("import_municipal_dog_parks")
    slept: list[float] = []
    monkeypatch.setattr(script.time, "sleep", slept.append)
    monkeypatch.setattr(script, "urlopen", lambda *_a, **_k: _Answer(200, b"a,b\n1,2\n"))
    dataset = _dataset(script)

    gate = _open_gate(tmp_path)
    script.download(dataset, tmp_path, gate)
    script.download(dataset, tmp_path, gate)

    # robots.txt came first (its own turn), then each file waited at least 30 s.
    assert slept[0] >= 29
    assert slept[1] >= 29
    lines = (tmp_path / "requests.log").read_text(encoding="utf-8").splitlines()
    assert len(lines) == 2
    entry = json.loads(lines[0])
    assert entry["nome"].startswith("Quokka")
    assert entry["indirizzo"] == "https://open.example.org/parks.csv"


def test_municipal_dog_parks_stop_the_host_on_429(
    tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    script = _load("import_municipal_dog_parks")
    monkeypatch.setattr(script.time, "sleep", lambda _s: None)

    def refuse(*_a: object, **_k: object) -> _Answer:
        raise script.HTTPError("https://open.example.org/parks.csv", 429, "Too Many", {}, None)  # type: ignore[arg-type]

    monkeypatch.setattr(script, "urlopen", refuse)
    with pytest.raises(script.HostStoppedError):
        script.download(_dataset(script), tmp_path, _open_gate(tmp_path))
    # Never asked again: the next run stops before any request.
    with pytest.raises(script.HostStoppedError):
        script.download(_dataset(script), tmp_path, _open_gate(tmp_path))
    assert len((tmp_path / "requests.log").read_text(encoding="utf-8").splitlines()) == 1


def test_hosts_paused_in_the_repository_are_refused_without_the_local_file(
    tmp_path: Path,
) -> None:
    log = _load("request_log")
    turns = log.HostTurns(tmp_path / "empty")  # as on GitHub: no .local/
    reason = turns.stopped_reason("dati.comune.milano.it")
    assert reason is not None and reason.startswith("fermato:") and "22/01/2027" in reason
    assert "nessuna richiesta finché la riga non viene tolta" in reason  # never lifts by itself
    assert turns.stopped_reason("www.garanteprivacy.it") is not None
    assert turns.stopped_reason("risorse.comune.torino.it") is None
