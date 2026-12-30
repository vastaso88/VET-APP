"""Builds the static site in apps/site from the page definitions in pages_<lang>.py.

    python apps/site/tools/build.py             # draft build: banner, noindex, robots blocks all
    python apps/site/tools/build.py --release   # publication build: stops if a marker is left
    python apps/site/tools/build.py --vercel --out dist   # what Vercel runs (see vercel.json)
    python apps/site/tools/build.py --release --partial --env-file FILE --out apps/site/dist
        # what goes on Firebase Hosting: only the pages that are ready, the others stay out;
        # FILE holds the QUOKKA_SITE_* values and lives outside the repository

The legal pages are laid out from the texts the legal workstream keeps in
docs/compliance/<lang>/, so they are never retyped here. The page «Fonti e licenze» is generated
from the chat's notes (sources_page.py): it needs the project's Python, so run the build with
`uv run python apps/site/tools/build.py ...`.

Owner data (company name, registered office, VAT number, ...) never lives in the
repository, which is public: the texts keep placeholders such as [TITOLARE]. A
publication build fills them from environment variables named QUOKKA_SITE_<NAME>
(QUOKKA_SITE_TITOLARE for [TITOLARE]) and stops if any placeholder stays open.
"""

from __future__ import annotations

import argparse
import hashlib
import html
import importlib
import os
import re
import shutil
import subprocess
import sys
from collections.abc import Mapping
from pathlib import Path
from types import ModuleType
from typing import Any

sys.path.insert(0, str(Path(__file__).resolve().parent))
import mdlite  # type: ignore[import-not-found]  # noqa: E402
import sources_page  # type: ignore[import-not-found]  # noqa: E402

SITE_DIR = Path(__file__).resolve().parents[1]
REPO_DIR = SITE_DIR.parents[1]
# The languages of the app. Italian is the base: its pages are the reference, the others are
# translations that go public page by page (see ready_slugs and is_pointer).
LANGS = ["it", "en", "es", "de", "fr"]
BASE_LANG = "it"
LANG_NAMES = {"it": "Italiano", "en": "English", "es": "Español", "de": "Deutsch", "fr": "Français"}
SITE_URL = "https://quokkapet.net"

# What this build publishes, by language: {"en": {"": "page", "privacy": "pointer"}}. A
# "pointer" stands in for a legal text not yet released in that language and leads to the
# Italian one. Set by main() before any page is written; empty = no language menu, no hreflang.
_SITE: dict[str, dict[str, str]] = {}

# Where the site is written. None = in place, next to the sources (draft, local preview).
OUT_DIR: Path | None = None

# While True every page asks search engines not to index it and robots.txt
# blocks everything. main() turns it off for a release build.
DRAFT = True

ENV_PREFIX = "QUOKKA_SITE_"
# Owner data for the placeholders of a release build: {"TITOLARE": "..."}; set by main().
_VALUES: dict[str, str] = {}
# What an environment value may not contain: it would break the Markdown or the HTML around it.
_FORBIDDEN_IN_VALUE = re.compile(r"[\[\]|`*<>\r\n]")

# Placeholders ending in _O_VUOTO are for facts that only some companies have (sole
# shareholder, winding up): without a value they are left out and never block a release.
_OPTIONAL = re.compile(r"\[[A-Z][A-Z0-9_]*_O_VUOTO\]")

# A release build refuses to run while any of these is left in a page: placeholders
# ([TITOLARE], [da verificare: ...], [in attesa del codice: ...]) and the lawyer flag.
_REVIEW_FLAG = "⚖"  # the scales symbol the legal texts put next to points to confirm
# Layout words that only exist while the site is a draft.
_DRAFT_ONLY_UI = {"draft_banner", "footer_draft"}


def _load_lang(lang: str) -> ModuleType:
    return importlib.import_module(f"pages_{lang}")


def italian_fingerprint(slug: str) -> str:
    """A short fingerprint of the Italian text a legal translation is made from. Normativa
    releases a translation together with this value (LEGAL_RELEASED = {slug: fingerprint});
    when the Italian text changes, the translation is out of date and the page goes back to
    the pointer until it is realigned (Normativa, 21/12/2026)."""
    page = next(p for p in _load_lang(BASE_LANG).PAGES if p["slug"] == slug)
    if "md" in page:
        text = _legal_raw(page, subs=False)[0]  # the source text, before any substitution
    elif page.get("generated"):
        text = sources_page.INTRO  # only the opening is translated, never the entries
    else:
        text = page["body"]
    return hashlib.sha256(text.encode("utf-8")).hexdigest()[:12]


def _released(lang_mod: ModuleType, page: dict[str, Any]) -> bool:
    fingerprint = getattr(lang_mod, "LEGAL_RELEASED", {}).get(page["slug"])
    return fingerprint is not None and fingerprint == italian_fingerprint(page["slug"])


