"""The script of the manual retry with its real opener against a small server on this
computer (127.0.0.1): every kind of answer, and the network failures. Nothing goes outside."""

from __future__ import annotations

import json
import socket
import ssl
import threading
import time
import urllib.error
import urllib.request
from collections.abc import Iterator
from datetime import UTC, datetime
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from typing import Any

import pytest

from scripts.requests import riprova, turno

HOST = "www.garanteprivacy.it"
TERMS = f"https://{HOST}/it/home/footer/regole-del-sito"
ROBOTS_OK: tuple[int, str, dict[str, str]] = (200, "User-agent: *\nDisallow: /c/portal/\n", {})
START = datetime(2027, 1, 25, 8, 0, tzinfo=UTC)


class Server:
    """Answers by path: (status, body, headers). «slow» does not answer in time."""

    def __init__(self) -> None:
        self.answers: dict[str, tuple[int, str, dict[str, str]]] = {"/robots.txt": ROBOTS_OK}
        self.asked: list[tuple[str, str]] = []
        self.release = threading.Event()
        server = self

        class Handler(BaseHTTPRequestHandler):
            def do_GET(self) -> None:  # noqa: N802
                server.asked.append((self.path, self.headers["User-Agent"]))
                status, body, headers = server.answers.get(self.path, (404, "no", {}))
                if body == "slow":
                    server.release.wait(5)
                    return
                self.send_response(status)
                for key, value in {"Content-Type": "text/html", **headers}.items():
                    self.send_header(key, value)
                self.end_headers()
                self.wfile.write(body.encode())

            def log_message(self, *args: object) -> None:
                return None

        self.httpd = ThreadingHTTPServer(("127.0.0.1", 0), Handler)
        self.base = f"http://127.0.0.1:{self.httpd.server_address[1]}"
        threading.Thread(target=self.httpd.serve_forever, daemon=True).start()

    def address(self, url: str) -> str:
        """What is asked for a registered address: the same path on this computer."""
        return self.base + "/" + url.split("/", 3)[3]


@pytest.fixture
def server() -> Iterator[Server]:
    local = Server()
    yield local
    local.release.set()
    local.httpd.shutdown()
    local.httpd.server_close()


def _turns(folder: Path) -> turno.Turns:
    now = [START.timestamp()]

    def sleep(seconds: float) -> None:
        now[0] += seconds

    return turno.Turns(folder, clock=lambda: now[0], sleep=sleep, jitter=lambda: 0.0)


def _opener() -> Any:
    """The script's own, without the proxies of the machine."""
    return urllib.request.build_opener(urllib.request.ProxyHandler({}), riprova._NoRedirect)


def _run(turns: turno.Turns, server: Server, *argv: str, opener: Any = None) -> int:
    return riprova.main(list(argv), turns, opener or _opener(), server.address)


def _first(turns: turno.Turns, server: Server, opener: Any = None) -> int:
    return _run(turns, server, "--host", HOST, opener=opener)


def _second(turns: turno.Turns, server: Server) -> int:
    return _run(turns, server, "--host", HOST, "--seguito", TERMS)


def _rows(folder: Path) -> list[dict[str, Any]]:
    path = folder / "registro.jsonl"
    return [json.loads(row) for row in path.read_text("utf-8").splitlines()]


def _used(turns: turno.Turns, server: Server) -> None:
    asked = len(server.asked)
    assert _first(turns, server) == 2 and len(server.asked) == asked


def test_200_then_200_through_the_real_opener(tmp_path: Path, server: Server) -> None:
    turns = _turns(tmp_path)
    server.answers["/it/home/footer/regole-del-sito"] = (200, "<p>Regole</p>", {})
    assert _first(turns, server) == 0 and _second(turns, server) == 0
    assert server.asked == [
        ("/robots.txt", "QuokkaNormativa/0.1"),
        ("/it/home/footer/regole-del-sito", "QuokkaNormativa/0.1"),
    ]
    assert [row.get("codice") for row in _rows(tmp_path)] == [None, 200, None, 200]
    _used(turns, server)


@pytest.mark.parametrize(
    ("location", "shown", "said"),
    [
        ("/nuova/regole?x=1#y", f"{HOST}/nuova/regole", "l'host si libera"),
        (
            "https://garanteprivacy.it/nuova",
            "garanteprivacy.it/nuova",
            "l'host si libera",
        ),
        ("https://altro.example/regole?token=abc", "altro.example/regole", "decide la Normativa"),
        ("/c/portal/login?redirect=x", f"{HOST}/c/portal/login", "decide la Normativa"),
        ("/verifica", f"{HOST}/verifica", "decide la Normativa"),
    ],
)
def test_a_redirect_of_the_terms_page_is_not_followed_and_says_where(
    tmp_path: Path,
    server: Server,
    capsys: pytest.CaptureFixture[str],
    location: str,
    shown: str,
    said: str,
) -> None:
    turns = _turns(tmp_path)
    server.answers["/it/home/footer/regole-del-sito"] = (302, "", {"Location": location})
    _first(turns, server)
    assert _second(turns, server) == 1
    out = capsys.readouterr().out
    assert f"Reindirizza a: {shown}\n" in out and said in out and "BLOCCO" not in out
    row = _rows(tmp_path)[-1]
    assert row["codice"] == 302 and row["destinazione"] == shown
    assert "token" not in out and "?" not in row["destinazione"]
    assert len(server.asked) == 2  # never followed
    assert _second(turns, server) == 2
    _used(turns, server)


