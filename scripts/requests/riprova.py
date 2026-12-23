"""La richiesta vera della riprova manuale, fatta con urllib e con la stessa intestazione
che era stata bloccata. Una richiesta per volta:

    python -m scripts.requests.riprova --host www.garanteprivacy.it            # robots.txt
    python -m scripts.requests.riprova --host www.garanteprivacy.it --seguito https://…

Prende il turno (e con esso tutte le regole: giorno, una volta sola, 15 minuti), non segue
reindirizzamenti, segna la fine e stampa solo codice, tipo di contenuto e «pagina di
verifica sì/no». Del contenuto non salva e non stampa niente; l'unica cosa conservata è il
robots.txt del primo passo (in `.local/requests/`), per non chiedere una pagina che vieta.
"""

from __future__ import annotations

import argparse
import sys
import urllib.error
import urllib.request
from pathlib import Path
from typing import Any, Protocol
from urllib.parse import urlsplit

from packages.infrastructure.compliance.legislative_watch import extract_visible_text
from packages.infrastructure.web.refusals import CHALLENGE, product_token, read_robots
from packages.shared.config.external_hosts import MANUAL_RETRY, paused_entry
from scripts.requests.turno import HostRefusedError, TurnBusyError, Turns, host_of

TIMEOUT_SECONDS = 30.0
_MAX_BYTES = 500_000


class Opener(Protocol):
    def open(self, request: urllib.request.Request, timeout: float) -> Any: ...


class _NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *args: object, **kwargs: object) -> None:  # type: ignore[override]
        return None


def header_of(entry: str) -> str:
    """The User-Agent that was blocked: the importer's own for Milan, taken from it."""
    if entry == "dati.comune.milano.it":
        radar = str(Path(__file__).resolve().parents[1] / "radar")
        if radar not in sys.path:
            sys.path.insert(0, radar)
        from import_municipal_dog_parks import (  # type: ignore[import-not-found]
            USER_AGENT as IMPORTER_AGENT,
        )

        return str(IMPORTER_AGENT)
    return MANUAL_RETRY[entry].name


def _ask(opener: Opener, url: str, agent: str) -> tuple[int, str, str]:
    """(status, content type, body as text) of one GET; OSError when nothing answered."""
    request = urllib.request.Request(url, headers={"User-Agent": agent})  # noqa: S310
    try:
        response = opener.open(request, timeout=TIMEOUT_SECONDS)
    except urllib.error.HTTPError as error:
        response = error
    with response:
        body: bytes = response.read(_MAX_BYTES) if response.fp else b""
        headers = response.headers
        kind = (headers.get("Content-Type") if headers else None) or "non dichiarato"
        return int(response.getcode() or 0), kind, body.decode("utf-8", errors="replace")


def _robots_file(turns: Turns, entry: str) -> Path:
    return turns.folder / f"riprova_robots_{entry}.txt"


def _allowed_by_robots(turns: Turns, entry: str, url: str) -> bool:
    saved = _robots_file(turns, entry)
    if not saved.exists():
        return False
    agent = product_token(header_of(entry))
    reading = read_robots(200, saved.read_text(encoding="utf-8"), exact_token=True)
    info = reading.info
    return bool(info and not info.ai_input_no and info.allowed_parser.can_fetch(agent, url))


def main(
    argv: list[str] | None = None, turns: Turns | None = None, opener: Opener | None = None
) -> int:
    parser = argparse.ArgumentParser(description="La richiesta della riprova manuale.")
    parser.add_argument("--host", required=True, help="il sito, come in www.example.org")
    parser.add_argument("--seguito", metavar="URL", help="seconda richiesta, dove è ammessa")
    args = parser.parse_args(argv)
    turns = turns or Turns()
    client: Any = opener or urllib.request.build_opener(_NoRedirect)
    netloc = urlsplit(f"https://{args.host}").netloc.lower()
    key = host_of(args.host)
    entry = paused_entry(key)
    if netloc != args.host.lower() or (entry and key != entry):
        parser.error("--host è il solo nome del sito (con o senza www)")
    if args.seguito and host_of(args.seguito) != key:
        parser.error("--seguito deve essere un indirizzo dello stesso sito di --host")

    url = args.seguito or f"https://{netloc}/robots.txt"
    try:
        # everything that can fail on our side comes before the retry is used up
        agent = header_of(entry) if entry in MANUAL_RETRY else ""
        if args.seguito:
            if entry and MANUAL_RETRY[entry].follow_up_allowed:
                if _robots_file(turns, entry).exists() and not _allowed_by_robots(
                    turns, entry, url
                ):
                    raise HostRefusedError(f"{key}: robots.txt vieta quella pagina: non si chiede")
            turns.manual_follow_up(url)
        else:
            turns.manual_retry(key)
    except (TurnBusyError, HostRefusedError) as exc:
        print(f"[riprova] {exc}. Nessuna richiesta.", file=sys.stderr)
        return 2
    assert entry is not None  # the turn refuses every host that is not paused

    code: int | str = "errore di rete"
    kind, challenged, body = "-", False, ""
    try:
        code, kind, body = _ask(client, url, agent)
    except OSError as exc:
        code = f"errore di rete {type(exc).__name__}"
    finally:
        turns.done(key)
    if isinstance(code, int):
        if args.seguito:
            challenged = bool(CHALLENGE.search(extract_visible_text(body)[:3000]))
        else:
            challenged = read_robots(code, body).kind == "challenge" or (
                code >= 400 and bool(CHALLENGE.search(extract_visible_text(body)[:3000]))
            )
    turns.manual_outcome(key, code, challenged, indirizzo=url, intestazione=agent)
    if not args.seguito and code == 200 and not challenged:
        _robots_file(turns, entry).write_text(body, encoding="utf-8")

    print(f"Indirizzo: {url}")
    print(f"Codice di risposta: {code}")
    print(f"Tipo di contenuto: {kind}")
    print(f"Pagina di verifica: {'sì' if challenged else 'no'}")
    if challenged or code in (401, 403, 429):
        print("BLOCCO: nessun'altra richiesta. Il sito va passato in FORBIDDEN_HOSTS.")
        return 3
    if code == 404 and args.seguito:
        print("404 non è un blocco: l'indirizzo era sbagliato. Nessun'altra richiesta.")
        return 1
    if code != 200:
        print("Non è andata a buon fine: nessun'altra richiesta, decide l'Orchestratore.")
        return 1
    if args.seguito:
        print("Riuscita. Il giorno dopo si toglie il fermo (vedi la guida).")
    elif MANUAL_RETRY[entry].follow_up_allowed:
        print("robots.txt risponde. Ora il seguito sulla pagina confermata, entro 15 minuti.")
    else:
        print("Riuscita. Il giorno dopo si toglie il fermo (vedi la guida).")
    return 0


if __name__ == "__main__":
    sys.exit(main())
