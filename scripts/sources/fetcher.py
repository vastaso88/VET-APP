"""Unico punto da cui il Cercafonti contatta siti esterni (CLAUDE.md, «Richieste a siti esterni»).

Regole incorporate, così sono il comportamento predefinito e non una disciplina da ricordare:
- nome proprio che inizia con «Quokka» (mai un nome di browser o di un'altra azienda);
- prima `robots.txt` (per nome e per `*`; contano `Content-Signal` e `ai-train`), poi la pagina;
- 10 secondi (o il `Crawl-delay`, se più alto) tra due richieste allo stesso host;
- stop a sfida, CAPTCHA, 403, 429, 5xx con pagina di verifica: l'host resta fuori, nessuna riprova;
- tetto di richieste per giro;
- ogni richiesta registrata (data, nome, indirizzo, esito) in un file che non si cancella.
I reindirizzamenti si seguono a mano (al massimo 3) e ogni nuovo host passa dal suo `robots.txt`.
"""

from __future__ import annotations

import hashlib
import io
import json
import os
import random
import re
import subprocess
import tempfile
import time
import urllib.error
import urllib.parse
import urllib.request
from collections.abc import Callable
from dataclasses import dataclass, field
from datetime import UTC, date, datetime, timedelta
from html.parser import HTMLParser
from pathlib import Path
from typing import Any

from packages.infrastructure.web.refusals import (
    CHALLENGE,
    EXPRESS_BAN,
    RETRY_AFTER_DAYS,
    RobotsInfo,
    page_reserves_mining,
    read_robots,
    tdmrep_reserves,
)
from packages.shared.config.external_hosts import (
    forbidden_path_reason,
    forbidden_reason,
    paused_reason,
)
from scripts.requests.turno import JITTER_SECONDS, TurnBusyError, Turns
from scripts.sources import facts_b

USER_AGENT = (
    "QuokkaCercafonti/0.1 (lettura rispettosa di fonti pubbliche; una richiesta alla volta)"
)
ROBOT_NAME = "QuokkaCercafonti"
# A human pace (owner, 10 Dec 2026): at least 30 s between two requests to the same site,
# plus a random wait of up to 15 s, and at least 5 s between any two requests at all.
MIN_PAUSE_SECONDS = 30.0
FINAL_MARK = "definitivo"
# Option of a final stop: the whole domain, i.e. the host and every «*.host» (Orchestratore,
# 13 Dec 2026: terms whose express ban covers the linked sites, e.g. apple.com). Blocks and
# challenges still stop one host only (owner, 10 Dec 2026).
DOMAIN_MARK = "tutto il dominio: sì"
# Machine-readable reservation of text and data mining (TDMRep, W3C CG) and «noai»: an
# express ban, never retried (doc 20 §23.13, 10 Dec 2026).
TDMREP_PATH = "/.well-known/tdmrep.json"


def _ban_note(text: str) -> str:
    return f"; {FINAL_MARK} (divieto espresso nella pagina)" if EXPRESS_BAN.search(text) else ""


MAX_BYTES = 6_000_000
MAX_REDIRECTS = 3
# A che cosa serve una lettura: `Fetcher.get(url, purpose=...)` lo dichiara SEMPRE.
PURPOSES: dict[str, str] = {
    "robots": "robots.txt e segnali (tdmrep, Content-Signal) letti come pagina",
    "termini": "pagine di termini, note legali, copyright e licenze",
    "fonte_verde": "contenuto con licenza aperta o atto ufficiale; anche API Europe PMC e Crossref",
    "eventi": "calendari del ponte degli eventi (host_ponte.json, host_eventi_vf.json)",
    "prodotti": "pagine prodotto dei produttori, classe V-F (host_prodotti.json)",
    facts_b.PURPOSE: "contenuto per i fatti B: serve la riga ammessa in host_fatti.json",
}

