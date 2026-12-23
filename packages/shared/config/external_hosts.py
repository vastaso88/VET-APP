"""External hosts our programs never contact (CLAUDE.md "Richieste a siti
esterni"): a host whose robots.txt forbids the paths we would use is out
for good, for the backend and for the offline importers alike.
"""

from datetime import date
from urllib.parse import urlsplit

# host -> why (neutral, shown in errors and in the importers' stop list)
FORBIDDEN_HOSTS: dict[str, str] = {
    "overpass-api.de": "il suo robots.txt vieta /api/ ai programmi",
    # Letto il 22/12/2026: vieta a tutti i programmi /api/ e i download dei dataset.
    "opendata.comune.bologna.it": "il suo robots.txt vieta /api/ e i download ai programmi",
    # Termini letti da Mappe il 23/12/2026.
    **dict.fromkeys(
        (
            "royalkennelclub.com",
            "thekennelclub.org.uk",
            "crufts.org.uk",
            "westminsterkennelclub.org",
        ),
        "termini: vietano scraping o mezzi automatici",
    ),
    # The source registry may still cite Merck for people («discovery only»): no program reads it.
    **dict.fromkeys(
        ("merckvetmanual.com", "merck.com"),
        "termini: vietano robot, scraper e programmi automatici, 23/12/2026",
    ),
    **dict.fromkeys(
        ("akc.org", "rsce.es"), "termini: vietano i mezzi automatici, 2/12/2026 (Normativa)"
    ),
}


def forbidden_reason(url_or_host: str) -> str | None:
    """Why `url_or_host` (a URL or a bare host name) may not be contacted,
    or None. Subdomains count: z.overpass-api.de is overpass-api.de."""
    text = url_or_host.strip().lower()
    host = urlsplit(text).hostname if "://" in text else text.split(":", 1)[0]
    if not host:
        return None
    for forbidden, reason in FORBIDDEN_HOSTS.items():
        if host == forbidden or host.endswith("." + forbidden):
            return reason
    return None


# -- Temporary stops (a 403, a 429 or a challenge): kept apart from the permanent bans above.
# host -> (why, first day on which the one retry may be made). Without a day (None) nothing
# retries by itself: the host is out until a person removes the line.
PAUSED_HOSTS: dict[str, tuple[str, date | None]] = {
    # 403 on 23/12/2026; the retry is made by hand by Normativa, under the same name.
    "garanteprivacy.it": ("riprova manuale di Normativa dal 23/01/2027", None),
    # 403 on robots.txt on 22/12/2026 (Mappe, municipal dog parks). One retry only, by hand,
    # same name and pace, allowed from 22/01/2027; if it blocks again the host moves to
    # FORBIDDEN_HOSTS. No stop lifts by itself.
    "dati.comune.milano.it": (
        "HTTP 403 su robots.txt il 22/12/2026; riprova manuale dal 22/01/2027",
        None,
    ),
}


# The one retry made by hand (python -m scripts.requests.turno --riprova-manuale): the first
# day it is allowed and the name it is made under, the same that got blocked. It opens one
# request only; the line in PAUSED_HOSTS is removed (or moved to FORBIDDEN_HOSTS) by hand.
MANUAL_RETRY: dict[str, tuple[date, str]] = {
    "garanteprivacy.it": (date(2027, 1, 23), "QuokkaNormativa/0.1"),
    "dati.comune.milano.it": (date(2027, 1, 22), "QuokkaImport/1.0"),
}


def paused_entry(url_or_host: str) -> str | None:
    """The host of PAUSED_HOSTS that covers `url_or_host` (itself or a parent), or None."""
    text = url_or_host.strip().lower()
    host = urlsplit(text).hostname if "://" in text else text.split(":", 1)[0]
    if not host:
        return None
    return next((p for p in PAUSED_HOSTS if host == p or host.endswith("." + p)), None)


def paused_reason(url_or_host: str, today: date) -> str | None:
    """Why `url_or_host` may not be contacted on `today`, or None. Subdomains count."""
    text = url_or_host.strip().lower()
    host = urlsplit(text).hostname if "://" in text else text.split(":", 1)[0]
    if not host:
        return None
    for paused, (reason, retry_from) in PAUSED_HOSTS.items():
        if not (host == paused or host.endswith("." + paused)):
            continue
        if retry_from is None:
            return f"{reason}; nessuna richiesta finché la riga non viene tolta"
        if today < retry_from:
            return f"{reason}; nessuna richiesta prima del {retry_from:%d/%m/%Y}"
    return None
