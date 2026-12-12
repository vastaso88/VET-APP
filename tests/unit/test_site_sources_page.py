"""The site page «Fonti e licenze» is generated from chat_sources() and refused while incomplete
(docs/compliance/20 §4.3, §4.5)."""

from __future__ import annotations

import importlib.util
from pathlib import Path
from types import ModuleType, SimpleNamespace
from typing import Any

import pytest

from packages.core.domain.knowledge.source_works import OGL_STATEMENT, SourceWork

_TOOLS = Path(__file__).resolve().parents[2] / "apps" / "site" / "tools"
_SITE = _TOOLS.parent
_SLUG = "fonti-e-licenze"


@pytest.fixture
def build(monkeypatch: pytest.MonkeyPatch) -> ModuleType:
    spec = importlib.util.spec_from_file_location("site_build_sources", _TOOLS / "build.py")
    assert spec and spec.loader
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    monkeypatch.setattr(module, "DRAFT", True)
    monkeypatch.setattr(module, "OUT_DIR", None)
    monkeypatch.setattr(module, "_VALUES", {})
    return module


def _page(lang: Any) -> dict[str, Any]:
    return next(p for p in lang.PAGES if p["slug"] == _SLUG)


def _complete() -> list[SourceWork]:
    return [
        SourceWork(
            kind="cc_by",
            title="A title",
            authors=("Rossi M", "Bianchi L"),
            journal="A Journal",
            year=2025,
            url="https://doi.org/10.1/x",
            licence_version="4.0",
        ),
        SourceWork(kind="ogl", title="A guide", body="A Body", url="https://example.com/g"),
        SourceWork(
            kind="official",
            body="Italia",
            title="Codice penale, art. 1",
            via="Normattiva",
            source_note="testo non ufficiale e gratuito; fa fede la Gazzetta Ufficiale a stampa",
            read_on="2026-11-22",
            url="https://example.com/cp",
        ),
    ]


def _lang_with(works: list[SourceWork], build: ModuleType, monkeypatch: pytest.MonkeyPatch) -> Any:
    monkeypatch.setattr(build.sources_page, "load_works", lambda _repo: works)
    page = {"slug": _SLUG, "title": "Fonti e licenze", "description": "d", "generated": "sources"}
    return SimpleNamespace(
        LANG="it",
        UI={"footer_owner": "", "footer_note": "", "draft_banner": "", "skip": "", "nav_label": ""},
        PAGES=[page],
        CONTACT_EMAIL="info@example.com",
    )


def test_the_committed_page_is_what_the_generator_writes_from_the_notes(
    build: ModuleType,
) -> None:
    lang = build._load_lang("it")
    published = {page["slug"] for page in lang.PAGES}

    expected = build.render_page(lang, _page(lang), published)

    committed = (_SITE / "it" / _SLUG / "index.html").read_text(encoding="utf-8")
    assert committed == expected, (
        "apps/site/it/fonti-e-licenze/ is behind the chat's notes: run "
        "`uv run python apps/site/tools/build.py` and commit the page"
    )


def test_a_complete_list_has_no_open_point(
    build: ModuleType, monkeypatch: pytest.MonkeyPatch
) -> None:
    lang = _lang_with(_complete(), build, monkeypatch)
    build._VALUES.update({"DATA": "12 dicembre 2026"})

    assert build.page_problems(lang, lang.PAGES[0]) == []


@pytest.mark.parametrize(
    ("index", "field", "marker"),
    [
        (0, "licence_version", "[da verificare: versione]"),
        (0, "authors", "[da verificare: autori o ente da citare]"),
        (0, "url", "[da verificare: collegamento al documento originale]"),
        (0, "year", "[da verificare: anno]"),
        (0, "title", "[da verificare: titolo]"),
        (1, "body", "[da verificare: ente che lo ha pubblicato]"),
        (1, "url", "[da verificare: collegamento al documento originale]"),
        (2, "read_on", "[da verificare: data di lettura]"),
        (2, "via", "[da verificare: sito da cui è stato letto]"),
    ],
)
def test_a_missing_required_field_is_marked_and_blocks_the_release(
    build: ModuleType, monkeypatch: pytest.MonkeyPatch, index: int, field: str, marker: str
) -> None:
    works = _complete()
    empty: object = () if field == "authors" else None
    works[index] = works[index].model_copy(update={field: empty})
    lang = _lang_with(works, build, monkeypatch)
    build._VALUES.update({"DATA": "12 dicembre 2026"})

    problems = build.page_problems(lang, lang.PAGES[0])

    assert any(marker[:-1] in problem for problem in problems), problems
    ready, held = build.ready_slugs(lang)
    assert _SLUG in held and _SLUG not in ready


