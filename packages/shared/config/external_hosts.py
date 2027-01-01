"""External hosts our programs never contact (CLAUDE.md "Richieste a siti
esterni"): a host whose robots.txt forbids the paths we would use is out
for good, for the backend and for the offline importers alike.
"""

import posixpath
import re
from datetime import date
from typing import NamedTuple
from urllib.parse import unquote, urlsplit

# host -> why (neutral, shown in errors and in the importers' stop list)
FORBIDDEN_HOSTS: dict[str, str] = {
    "overpass-api.de": "il suo robots.txt vieta /api/ ai programmi",
    # Letto dal nostro controllo il 30/12/2026 (prova su GitHub): i file .osm.pbf sono vietati. Da
    # togliere solo con un permesso scritto.
    "download.geofabrik.de": "il suo robots.txt vieta i file ai programmi",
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
    "merckvetmanual.com": (
        "termini di merck.com (sito USA): vietano robot, scraper e programmi automatici, 23/12/2026"
    ),
    "merck.com": "termini: vietano robot, scraper e programmi automatici, 23/12/2026",
    # No terms of its own: it refers to the terms of the country's MSD site.
    "msdvetmanual.com": (
        "il manuale rimanda ai siti MSD dei Paesi; i termini del sito italiano vietano i "
        "programmi, 24/12/2026 (Normativa)"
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


# -- Some addresses of a host that is otherwise read: host -> (beginnings of the path, why).
# Checked by every reader that knows the address, with subdomains as above.
FORBIDDEN_PATHS: dict[str, tuple[tuple[str, ...], str]] = {
    # PMC terms: articles are downloaded only through its own services, never from the site
    # by a program. robots.txt and the pages of the terms and tools stay readable.
    "pmc.ncbi.nlm.nih.gov": (
        ("/articles/",),
        "termini di PMC: nessun programma legge le pagine d'articolo del sito, 23/12/2026",
    ),
    # The old address of the same articles (it redirects to the host above).
    "www.ncbi.nlm.nih.gov": (
        ("/pmc/articles/",),
        "termini di PMC: nessun programma legge le pagine d'articolo del sito, 23/12/2026",
    ),
}


def forbidden_path_reason(url: str) -> str | None:
    """Why this address may not be asked although its host may, or None. Takes a URL, with
    or without scheme; a bare host name has no path and is never refused here."""
    text = url.strip()
    parts = urlsplit(text if "://" in text else f"https://{text}")
    host = parts.hostname or ""
    # as a server would read it: decoded, without doubled slashes or dot segments
    path = re.sub(r"/{2,}", "/", unquote(parts.path)).lower()
    if path:
        path = posixpath.normpath(path) + ("/" if path.endswith("/") else "")
    for listed, (prefixes, reason) in FORBIDDEN_PATHS.items():
        if (host == listed or host.endswith("." + listed)) and path.startswith(prefixes):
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
    # 403 on robots.txt on 24/12/2026 (search for news sources: Kodami).
    "www.fanpage.it": (
        "HTTP 403 su robots.txt il 24/12/2026; riprova manuale dal 23/01/2027",
        None,
    ),
    # 429 at its second request on 25/12/2026 (search for news sources).
    "www.efsa.europa.eu": (
        "HTTP 429 su tdmrep.json il 25/12/2026; riprova manuale dal 24/01/2027",
        None,
    ),
}


# The one retry made by hand (python -m scripts.requests.turno --riprova-manuale): the first
# day it is allowed and the name it is made under, the same that got blocked. It opens one
# request (robots.txt); where the block was on a page, `follow_up_allowed` opens one more,
# within 15 minutes. The line in PAUSED_HOSTS is removed (or moved to FORBIDDEN_HOSTS) by hand.
class ManualRetry(NamedTuple):
    first_day: date
    name: str
    follow_up_allowed: bool = False


# The keys are the exact host names that were blocked: the retry accepts no other spelling.
# (PAUSED_HOSTS above still covers every subdomain.)
MANUAL_RETRY: dict[str, ManualRetry] = {
    # robots.txt answered 200 on 22/12/2026, the 403 came from a page (Normativa, 23/12)
    "www.garanteprivacy.it": ManualRetry(date(2027, 1, 23), "QuokkaNormativa/0.1", True),
    # the block was on robots.txt itself: nothing else to try
    "dati.comune.milano.it": ManualRetry(date(2027, 1, 22), "QuokkaImport/1.0"),
    # as above (search for news sources)
    "www.fanpage.it": ManualRetry(date(2027, 1, 23), "QuokkaNews/1.0"),
    # robots.txt answered 200 on 25/12/2026, the 429 came at the next request; a second
    # request, as for the Garante, only after an opinion of its own
    "www.efsa.europa.eu": ManualRetry(date(2027, 1, 24), "QuokkaNews/1.0"),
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
