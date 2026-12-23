"""La richiesta vera della riprova manuale, fatta con urllib e con la stessa intestazione
che era stata bloccata. Una richiesta per volta:

    python -m scripts.requests.riprova --prova                                 # il mattino
    python -m scripts.requests.riprova --host www.garanteprivacy.it            # robots.txt
    python -m scripts.requests.riprova --host www.garanteprivacy.it --seguito https://…

Il nome del sito va scritto esattamente come in MANUAL_RETRY, e l'indirizzo si costruisce da
quello. Prende il turno (e con esso tutte le regole: giorno, una volta sola, 15 minuti), non
segue reindirizzamenti, segna la fine e stampa solo codice, tipo di contenuto, «pagina di
verifica sì/no» e, per un reindirizzamento, dove porta. Del contenuto non salva e non stampa
niente; l'unica cosa conservata è il robots.txt del primo passo (in `.local/requests/`), per
non chiedere una pagina che vieta. `--prova` chiede solo il robots.txt di example.com, per
sapere che rete e certificati di questo PC funzionano: non tocca la riprova.
"""

from __future__ import annotations

import argparse
import http.client
import re
import socket
import ssl
import sys
import urllib.error
import urllib.request
from collections.abc import Callable
from pathlib import Path
from typing import Any, NamedTuple, Protocol
from urllib.parse import urljoin, urlsplit

from packages.infrastructure.compliance.legislative_watch import extract_visible_text
from packages.infrastructure.web.refusals import CHALLENGE, product_token, read_robots
from packages.shared.config.external_hosts import MANUAL_RETRY
from scripts.requests.turno import HostRefusedError, TurnBusyError, Turns, host_of

TIMEOUT_SECONDS = 30.0
_MAX_BYTES = 500_000
TRIAL_URL = "https://example.com/robots.txt"
TRIAL_NOTE = "prova"
_TRIAL_HOST = "www.garanteprivacy.it"  # the trial goes under the Garante's header
# A redirect towards one of these is a check, a sign-in or an error page, not a moved page.
_NOT_A_PAGE = re.compile(
    r"log-?in|sign-?in|accedi|accesso|auth|captcha|challenge|verif|error|errore|blocked|denied|403",
    re.IGNORECASE,
)


class Opener(Protocol):
    def open(self, request: urllib.request.Request, timeout: float) -> Any: ...


class _NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *args: object, **kwargs: object) -> None:  # type: ignore[override]
        return None


class Answer(NamedTuple):
    """What came back: a status code, or the kind of network failure. No text is kept."""

    code: int | str
    kind: str = "-"
    body: str = ""
    location: str = ""


def header_of(host: str) -> str:
    """The User-Agent that was blocked: the importer's own for Milan, taken from it."""
    if host == "dati.comune.milano.it":
        radar = str(Path(__file__).resolve().parents[1] / "radar")
        if radar not in sys.path:
            sys.path.insert(0, radar)
        from import_municipal_dog_parks import (  # type: ignore[import-not-found]
            USER_AGENT as IMPORTER_AGENT,
        )

        return str(IMPORTER_AGENT)
    return MANUAL_RETRY[host].name


def failure_type(exc: BaseException) -> str:
    """The kind of network failure, never the text of the error."""
    reason = exc.reason if isinstance(exc, urllib.error.URLError) else exc
    if isinstance(reason, ssl.SSLCertVerificationError):
        return "certificato non fidato"
    if isinstance(reason, socket.gaierror):
        return "nome non risolto"
    if isinstance(reason, ConnectionRefusedError):
        return "connessione rifiutata"
    if isinstance(reason, TimeoutError):
        return "timeout"
    return "altro"


def _ask(opener: Opener, url: str, agent: str) -> Answer:
    """One GET; a network failure is an answer too, with its kind instead of a code."""
    request = urllib.request.Request(url, headers={"User-Agent": agent})  # noqa: S310
    try:
        try:
            response = opener.open(request, timeout=TIMEOUT_SECONDS)
        except urllib.error.HTTPError as error:
            response = error
        with response:
            body: bytes = response.read(_MAX_BYTES) if response.fp else b""
            headers = response.headers
            return Answer(
                int(response.getcode() or 0),
                (headers.get("Content-Type") if headers else None) or "non dichiarato",
                body.decode("utf-8", errors="replace"),
                (headers.get("Location") if headers else None) or "",
            )
    except (OSError, http.client.HTTPException) as exc:
        return Answer(f"errore di rete: {failure_type(exc)}")


def destination(asked: str, location: str) -> str:
    """Where a redirect leads: site and path only, never query or fragment."""
    if not location:
        return ""
    parts = urlsplit(urljoin(asked, location))
    return f"{parts.netloc.lower()}{parts.path or '/'}"


def _robots_file(turns: Turns, host: str) -> Path:
    return turns.folder / f"riprova_robots_{host}.txt"


def _allowed_by_robots(turns: Turns, host: str, url: str) -> bool:
    saved = _robots_file(turns, host)
    if not saved.exists():
        return False
    agent = product_token(header_of(host))
    reading = read_robots(200, saved.read_text(encoding="utf-8"), exact_token=True)
    info = reading.info
    return bool(info and not info.ai_input_no and info.allowed_parser.can_fetch(agent, url))


