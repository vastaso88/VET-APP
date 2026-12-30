"""Calendari di eventi: il «ponte» e il V-F (doc 20 §23.12, decisione del proprietario 2/12/2026).

Il programma legge da un calendario SOLO i fatti, host per host, e solo se l'host è scritto dalla
Normativa in uno di due file. Campi: nome, date, città e Paese, sede, collegamento; l'organizzatore
SOLO per il V-F, mai per il ponte (decisione del proprietario del 2/12, campi allineati dalla
Normativa il 23/12: il codice lo toglie al ponte anche se il file lo elencasse):

- `host_ponte.json`: federazioni con una clausola «non riprodurre»; scade al più tardi il
  31/3/2027, poi l'host torna R da solo;
- `host_eventi_vf.json`: federazioni senza nessuna clausola da superare (V-F), con ricontrollo
  ogni 90 giorni.

Regole che il codice fa rispettare: niente host fuori dai due file o con `"uso"` diverso da
«fatti»; `host_fermati.json` vince su tutto; un host con `divieto_automatico` non si ammette mai;
ogni giro rilegge `robots.txt` (il Fetcher) e i segnali `tdm-reservation` e `Content-Signal`
(se ci sono, l'host esce); una pagina per volta, al massimo `max_pagine_notte` a notte; stop se la
pagina chiede un accesso con credenziali; si scrivono solo i `campi` ammessi; senza
`collegamento` non c'è l'indirizzo dell'evento; con `"uso": "ritirato"` gli eventi dell'ente si
tolgono entro 24 ore. Mai `WebFetch` né il browser: solo il Fetcher del progetto.

Campo facoltativo `collegamento_solo_home` (booleano) in tutti e due i file: con `true` il
`source_url` di un evento può essere solo la home dell'host (schema + host + «/»), mai una
pagina interna; senza il campo (o con `false`) vale il controllo di sempre.
"""

from __future__ import annotations

import json
import re
from collections.abc import Callable
from datetime import date, timedelta
from pathlib import Path
from typing import Any
from urllib.parse import urlparse

from packages.core.domain.events.rules import EVENTS_BRIDGE_HOSTS, EVENTS_BRIDGE_LAST_DAY
from scripts.sources import product_notes
from scripts.sources.fetcher import Blocked, Fetcher

BRIDGE_FILE = "host_ponte.json"
VF_FILE = "host_eventi_vf.json"
EXCLUDED_FILE = "host_eventi_esclusi.json"  # lo scrive il programma: segnali, accessi, blocchi
LOG_FILE = "registro_eventi.jsonl"
BRIDGE_LAST_DAY = EVENTS_BRIDGE_LAST_DAY  # one date for the reader, eventi-valida and the import
DEFAULT_MAX_PAGES = 5
DEFAULT_RECHECK_DAYS = 90

# campo ammesso nel file `host_*.json` -> campi del file curato che può scrivere
FIELD_MAP: dict[str, tuple[str, ...]] = {
    "nome": ("title",),
    "date": ("starts_on", "ends_on"),
    "citta_paese": ("country", "region", "city", "province_code"),
    "sede": ("venue_name",),
    "organizzatore": ("organizer_name",),
    "collegamento": ("source_url",),
}
# campi che il ponte non ammette mai, anche se `host_ponte.json` li elencasse
BRIDGE_NEVER = frozenset({"organizzatore"})
# campi tecnici del file curato: non vengono dal sito (o sono nostri)
TECHNICAL_FIELDS = frozenset(
    {
        "slug",
        "event_type",
        "level",
        "level_basis",
        "level_proposed",
        "level_note",
        "species",
        "verified_on",
        "verification_note",
        "status",
        "description",  # parole nostre, mai il testo del sito
    }
)
MAX_DESCRIPTION = 220
_LOGIN = re.compile(r"""type\s*=\s*["']?password""", re.IGNORECASE)


def bare(host: str) -> str:
    return host.lower().split(":")[0].removeprefix("www.")


def load_hosts(data_dir: Path) -> dict[str, dict[str, Any]]:
    """Gli host dei due file, con `_file` («ponte» o «vf»). Il ponte vince sul V-F."""
    out: dict[str, dict[str, Any]] = {}
    for name, kind in ((VF_FILE, "vf"), (BRIDGE_FILE, "ponte")):
        path = data_dir / name
        if not path.exists():
            continue
        data: dict[str, Any] = json.loads(path.read_text("utf-8"))
        for host, entry in data.items():
            out[bare(host)] = {**entry, "_file": kind, "_host": host}
    return out


