"""One turn for every program of this computer that reads external sites (CLAUDE.md: 5 s
between any two requests, 30 s plus a random wait to the same host). No request is made."""

from __future__ import annotations

import json
import os
import subprocess
import sys
import threading
from pathlib import Path

import pytest

from scripts.requests import turno

ROOT = Path(__file__).resolve().parents[2]


class Clock:
    def __init__(self, now: float = 1000.0) -> None:
        self.now = now
        self.slept: list[float] = []

    def time(self) -> float:
        return self.now

    def sleep(self, seconds: float) -> None:
        self.slept.append(seconds)
        self.now += seconds


def _turns(folder: Path, clock: Clock, jitter: float = 0.0) -> turno.Turns:
    return turno.Turns(folder, clock=clock.time, sleep=clock.sleep, jitter=lambda: jitter)


def test_five_seconds_between_any_two_thirty_plus_the_jitter_for_the_same_host(
    tmp_path: Path,
) -> None:
    clock = Clock()
    first, second = _turns(tmp_path, clock, 7.0), _turns(tmp_path, clock)
    assert first.reserve("www.a.example.org") == 0
    assert second.reserve("b.example.org") == 5
    assert second.reserve("https://a.example.org/x") == 37  # «www.x» is «x»
    assert second.reserve("a.example.org", min_gap=60) == 37 + 60  # Crawl-delay


def test_the_pauses_count_from_the_end_of_the_request(tmp_path: Path) -> None:
    clock = Clock()
    turns = _turns(tmp_path, clock)
    turns.reserve("a.example.org")
    clock.now += 100  # a long download
    turns.done("a.example.org")
    assert turns.seconds_to_wait("a.example.org") == 30
    assert turns.seconds_to_wait("b.example.org") == 5


def test_threads_starting_together_each_get_their_own_slot(tmp_path: Path) -> None:
    clock = Clock()
    waits: list[float] = []
    threads = [
        threading.Thread(
            target=lambda i=i: waits.append(_turns(tmp_path, clock).reserve(f"h{i}.example.org"))
        )
        for i in range(8)
    ]
    for thread in threads:
        thread.start()
    for thread in threads:
        thread.join()
    assert sorted(waits) == [5.0 * i for i in range(8)]


def _python(code: str, folder: Path) -> subprocess.Popen[str]:
    return subprocess.Popen(
        [sys.executable, "-c", code],
        cwd=ROOT,
        env={**os.environ, "QUOKKA_TURN_DIR": str(folder), "PYTHONDONTWRITEBYTECODE": "1"},
        stdout=subprocess.PIPE,
        text=True,
    )


def test_processes_starting_together_respect_both_pauses(tmp_path: Path) -> None:
    code = (
        "from scripts.requests.turno import Turns\n"
        "t = Turns(clock=lambda: 1000.0, jitter=lambda: 0.0)\n"
        "print(t.reserve('same.example.org'))\n"
    )
    processes = [_python(code, tmp_path) for _ in range(4)]
    waits = sorted(float(p.communicate(timeout=60)[0]) for p in processes)
    assert waits == [0.0, 30.0, 60.0, 90.0]
    other = _python(code.replace("same.", "other."), tmp_path)
    assert float(other.communicate(timeout=60)[0]) == 95.0  # 5 s after the last one


def test_a_program_that_dies_holding_the_lock_does_not_block_the_others(tmp_path: Path) -> None:
    code = (
        "import os\n"
        "from scripts.requests.turno import Turns\n"
        "with Turns()._locked():\n"
        "    os._exit(1)\n"
    )
    dead = _python(code, tmp_path)
    dead.communicate(timeout=60)
    assert dead.returncode == 1 and (tmp_path / "turno.lock").exists()
    assert _turns(tmp_path, Clock()).reserve("a.example.org") == 0


def test_a_turn_that_cannot_be_taken_means_no_request(tmp_path: Path) -> None:
    holder = _turns(tmp_path, Clock())
    waiter = _turns(tmp_path, Clock())
    waiter.lock_wait = 0.1
    with holder._locked(), pytest.raises(turno.TurnBusyError):
        waiter.reserve("a.example.org")
    assert turno.main(["--host", "a.example.org"], waiter) == 0


def test_the_command_waits_records_and_exits(
    tmp_path: Path, capsys: pytest.CaptureFixture[str]
) -> None:
    clock = Clock()
    turns = _turns(tmp_path, clock)
    assert turno.main(["--host", "https://www.a.example.org/page"], turns) == 0
    assert turno.main(["--host", "a.example.org"], turns) == 0
    assert clock.slept == [30]
    assert turno.main(["--host", "a.example.org", "--fine"], turns) == 0
    state = json.loads((tmp_path / "turno.json").read_text("utf-8"))
    assert set(state) == {"*", "a.example.org"}
    assert "tocca a te" in capsys.readouterr().out


def test_the_command_runs_as_a_module(tmp_path: Path) -> None:
    result = subprocess.run(
        [sys.executable, "-m", "scripts.requests.turno", "--host", "a.example.org"],
        cwd=ROOT,
        env={**os.environ, "QUOKKA_TURN_DIR": str(tmp_path), "PYTHONDONTWRITEBYTECODE": "1"},
        capture_output=True,
        text=True,
        timeout=60,
        check=False,
    )
    assert result.returncode == 0, result.stderr
    assert (tmp_path / "turno.json").exists()


def test_a_working_copy_uses_the_turn_of_the_main_checkout(tmp_path: Path) -> None:
    main, copy = tmp_path / "main", tmp_path / "copy"
    (main / ".git" / "worktrees" / "copy").mkdir(parents=True)
    copy.mkdir()
    (copy / ".git").write_text(f"gitdir: {main / '.git' / 'worktrees' / 'copy'}\n", "utf-8")
    assert turno.main_checkout(copy) == main == turno.main_checkout(main)


def test_the_radar_programs_and_cercafonti_share_it(tmp_path: Path) -> None:
    sys.path.insert(0, str(ROOT / "scripts" / "radar"))
    from request_log import HostTurns  # type: ignore[import-not-found]

    from scripts.sources.fetcher import Fetcher

    clock = Clock()
    radar = HostTurns(tmp_path / "radar", clock=clock.time, jitter=lambda: 0.0)
    assert radar.reserve("a.example.org") == 0
    cercafonti = Fetcher(tmp_path / "cercafonti", clock=clock.time, sleep=clock.sleep)
    cercafonti._pause("a.example.org", 0.0)
    assert clock.slept == [30]
    assert radar.reserve("b.example.org") == 5


def test_the_radar_programs_leave_the_paused_hosts_alone(tmp_path: Path) -> None:
    sys.path.insert(0, str(ROOT / "scripts" / "radar"))
    from request_log import HostTurns

    reason = HostTurns(tmp_path).stopped_reason("www.garanteprivacy.it")
    assert reason is not None and reason.startswith("fermato:")


class Ticking:
    """A clock that moves at every reading, as a real one does."""

    def __init__(self) -> None:
        self.now = 1000.0

    def __call__(self) -> float:
        self.now += 0.001
        return self.now


def test_a_free_turn_means_no_wait_even_with_a_clock_that_moves(tmp_path: Path) -> None:
    turns = turno.Turns(tmp_path, clock=Ticking(), jitter=lambda: 0.0)
    assert turns.seconds_to_wait("a.example.org") == 0
    assert turns.reserve("a.example.org") == 0