# The app's bands end in a wave of the colour below them. In a page: <!--WAVE coral-->, with
# " 2" for the second shape; the colours are the .to-* classes of style.css.
_WAVE_MARK = re.compile(r"<!--WAVE (\w+)( 2)?-->")
_WAVE_SHAPES = (
    "M0 34C240 4 420 58 720 36S1200 8 1440 30V60H0Z",
    "M0 22C260 56 480 6 760 28S1230 54 1440 20V60H0Z",
)


def _wave(mark: re.Match[str]) -> str:
    return (
        f'<svg class="wave to-{mark[1]}" viewBox="0 0 1440 60" preserveAspectRatio="none" '
        f'aria-hidden="true" focusable="false"><path d="{_WAVE_SHAPES[bool(mark[2])]}"/></svg>'
    )


def is_pointer(lang_mod: ModuleType, page: dict[str, Any]) -> bool:
    """A legal page in a language whose text Normativa has not released yet, or whose Italian
    text has changed since: the site shows a short page in that language that leads to the
    Italian text, never a draft or an out-of-date translation."""
    return lang_mod.LANG != BASE_LANG and bool(page.get("legal")) and not _released(lang_mod, page)


def stale_translations(lang_mod: ModuleType) -> list[str]:
    """Released legal translations whose Italian text has changed since (shown as pointers)."""
    released = getattr(lang_mod, "LEGAL_RELEASED", {})
    return [
        f"{lang_mod.LANG}/{slug}: the Italian text changed after the translation was released "
        f"(fingerprint {italian_fingerprint(slug)}, released {mark}): back to the pointer"
        for slug, mark in released.items()
        if mark != italian_fingerprint(slug)
    ]


def _translation_problems(lang_mod: ModuleType, page: dict[str, Any]) -> list[str]:
    """A translated page (not a legal one) goes public only once the reviewers have approved it:
    its slug in REVIEWED ("" = the home and the words every page shares)."""
    reviewed = getattr(lang_mod, "REVIEWED", None)
    if reviewed is None or lang_mod.LANG == BASE_LANG or page.get("legal"):
        return []
    if page["slug"] in reviewed:
        return []
    return [f"pages_{lang_mod.LANG}.py [{page['slug'] or 'home'}]: traduzione da rivedere"]


def _out() -> Path:
    return OUT_DIR or SITE_DIR


def values_from_environ(environ: Mapping[str, str]) -> tuple[dict[str, str], list[str]]:
    """Owner data from QUOKKA_SITE_* variables, and a message per unusable variable.

    The messages never repeat a value: they may be personal data.
    """
    values: dict[str, str] = {}
    errors: list[str] = []
    for key, raw in environ.items():
        if not key.startswith(ENV_PREFIX):
            continue
        name, value = key[len(ENV_PREFIX) :], raw.strip()
        if not value:
            continue
        if not re.fullmatch(r"[A-Z][A-Z0-9_]+", name):
            errors.append(f"{key}: the name after {ENV_PREFIX} must be UPPER_CASE (A-Z, 0-9, _)")
        elif _FORBIDDEN_IN_VALUE.search(value):
            errors.append(f"{key}: value must be one line without [ ] | ` * < >")
        else:
            values[name] = value
    return values, errors


def read_env_file(path: Path) -> dict[str, str]:
    """QUOKKA_SITE_* lines of a KEY=VALUE file; blank lines, comments and other keys are skipped."""
    found: dict[str, str] = {}
    for line in path.read_text(encoding="utf-8-sig").splitlines():
        key, sep, value = line.strip().partition("=")
        if sep and key.strip().startswith(ENV_PREFIX):
            found[key.strip()] = value.strip().strip('"').strip("'")
    return found


# Facts a translated page writes in its own language (a date, «not designated»): for a
# language other than the Italian one they come only from QUOKKA_SITE_<NAME>_<LANG> (for
# example QUOKKA_SITE_DATA_EN), never from the Italian value, so a page never goes out
# with an Italian word in an English sentence. Without the value the marker stays open.
_PER_LANGUAGE = frozenset({"DATA", "DPO_O_NON_DESIGNATO"})


def _fill(text: str, *, escape: bool, lang: str = BASE_LANG) -> str:
    """Replace every [NAME] that has an environment value.

    In a publication build an optional placeholder (see _OPTIONAL) that has no value
    disappears; in a draft it stays visible so the owner can see where it goes.
    """
    suffix = f"_{lang.upper()}"
    for name, value in _VALUES.items():
        target = name
        if lang != BASE_LANG:
            if name in _PER_LANGUAGE:
                continue
            if name.endswith(suffix) and name[: -len(suffix)] in _PER_LANGUAGE:
                target = name[: -len(suffix)]
        text = text.replace(f"[{target}]", html.escape(value) if escape else value)
    if not DRAFT:
        text = _OPTIONAL.sub("", text)
    return text


