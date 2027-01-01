"""The page «Fonti e licenze», generated from the chat's notes (docs/compliance/20 §4.3, §4.5).

The list comes from `chat_sources()` in packages/core, the single source of truth: the page
cannot fall behind the notes, and tests/unit/test_site_sources_page.py fails when the committed
HTML differs from what this module writes. Importing it needs the project's Python (pydantic):
run the site build with `uv run python apps/site/tools/build.py`.

Every required field that nobody has recorded is written as «[da verificare: …]»: the release
build refuses the page while one is left (build.py, page_problems).
"""

from __future__ import annotations

import html
import sys
from collections.abc import Sequence
from pathlib import Path
from typing import Any

# Normativa's opening text (§4.3), verbatim (the sentence on licences and «fatti riscritti»
# approved by the owner on 21/12/2026); {contact} is the site's contact link, [DATA_FONTI]
# the date this list was last updated (QUOKKA_SITE_DATA_FONTI in a release build). It is not
# [DATA], the date of the legal texts: a new source must not re-date the privacy notice.
INTRO = (
    "Nell'app Quokka le risposte le dà un'intelligenza artificiale, che può sbagliare. Alcune "
    "risposte usano anche informazioni tratte dai documenti elencati qui sotto (leggi e atti "
    "ufficiali, guide di enti pubblici, articoli scientifici ad accesso aperto): una risposta può "
    "usarne uno, più d'uno o nessuno, e la chat non dice quale. Li riassumiamo o traduciamo "
    "nei limiti delle loro licenze; dove non c'è una licenza aperta, riportiamo solo i fatti e li "
    "riscriviamo con parole nostre. Per questo ogni voce dice «riassunto», «modificato» o «fatti "
    "riscritti», e un riassunto o una riscrittura può contenere errori. Gli autori e gli enti "
    "citati non hanno approvato Quokka né le sue risposte. Per capire meglio apri il documento "
    "originale dal collegamento; per la salute del tuo animale rivolgiti a un veterinario. Per i "
    "testi di legge fa fede la pubblicazione ufficiale, non il nostro riassunto. I nomi degli "
    "autori vengono dai documenti pubblici e si usano solo per citarli. Se sei titolare dei "
    "diritti su un documento e vuoi che lo togliamo o che cambiamo la citazione, scrivi a "
    "{contact}. Ultimo aggiornamento: [DATA_FONTI]."
)

SECTIONS = (
    ("cc_by", "Documenti con licenza Creative Commons Attribuzione (CC BY)"),
    ("ogl", "Documenti con Open Government Licence v3.0"),
    ("official", "Leggi, atti ufficiali e guide di enti pubblici"),
)
# The laws the chat reads and links: what each official site asks to say about its texts. The
# answer only has the link (owner, 31/12/2026).
LAWS_HEADING = "Testi di legge aperti dai collegamenti della chat"
LAWS = (
    "Italia: Normattiva, testo non ufficiale e disponibile gratuitamente; l'unico testo "
    "ufficiale è quello della Gazzetta Ufficiale a stampa. Gazzetta Ufficiale della Repubblica "
    "Italiana.",
    "Unione europea: Ufficio delle pubblicazioni dell'Unione europea. Fa fede solo la Gazzetta "
    "ufficiale dell'Unione europea; i testi consolidati sono documentazione.",
    "Regno Unito: legislation.gov.uk e GOV.UK, Open Government Licence v3.0.",
    "Spagna: Agencia Estatal Boletín Oficial del Estado (https://www.boe.es). Texto consolidado "
    "de carácter meramente informativo.",
    "Francia: DILA, base LEGI, Licence Ouverte.",
    "Germania: Gesetze im Internet, testo consolidato, non ufficiale.",
    "Stati Uniti: U.S. Government Publishing Office, govinfo.gov.",
    "Australia: Federal Register of Legislation, licenza CC BY 4.0 "
    "(https://creativecommons.org/licenses/by/4.0/).",
)