def _trial(turns: Turns, opener: Opener, address: Callable[[str], str]) -> int:
    agent = header_of(_TRIAL_HOST)
    try:
        turns.wait(TRIAL_URL)
    except (TurnBusyError, HostRefusedError) as exc:
        print(f"[prova] {exc}. Nessuna richiesta.", file=sys.stderr)
        return 2
    try:
        answer = _ask(opener, address(TRIAL_URL), agent)
    finally:
        turns.done(host_of(TRIAL_URL))
    turns.register(
        agent,
        "example.com",
        TRIAL_NOTE,
        codice=answer.code,
        indirizzo=TRIAL_URL,
        intestazione=agent,
    )
    print(f"Indirizzo: {TRIAL_URL}")
    print(f"Codice di risposta: {answer.code}")
    if isinstance(answer.code, int):
        print("Rete e certificati funzionano: si può procedere. La riprova non è stata toccata.")
        return 0
    print("NON procedere: il guasto è da questa parte. La riprova non è stata toccata.")
    return 1


def _redirect_outcome(host: str, target: str, follow_up: bool) -> str:
    if not follow_up:
        return (
            "Reindirizzamento su robots.txt: non è un blocco, ma non si fa il seguito; la "
            "riprova è usata. Decide l'Orchestratore."
        )
    site, _, path = target.partition("/")
    if site and host_of(site) == host_of(host) and not _NOT_A_PAGE.search(path):
        return (
            "Reindirizzamento sullo stesso sito: non è un blocco, l'host si libera come per un "
            "404. Nessun'altra richiesta."
        )
    return "Reindirizzamento: non è un blocco, ma decide la Normativa. Nessun'altra richiesta."


def main(
    argv: list[str] | None = None,
    turns: Turns | None = None,
    opener: Opener | None = None,
    address: Callable[[str], str] = lambda url: url,
) -> int:
    """`address` is for the tests: what is really asked for a registered address."""
    parser = argparse.ArgumentParser(description="La richiesta della riprova manuale.")
    what = parser.add_mutually_exclusive_group(required=True)
    what.add_argument("--host", help="il sito, scritto esattamente come nella tabella")
    what.add_argument(
        "--prova", action="store_true", help="solo il robots.txt di example.com, per la rete"
    )
    parser.add_argument("--seguito", metavar="URL", help="seconda richiesta, dove è ammessa")
    args = parser.parse_args(argv)
    if args.prova and args.seguito:
        parser.error("--prova si usa da sola")
    turns = turns or Turns()
    client: Any = opener or urllib.request.build_opener(_NoRedirect)
    if args.prova:
        return _trial(turns, client, address)

    host = args.host
    if host not in MANUAL_RETRY:
        exact = ", ".join(MANUAL_RETRY)
        print(
            f"[riprova] «{host}» non è un nome ammesso: scrivilo esattamente così: {exact}. "
            "Nessuna richiesta, niente di consumato.",
            file=sys.stderr,
        )
        return 2
    url = args.seguito or f"https://{host}/robots.txt"
    try:
        # everything that can fail on our side comes before the retry is used up
        agent = header_of(host)
        if args.seguito:
            if _robots_file(turns, host).exists() and not _allowed_by_robots(turns, host, url):
                raise HostRefusedError(f"{host}: robots.txt vieta quella pagina: non si chiede")
            if urlsplit(url).netloc.lower() != host:
                raise HostRefusedError(f"{host}: --seguito deve essere un indirizzo di {host}")
            turns.manual_follow_up(url)
        else:
            turns.manual_retry(host)
    except (TurnBusyError, HostRefusedError) as exc:
        print(f"[riprova] {exc}. Nessuna richiesta.", file=sys.stderr)
        return 2

    answer = Answer("errore di rete: altro")
    try:
        answer = _ask(client, address(url), agent)
    finally:
        turns.done(host_of(host))
    code, body = answer.code, answer.body
    challenged, target = False, ""
    if isinstance(code, int):
        if args.seguito:
            challenged = bool(CHALLENGE.search(extract_visible_text(body)[:3000]))
        else:
            challenged = read_robots(code, body).kind == "challenge" or (
                code >= 300 and bool(CHALLENGE.search(extract_visible_text(body)[:3000]))
            )
        if 300 <= code < 400:
            target = destination(url, answer.location)
    more = {"destinazione": target} if target else {}
    turns.manual_outcome(host, code, challenged, indirizzo=url, intestazione=agent, **more)
    if not args.seguito and code == 200 and not challenged:
        _robots_file(turns, host).write_text(body, encoding="utf-8")

    print(f"Indirizzo: {url}")
    print(f"Codice di risposta: {code}")
    print(f"Tipo di contenuto: {answer.kind}")
    print(f"Pagina di verifica: {'sì' if challenged else 'no'}")
    if target:
        print(f"Reindirizza a: {target}")
    if challenged or code in (401, 403, 429):
        print("BLOCCO: nessun'altra richiesta. Il sito va passato in FORBIDDEN_HOSTS.")
        return 3
    if isinstance(code, int) and 300 <= code < 400:
        print(_redirect_outcome(host, target, bool(args.seguito)))
        return 1
    if code == 404 and args.seguito:
        print("404 non è un blocco: l'indirizzo era sbagliato. Nessun'altra richiesta.")
        return 1
    if code != 200:
        print("Non è andata a buon fine: nessun'altra richiesta, decide l'Orchestratore.")
        return 1
    if args.seguito:
        print("Riuscita. Il giorno dopo si toglie il fermo (vedi la guida).")
    elif MANUAL_RETRY[host].follow_up_allowed:
        print("robots.txt risponde. Ora il seguito sulla pagina confermata, entro 15 minuti.")
    else:
        print("Riuscita. Il giorno dopo si toglie il fermo (vedi la guida).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