def _page_link(lang_mod: ModuleType, page: dict[str, Any], path: str, label: str) -> str:
    slug = page["slug"]
    current = ' aria-current="page"' if path == slug else ""
    href = f"/{lang_mod.LANG}/{slug}{'/' if slug else ''}"
    return f'<li><a href="{href}"{current}>{html.escape(label)}</a></li>'


def _label(lang_mod: ModuleType, page: dict[str, Any], label: str) -> str:
    """A link label, with «(in Italian)» when it leads to a pointer page."""
    mark = lang_mod.UI.get("in_italian", "")
    return f"{label} {mark}" if mark and is_pointer(lang_mod, page) else label


def _alternates(lang: str, slug: str, pointer: bool) -> str:
    """hreflang links to the same page in the other published languages, and, on a pointer
    page, the Italian text as the canonical address (a pointer is not a page of its own)."""
    path = f"{slug}/" if slug else ""
    if pointer:
        return f'<link rel="canonical" href="{SITE_URL}/{BASE_LANG}/{path}">\n'
    langs = [code for code in LANGS if _SITE.get(code, {}).get(slug) == "page"]
    if len(langs) < 2 or lang not in langs:
        return ""
    links = [
        f'<link rel="alternate" hreflang="{code}" href="{SITE_URL}/{code}/{path}">'
        for code in langs
    ]
    if BASE_LANG in langs:
        links.append(
            f'<link rel="alternate" hreflang="x-default" href="{SITE_URL}/{BASE_LANG}/{path}">'
        )
    return "\n".join(links) + "\n"


def _language_menu(lang_mod: ModuleType, slug: str) -> str:
    """Links to the published languages: the same page where it exists, else that language's
    home. Each name is written in its own language. Nothing while only one language is out."""
    langs = [code for code in LANGS if _SITE.get(code)]
    if len(langs) < 2:
        return ""
    items = []
    for code in langs:
        target = slug if slug in _SITE[code] else ""
        href = f"/{code}/{target}{'/' if target else ''}"
        current = ' aria-current="true"' if code == lang_mod.LANG else ""
        name = LANG_NAMES[code]
        items.append(
            f'<li><a href="{href}" hreflang="{code}" lang="{code}"{current}>{name}</a></li>'
        )
    label = lang_mod.UI.get("lang_label", "Lingua")
    return f'<nav class="langs" aria-label="{label}"><ul>{"".join(items)}</ul></nav>'


def _footer(lang_mod: ModuleType, path: str, published: set[str]) -> str:
    """Every published document, grouped as the pages say ("footer": "docs" or "site"), then
    the company line and what the site does not do. Only published pages are linked, so a
    published page never leads to a held-back one."""
    T = lang_mod.UI
    columns = []
    for group, key in (("docs", "footer_docs"), ("site", "footer_site")):
        heading = T.get(key, "")
        links = "".join(
            _page_link(lang_mod, p, path, _label(lang_mod, p, p.get("footer_label") or p["title"]))
            for p in lang_mod.PAGES
            if p.get("footer") == group and p["slug"] in published
        )
        if links and heading:
            columns.append(f'<nav aria-label="{heading}"><h2>{heading}</h2><ul>{links}</ul></nav>')
    owner = _fill(T["footer_owner"], escape=True, lang=lang_mod.LANG).strip()
    if DRAFT:
        owner = mdlite.PLACEHOLDER.sub(lambda m: f"<mark>{m.group(0)}</mark>", owner)
    about = f"<div><h2>Quokka</h2><p>{T['footer_about']}</p></div>" if T.get("footer_about") else ""
    return f"""<footer class="site-footer">
<div class="wrap-wide">
<div class="footer-cols">
{about}
{"".join(columns)}
</div>
<div class="footer-legal">
<p>{owner}</p>
<p>{T["footer_note"]}{" " + T["footer_draft"] if DRAFT else ""}</p>
{f"<p>{T['footer_fonts']}</p>" if T.get("footer_fonts") else ""}
</div>
</div>
</footer>"""