# Con purpose="termini" si leggono solo pagine legali: una parola da pagina legale nel percorso,
# oppure il `termini_url` della riga dell'host in host_fatti.json (proposta della Normativa
# approvata dall'Orchestratore, 23/12). Così lo scopo «termini» non apre il contenuto.
LEGAL_PATH = re.compile(
    r"terms|termini|conditions|condizioni|privacy|legal|copyright|licen|cookie|imprint|impressum"
    r"|mentions|aviso|disclaimer|note[-_]?legali",
    re.I,
)
TERMS_ONLY = (
    "con lo scopo «termini» si leggono solo pagine legali (una parola legale nel percorso o il "
    "termini_url della riga dell'host): per il contenuto usa lo scopo giusto "
    "(fatti_b, fonte_verde, eventi, prodotti); robots.txt e tdmrep vanno con «robots»"
)


def _url_key(url: str) -> str:
    parts = urllib.parse.urlsplit(url.strip())
    host = facts_b.bare(parts.hostname or "")
    path = urllib.parse.unquote(parts.path).rstrip("/").lower()
    return f"{host}{path}?{parts.query}" if parts.query else f"{host}{path}"


def terms_page_reason(url: str, data_dir: Path) -> str | None:
    """None se `url` è una pagina legale da leggere con lo scopo «termini», se no il motivo."""
    parts = urllib.parse.urlsplit(url)
    if LEGAL_PATH.search(urllib.parse.unquote(parts.path)):
        return None
    row = facts_b.load_hosts(data_dir).get(facts_b.bare(parts.hostname or ""), {})
    listed = row.get("termini_url") or ""
    for candidate in [listed] if isinstance(listed, str) else list(listed):
        if candidate and _url_key(str(candidate)) == _url_key(url):
            return None
    return TERMS_ONLY


# Dopo tanti errori 5xx di fila verso lo stesso host, l'host resta fuori per il resto del giro
# (l'istanza del Fetcher). Non è un fermo di 30 giorni: il giro dopo riparte da zero.
SERVER_ERRORS_PER_ROUND = 3
ROBOTS_CACHE_SECONDS = 24 * 3600
DEFAULT_MAX_REQUESTS = 150


class Blocked(Exception):
    """Il sito ha detto no (robots, sfida, 403/429): nessuna riprova, nessun altro strumento."""

    def __init__(self, host: str, reason: str) -> None:
        super().__init__(f"{host}: {reason}")
        self.host = host
        self.reason = reason


class CapReached(Exception):
    """Tetto di richieste del giro raggiunto (o pagine di contenuto per host in una notte)."""


# Pagine di contenuto per i fatti B: al massimo `max_pagine_notte` della riga dell'host
# (5 se manca) in una notte (doc 20 §23.13 condizione 5). Il conto si fa sul registro delle
# richieste, quindi vale per ogni programma che usa il Fetcher con la stessa cartella dei dati.
MAX_CONTENT_PAGES_PER_NIGHT = 5
REDIRECTS = (301, 302, 303, 307, 308)  # un reindirizzamento non è una pagina letta
# Confine della «notte»: ora locale, taglio alle 12:00. Una notte va dalle 12:00 di un giorno
# alle 11:59 del giorno dopo e prende la data del giorno in cui comincia: un giro dalle 22 alle
# 6 è una notte sola.
NIGHT_CUT_HOUR = 12


def _counts_as_content(row: dict[str, Any]) -> bool:
    """Una riga del registro conta come pagina di contenuto? Sì con scopo «fatti_b». Le righe
    senza scopo (registro di prima del 23/12) o con «?»: sì, per prudenza (Orchestratore, 23/12),
    tranne quando il percorso è robots.txt, tdmrep o una pagina legale (LEGAL_PATH)."""
    purpose = row.get("scopo")
    if purpose == facts_b.PURPOSE:
        return True
    if purpose not in (None, "", "?"):
        return False
    path = urllib.parse.unquote(urllib.parse.urlsplit(str(row.get("indirizzo", ""))).path)
    if path.rstrip("/").lower() in ("/robots.txt", TDMREP_PATH):
        return False
    return not LEGAL_PATH.search(path)


def night_of(moment: datetime) -> date:
    """La notte (data del giorno in cui comincia) a cui appartiene un istante."""
    local = moment.astimezone() if moment.tzinfo else moment
    return (local - timedelta(hours=NIGHT_CUT_HOUR)).date()


@dataclass
class Page:
    url: str
    status: int
    content_type: str
    body: bytes
    text: str = ""
    title: str = ""
    fingerprint: str = ""
    full_text: str = ""  # anche menu e piè di pagina: serve a leggere la riga di licenza
    note: str = ""  # perché il testo è vuoto (per esempio un PDF senza testo estraibile)