def load_excluded(data_dir: Path) -> dict[str, str]:
    path = data_dir / EXCLUDED_FILE
    if not path.exists():
        return {}
    data: dict[str, str] = json.loads(path.read_text("utf-8"))
    return data


def exclude(data_dir: Path, host: str, reason: str, today: date) -> None:
    excluded = load_excluded(data_dir)
    excluded[bare(host)] = f"{today.isoformat()}: {reason}"
    (data_dir / EXCLUDED_FILE).write_text(
        json.dumps(excluded, ensure_ascii=False, indent=1), "utf-8"
    )


def admission(
    host: str,
    hosts: dict[str, dict[str, Any]],
    today: date,
    stopped: Callable[[str], str | None],
    excluded: dict[str, str] | None = None,
) -> tuple[bool, str]:
    """(ammesso, motivo). Un host che non è nei due file non si legge."""
    entry = hosts.get(bare(host))
    if entry is None:
        return False, "host non ammesso: non è in host_ponte.json né in host_eventi_vf.json"
    if entry.get("uso") != "fatti":
        return False, f"uso «{entry.get('uso')}»: non ammesso"
    if entry.get("divieto_automatico"):
        return False, "i termini vietano gli strumenti automatici: non si ammette mai"
    if reason := stopped(host):
        return False, f"host fermato ({reason}): host_fermati.json vince"
    if excluded and bare(host) in excluded:
        return False, f"host uscito dal programma ({excluded[bare(host)]})"
    if entry["_file"] == "ponte":
        expires = entry.get("scade_il")
        if not expires:
            return False, "il ponte richiede «scade_il»"
        limit = min(date.fromisoformat(expires), BRIDGE_LAST_DAY)
        if today > limit:
            return False, f"ponte scaduto il {limit.isoformat()}: l'host torna R"
    else:
        read_on = entry.get("letto_il", "")[:10]
        days = int(entry.get("ricontrollo_giorni", DEFAULT_RECHECK_DAYS))
        if not read_on or today > date.fromisoformat(read_on) + timedelta(days=days):
            return False, "ricontrollo di 90 giorni scaduto: serve il via della Normativa"
    return True, "ok"


def pages_tonight(data_dir: Path, host: str, today: date) -> int:
    path = data_dir / LOG_FILE
    if not path.exists():
        return 0
    count = 0
    for line in path.read_text("utf-8").splitlines():
        row = json.loads(line)
        if row.get("data") == today.isoformat() and bare(row.get("host", "")) == bare(host):
            count += 1
    return count


def read_event_page(
    fetcher: Fetcher,
    data_dir: Path,
    url: str,
    today: date | None = None,
    save_html: Path | None = None,
) -> tuple[str, str | None]:
    """Una pagina di calendario di un host ammesso: («OK», testo) oppure («STOP: …», None)."""
    today = today or date.today()
    parts = urlparse(url)
    host = (parts.hostname or "").lower()
    hosts = load_hosts(data_dir)
    ok, reason = admission(host, hosts, today, fetcher.is_stopped, load_excluded(data_dir))
    if not ok:
        return f"STOP: {reason}", None
    entry = hosts[bare(host)]
    limit = int(entry.get("max_pagine_notte", DEFAULT_MAX_PAGES))
    if pages_tonight(data_dir, host, today) >= limit:
        return f"STOP: al massimo {limit} pagine a notte per questo host", None
    try:
        # robots.txt, Content-Signal, tdmrep, ritmo, registro, stop; mai su un altro host
        page = fetcher.get(url, same_host=True, purpose="eventi")
    except Blocked as err:
        if err.reason.startswith("reindirizzato su un altro host"):
            return f"STOP: {err.reason}", None
        if "riserva" not in err.reason and "tdmrep" not in err.reason:
            raise
        # The Fetcher already stops the host for an express TDM reservation or «noai».
        exclude(data_dir, host, f"tdm-reservation: {err.reason}", today)
        return f"STOP: tdm-reservation ({err.reason}) (l'host esce)", None
    with (data_dir / LOG_FILE).open("a", encoding="utf-8") as log:
        log.write(json.dumps({"data": today.isoformat(), "host": bare(host), "url": url}) + "\n")
    if bare(urlparse(page.url).hostname or "") != bare(host):  # seconda difesa
        return "STOP: la pagina arriva da un altro host: non ammesso", None
    raw = page.body.decode("utf-8", "replace")
    if save_html is not None:  # solo per trovare i collegamenti ai calendari dei Paesi
        save_html.write_text(raw, "utf-8")
    signals = product_notes.reservation_signals(fetcher.last_headers, raw)
    if signals:
        exclude(data_dir, host, "; ".join(signals), today)
        return "STOP: " + "; ".join(signals) + " (l'host esce)", None
    if _LOGIN.search(raw) or "/login" in (urlparse(page.url).path or "").lower():
        exclude(data_dir, host, "la pagina chiede un accesso con credenziali", today)
        return "STOP: la pagina chiede un accesso con credenziali (l'host esce)", None
    if page.status != 200:
        return f"STOP: risposta {page.status}", None
    # alcune pagine hanno il corpo dentro elementi che l'estrattore scarta come «cornice»
    text = page.text if len(page.text) > 1500 else (page.full_text or page.text)
    if not text.strip():  # mai un «OK» con un testo vuoto
        return f"STOP: testo vuoto ({page.note or 'nessun testo nella pagina'})", None
    return "OK", text