def _page_shell(
    lang_mod: ModuleType,
    *,
    title: str,
    description: str,
    body: str,
    path: str,
    published: set[str],
    nav: bool = True,
    wide: bool = False,
    pointer: bool = False,
) -> str:
    T = lang_mod.UI
    links = "".join(
        _page_link(lang_mod, p, path, p["nav"])
        for p in lang_mod.PAGES
        if p.get("nav") and p["slug"] in published
    )
    if links.count("<li>") < 2:
        nav = False  # a menu with only "Home" in it says nothing
    robots = '<meta name="robots" content="noindex, nofollow">\n' if DRAFT else ""
    if pointer and not DRAFT:
        robots = '<meta name="robots" content="noindex, follow">\n'
    alternates = _alternates(lang_mod.LANG, path, pointer)
    # the home lays out its own full-width bands; every other page is one readable column
    content = body if wide else f'<div class="wrap page">\n{body}\n</div>'
    return f"""<!doctype html>
<html lang="{lang_mod.LANG}">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>{html.escape(title)}</title>
<meta name="description" content="{html.escape(description)}">
<meta name="theme-color" content="#0e3b47">
{robots}{alternates}<link rel="icon" href="/assets/logo.svg" type="image/svg+xml">
<link rel="stylesheet" href="/assets/style.css">
</head>
<body>
<a class="skip" href="#contenuto">{T["skip"]}</a>
<header class="site-header">
<div class="wrap-wide">
<a class="brand" href="/{lang_mod.LANG}/">
<img src="/assets/logo.svg" alt="" width="38" height="38">Quokka</a>
{f'<nav aria-label="{T["nav_label"]}"><ul>{links}</ul></nav>' if nav else ""}
{_language_menu(lang_mod, path)}
</div>
</header>
<main id="contenuto" tabindex="-1">
{content}
</main>
{_footer(lang_mod, path, published)}
</body>
</html>
"""


# Texts read from another file than the one a page names (--md-from): a copy Normativa has
# corrected outside docs/ (for example .local/consegne/sito/), used for one release build.
_MD_FROM: dict[str, Path] = {}


def _md_file(page: dict[str, Any]) -> Path:
    return _MD_FROM.get(str(page["md"]), REPO_DIR / str(page["md"]))


def _legal_source(page: dict[str, Any], lang: str = BASE_LANG) -> tuple[str, int]:
    """The publishable part of a docs/compliance text, filled, and the file line it starts on."""
    text, first_line = _legal_raw(page)
    return _fill(text, escape=False, lang=lang), first_line


def _legal_raw(page: dict[str, Any], *, subs: bool = True) -> tuple[str, int]:
    """The publishable part of a docs/compliance text, before filling, and its first line.
    `subs=False`: also before the page's own substitutions (what the fingerprint is made of,
    so that writing an address or a link into a page never makes a translation out of date)."""
    raw = _md_file(page).read_text(encoding="utf-8")
    # Drop the draft header (before the first rule) and the reviewer notes (last section).
    header, text = raw.split("\n---\n", 1)
    first_line = header.count("\n") + 3
    text = text.split("\n## Note per il revisore", 1)[0].rstrip().rstrip("-").rstrip()
    if subs:
        for old, new in page.get("subs", {}).items():
            text = text.replace(old, new)
    return text, first_line


def _generated_body(lang_mod: ModuleType, page: dict[str, Any]) -> str:
    """The body of a page written from data (today only «Fonti e licenze»), before filling."""
    if page["generated"] != "sources":
        raise ValueError(f"unknown generated page: {page['generated']}")
    return str(
        sources_page.page_body(
            sources_page.load_works(REPO_DIR),
            title=page["title"],
            contact_email=lang_mod.CONTACT_EMAIL,
        )
    )


# Any other text in square brackets is a note someone left for a decision (for example
# «[I pagamenti non sono ancora attivi…]», Normativa 21/12/2026): it would go out with its
# brackets, so it blocks the release too. Not a note: a Markdown link «[text](url)» and the
# few literal labels a text quotes on purpose (the app writes «verificata il [data]»).
_BRACKETS = re.compile(r"\[[^\[\]\n]*\](?!\()")
_LITERAL_BRACKETS = frozenset({"[data]"})


def _open_markers(label: str, text: str, first_line: int = 1) -> list[str]:
    """One message per placeholder, note in square brackets or review flag still in the
    text, with its line."""
    found = []
    for number, line in enumerate(text.splitlines(), start=first_line):
        markers = [
            m.group(0)
            for m in _BRACKETS.finditer(line)
            if m.group(0) not in _LITERAL_BRACKETS and not _OPTIONAL.fullmatch(m.group(0))
        ]
        if _REVIEW_FLAG in line:
            markers.append(_REVIEW_FLAG)
        found += [f"{label}:{number}: {marker[:90]}" for marker in markers]
    return found


def page_problems(lang_mod: ModuleType, page: dict[str, Any]) -> list[str]:
    """What must be settled before this one page can go public (empty = ready). A pointer page
    has nothing of its own to settle: it is ready when the Italian text is (see ready_slugs)."""
    if is_pointer(lang_mod, page):
        return []
    problems: list[str] = _translation_problems(lang_mod, page)
    if "md" in page:
        text, first_line = _legal_source(page, lang_mod.LANG)
        label = str(_MD_FROM.get(page["md"], page["md"]))
        problems += _open_markers(label, text, first_line)
    label = f"pages_{lang_mod.LANG}.py [{page['slug'] or 'home'}]"
    if lang_mod.LANG != BASE_LANG and page.get("legal") and not page.get("translation_note"):
        problems.append(f"{label}: nota di traduzione mancante (Normativa)")
    for key in ("title", "description", "intro", "body", "card", "translation_note"):
        problems += _open_markers(
            f"{label} {key}", _fill(page.get(key, ""), escape=True, lang=lang_mod.LANG)
        )
    if page.get("generated"):
        problems += _open_markers(
            f"{label} generated",
            _fill(_generated_body(lang_mod, page), escape=True, lang=lang_mod.LANG),
        )
    return problems