def now_iso() -> str:
    return datetime.now().astimezone().isoformat(timespec="seconds")


class _NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *args: object, **kwargs: object) -> None:  # type: ignore[override]
        return None


class _Text(HTMLParser):
    CHROME = {"nav", "footer", "header", "form", "aside"}

    def __init__(self, keep_chrome: bool = False) -> None:
        super().__init__()
        self.SKIP = {"script", "style", "noscript", "svg"} | (set() if keep_chrome else self.CHROME)
        self.parts: list[str] = []
        self.title = ""
        self._skip = 0
        self._in_title = False

    def handle_starttag(self, tag: str, attrs: list[tuple[str, str | None]]) -> None:
        if tag in self.SKIP:
            self._skip += 1
        elif tag == "title":
            self._in_title = True
        elif tag in {"p", "li", "br", "h1", "h2", "h3", "h4", "tr", "div"}:
            self.parts.append("\n")

    def handle_endtag(self, tag: str) -> None:
        if tag in self.SKIP and self._skip:
            self._skip -= 1
        elif tag == "title":
            self._in_title = False

    def handle_data(self, data: str) -> None:
        if self._in_title:
            self.title += data
        elif not self._skip:
            self.parts.append(data)


def html_to_text(raw: str, keep_chrome: bool = False) -> tuple[str, str]:
    """(titolo, testo) di una pagina HTML; scarta script e, di norma, menu e piè di pagina."""
    parser = _Text(keep_chrome)
    parser.feed(raw)
    text = re.sub(r"[ \t ]+", " ", "".join(parser.parts))
    text = re.sub(r"\n\s*\n+", "\n", text).strip()
    return re.sub(r"\s+", " ", parser.title).strip(), text


def main_text(host: str, raw: str) -> str | None:
    """Solo il corpo dell'atto per i portali di leggi (niente data di vigenza né menu): così
    l'impronta cambia solo se cambia il testo."""
    if host.endswith("normattiva.it") and "bodyTesto" in raw:
        segment = raw[raw.index("bodyTesto") :]
        text = html_to_text("<div>" + segment, keep_chrome=True)[1]
        cut = re.search(r"articolo successivo|Approfondimenti|nascondi", text)
        return (text[: cut.start()] if cut else text).split(">", 1)[-1].strip()
    return None


# Suffissi «ombrello»: sotto ognuno ci sono enti diversi con server diversi (gov.uk, europa.eu...).
# Un 403, 429 o sfida ferma quell'host e i suoi sottodomini; se un SECONDO ente sotto lo stesso
# suffisso dà un blocco nello stesso giorno, si ferma tutto il suffisso. Elenco CHIUSO: ogni
# modifica richiede il parere della Normativa e l'aggiornamento del test.
UMBRELLA_SUFFIXES = {
    "co.uk", "org.uk", "gov.uk", "ac.uk", "com.au", "gov.au", "org.au", "edu.au", "govt.nz",
    "co.nz", "gov.it", "gv.at", "co.at", "gob.es", "com.es", "europa.eu", "gouv.fr",
}  # fmt: skip


def registrable_domain(host: str) -> str:
    """Il dominio registrabile (es. «usda.gov» per «www.aphis.usda.gov»), approssimato."""
    labels = host.lower().split(":")[0].split(".")
    if len(labels) >= 3 and ".".join(labels[-2:]) in UMBRELLA_SUFFIXES:
        return ".".join(labels[-3:])
    return ".".join(labels[-2:])


def umbrella_of(host: str) -> str:
    """Il suffisso ombrello dell'host («europa.eu» per «www.ecdc.europa.eu»), o stringa vuota."""
    host = host.lower().split(":")[0]
    return next((u for u in sorted(UMBRELLA_SUFFIXES) if host.endswith("." + u)), "")


def decode_body(body: bytes, ctype: str) -> str:
    """Decodifica con il charset dichiarato (intestazione o meta), altrimenti UTF-8."""
    match = re.search(r"charset=([\w-]+)", ctype, re.I) or re.search(
        rb"<meta[^>]+charset=[\"']?([\w-]+)", body[:4000], re.I
    )
    candidate = match.group(1) if match else "utf-8"
    name = candidate.decode("ascii", "ignore") if isinstance(candidate, bytes) else candidate
    try:
        return body.decode(name, "replace")
    except LookupError:
        return body.decode("utf-8", "replace")


