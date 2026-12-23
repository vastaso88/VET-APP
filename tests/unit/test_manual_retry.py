"""The one retry by hand of a paused host (`--riprova-manuale`): only paused hosts, only
from their day, once, in the register, inside the shared turn. No request is made."""

from __future__ import annotations

import itertools
import json
from datetime import UTC, datetime
from pathlib import Path

import pytest

from packages.shared.config import external_hosts
from packages.shared.config.external_hosts import MANUAL_RETRY, PAUSED_HOSTS
from scripts.requests import turno


class Clock:
    def __init__(self, when: datetime) -> None:
        self.now = when.timestamp()
        self.slept: list[float] = []

    def time(self) -> float:
        return self.now

    def sleep(self, seconds: float) -> None:
        self.slept.append(seconds)
        self.now += seconds


def _turns(folder: Path, day: datetime) -> tuple[turno.Turns, Clock]:
    clock = Clock(day)
    return turno.Turns(folder, clock=clock.time, sleep=clock.sleep, jitter=lambda: 0.0), clock


def _register(folder: Path) -> list[dict[str, str]]:
    path = folder / "registro.jsonl"
    return [json.loads(row) for row in path.read_text("utf-8").splitlines()]


CASES = [
    ("www.garanteprivacy.it", "www.garanteprivacy.it", datetime(2027, 1, 23, tzinfo=UTC)),
    ("dati.comune.milano.it", "dati.comune.milano.it", datetime(2027, 1, 22, tzinfo=UTC)),
]


@pytest.mark.parametrize(("host", "entry", "first_day"), CASES)
def test_refused_before_the_day_then_once_and_written_in_the_register(
    host: str, entry: str, first_day: datetime, tmp_path: Path
) -> None:
    early, _ = _turns(tmp_path, datetime.fromtimestamp(first_day.timestamp() - 1, UTC))
    with pytest.raises(turno.HostRefusedError, match=f"dal {first_day:%d/%m/%Y}"):
        early.manual_retry(host)
    assert not (tmp_path / "registro.jsonl").exists()

    turns, _ = _turns(tmp_path, first_day)
    name, waited = turns.manual_retry(host)
    assert name == MANUAL_RETRY[entry][1] and name.startswith("Quokka") and waited == 0
    [row] = _register(tmp_path)
    assert row == {
        "data": first_day.isoformat(timespec="seconds"),
        "nome": name,
        "host": entry,
        "nota": "riprova manuale",
    }
    with pytest.raises(turno.HostRefusedError, match="già stata fatta"):
        turns.manual_retry(host)
    # the line stays: an ordinary turn is still refused
    assert external_hosts.paused_entry(entry) in PAUSED_HOSTS
    with pytest.raises(turno.HostRefusedError):
        turns.reserve(host)
    # and the memory of the retry holds even if one of the two files is lost
    (tmp_path / "turno.json").unlink()
    with pytest.raises(turno.HostRefusedError, match="già stata fatta"):
        turns.manual_retry(host)


def test_the_retry_keeps_the_shared_turn(tmp_path: Path) -> None:
    turns, clock = _turns(tmp_path, datetime(2027, 2, 1, tzinfo=UTC))
    turns.reserve("other.example.org")
    _, waited = turns.manual_retry("www.garanteprivacy.it")
    assert waited == 5 and clock.slept == [5]
    turns.done("www.garanteprivacy.it")
    assert turns.seconds_to_wait("www.garanteprivacy.it") == 30


@pytest.mark.parametrize("host", ["overpass-api.de", "www.crufts.org.uk"])
def test_a_forbidden_host_is_always_refused(
    host: str, tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    # even if someone also listed it among the paused ones, with a retry day
    name = host.removeprefix("www.")
    monkeypatch.setitem(external_hosts.PAUSED_HOSTS, name, ("x", None))
    monkeypatch.setitem(external_hosts.MANUAL_RETRY, name, (datetime(2026, 1, 1).date(), "Quokka"))
    turns, _ = _turns(tmp_path, datetime(2030, 1, 1, tzinfo=UTC))
    with pytest.raises(turno.HostRefusedError, match="fuori per sempre"):
        turns.manual_retry(host)


def test_a_host_that_is_not_paused_is_refused_with_an_explanation(
    tmp_path: Path, capsys: pytest.CaptureFixture[str]
) -> None:
    turns, _ = _turns(tmp_path, datetime(2027, 2, 1, tzinfo=UTC))
    assert turno.main(["--host", "www.example.org", "--riprova-manuale"], turns) == 2
    error = capsys.readouterr().err
    assert "non è fermo" in error and "senza --riprova-manuale" in error


def test_the_command_says_which_name_to_use(
    tmp_path: Path, capsys: pytest.CaptureFixture[str]
) -> None:
    turns, _ = _turns(tmp_path, datetime(2027, 1, 23, 9, tzinfo=UTC))
    command = ["--host", "www.garanteprivacy.it", "--riprova-manuale"]
    assert turno.main(command, turns) == 0
    assert "QuokkaNormativa/0.1" in capsys.readouterr().out
    assert turno.main(command, turns) == 2
    with pytest.raises(SystemExit):
        turno.main([*command, "--fine"], turns)


def test_every_manual_retry_is_of_a_paused_host_that_never_restarts_alone() -> None:
    paused = {host: external_hosts.paused_entry(host) for host in MANUAL_RETRY}
    assert set(paused.values()) == set(PAUSED_HOSTS)
    assert all(PAUSED_HOSTS[str(entry)][1] is None for entry in paused.values())


@pytest.mark.parametrize(
    "typed",
    [
        "garanteprivacy.it",
        "www.dati.comune.milano.it",
        "WWW.garanteprivacy.it",
        "www.garanteprivacy.it.",
        "altro.garanteprivacy.it",
        "https://www.garanteprivacy.it",
    ],
)
def test_another_spelling_is_refused_and_uses_up_nothing(typed: str, tmp_path: Path) -> None:
    turns, _ = _turns(tmp_path, datetime(2027, 2, 1, tzinfo=UTC))
    with pytest.raises(turno.HostRefusedError):
        turns.manual_retry(typed)
    assert not (tmp_path / "registro.jsonl").exists()
    assert not (tmp_path / "turno.json").exists()


def test_a_free_retry_waits_exactly_zero_with_a_clock_that_moves(tmp_path: Path) -> None:
    ticks = itertools.count(datetime(2027, 2, 1, tzinfo=UTC).timestamp(), 0.001)
    turns = turno.Turns(tmp_path, clock=lambda: next(ticks), jitter=lambda: 0.0)
    _, waited = turns.manual_retry("www.garanteprivacy.it")
    assert waited == 0