def ui_problems(lang_mod: ModuleType) -> list[str]:
    """Open markers in the words every page shares (header, footer): they block every page."""
    problems: list[str] = []
    for key, value in lang_mod.UI.items():
        if key not in _DRAFT_ONLY_UI:
            problems += _open_markers(
                f"pages_{lang_mod.LANG}.py UI[{key}]", _fill(value, escape=True, lang=lang_mod.LANG)
            )
    return problems


def release_problems(lang_mod: ModuleType) -> list[str]:
    """Everything that must be settled before the whole site goes public (empty = ready)."""
    problems = [line for page in lang_mod.PAGES for line in page_problems(lang_mod, page)]
    return problems + ui_problems(lang_mod)


def _internal_links(lang_mod: ModuleType, page: dict[str, Any]) -> set[str]:
    """Slugs of the other pages this page links to (/it/privacy/ -> "privacy")."""
    text = page.get("body", "") + page.get("intro", "")
    if "md" in page:
        text += _legal_source(page, lang_mod.LANG)[0]
    return set(re.findall(rf"/{lang_mod.LANG}/([a-z0-9-]+)/", text))


def ready_slugs(
    lang_mod: ModuleType, base: set[str] | None = None
) -> tuple[set[str], dict[str, list[str]]]:
    """Pages that can go public on their own, and why each other page is held back.

    A page is ready when it has no open marker and every page it links to is ready too,
    so a published page never leads to a draft or to a missing page. `base`: the Italian
    pages that are ready; a pointer page is ready only when the Italian text it leads to is.
    """
    held: dict[str, list[str]] = {}
    for page in lang_mod.PAGES:
        problems = page_problems(lang_mod, page)
        if is_pointer(lang_mod, page) and base is not None and page["slug"] not in base:
            problems = ["il testo italiano a cui porta non è pubblicato"]
        if problems:
            held[page["slug"]] = problems
    known = {page["slug"] for page in lang_mod.PAGES}
    changed = True
    while changed:
        changed = False
        for page in lang_mod.PAGES:
            if page["slug"] in held:
                continue
            missing = sorted(
                s for s in _internal_links(lang_mod, page) if s in held or s not in known
            )
            if missing:
                held[page["slug"]] = [
                    f"links to a page that is not published: {', '.join(missing)}"
                ]
                changed = True
    return known - set(held), held


# The file «Fonti e licenze» is generated from (see sources_page.load_works).
_SOURCES_DATA = "packages/core/application/services/chat_sources.py"


def _source_files() -> list[str]:
    """Repository paths (relative, with «/») of the files the published pages are read from:
    every legal text and the data of the generated page. A text read from another file
    (--md-from) is not one of them: it is outside the repository by design."""
    files: set[str] = set()
    for lang in LANGS:
        for page in _load_lang(lang).PAGES:
            if "md" in page and str(page["md"]) not in _MD_FROM:
                try:
                    inside = (REPO_DIR / str(page["md"])).resolve().relative_to(REPO_DIR.resolve())
                except ValueError:
                    continue  # a file outside the repository cannot be committed here
                files.add(inside.as_posix())
            if page.get("generated") == "sources":
                files.add(_SOURCES_DATA)
    return sorted(files)


def uncommitted_sources() -> list[str]:
    """One message per source file with changes not committed (`git status --porcelain`), or
    one message saying git could not tell (empty = every source is as committed).

    A public page must be made from committed text only: a copy someone is still editing
    would go out before anyone approved it."""
    files = _source_files()
    if not files:
        return []
    try:
        done = subprocess.run(
            ["git", "-C", str(REPO_DIR), "status", "--porcelain", "--", *files],
            capture_output=True,
            text=True,
            check=False,
        )
    except OSError as error:
        return [f"git is not available ({error.__class__.__name__}): cannot check the sources"]
    if done.returncode != 0:
        reason = (done.stderr.strip().splitlines() or ["unknown error"])[0]
        return [f"git could not check the sources: {reason}"]
    return [
        f"{line[3:].strip()}: changes not committed ({line[:2].strip() or '?'})"
        for line in done.stdout.splitlines()
        if line.strip()
    ]


