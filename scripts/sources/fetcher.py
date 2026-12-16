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
from collections.abc import Callable, Iterator
from contextlib import contextmanager
from dataclasses import dataclass, field
from datetime import datetime
from html.parser import HTMLParser
from pathlib import Path
from typing import Any

from scripts.sources.robots9309 import Robots9309

USER_AGENT = (
    "QuokkaCercafonti/0.1 (lettura rispettosa di fonti pubbliche; una richiesta alla volta)"
)
ROBOT_NAME = "QuokkaCercafonti"
# A human pace (owner, 10 Dec 2026): at least 30 s between two requests to the same site,
# plus a random wait of up to 15 s, and at least 5 s between any two requests at all.
MIN_PAUSE_SECONDS = 30.0
JITTER_SECONDS = 15.0
GLOBAL_PAUSE_SECONDS = 5.0
_GLOBAL_KEY = "*"
# A blocked site gets one more try after this many days; a second block is final.
RETRY_AFTER_DAYS = 30
FINAL_MARK = "definitivo"
# Option of a final stop: the whole domain, i.e. the host and every «*.host» (Orchestratore,
# 13 Dec 2026: terms whose express ban covers the linked sites, e.g. apple.com). Blocks and
# challenges still stop one host only (owner, 10 Dec 2026).
DOMAIN_MARK = "tutto il dominio: sì"
# Machine-readable reservation of text and data mining (TDMRep, W3C CG) and «noai»: an
# express ban, never retried (doc 20 §23.13, 10 Dec 2026).
TDMREP_PATH = "/.well-known/tdmrep.json"
_META_TAG = re.compile(r"<meta\b[^>]*>", re.IGNORECASE)
_META_ATTR = re.compile(r"""([a-z-]+)\s*=\s*(?:"([^"]*)"|'([^']*)'|([^\s>]+))""", re.IGNORECASE)
_NOAI = re.compile(r"\bnoai\b", re.IGNORECASE)


def page_reserves_mining(headers: dict[str, str], html: str) -> bool:
    """Express reservation in a page: `tdm-reservation: 1` or «noai» (header or meta).

    Meta attributes are read in any order, anywhere in the page's first 200 kB.
    """
    if headers.get("tdm-reservation", "").strip() == "1":
        return True
    if _NOAI.search(headers.get("x-robots-tag", "")):
        return True
    for tag in _META_TAG.findall(html):
        attrs = {m[0].lower(): (m[1] or m[2] or m[3]) for m in _META_ATTR.findall(tag)}
        name = attrs.get("name", "").strip().lower()
        content = attrs.get("content", "")
        if name == "tdm-reservation" and content.strip() == "1":
            return True
        if (name == "robots" or name.endswith("bot")) and _NOAI.search(content):
            return True
    return False


# A block page that says programs are not allowed is an express ban: no retry.
EXPRESS_BAN = re.compile(
    r"programmi non (?:sono )?ammessi|accesso automatico (?:non (?:è )?consentito|vietato)"
    r"|automated (?:access|requests?|queries) (?:is |are )?(?:not (?:permitted|allowed)|prohibited)"
    r"|bots? (?:are |is )?not (?:permitted|allowed)|scraping is (?:not permitted|prohibited)",
    re.IGNORECASE,
)


def _ban_note(text: str) -> str:
    return f"; {FINAL_MARK} (divieto espresso nella pagina)" if EXPRESS_BAN.search(text) else ""


MAX_BYTES = 6_000_000
MAX_REDIRECTS = 3
ROBOTS_CACHE_SECONDS = 24 * 3600
DEFAULT_MAX_REQUESTS = 150

CHALLENGE = re.compile(
    r"just a moment|captcha|are you human|verify you are|access denied|request unsuccessful"
    r"|enable javascript and cookies|incapsula|attention required|cf-chl|checking your browser"
    r"|pardon our interruption|bot detection"
    # Firewall pages that answer 200 (F5 and similar; a government site, 9 Dec 2026).
    r"|request rejected|the requested url was rejected",
    re.IGNORECASE,
)


class Blocked(Exception):
    """Il sito ha detto no (robots, sfida, 403/429): nessuna riprova, nessun altro strumento."""

    def __init__(self, host: str, reason: str) -> None:
        super().__init__(f"{host}: {reason}")
        self.host = host
        self.reason = reason


class CapReached(Exception):
    """Tetto di richieste del giro raggiunto."""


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


@dataclass
class RobotsInfo:
    allowed_parser: Robots9309
    crawl_delay: float = 0.0
    ai_train_no: bool = False
    ai_input_no: bool = False
    signal_line: str = ""
    present: bool = True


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