def _tidy(text: str) -> str:
    text = re.sub(r"[ \t ]+", " ", text)
    return re.sub(r"\n\s*\n+", "\n", text).strip()


def _pdftotext(body: bytes) -> str:
    with tempfile.TemporaryDirectory() as folder:
        source = Path(folder) / "documento.pdf"
        source.write_bytes(body)
        try:
            proc = subprocess.run(
                ["pdftotext", "-enc", "UTF-8", str(source), "-"],
                capture_output=True,
                timeout=90,
                check=False,
            )
        except (OSError, subprocess.TimeoutExpired):
            return ""  # programma assente (PATH di Windows) o troppo lento
    return _tidy(proc.stdout.decode("utf-8", "replace"))


def _pypdf_text(body: bytes) -> str:
    try:
        from pypdf import PdfReader

        reader = PdfReader(io.BytesIO(body))
        return _tidy("\n".join(page.extract_text() or "" for page in reader.pages))
    except Exception:  # file rotto o troncato: nessun testo
        return ""


def pdf_text(body: bytes) -> str:
    """Testo di un PDF: `pdftotext`, e se manca o non dà nulla `pypdf` (dipendenza del progetto).

    Vuoto solo se nessuno dei due trova testo: il motivo lo dà `pdf_empty_reason`.
    """
    return _pdftotext(body) or _pypdf_text(body)


def pdf_empty_reason(body: bytes) -> str:
    """Perché un PDF non ha dato testo, per il registro e per chi legge."""
    if not body.lstrip().startswith(b"%PDF"):
        return "il file non è un PDF"
    if len(body) >= MAX_BYTES:
        return f"PDF troncato a {MAX_BYTES // 1_000_000} MB: testo non estraibile"
    return "PDF senza testo estraibile (forse solo immagini)"


def _same_server(host: str) -> str:
    """«www.x», «X» e «x:443» sono lo stesso server."""
    return host.lower().split(":")[0].removeprefix("www.")


def fingerprint_of(text: str) -> str:
    """Impronta del testo normalizzato (maiuscole, spazi e punteggiatura non contano)."""
    norm = re.sub(r"\W+", " ", text.lower()).strip()
    return hashlib.sha256(norm.encode("utf-8")).hexdigest()[:24]