def _open_names(problems: list[str]) -> list[str]:
    """Names of the [UPPER_CASE] placeholders among the problems, without repeats."""
    names = []
    for problem in problems:
        found = re.search(r"\[([A-Z][A-Z0-9_]+)\]$", problem)
        if found and found.group(1) not in names:
            names.append(found.group(1))
    return names


def _legal_body(lang_mod: ModuleType, page: dict[str, Any]) -> str:
    """Take the publishable part of a docs/compliance text and lay it out."""
    text, _ = _legal_source(page, lang_mod.LANG)
    lines = text.strip().splitlines()
    if lines and lines[0].startswith("# "):
        lines = lines[1:]  # the page's own h1 is written by the template
    text = "\n".join(lines)
    body, toc = mdlite.convert(text)
    toc_html = ""
    if page.get("toc") and toc:
        items = "".join(f'<li><a href="#{i}">{t}</a></li>' for i, t in toc)
        toc_html = (
            f'<nav class="toc" aria-label="{lang_mod.UI["toc_label"]}"><ol>{items}</ol></nav>'
        )
    banner = f'<p class="draft" role="note">{lang_mod.UI["draft_banner"]}</p>' if DRAFT else ""
    return (
        f"<h1>{html.escape(page['title'])}</h1>\n{banner}\n{page.get('intro', '')}\n{toc_html}\n"
        f'<div class="prose">\n{body}\n</div>'
    )


def _cards(lang_mod: ModuleType, published: set[str]) -> str:
    """The home's links to the other published pages (pages with a "card" text)."""
    items = "".join(
        f'<li><a href="/{lang_mod.LANG}/{p["slug"]}/">'
        f"<strong>{html.escape(_label(lang_mod, p, p['title']))}</strong>"
        f"<span>{html.escape(p['card'])}</span></a></li>"
        for p in lang_mod.PAGES
        if p["slug"] and p["slug"] in published and p.get("card")
    )
    return f'<ul class="cards">{items}</ul>' if items else ""


def _play_block(lang_mod: ModuleType) -> str:
    """Download button once the store link exists, otherwise a "coming soon" line."""
    # the store link lives in the base language only (pages_it.PLAY_STORE_URL)
    url = getattr(lang_mod, "PLAY_STORE_URL", "") or (
        "" if lang_mod.LANG == BASE_LANG else getattr(_load_lang(BASE_LANG), "PLAY_STORE_URL", "")
    )
    if url:
        return str(lang_mod.UI.get("play_button", "")).replace("{url}", html.escape(url))
    return str(lang_mod.UI.get("play_soon", ""))


def render_page(lang_mod: ModuleType, page: dict[str, Any], published: set[str]) -> str:
    """The whole HTML of one page, as build_lang writes it."""
    pointer = is_pointer(lang_mod, page)
    if pointer:
        url = f"/{BASE_LANG}/{page['slug']}/"
        body = (
            lang_mod.UI["pointer"]
            .replace("{title}", html.escape(page["title"]))
            .replace("{url}", url)
        )
    elif "md" in page:
        body = _legal_body(lang_mod, page)
    elif page.get("generated"):
        body = _fill(_generated_body(lang_mod, page), escape=True, lang=lang_mod.LANG)
        if DRAFT:
            body = mdlite.PLACEHOLDER.sub(lambda m: f"<mark>{m.group(0)}</mark>", body)
    else:
        body = _fill(page["body"], escape=True, lang=lang_mod.LANG)
        if DRAFT:  # open points stand out in the draft, as in the legal texts
            body = mdlite.PLACEHOLDER.sub(lambda m: f"<mark>{m.group(0)}</mark>", body)
    body = body.replace("<!--CARDS-->", _cards(lang_mod, published))
    body = body.replace("<!--PLAY-->", _play_block(lang_mod))
    body = _WAVE_MARK.sub(_wave, body)
    plans = getattr(lang_mod, "PLANS", "") if getattr(lang_mod, "SHOW_PLANS", False) else ""
    body = body.replace("<!--PLANS-->", plans)
    if lang_mod.LANG != BASE_LANG and page.get("legal") and not pointer:
        # a released legal translation opens with Normativa's note on the Italian text
        note = _fill(page["translation_note"], escape=True, lang=lang_mod.LANG)
        if page.get("translation_link"):
            # the Italian text prevails there: whoever reads must be able to open it in one click
            label = html.escape(lang_mod.UI["italian_text_link"])
            href = f"/{BASE_LANG}/{page['slug']}/"
            note += f' <a href="{href}" hreflang="{BASE_LANG}" lang="{BASE_LANG}">{label}</a>'
        body = body.replace("</h1>", f'</h1>\n<p class="notice" role="note">{note}</p>', 1)
    if DRAFT and page.get("draft") and "md" not in page:
        body = body.replace(
            "</h1>", f'</h1>\n<p class="draft" role="note">{lang_mod.UI["draft_banner"]}</p>', 1
        )
    return _page_shell(
        lang_mod,
        title=f"{page['title']} · Quokka" if page["slug"] else "Quokka",
        description=page["description"],
        body=body,
        path=page["slug"],
        published=published,
        wide=bool(page.get("wide")),
        pointer=pointer,
    )