def test_a_redirect_of_robots_txt_means_no_follow_up(
    tmp_path: Path, server: Server, capsys: pytest.CaptureFixture[str]
) -> None:
    turns = _turns(tmp_path)
    server.answers["/robots.txt"] = (301, "", {"Location": "/r2.txt"})
    assert _first(turns, server) == 1
    assert "non si fa il seguito" in capsys.readouterr().out
    assert _rows(tmp_path)[-1]["destinazione"] == f"{HOST}/r2.txt"
    assert _second(turns, server) == 2 and len(server.asked) == 1
    _used(turns, server)


@pytest.mark.parametrize(("status", "exit_code"), [(403, 3), (404, 1), (500, 1)])
def test_the_other_answers_use_up_the_retry(
    tmp_path: Path, server: Server, status: int, exit_code: int
) -> None:
    turns = _turns(tmp_path)
    server.answers["/robots.txt"] = (status, "x", {})
    assert _first(turns, server) == exit_code
    assert _rows(tmp_path)[-1]["codice"] == status
    assert _second(turns, server) == 2
    _used(turns, server)


class _Failing:
    """A failure the local server cannot produce: no name is looked up, no TLS is opened."""

    def __init__(self, error: BaseException) -> None:
        self.error = error

    def open(self, request: Any, timeout: float) -> Any:
        raise self.error


@pytest.mark.parametrize(
    ("error", "kind"),
    [
        (urllib.error.URLError(ssl.SSLCertVerificationError("x" * 500)), "certificato non fidato"),
        (urllib.error.URLError(socket.gaierror(11001, "getaddrinfo failed")), "nome non risolto"),
        (urllib.error.URLError(ConnectionRefusedError()), "connessione rifiutata"),
        (urllib.error.URLError(TimeoutError()), "timeout"),
        (urllib.error.URLError(ssl.SSLError("handshake")), "altro"),
        (ConnectionResetError(), "altro"),
    ],
)
def test_the_kind_of_a_network_failure_is_written_and_nothing_else(
    tmp_path: Path,
    server: Server,
    capsys: pytest.CaptureFixture[str],
    error: BaseException,
    kind: str,
) -> None:
    turns = _turns(tmp_path)
    assert _first(turns, server, _Failing(error)) == 1
    row = _rows(tmp_path)[-1]
    assert row["codice"] == f"errore di rete: {kind}"
    out = capsys.readouterr().out
    assert f"errore di rete: {kind}" in out and "xxx" not in out and "getaddrinfo" not in out
    _used(turns, server)  # the rule stays: consumed as soon as the turn wrote it


def test_a_refused_connection_and_a_timeout_for_real(
    tmp_path: Path, server: Server, monkeypatch: pytest.MonkeyPatch
) -> None:
    with socket.socket() as probe:
        probe.bind(("127.0.0.1", 0))
        closed = probe.getsockname()[1]  # nothing listens here once closed
    turns = _turns(tmp_path / "a")
    refused = riprova.main(
        ["--host", HOST], turns, _opener(), lambda _u: f"http://127.0.0.1:{closed}/robots.txt"
    )
    assert refused == 1
    # Windows may answer a closed local port only after its own retries
    assert _rows(tmp_path / "a")[-1]["codice"] in (
        "errore di rete: connessione rifiutata",
        "errore di rete: timeout",
    )

    monkeypatch.setattr(riprova, "TIMEOUT_SECONDS", 0.3)
    server.answers["/robots.txt"] = (200, "slow", {})
    slow = _turns(tmp_path / "b")
    started = time.monotonic()
    assert _first(slow, server) == 1 and time.monotonic() - started < 4
    assert _rows(tmp_path / "b")[-1]["codice"] == "errore di rete: timeout"
    _used(slow, server)


@pytest.mark.parametrize(
    "typed", ["garanteprivacy.it", "www.dati.comune.milano.it", "WWW.GARANTEPRIVACY.IT"]
)
def test_another_spelling_sends_nothing_and_uses_nothing(
    tmp_path: Path, server: Server, typed: str
) -> None:
    turns = _turns(tmp_path)
    assert _run(turns, server, "--host", typed) == 2
    assert server.asked == [] and not (tmp_path / "registro.jsonl").exists()
    assert _first(turns, server) == 0  # still available under the right name


@pytest.mark.parametrize("status", [200, 404, 403])
def test_the_trial_is_one_request_and_leaves_the_retry_alone(
    tmp_path: Path, server: Server, capsys: pytest.CaptureFixture[str], status: int
) -> None:
    turns = _turns(tmp_path)
    server.answers["/robots.txt"] = (status, "x", {})
    assert _run(turns, server, "--prova") == 0
    assert server.asked == [("/robots.txt", "QuokkaNormativa/0.1")]
    [row] = _rows(tmp_path)
    assert (row["nota"], row["indirizzo"], row["codice"]) == (
        "prova",
        "https://example.com/robots.txt",
        status,
    )
    assert "si può procedere" in capsys.readouterr().out
    state = json.loads((tmp_path / "turno.json").read_text("utf-8"))
    assert set(state) == {"*", "example.com"}  # an ordinary turn, no «riprova:»
    server.answers["/robots.txt"] = ROBOTS_OK
    assert _first(turns, server) == 0


def test_a_trial_that_fails_says_not_to_go_on(
    tmp_path: Path, server: Server, capsys: pytest.CaptureFixture[str]
) -> None:
    error = urllib.error.URLError(ssl.SSLCertVerificationError())
    assert _run(_turns(tmp_path), server, "--prova", opener=_Failing(error)) == 1
    out = capsys.readouterr().out
    assert "NON procedere" in out and "certificato non fidato" in out


def test_the_trial_is_used_alone(tmp_path: Path, server: Server) -> None:
    for argv in (["--prova", "--host", HOST], ["--prova", "--seguito", TERMS], []):
        with pytest.raises(SystemExit):
            _run(_turns(tmp_path), server, *argv)
    assert server.asked == []
    assert riprova.TRIAL_URL == "https://example.com/robots.txt"