def pdf_text(body: bytes) -> str:
    """Testo di un PDF con `pdftotext` (se manca, testo vuoto: la fonte non viene letta)."""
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
            return ""
    text = proc.stdout.decode("utf-8", "replace")
    text = re.sub(r"[ \t ]+", " ", text)
    return re.sub(r"\n\s*\n+", "\n", text).strip()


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
    _last: dict[str, float] = field(default_factory=dict)
    _robots: dict[str, RobotsInfo] = field(default_factory=dict)
    _stopped: dict[str, str] = field(default_factory=dict)

    def __post_init__(self) -> None:
        self.data_dir.mkdir(parents=True, exist_ok=True)
        if self.opener is None:
            self.opener = urllib.request.build_opener(_NoRedirect)
        self.log_path = self.data_dir / "registro_richieste.jsonl"
        self.stop_path = self.data_dir / "host_fermati.json"
        self.last_path = self.data_dir / "ultima_richiesta.json"
        if self.last_path.exists():  # la pausa vale anche tra un comando e il successivo
            self._last = {
                k: float(v) for k, v in json.loads(self.last_path.read_text("utf-8")).items()
            }
        self.robots_path = self.data_dir / "robots_cache.json"
        if self.stop_path.exists():
            self._stopped = json.loads(self.stop_path.read_text("utf-8"))

    # -- registro -------------------------------------------------------------------------
    def _log(self, url: str, esito: object, nota: str = "", started: str = "") -> None:
        """`quando` è l'istante di PARTENZA della richiesta (la distanza di 10 s si misura lì)."""
        row = {
            "quando": started or now_iso(),
            "nome": USER_AGENT,
            "indirizzo": url,
            "esito": esito,
        }
        if nota:
            row["nota"] = nota
        with self.log_path.open("a", encoding="utf-8") as handle:
            handle.write(json.dumps(row, ensure_ascii=False) + "\n")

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

    def _save_last(self, host: str) -> None:
        """Registra l'istante di fine richiesta, senza mai riportare indietro un turno prenotato."""
        key = host.removeprefix("www.")
        with self._slot_lock(host):
            current = float(self._disk_last().get(key, -1e9))
            self._merge_file(self.last_path, {key: max(current, self._last[key])})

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
        """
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
    @contextmanager
    def _slot_lock(self, host: str) -> Iterator[None]:
        lock = self.last_path.with_suffix(".lock")
        for _ in range(400):
            try:
                handle = os.open(lock, os.O_CREAT | os.O_EXCL | os.O_WRONLY)
                break
            except FileExistsError:
                try:
                    if time.time() - lock.stat().st_mtime > 20:  # lock di un comando morto
                        lock.unlink(missing_ok=True)
                except FileNotFoundError:
                    pass
                time.sleep(0.05)
        else:
            raise Blocked(host, "prenotazione del turno non riuscita")
        try:
            yield
        finally:
            os.close(handle)
            lock.unlink(missing_ok=True)

    def _disk_last(self) -> dict[str, Any]:
        if self.last_path.exists():
            try:
                data: dict[str, Any] = json.loads(self.last_path.read_text("utf-8"))
                return data
            except json.JSONDecodeError:
                return {}
        return {}

    def _pause(self, host: str, delay: float) -> None:
        """Prenota il prossimo turno sull'host in modo atomico tra tutti i comandi in corso.

        Senza prenotazione due comandi che partono insieme leggerebbero lo stesso «ultimo
        turno» e colpirebbero l'host nello stesso istante: il turno si scrive PRIMA di aspettare.
        """
        gap = max(MIN_PAUSE_SECONDS, delay) + max(0.0, self.jitter())
        host = host.removeprefix("www.")  # «www.x» e «x» sono lo stesso server
        with self._slot_lock(host):
            disk = self._disk_last()
            last = max(self._last.get(host, -1e9), float(disk.get(host, -1e9)))
            last_any = max(self._last.get(_GLOBAL_KEY, -1e9), float(disk.get(_GLOBAL_KEY, -1e9)))
            now = self.clock()
            slot = max(now, last + gap, last_any + GLOBAL_PAUSE_SECONDS)
            self._last[host] = slot
            self._last[_GLOBAL_KEY] = slot
            self._merge_file(self.last_path, {host: slot, _GLOBAL_KEY: slot})
        if slot > now:
            self.sleep(slot - now)

    def _raw_get(
        self, url: str, host: str, delay: float, accept: str
    ) -> tuple[int, str, bytes, str]:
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
            self._last[host.removeprefix("www.")] = self.clock()
            self._save_last(host)
            self._log(url, f"errore {type(err).__name__}", started=started)
            raise Blocked(host, f"errore di rete {type(err).__name__}") from err
        self._last[host.removeprefix("www.")] = self.clock()
        self._save_last(host)
        self._log(url, status, started=started)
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
            status, _, body, _ = self._raw_get(url, host, 0.0, "application/json")
            text = body.decode("utf-8", "replace")
            # 401/403 on a missing file are common (static hosting answers 403 for any
            # unknown path): the file counts as absent. Only «too many requests» stops.
            if status == 429:
                self._stop_host(host, f"tdmrep.json {status}" + _ban_note(text))
                raise Blocked(host, f"tdmrep.json risponde {status}")
            self._robots_store(key, status, text)
        if status != 200:
            return False
        try:
            rules = json.loads(text)
        except ValueError:
            return False
        for rule in rules if isinstance(rules, list) else [rules]:
            if not isinstance(rule, dict) or str(rule.get("tdm-reservation", "0")).strip() != "1":
                continue
            location = str(rule.get("location", "/*")) or "/*"
            if re.match("^" + re.escape(location).replace(r"\*", ".*"), path):
                return True
        return False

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
            status, _, body, _ = self._raw_get(url, host, 0.0, "text/plain")
            text = body.decode("utf-8", "replace")
            if status in (401, 403) or status == 429 or status >= 500:
                self._stop_host(host, f"robots.txt {status}")
                raise Blocked(host, f"robots.txt risponde {status}")
            self._robots_store(host, status, text)
        is_file = status == 200 and not re.search(r"<html|<!doctype", text[:300], re.IGNORECASE)
        # A block page served in place of robots.txt is a block, never «no robots.txt»
        # (a government site, 9 Dec 2026). A real file names its robots, so a line such as
        # «Disallow: /captcha» does not trip it.
        names_robots = re.search(r"(?im)^\s*user-agent\s*:", text)
        if status == 200 and not names_robots and CHALLENGE.search(text[:3000]):
            self._stop_host(host, "robots.txt: pagina di blocco o di verifica" + _ban_note(text))
            raise Blocked(host, "robots.txt risponde con una pagina di blocco: l'host resta fuori")
        parser = Robots9309(text if is_file else "")
        info = RobotsInfo(parser)
        if is_file:
            if parser.ambiguous:  # file ambiguo o illeggibile: stop (doc 20 §23.1)
                self._stop_host(host, f"robots.txt ambiguo: {parser.reason}")
                raise Blocked(host, f"robots.txt ambiguo ({parser.reason}): l'host resta fuori")
            delays = re.findall(r"(?im)^\s*crawl-delay:\s*(\d+(?:\.\d+)?)", text)
            info.crawl_delay = float(delays[0]) if delays else 0.0
            signals = re.findall(r"(?im)^\s*content-signal:\s*(.+)$", text)
            info.signal_line = signals[0].strip() if signals else ""
            info.ai_train_no = bool(re.search(r"ai-train\s*=\s*no", " ".join(signals), re.I))
            info.ai_input_no = bool(re.search(r"ai-input\s*=\s*no", " ".join(signals), re.I))
        else:  # nessun robots.txt (404 e simili): nessun divieto dichiarato
            info.present = False
        self._robots[host] = info
        return info

    def get(self, url: str, accept: str = "text/html,application/pdf;q=0.9,*/*;q=0.5") -> Page:
        """Una pagina, nel rispetto di tutte le regole. Solleva Blocked o CapReached."""
        current = url
        for _ in range(MAX_REDIRECTS + 1):
            parts = urllib.parse.urlsplit(current)
            host = parts.netloc.lower()
            if parts.scheme not in ("http", "https") or not host:
                raise Blocked(host or current, "indirizzo non valido")
            if reason := self.is_stopped(host):
                raise Blocked(host, f"host fermato: {reason}")
            info = self.robots(host, parts.scheme)
            if not info.allowed_parser.can_fetch(ROBOT_NAME, current):
                raise Blocked(host, "robots.txt non permette questa pagina ai programmi")
            if info.ai_input_no:
                raise Blocked(host, f"Content-Signal ai-input=no ({info.signal_line})")
            if self.check_tdmrep and self._tdmrep_reserved(host, parts.scheme, parts.path or "/"):
                raise Blocked(host, "tdmrep.json riserva l'estrazione di testi e dati")
            status, ctype, body, location = self._raw_get(current, host, info.crawl_delay, accept)
            head = body[:6000].decode("utf-8", "ignore")
            if status in (301, 302, 303, 307, 308) and location:
                current = urllib.parse.urljoin(current, location)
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
                else:
                    page.fingerprint = hashlib.sha256(body).hexdigest()[:24]
            return page
        raise Blocked(urllib.parse.urlsplit(url).netloc, "troppi reindirizzamenti")