def build_lang(lang: str, published: set[str] | None = None) -> None:
    """Write the pages of one language; with `published`, only those slugs exist."""
    lang_mod = _load_lang(lang)
    if published is None:
        published = {page["slug"] for page in lang_mod.PAGES}
    for page in lang_mod.PAGES:
        if page["slug"] not in published:
            continue
        out_dir = _out() / lang / page["slug"]
        out_dir.mkdir(parents=True, exist_ok=True)
        (out_dir / "index.html").write_text(
            render_page(lang_mod, page, published), encoding="utf-8"
        )
    if lang != LANGS[0]:
        return
    # One 404 for the whole site, in Italian, with the way home in every published language.
    not_found = lang_mod.NOT_FOUND
    others = "".join(
        f'<li><a href="/{code}/" hreflang="{code}" lang="{code}">{LANG_NAMES[code]}</a></li>'
        for code in LANGS
        if code != lang and _SITE.get(code)
    )
    body = not_found["body"] + (f'\n<ul class="plain">{others}</ul>' if others else "")
    (_out() / "404.html").write_text(
        _page_shell(
            lang_mod,
            title=not_found["title"] + " · Quokka",
            description=not_found["title"],
            body=body,
            path="",
            published=published,
        ),
        encoding="utf-8",
    )


def _redirect_page(lang: str, links: str) -> str:
    """A page that sends the browser to /<lang>/ at once (no script: a meta refresh), with the
    list of languages for anyone whose browser does not follow it."""
    robots = '<meta name="robots" content="noindex, nofollow">\n' if DRAFT else ""
    return f"""<!doctype html>
<html lang="{lang}">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Quokka</title>
{robots}<meta http-equiv="refresh" content="0; url=/{lang}/">
<link rel="icon" href="/assets/logo.svg" type="image/svg+xml">
<link rel="stylesheet" href="/assets/style.css">
</head>
<body>
<main class="wrap page"><h1>Quokka</h1><ul class="plain">{links}</ul></main>
</body>
</html>
"""


def build_root() -> None:
    """/ goes to Italian; Firebase Hosting serves /intl/<lang>_ALL/index.html instead to a
    browser that asks for that language first (its i18n feature reads Accept-Language), so
    / leads to /en/ for an English browser without cookies or scripts. Only published
    languages get a folder."""
    first = LANGS[0]
    langs = [code for code in LANGS if _SITE.get(code)] or [first]
    links = "".join(
        f'<li><a href="/{code}/" hreflang="{code}" lang="{code}">{LANG_NAMES.get(code, code)}'
        "</a></li>"
        for code in langs
    )
    out = _out()
    out.mkdir(parents=True, exist_ok=True)
    (out / "index.html").write_text(_redirect_page(first, links), encoding="utf-8")
    intl = out / "intl"
    if intl.exists():
        shutil.rmtree(intl)
    for code in langs:
        if code != first:
            folder = intl / f"{code}_ALL"
            folder.mkdir(parents=True)
            (folder / "index.html").write_text(_redirect_page(code, links), encoding="utf-8")
    robots = "User-agent: *\nDisallow: /\n" if DRAFT else "User-agent: *\nAllow: /\n"
    robots_file = out / "robots.txt"
    # written only when it changes: on Windows a preview server or an antivirus may hold it open
    if not robots_file.is_file() or robots_file.read_text(encoding="utf-8") != robots:
        robots_file.write_text(robots, encoding="utf-8")
    if out.resolve() != SITE_DIR.resolve():
        shutil.copytree(SITE_DIR / "assets", out / "assets", dirs_exist_ok=True)


def set_site(published: Mapping[str, set[str]] | None = None) -> None:
    """Record what this build publishes in each language (_SITE), before any page is written:
    the language menu, hreflang and the root pages read it. A language missing from
    `published` publishes every page (a draft, or a release where everything is ready);
    an empty set leaves the language out."""
    _SITE.clear()
    for lang in LANGS:
        lang_mod = _load_lang(lang)
        slugs = (published or {}).get(lang, {page["slug"] for page in lang_mod.PAGES})
        if slugs:
            _SITE[lang] = {
                page["slug"]: "pointer" if is_pointer(lang_mod, page) else "page"
                for page in lang_mod.PAGES
                if page["slug"] in slugs
            }