@dataclass
class Fetcher:
    data_dir: Path
    max_requests: int = DEFAULT_MAX_REQUESTS
    clock: Callable[[], float] = time.time
    sleep: Callable[[float], None] = time.sleep
    jitter: Callable[[], float] = lambda: random.uniform(0.0, JITTER_SECONDS)  # noqa: E731
    check_tdmrep: bool = True  # /.well-known/tdmrep.json, once a day per host
    opener: urllib.request.OpenerDirector | None = None
    requests_made: int = 0
    last_headers: dict[str, str] = field(default_factory=dict)  # intestazioni dell'ultima risposta
    _robots: dict[str, RobotsInfo] = field(default_factory=dict)
    _stopped: dict[str, str] = field(default_factory=dict)
    _server_errors: dict[str, int] = field(default_factory=dict)  # 5xx di fila, per host
    _out_this_round: dict[str, str] = field(default_factory=dict)  # host fuori per il giro

    def __post_init__(self) -> None:
        self.data_dir.mkdir(parents=True, exist_ok=True)
        if self.opener is None:
            self.opener = urllib.request.build_opener(_NoRedirect)
        self.log_path = self.data_dir / "registro_richieste.jsonl"
        self.stop_path = self.data_dir / "host_fermati.json"
        self.turns = Turns(clock=self.clock, sleep=self.sleep, jitter=self.jitter)
        self.robots_path = self.data_dir / "robots_cache.json"
        if self.stop_path.exists():
            self._stopped = json.loads(self.stop_path.read_text("utf-8"))

    # -- registro -------------------------------------------------------------------------
    def _log(
        self, url: str, esito: object, nota: str = "", started: str = "", purpose: str = ""
    ) -> None:
        """`quando` è l'istante di PARTENZA della richiesta (la distanza di 10 s si misura lì).
        `scopo` dice a che cosa serviva la richiesta (PURPOSES): serve al conto per notte."""
        row = {
            "quando": started or now_iso(),
            "nome": USER_AGENT,
            "indirizzo": url,
            "scopo": purpose or "?",
            "esito": esito,
        }
        if nota:
            row["nota"] = nota
        with self.log_path.open("a", encoding="utf-8") as handle:
            handle.write(json.dumps(row, ensure_ascii=False) + "\n")

    def content_pages_tonight(self, host: str, now: datetime | None = None) -> int:
        """Pagine di contenuto per i fatti B già chieste a `host` («www.» a parte) nella notte
        di `now`, dal registro delle richieste. Contano le richieste con scopo «fatti_b» che
        non sono un reindirizzamento (anche un errore conta: la richiesta è partita); robots,
        tdmrep e termini non contano. Le righe vecchie senza scopo (o con «?») contano come
        contenuto, tranne robots.txt, tdmrep e pagine legali: vedi `_counts_as_content`."""
        if not self.log_path.exists():
            return 0
        night = night_of(now or datetime.now().astimezone())
        target = facts_b.bare(host)
        count = 0
        for line in self.log_path.read_text("utf-8").splitlines():
            try:
                row = json.loads(line)
                if not _counts_as_content(row) or row.get("esito") in REDIRECTS:
                    continue
                url_host = urllib.parse.urlsplit(str(row.get("indirizzo", ""))).hostname or ""
                if facts_b.bare(url_host) != target:
                    continue
                if night_of(datetime.fromisoformat(str(row["quando"]))) == night:
                    count += 1
            except (ValueError, KeyError, TypeError, AttributeError):
                continue  # riga illeggibile: non si conta
        return count

    def _merge_file(self, path: Path, mine: dict[str, Any]) -> None:
        """Più comandi possono girare insieme: si fonde con il file, non lo si riscrive."""
        current: dict[str, Any] = {}
        if path.exists():
            try:
                current = json.loads(path.read_text("utf-8"))
            except json.JSONDecodeError:
                current = {}
        current.update(mine)
        tmp = path.with_suffix(f".{os.getpid()}.tmp")
        tmp.write_text(json.dumps(current, ensure_ascii=False, indent=1), "utf-8")
        tmp.replace(path)

    def _stop_host(self, host: str, reason: str) -> None:
        """Stops this host only (owner, 10 Dec 2026: no longer the whole domain).

        A host that blocks again on its one retry, 30 days later, stays out for good.
        """
        if host in self._stopped:
            reason = f"{reason}; {FINAL_MARK} (bloccato anche alla riprova)"
        self._stopped[host] = f"{now_iso()} {reason}"
        self._merge_file(self.stop_path, {host: self._stopped[host]})

    def is_stopped(self, host: str) -> str | None:
        """Shared switch, read from the file before EVERY request, for this host only.

        «www.x» and «x» are the same server. A stop older than RETRY_AFTER_DAYS that is not
        final lets one more try through (owner, 10 Dec 2026). A final stop marked DOMAIN_MARK
        also stops every subdomain of its host.

        First of all the lists of the repository (packages/shared/config/external_hosts.py):
        the hosts out for good and the paused ones.
        """
        today = datetime.fromtimestamp(self.clock(), UTC).date()
        if listed := forbidden_reason(host) or paused_reason(host, today):
            return listed
        if self.stop_path.exists():
            try:
                self._stopped.update(json.loads(self.stop_path.read_text("utf-8")))
            except json.JSONDecodeError:
                pass
        bare = host.removeprefix("www.")
        for key in (host, bare, "www." + bare):
            reason = self._stopped.get(key)
            if reason is None:
                continue
            if FINAL_MARK in reason or not self._old_enough_to_retry(reason):
                return reason
        for key, reason in self._stopped.items():
            if FINAL_MARK not in reason or DOMAIN_MARK not in reason:
                continue
            domain = key.removeprefix("www.")
            if bare == domain or bare.endswith("." + domain):
                return reason
        return None

    def _old_enough_to_retry(self, reason: str) -> bool:
        try:
            when = datetime.fromisoformat(reason.split(" ", 1)[0])
        except ValueError:
            return False
        age_days = (self.clock() - when.timestamp()) / 86400
        return age_days >= RETRY_AFTER_DAYS

    # -- una richiesta ---------------------------------------------------------------------
    def _pause(self, host: str, delay: float) -> None:
        """Il turno condiviso da tutti i programmi del computer (scripts/requests/turno.py),
        prenotato prima di aspettare."""
        try:
            self.turns.wait(host, max(MIN_PAUSE_SECONDS, delay))
        except TurnBusyError as err:
            raise Blocked(host, str(err)) from err

    def _count_server_error(self, host: str, status: int, head: str, limit: int) -> str:
        """Conta i 5xx di fila per host; al `limit`-esimo l'host esce per il resto del giro.

        Restituisce la nota da scrivere nel registro (vuota se non succede nulla). Un 5xx con
        una pagina di sfida non si conta: lì chi chiama ferma l'host subito.
        """
        key = host.removeprefix("www.")
        if status < 500:
            self._server_errors.pop(key, None)
            return ""
        if CHALLENGE.search(head):
            return ""
        self._server_errors[key] = self._server_errors.get(key, 0) + 1
        if self._server_errors[key] < limit:
            return ""
        why = f"{limit} errori 5xx di fila" if limit > 1 else f"robots.txt {status} (RFC 9309)"
        note = f"{why}: host fuori per il resto del giro (non è un fermo di 30 giorni)"
        self._out_this_round[key] = note
        return note

    def _raw_get(
        self,
        url: str,
        host: str,
        delay: float,
        accept: str,
        server_error_limit: int = SERVER_ERRORS_PER_ROUND,
        purpose: str = "",
    ) -> tuple[int, str, bytes, str]:
        if reason := forbidden_path_reason(url):
            raise Blocked(host, reason)
        if reason := self._out_this_round.get(host.removeprefix("www.")):
            raise Blocked(host, reason)
        if self.requests_made >= self.max_requests:
            raise CapReached(f"tetto di {self.max_requests} richieste raggiunto")
        self._pause(host, delay)
        assert self.opener is not None
        req = urllib.request.Request(
            url, headers={"User-Agent": USER_AGENT, "Accept": accept, "Accept-Language": "*"}
        )
        self.requests_made += 1
        location = ""
        started = now_iso()
        try:
            with self.opener.open(req, timeout=45) as resp:
                status = resp.status
                ctype = resp.headers.get("Content-Type", "")
                self.last_headers = {k.lower(): v for k, v in resp.headers.items()}
                body = resp.read(MAX_BYTES)
        except urllib.error.HTTPError as err:
            status = err.code
            ctype = err.headers.get("Content-Type", "") if err.headers else ""
            self.last_headers = (
                {k.lower(): v for k, v in err.headers.items()} if err.headers else {}
            )
            location = err.headers.get("Location", "") if err.headers else ""
            body = err.read(20_000) if err.fp else b""
        except Exception as err:  # rete, timeout: una sola prova, nessuna riprova
            self.turns.done(host)
            self._log(url, f"errore {type(err).__name__}", started=started, purpose=purpose)
            raise Blocked(host, f"errore di rete {type(err).__name__}") from err
        self.turns.done(host)
        head = body[:6000].decode("utf-8", "ignore")
        note = self._count_server_error(host, status, head, server_error_limit)
        self._log(url, status, note, started=started, purpose=purpose)
        return status, ctype, body, location

    def _robots_cached(self, host: str) -> tuple[int, str] | None:
        """robots.txt già letto nelle ultime 24 ore (si ricontrolla ogni giorno)."""
        if not self.robots_path.exists():
            return None
        entry = json.loads(self.robots_path.read_text("utf-8")).get(host)
        if entry and time.time() - entry["quando"] < ROBOTS_CACHE_SECONDS:
            return int(entry["status"]), str(entry["text"])
        return None

    def _robots_store(self, host: str, status: int, text: str) -> None:
        cache = json.loads(self.robots_path.read_text("utf-8")) if self.robots_path.exists() else {}
        cache[host] = {"quando": time.time(), "status": status, "text": text[:60_000]}
        self.robots_path.write_text(json.dumps(cache, ensure_ascii=False), "utf-8")

    def _tdmrep_reserved(self, host: str, scheme: str, path: str) -> bool:
        """True if the host's tdmrep.json reserves text and data mining for this path."""
        key = f"{host}#tdmrep"
        cached = self._robots_cached(key)
        if cached:
            status, text = cached
        else:
            url = f"{scheme}://{host}{TDMREP_PATH}"
            status, _, body, _ = self._raw_get(url, host, 0.0, "application/json", purpose="robots")
            text = body.decode("utf-8", "replace")
            # 401/403 on a missing file are common (static hosting answers 403 for any
            # unknown path): the file counts as absent. Only «too many requests» stops.
            if status == 429:
                self._stop_host(host, f"tdmrep.json {status}" + _ban_note(text))
                raise Blocked(host, f"tdmrep.json risponde {status}")
            self._robots_store(key, status, text)
        return status == 200 and tdmrep_reserves(text, path)

    def robots(self, host: str, scheme: str = "https") -> RobotsInfo:
        if reason := self.is_stopped(host):
            raise Blocked(host, f"host fermato: {reason}")
        if host in self._robots:
            return self._robots[host]
        cached = self._robots_cached(host)
        if cached:
            status, text = cached
        else:
            url = f"{scheme}://{host}/robots.txt"
            # un 5xx su robots.txt: nessuna lettura di questo host per il resto del giro
            # (RFC 9309 e packages/infrastructure/web/robots9309.py), non un fermo di 30 giorni
            status, _, body, _ = self._raw_get(url, host, 0.0, "text/plain", 1, "robots")
            text = body.decode("utf-8", "replace")
            if status >= 500 and CHALLENGE.search(text[:6000]):
                self._stop_host(host, f"robots.txt {status}" + _ban_note(text))
                raise Blocked(host, f"robots.txt risponde {status} con una pagina di sfida")
            if status >= 500:
                raise Blocked(host, self._out_this_round[host.removeprefix("www.")])
            if status in (401, 403) or status == 429:
                self._stop_host(host, f"robots.txt {status}")
                raise Blocked(host, f"robots.txt risponde {status}")
            self._robots_store(host, status, text)
        reading = read_robots(status, text)
        if reading.kind == "challenge":
            self._stop_host(host, "robots.txt: pagina di blocco o di verifica" + _ban_note(text))
            raise Blocked(host, "robots.txt risponde con una pagina di blocco: l'host resta fuori")
        if reading.kind == "ambiguous":
            self._stop_host(host, f"robots.txt ambiguo: {reading.reason}")
            raise Blocked(host, f"robots.txt ambiguo ({reading.reason}): l'host resta fuori")
        if reading.info is None:  # a refusal kept in the cache: still a refusal
            raise Blocked(host, reading.reason)
        info = reading.info
        self._robots[host] = info
        return info

    def get(
        self,
        url: str,
        accept: str = "text/html,application/pdf;q=0.9,*/*;q=0.5",
        same_host: bool = False,
        *,
        purpose: str,
    ) -> Page:
        """Una pagina, nel rispetto di tutte le regole. Solleva Blocked o CapReached.

        `purpose` è obbligatorio: ogni lettura dichiara a che cosa serve (vedi PURPOSES). Uno
        scopo che non è nell'elenco solleva ValueError prima di qualsiasi richiesta.

        Con `same_host=True` (ponte degli eventi) un reindirizzamento verso un altro host
        («www.» a parte) ferma la lettura PRIMA della richiesta al nuovo host.

        Con `purpose="fatti_b"` (lettura di contenuto per i fatti B) l'host deve avere già una
        riga ammessa in `host_fatti.json`, anche dopo un reindirizzamento: se no nessuna
        richiesta, nemmeno robots.txt.

        Con `purpose="termini"` l'indirizzo (anche dopo un reindirizzamento) deve essere una
        pagina legale: parola legale nel percorso o `termini_url` della riga dell'host.
        """
        if purpose not in PURPOSES:  # un nome sbagliato non deve aprire nulla
            raise ValueError(f"purpose sconosciuto: {purpose!r} (ammessi: {', '.join(PURPOSES)})")
        current = url
        first = _same_server(urllib.parse.urlsplit(url).hostname or "")
        for _ in range(MAX_REDIRECTS + 1):
            parts = urllib.parse.urlsplit(current)
            host = parts.netloc.lower()
            if parts.scheme not in ("http", "https") or not host:
                raise Blocked(host or current, "indirizzo non valido")
            if reason := self.is_stopped(host):
                raise Blocked(host, f"host fermato: {reason}")
            if purpose == facts_b.PURPOSE:
                rows = facts_b.load_hosts(self.data_dir)
                ok, why = facts_b.admission(host, rows, self.is_stopped)
                if not ok:
                    raise Blocked(host, f"lettura per i fatti B rifiutata: {why}")
                entry = rows.get(facts_b.bare(host), {})
                limit = int(entry.get("max_pagine_notte", MAX_CONTENT_PAGES_PER_NIGHT))
                done = self.content_pages_tonight(host)
                if done >= limit:  # prima della richiesta, anche dopo un reindirizzamento
                    raise CapReached(
                        f"{facts_b.bare(host)}: già {done} pagine di contenuto stanotte (taglio "
                        f"alle {NIGHT_CUT_HOUR}:00), al massimo {limit} per host "
                        "(doc 20 §23.13 condizione 5)"
                    )
            if purpose == "termini" and (why_not := terms_page_reason(current, self.data_dir)):
                raise Blocked(
                    host, why_not
                )  # anche dopo un reindirizzamento, prima della richiesta
            if reason := forbidden_path_reason(current):  # before its robots.txt too
                raise Blocked(host, reason)
            info = self.robots(host, parts.scheme)
            if not info.allowed_parser.can_fetch(ROBOT_NAME, current):
                raise Blocked(host, "robots.txt non permette questa pagina ai programmi")
            if info.ai_input_no:
                raise Blocked(host, f"Content-Signal ai-input=no ({info.signal_line})")
            if self.check_tdmrep and self._tdmrep_reserved(host, parts.scheme, parts.path or "/"):
                raise Blocked(host, "tdmrep.json riserva l'estrazione di testi e dati")
            status, ctype, body, location = self._raw_get(
                current, host, info.crawl_delay, accept, purpose=purpose
            )
            head = body[:6000].decode("utf-8", "ignore")
            if status in (301, 302, 303, 307, 308) and location:
                current = urllib.parse.urljoin(current, location)
                target = urllib.parse.urlsplit(current).hostname or ""
                if same_host and _same_server(target) != first:
                    raise Blocked(
                        target, f"reindirizzato su un altro host: non ammesso ({current})"
                    )
                continue
            if status in (401, 403, 429) or (status >= 500 and CHALLENGE.search(head)):
                self._stop_host(host, f"risposta {status}" + _ban_note(head))
                raise Blocked(host, f"risposta {status}: l'host resta fuori")
            if status == 200 and "html" in ctype.lower() and CHALLENGE.search(head[:3000]):
                self._stop_host(host, "pagina di verifica" + _ban_note(head))
                raise Blocked(host, "pagina di verifica o sfida: l'host resta fuori")
            if status == 200 and page_reserves_mining(
                self.last_headers,
                body[:200_000].decode("utf-8", "ignore") if "html" in ctype.lower() else "",
            ):
                self._stop_host(host, f"riserva TDM o noai nella pagina; {FINAL_MARK}")
                raise Blocked(host, "riserva espressa dell'estrazione di testi e dati o noai")
            page = Page(current, status, ctype, body)
            if status == 200:
                if "html" in ctype.lower() or "xml" in ctype.lower():
                    raw = decode_body(body, ctype)
                    page.title, page.text = html_to_text(raw)
                    page.full_text = html_to_text(raw, keep_chrome=True)[1]
                    if law_text := main_text(urllib.parse.urlsplit(current).netloc.lower(), raw):
                        page.text = law_text
                    page.fingerprint = fingerprint_of(page.text)
                elif "pdf" in ctype.lower():
                    page.text = page.full_text = pdf_text(body)
                    page.fingerprint = fingerprint_of(page.text) if page.text else ""
                    if not page.text:
                        page.note = pdf_empty_reason(body)
                else:
                    page.fingerprint = hashlib.sha256(body).hexdigest()[:24]
            return page
        raise Blocked(urllib.parse.urlsplit(url).netloc, "troppi reindirizzamenti")
