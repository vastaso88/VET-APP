"""The second request of a manual retry (Garante only) and the script that sends the two:
fake opener and fake clock, no request leaves."""

from __future__ import annotations

import io
import json
import urllib.error
from datetime import UTC, datetime
from email.message import Message
from pathlib import Path
from typing import Any

import pytest

from packages.shared.config import external_hosts
from scripts.requests import riprova, turno

HOST = "www.garanteprivacy.it"
ROBOTS = f"https://{HOST}/robots.txt"
TERMS = f"https://{HOST}/it/home/footer/regole-del-sito"
MILAN = "dati.comune.milano.it"
START = datetime(2027, 1, 25, 8, 0, tzinfo=UTC)
SECRET = "testo riservato della pagina"


class Clock:
    def __init__(self) -> None:
        self.now = START.timestamp()
        self.slept: list[float] = []

    def time(self) -> float:
        return self.now

    def sleep(self, seconds: float) -> None:
        self.slept.append(seconds)
        self.now += seconds


class _Response(io.BytesIO):
    def __init__(self, status: int, body: str) -> None:
        super().__init__(body.encode())
        self.fp = self
        self.status = status
        self.headers = Message()
        self.headers["Content-Type"] = "text/html"

    def getcode(self) -> int:
        return self.status


class Site:
    def __init__(self, **answers: tuple[int, str]) -> None:
        self.robots = answers.get("robots", (200, "User-agent: *\nDisallow: /c/portal/\n"))
        self.page = answers.get("page", (200, f"<p>{SECRET}</p>"))
        self.asked: list[tuple[str, str]] = []

    def open(self, request: Any, timeout: float) -> Any:
        assert timeout > 0
        self.asked.append((request.full_url, request.get_header("User-agent")))
        status, body = self.robots if request.full_url.endswith("robots.txt") else self.page
        if status >= 300:
            raise urllib.error.HTTPError(
                request.full_url, status, "x", Message(), io.BytesIO(body.encode())
            )
        return _Response(status, body)


def _turns(folder: Path) -> tuple[turno.Turns, Clock]:
    clock = Clock()
    return turno.Turns(folder, clock=clock.time, sleep=clock.sleep, jitter=lambda: 9.0), clock


def _register(folder: Path) -> list[dict[str, Any]]:
    path = folder / "registro.jsonl"
    return [json.loads(row) for row in path.read_text("utf-8").splitlines()]


def _first(turns: turno.Turns, site: Site) -> int:
    return riprova.main(["--host", HOST], turns, site)


def _second(turns: turno.Turns, site: Site, url: str = TERMS) -> int:
    return riprova.main(["--host", HOST, "--seguito", url], turns, site)


def test_the_two_steps_in_order_with_the_turn_the_register_and_no_text(
    tmp_path: Path, capsys: pytest.CaptureFixture[str]
) -> None:
    turns, clock = _turns(tmp_path)
    site = Site()
    assert _first(turns, site) == 0
    assert _second(turns, site) == 0
    assert site.asked == [(ROBOTS, "QuokkaNormativa/0.1"), (TERMS, "QuokkaNormativa/0.1")]
    assert clock.slept == [39]  # 30 s plus the random wait to the same site
    rows = _register(tmp_path)
    assert [row["nota"] for row in rows] == [
        "riprova manuale",
        "riprova manuale: esito",
        "riprova manuale: seguito",
        "riprova manuale: esito",
    ]
    assert {row["host"] for row in rows} == {"garanteprivacy.it"}
    assert rows[-1]["intestazione"] == "QuokkaNormativa/0.1" and rows[-1]["codice"] == 200
    out = capsys.readouterr().out
    assert "Codice di risposta: 200" in out and "Tipo di contenuto: text/html" in out
    assert "Pagina di verifica: no" in out and SECRET not in out
    for kept in tmp_path.iterdir():
        if kept.is_file() and kept.name != "turno.lock":
            assert SECRET not in kept.read_text("utf-8")
    # the retry was one: neither step can be taken again
    assert _first(turns, site) == 2 and _second(turns, site) == 2
    assert len(site.asked) == 2


def test_without_the_first_step_there_is_no_follow_up(tmp_path: Path) -> None:
    turns, _ = _turns(tmp_path)
    site = Site()
    assert _second(turns, site) == 2 and site.asked == []
    with pytest.raises(turno.HostRefusedError, match="prima va fatto il primo passo"):
        turns.manual_follow_up(TERMS)
    # booked but never sent: no answer recorded, so no follow-up either
    turns.manual_retry(HOST)
    with pytest.raises(turno.HostRefusedError, match="non risulta riuscito"):
        turns.manual_follow_up(TERMS)