OGL_STANDARD_STATEMENT = (
    "Contains public sector information licensed under the Open Government Licence v3.0."
)
MODIFIED = "Riassunto e tradotto da Quokka (modificato)."
SUMMARY = "Riassunto da Quokka."
# strada B2 (doc 20 §23.13): only facts, in our words; the form awaits Normativa (21/12/2026)
FACTS = "Fatti riscritti da Quokka."
OPEN = "Apri il documento originale"
LICENCE_TEXT = "Testo della licenza"
MAX_AUTHORS = 6  # beyond six names: the first and «e altri», the link leads to the full list


def missing(what: str) -> str:
    return f"[da verificare: {what}]"


def load_works(repo_dir: Path) -> list[Any]:
    """`chat_sources()` from packages/core; stops with a clear message without the project's
    Python, never with a page silently left out."""
    if str(repo_dir) not in sys.path:
        sys.path.insert(0, str(repo_dir))
    try:
        from packages.core.application.services.chat_sources import chat_sources
    except ImportError as error:
        raise SystemExit(
            "The page «Fonti e licenze» is generated from packages/core and needs the project's "
            "Python: run `uv run python apps/site/tools/build.py ...` "
            f"(import failed: {error})"
        ) from error
    return list(chat_sources())


def _e(text: str) -> str:
    return html.escape(text, quote=True)


def _link(url: str | None, label: str, what: str) -> str:
    if not url:
        return missing(what)
    return f'<a href="{_e(url)}" rel="noopener">{_e(label)}</a>'


def _sentence(text: str) -> str:
    """The text with a closing full stop, unless it already ends a sentence."""
    return text if text.endswith((".", "?", "!")) else f"{text}."


def _author(name: str) -> str:
    """«Rossi M» -> «Rossi M.» (§4.3): a full stop after the initials."""
    last = name.rsplit(" ", 1)[-1]
    return f"{name}." if last.isupper() and last.isalpha() and len(last) <= 4 else name


def authors_text(work: Any) -> str:
    names: Sequence[str] = work.authors
    if not names:
        return _e(work.body) if work.body else missing("autori o ente da citare")
    if len(names) > MAX_AUTHORS or work.more_authors:
        return f"{_e(_author(names[0]))} e altri"
    return _e(", ".join(_author(name) for name in names))


def _date(iso: str | None, what: str = "data di lettura") -> str:
    if not iso:
        return missing(what)
    year, month, day = iso.split("-")
    return f"{day}/{month}/{year}"


# Every CC BY version asks to keep the copyright notice the document supplies (4.0 §3(a)(1)(A)(iv);
# 2.0/3.0 §4(b)); an entry without one is held until it is read, or recorded as absent.
_NOTICE_REQUIRED = frozenset({"2.0", "3.0", "4.0"})


def _cc_by(work: Any) -> str:
    if work.year:
        year = str(work.year)
    else:
        # «s.d.» only where the data record that there is no year to cite (§4.5)
        year = "s.d." if work.no_year else missing("anno")
    title = f"<em>{_e(_sentence(work.title))}</em>" if work.title else missing("titolo")
    parts = [f"{authors_text(work)} ({year}).", title]
    if work.journal:
        parts.append(_e(_sentence(work.journal)))
    elif not work.body:
        parts.append(missing("rivista o ente"))
    if work.copyright_notice:
        parts.append(_e(_sentence(work.copyright_notice)))
    elif work.licence_version in _NOTICE_REQUIRED and not work.copyright_notice_absent:
        # the notice must be kept in the entry, a link is not enough
        parts.append(missing("avviso di copyright"))
    version = _e(work.licence_version) if work.licence_version else missing("versione")
    parts += [f"Licenza CC BY {version}.", MODIFIED]
    parts.append(_link(work.url, OPEN, "collegamento al documento originale"))
    parts.append(_link(work.licence_url, LICENCE_TEXT, "collegamento al testo della licenza"))
    return " ".join(parts)


def _ogl(work: Any) -> str:
    title = f"<em>{_e(work.title)}</em>" if work.title else missing("titolo")
    body = _e(work.body) if work.body else missing("ente che lo ha pubblicato")
    statement = work.attribution_statement or OGL_STANDARD_STATEMENT
    return " ".join(
        [
            f"{title}, {body}.",
            f'<span lang="en">{_e(statement)}</span>',
            MODIFIED,
            _link(work.url, OPEN, "collegamento al documento originale"),
            _link(work.licence_url, LICENCE_TEXT, "collegamento al testo della licenza"),
        ]
    )