def is_home(url: str, host: str | None = None) -> bool:
    """Vero solo per «schema://host/»: niente percorso, query, frammento o credenziali."""
    parts = urlparse(url)
    if parts.scheme not in ("http", "https") or not parts.hostname:
        return False
    if parts.path != "/" or parts.params or parts.query or parts.fragment:
        return False
    if parts.username or parts.password or url.endswith(("?", "#")):
        return False
    return host is None or bare(parts.hostname) == bare(host)


def validate_event(event: dict[str, Any], entry: dict[str, Any]) -> list[str]:
    """Perché un evento curato non rispetta i campi ammessi dell'ente."""
    allowed = set(TECHNICAL_FIELDS)
    for field in entry.get("campi", []):
        if field in BRIDGE_NEVER and entry.get("_file") == "ponte":
            continue  # l'organizzatore solo per il V-F
        allowed.update(FIELD_MAP.get(field, ()))
    problems: list[str] = []
    extra = sorted(set(event) - allowed)
    if extra:
        problems.append(f"campi non ammessi per questo host: {', '.join(extra)}")
    if not entry.get("collegamento", True) and "source_url" in event:
        problems.append("l'ente non permette il collegamento: niente source_url")
    if (
        entry.get("collegamento_solo_home") is True
        and "source_url" in event
        and not is_home(str(event["source_url"]), entry.get("_host"))
    ):
        problems.append(
            "l'ente ammette il collegamento solo alla home: source_url = schema://host/"
        )
    if len(str(event.get("description", ""))) > MAX_DESCRIPTION:
        problems.append(f"description oltre {MAX_DESCRIPTION} caratteri: parole nostre, brevi")
    return problems


def validate_events(
    events: list[dict[str, Any]],
    hosts: dict[str, dict[str, Any]],
    today: date | None = None,
) -> dict[str, list[str]]:
    """Per slug: i problemi (vuoto se va bene). L'host viene dal `source_url`.
    Con `today`, un evento di un host del ponte scaduto (sua «scade_il» o fine del ponte)
    va tolto, come per l'import."""
    out: dict[str, list[str]] = {}
    for event in events:
        slug = str(event.get("slug", "?"))
        host = bare(urlparse(str(event.get("source_url", ""))).hostname or "")
        entry = hosts.get(host)
        if entry is None:
            out[slug] = [f"{host or 'senza indirizzo'}: host non ammesso per gli eventi"]
        elif entry.get("uso") != "fatti":
            out[slug] = [f"uso «{entry.get('uso')}»: da togliere"]
        else:
            out[slug] = validate_event(event, entry)
            if today is not None and entry.get("_file") == "ponte":
                expires = entry.get("scade_il")
                limit = min(date.fromisoformat(expires), BRIDGE_LAST_DAY) if expires else None
                if limit is None or today > limit:
                    when = limit.isoformat() if limit else "senza «scade_il»"
                    out[slug].append(f"ponte scaduto ({when}): l'evento va tolto entro 24 ore")
    return out


def unregistered_bridge_hosts(hosts: dict[str, dict[str, Any]]) -> list[str]:
    """Host del ponte con «uso: fatti» che il repository non conosce (EVENTS_BRIDGE_HOSTS):
    il controllo automatico della fine del ponte non li vedrebbe."""
    return sorted(
        h
        for h, e in hosts.items()
        if e.get("_file") == "ponte" and e.get("uso") == "fatti" and h not in EVENTS_BRIDGE_HOSTS
    )


def withdrawn_hosts(hosts: dict[str, dict[str, Any]]) -> list[str]:
    """Host con `"uso": "ritirato"`: i loro eventi vanno tolti entro 24 ore."""
    return sorted(h for h, e in hosts.items() if e.get("uso") == "ritirato")