@pytest.mark.parametrize(
    ("seconds", "allowed"), [(15 * 60 - 1, True), (15 * 60 + 1, False), (3600, False)]
)
def test_the_follow_up_has_fifteen_minutes(tmp_path: Path, seconds: int, allowed: bool) -> None:
    turns, clock = _turns(tmp_path)
    site = Site()
    _first(turns, site)
    clock.now = START.timestamp() + seconds
    assert _second(turns, site) == (0 if allowed else 2)
    assert len(site.asked) == (2 if allowed else 1)


def test_milan_is_robots_only_with_the_importers_own_header(
    tmp_path: Path, capsys: pytest.CaptureFixture[str]
) -> None:
    header = riprova.header_of(MILAN)  # this puts scripts/radar on the path
    import import_municipal_dog_parks as importer  # type: ignore[import-not-found]

    assert header == importer.USER_AGENT
    turns, _ = _turns(tmp_path)
    site = Site()
    assert riprova.main(["--host", MILAN], turns, site) == 0
    assert site.asked == [(f"https://{MILAN}/robots.txt", importer.USER_AGENT)]
    assert importer.USER_AGENT.startswith("QuokkaImport/1.0 (+https://quokkapet.net")
    second = ["--host", MILAN, "--seguito", f"https://{MILAN}/explore/"]
    assert riprova.main(second, turns, site) == 2 and len(site.asked) == 1
    assert "solo robots.txt" in capsys.readouterr().err


def test_a_forbidden_host_or_path_gets_neither_step(
    tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    turns, _ = _turns(tmp_path)
    site = Site()
    monkeypatch.setitem(external_hosts.FORBIDDEN_HOSTS, "garanteprivacy.it", "vietato ora")
    assert _first(turns, site) == 2 and _second(turns, site) == 2
    monkeypatch.delitem(external_hosts.FORBIDDEN_HOSTS, "garanteprivacy.it")
    monkeypatch.setitem(external_hosts.FORBIDDEN_PATHS, HOST, (("/it/",), "percorso vietato"))
    _first(turns, site)
    assert _second(turns, site) == 2
    assert [url for url, _ in site.asked] == [ROBOTS]


def test_a_page_that_robots_txt_forbids_is_not_asked(tmp_path: Path) -> None:
    turns, _ = _turns(tmp_path)
    site = Site(robots=(200, "User-agent: *\nDisallow: /it/home/\n"))
    _first(turns, site)
    assert _second(turns, site) == 2 and len(site.asked) == 1


@pytest.mark.parametrize(
    "robots",
    [(403, "no"), (429, "no"), (200, "<html>Just a moment...</html>"), (404, ""), (301, "")],
)
def test_a_first_step_that_did_not_answer_200_closes_the_retry(
    tmp_path: Path, robots: tuple[int, str]
) -> None:
    turns, _ = _turns(tmp_path)
    site = Site(robots=robots)
    assert _first(turns, site) != 0
    assert _second(turns, site) == 2 and len(site.asked) == 1


@pytest.mark.parametrize(
    ("page", "code", "said"),
    [
        ((403, "Forbidden"), 3, "BLOCCO"),
        ((429, "slow down"), 3, "BLOCCO"),
        ((200, "<title>Attention Required</title>"), 3, "BLOCCO"),
        ((404, "not found"), 1, "404 non è un blocco"),
    ],
)
def test_the_answer_to_the_page_is_said_clearly(
    tmp_path: Path,
    capsys: pytest.CaptureFixture[str],
    page: tuple[int, str],
    code: int,
    said: str,
) -> None:
    turns, _ = _turns(tmp_path)
    site = Site(page=page)
    _first(turns, site)
    assert _second(turns, site) == code
    assert said in capsys.readouterr().out


def test_a_word_in_a_script_is_not_a_verification_page(tmp_path: Path) -> None:
    turns, _ = _turns(tmp_path)
    site = Site(page=(200, "<script>var captcha=1</script><p>Regole del sito</p>"))
    _first(turns, site)
    assert _second(turns, site) == 0


def test_the_command_of_the_turn_takes_the_same_follow_up(tmp_path: Path) -> None:
    turns, _ = _turns(tmp_path)
    command = ["--host", HOST, "--riprova-manuale", "--seguito", TERMS]
    assert turno.main(command, turns) == 2
    _first(turns, Site())
    assert turno.main(command, turns) == 0
    assert turno.main(command, turns) == 2
    with pytest.raises(SystemExit):
        turno.main(["--host", HOST, "--seguito", TERMS], turns)
    with pytest.raises(SystemExit):
        turno.main(["--host", "example.org", "--riprova-manuale", "--seguito", TERMS], turns)


def test_the_script_does_not_follow_redirects() -> None:
    assert riprova._NoRedirect().redirect_request() is None  # type: ignore[func-returns-value]


def test_only_the_garante_has_a_follow_up() -> None:
    assert [h for h, plan in external_hosts.MANUAL_RETRY.items() if plan.follow_up_allowed] == [
        "garanteprivacy.it"
    ]