def test_entries_follow_the_format_of_section_4_3(build: ModuleType) -> None:
    page = build.sources_page
    cc_by, ogl, act = _complete()

    assert page.entry(cc_by) == (
        "Rossi M., Bianchi L. (2025). <em>A title.</em> A Journal. Licenza CC BY 4.0. "
        "Riassunto e tradotto da Quokka (modificato). "
        '<a href="https://doi.org/10.1/x" rel="noopener">Apri il documento originale</a> '
        '<a href="https://creativecommons.org/licenses/by/4.0/" rel="noopener">'
        "Testo della licenza</a>"
    )
    assert page.entry(ogl).startswith(
        f'<em>A guide</em>, A Body. <span lang="en">{OGL_STATEMENT}</span> '
        "Riassunto e tradotto da Quokka (modificato)."
    )
    assert page.entry(act).startswith(
        "Italia, Codice penale, art. 1. Fonte: Normattiva (testo non ufficiale e gratuito; fa "
        "fede la Gazzetta Ufficiale a stampa). Letto il 22/11/2026. Riassunto da Quokka."
    )


def test_more_than_six_authors_become_the_first_and_others(build: ModuleType) -> None:
    names = tuple(f"Autore{n} A" for n in range(7))
    work = SourceWork(kind="cc_by", authors=names)

    assert build.sources_page.authors_text(work) == "Autore0 A. e altri"
    assert build.sources_page.authors_text(work.model_copy(update={"authors": names[:6]})) == (
        ", ".join(f"{name}." for name in names[:6])
    )


def test_a_body_specific_ogl_statement_replaces_the_standard_one(build: ModuleType) -> None:
    work = SourceWork(kind="ogl", title="T", body="B", attribution_statement="Own statement.")

    assert "Own statement." in build.sources_page.entry(work)
    assert OGL_STATEMENT not in build.sources_page.entry(work)


def test_the_real_page_is_held_back_while_data_are_missing(build: ModuleType) -> None:
    lang = build._load_lang("it")

    problems = build.page_problems(lang, _page(lang))

    assert any("[da verificare: versione]" in problem for problem in problems)
    ready, held = build.ready_slugs(lang)
    assert _SLUG in held and _SLUG not in ready


def test_opening_text_is_normativa_s_with_the_contact_and_the_date(build: ModuleType) -> None:
    body = build.sources_page.page_body([], title="Fonti e licenze", contact_email="a@example.com")

    assert "una risposta può usarne uno, più d'uno o nessuno, e la chat non dice quale." in body
    assert 'scrivi a <a href="mailto:a@example.com">a@example.com</a>.' in body
    assert body.rstrip().endswith("Ultimo aggiornamento: [DATA].</p>\n</div>")


def test_boe_entries_carry_the_sentence_the_link_and_the_last_update(build: ModuleType) -> None:
    from packages.core.domain.knowledge.source_works import WORKS

    boe = [work for work in WORKS.values() if work.via and work.via.startswith("BOE")]
    assert len(boe) == 2
    for work in boe:
        text = build.sources_page.entry(work)
        assert (
            '<span lang="es">Basado en datos de la <a href="https://www.boe.es" rel="noopener">'
            "Agencia Estatal Boletín Oficial del Estado</a></span>. Ultimo aggiornamento: "
        ) in text
        assert "Riassunto e tradotto da Quokka (modificato)." in text
        assert "Riassunto da Quokka." not in text
    undated = boe[0].model_copy(update={"updated_on": None})
    text = build.sources_page.entry(undated)
    assert "Ultimo aggiornamento: [da verificare: data dell'ultimo aggiornamento]." in text
    dated = boe[0].model_copy(update={"updated_on": "2026-11-21"})
    assert "Ultimo aggiornamento: 21/11/2026." in build.sources_page.entry(dated)
    unlinked = boe[0].model_copy(update={"attribution_url": None})
    assert "[da verificare: collegamento chiesto dai termini del sito]" in (
        build.sources_page.entry(unlinked)
    )


def test_mattilsynet_entries_use_its_own_citation_form(build: ModuleType) -> None:
    from packages.core.domain.knowledge.source_works import WORKS

    mattilsynet = [w for w in WORKS.values() if w.body and w.body.startswith("Mattilsynet")]
    assert mattilsynet and all(work.kilde == "Mattilsynet" for work in mattilsynet)
    for work in mattilsynet:
        assert f"(Kilde: Mattilsynet, {work.url}, 09/12/2026)." in build.sources_page.entry(work)
    no_address = mattilsynet[0].model_copy(update={"url": None})
    assert "(Kilde: Mattilsynet, [da verificare: indirizzo della pagina], " in (
        build.sources_page.entry(no_address)
    )