def main(argv: list[str] | None = None, environ: Mapping[str, str] | None = None) -> int:
    global DRAFT, OUT_DIR
    environ = os.environ if environ is None else environ
    parser = argparse.ArgumentParser(description="Build the Quokka static site.")
    parser.add_argument(
        "--release",
        action="store_true",
        help="publication build: owner data from QUOKKA_SITE_* variables, fails while any "
        "placeholder is open; no draft banner, no noindex",
    )
    parser.add_argument(
        "--vercel",
        action="store_true",
        help="--release when Vercel builds the production deployment (VERCEL_ENV=production), "
        "a draft build for previews",
    )
    parser.add_argument(
        "--partial",
        action="store_true",
        help="with --release: publish only the pages that are ready on their own (no open "
        "marker, no link to a held-back page); the home and the shared footer must be ready",
    )
    parser.add_argument(
        "--env-file",
        type=Path,
        help="read QUOKKA_SITE_* values from this KEY=VALUE file (keep it outside the repository)",
    )
    parser.add_argument(
        "--out", type=Path, help="write the site here instead of next to the sources"
    )
    parser.add_argument(
        "--md-from",
        action="append",
        default=[],
        metavar="DOC=FILE",
        help="read the text a page names as DOC (its md path, e.g. "
        "docs/compliance/it/02_informativa_privacy_it.md) from FILE instead; repeatable",
    )
    args = parser.parse_args(argv)
    _MD_FROM.clear()
    known = {page["md"] for lang in LANGS for page in _load_lang(lang).PAGES if "md" in page}
    for item in args.md_from:
        doc, sep, file = item.partition("=")
        if not sep or doc not in known or not Path(file).is_file():
            parser.error(f"--md-from {item}: DOC must be a page's md path and FILE must exist")
        _MD_FROM[doc] = Path(file)
    release = args.release or (args.vercel and environ.get("VERCEL_ENV") == "production")
    if args.partial and not release:
        parser.error("--partial only makes sense with --release")
    if args.env_file:
        environ = {**environ, **read_env_file(args.env_file)}
    OUT_DIR = args.out
    published: dict[str, set[str]] = {}
    if release:
        dirty = uncommitted_sources()
        if dirty:
            print(
                "Release blocked: a public page is built from committed text only. "
                "Commit (or discard) these first:",
                file=sys.stderr,
            )
            print("\n".join(dirty), file=sys.stderr)
            return 1
        values, errors = values_from_environ(environ)
        if errors:
            print("Release blocked: unusable environment variable(s):", file=sys.stderr)
            print("\n".join(errors), file=sys.stderr)
            return 1
        _VALUES.clear()
        _VALUES.update(values)
        if args.partial:
            problems = []
            base: set[str] | None = None
            for lang in LANGS:
                lang_mod = _load_lang(lang)
                ready, held = ready_slugs(lang_mod, base)
                if base is None:  # the base language: its home and footer must be ready
                    problems += ui_problems(lang_mod) + held.get("", [])
                    base = ready
                elif "" in held or ui_problems(lang_mod):
                    # a translation goes out whole or not at all: no home, no language
                    print(f"{lang}: not published (home or shared words not ready)")
                    published[lang] = set()
                    continue
                published[lang] = ready
                for slug, reasons in held.items():
                    if slug:
                        print(f"{lang}/{slug}: held back ({len(reasons)} open point(s))")
        else:
            problems = [line for lang in LANGS for line in release_problems(_load_lang(lang))]
        if problems:
            print(f"Release blocked: {len(problems)} open marker(s).", file=sys.stderr)
            print("\n".join(problems), file=sys.stderr)
            names = _open_names(problems)
            if names:
                print(
                    f"\nOwner data is set with environment variables {ENV_PREFIX}<NAME>, "
                    f"never in the repository. Open names: {', '.join(names)}.",
                    file=sys.stderr,
                )
                if _PER_LANGUAGE & set(names):
                    print(
                        "In a translated page these are written in its language: "
                        f"{ENV_PREFIX}<NAME>_<LANGUAGE>, for example {ENV_PREFIX}DATA_"
                        f"{LANGS[1].upper()} (languages: {', '.join(LANGS[1:])}).",
                        file=sys.stderr,
                    )
            return 1
        DRAFT = False
        # A release folder holds exactly this build: a page left by an earlier build
        # (a draft, or a page now held back) must never be uploaded with it.
        if OUT_DIR is not None and OUT_DIR.resolve() != SITE_DIR.resolve() and OUT_DIR.exists():
            shutil.rmtree(OUT_DIR)
    if not release:
        for line in uncommitted_sources():
            print(f"Warning (a release would stop): {line}", file=sys.stderr)
    for lang in LANGS[1:]:
        for line in stale_translations(_load_lang(lang)):
            print(line)
    set_site(published)
    for lang in LANGS:
        if lang in _SITE:
            build_lang(lang, set(_SITE[lang]))
    build_root()
    print(f"built {', '.join(_SITE)} (draft={DRAFT}) in {_out()}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