def _last_update(work: Any) -> str:
    """« Ultimo aggiornamento: <date>.», or nothing for an original text whose page shows no
    update date (§4.5, 13/12/2026). A consolidated text, or one whose page is not recorded as
    lacking the date, gets the marker without one."""
    if not work.updated_on and work.text_kind == "original" and work.update_date_absent:
        return ""
    updated = _date(work.updated_on, "data dell'ultimo aggiornamento")
    return f" Ultimo aggiornamento: {updated}."


def _facts(work: Any) -> str:
    """A fact-only entry: «Fonte: <body>», then each page used with its own title, the date it
    shows and its address written out in full (the WHO asks for the address), the date read and
    «fatti riscritti»."""
    body = _e(work.body) if work.body else missing("ente")
    lines = []
    for page in work.pages:
        address = f'<a href="{_e(page.url)}" rel="noopener">{_e(page.url)}</a>'
        lines.append(
            f'<span lang="en">«{_e(page.title)}»</span>, pagina del {_date(page.dated)}: {address}'
        )
    return " ".join(
        [f"Fonte: {body}.", "; ".join(lines) + ".", f"Letto il {_date(work.read_on)}.", FACTS]
    )


def _official(work: Any) -> str:
    if work.pages:
        return _facts(work)
    body = _e(work.body) if work.body else missing("ente")
    title = _e(work.title) if work.title else missing("atto o titolo")
    via = _e(work.via) if work.via else missing("sito da cui è stato letto")
    note = f" ({_e(work.source_note)})" if work.source_note else ""
    parts = [f"{body}, {_sentence(title)}", f"Fonte: {via}{note}."]
    parts.append(f"Letto il {_date(work.read_on)}.")
    if work.attribution_statement:
        # the sentence the site's terms ask for, verbatim, its words linked to the site, and the
        # date of the last update (BOE, §4.3 and §4.5)
        statement = _e(work.attribution_statement)
        linked = _e(work.attribution_linked or work.attribution_statement)
        if work.attribution_url:
            statement = statement.replace(
                linked, f'<a href="{_e(work.attribution_url)}" rel="noopener">{linked}</a>', 1
            )
        else:
            statement += " " + missing("collegamento chiesto dai termini del sito")
        parts.append(f'<span lang="es">{statement}</span>.{_last_update(work)}')
    if work.kilde:
        # the body's own citation form: «(Kilde: Mattilsynet, address in full, date read)»
        address = _e(work.url) if work.url else missing("indirizzo della pagina")
        parts.append(f"(Kilde: {_e(work.kilde)}, {address}, {_date(work.read_on)}).")
    parts.append(MODIFIED if work.adapted else SUMMARY)
    parts.append(_link(work.url, OPEN, "collegamento al documento originale"))
    return " ".join(parts)


_ENTRY = {"cc_by": _cc_by, "ogl": _ogl, "official": _official}


def entry(work: Any) -> str:
    text = _ENTRY[work.kind](work)
    return " ".join([text, *(missing(point) for point in work.open_points)])


def page_body(works: Sequence[Any], *, title: str, contact_email: str) -> str:
    """The page's HTML body: title, opening text, then one list per kind of document."""
    contact = f'<a href="mailto:{_e(contact_email)}">{_e(contact_email)}</a>'
    out = [f"<h1>{_e(title)}</h1>", f"<p>{INTRO.replace('{contact}', contact)}</p>"]
    for kind, heading in SECTIONS:
        items = [work for work in works if work.kind == kind]
        if items:
            out.append(f"<h2>{_e(heading)}</h2>")
            out.append("<ol>\n" + "\n".join(f"<li>{entry(w)}</li>" for w in items) + "\n</ol>")
    out.append(f"<h2>{_e(LAWS_HEADING)}</h2>")
    out.append("<ul>\n" + "\n".join(f"<li>{_e(line)}</li>" for line in LAWS) + "\n</ul>")
    return '<div class="prose">\n' + "\n".join(out) + "\n</div>"
