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
            copyright_notice="© 2025 by the authors.",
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
    build.set_site()  # the draft publishes every language: the language menu is in the page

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
    build._VALUES.update({"DATA_FONTI": "12 dicembre 2026"})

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
    build._VALUES.update({"DATA_FONTI": "12 dicembre 2026"})

    problems = build.page_problems(lang, lang.PAGES[0])

    assert any(marker[:-1] in problem for problem in problems), problems
    ready, held = build.ready_slugs(lang)
    assert _SLUG in held and _SLUG not in ready


def test_entries_follow_the_format_of_section_4_3(build: ModuleType) -> None:
    page = build.sources_page
    cc_by, ogl, act = _complete()

    assert page.entry(cc_by) == (
        "Rossi M., Bianchi L. (2025). <em>A title.</em> A Journal. © 2025 by the authors. "
        "Licenza CC BY 4.0. "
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


def test_the_real_page_is_held_back_while_data_are_missing(
    build: ModuleType, monkeypatch: pytest.MonkeyPatch
) -> None:
    lang = build._load_lang("it")
    works = build.sources_page.load_works(build.REPO_DIR)
    # the real notes' documents carry every required field (the WHO entry's form confirmed by
    # Normativa, its «Linking» page read, 21/12) except the copyright notices still to read
    # (see the next test): those and the date of the list are what is still open
    problems = build.page_problems(lang, _page(lang))
    notices = [p for p in problems if "[da verificare: avviso di copyright]" in p]
    assert len(notices) == len(_CC_BY_NOTICE_TO_READ), problems
    assert len(problems) == len(notices) + 1, problems
    assert any("[DATA_FONTI]" in p for p in problems), problems
    monkeypatch.setitem(build._VALUES, "DATA_FONTI", "13 dicembre 2026")
    assert build.page_problems(lang, _page(lang)) == notices
    assert all(not work.open_points for work in works)

    # one real CC BY document losing its version holds the real page back again
    index = next(i for i, work in enumerate(works) if work.kind == "cc_by")
    works[index] = works[index].model_copy(update={"licence_version": None})
    monkeypatch.setattr(build.sources_page, "load_works", lambda _repo: works)

    problems = build.page_problems(lang, _page(lang))

    assert any("[da verificare: versione]" in problem for problem in problems)
    ready, held = build.ready_slugs(lang)
    assert _SLUG in held and _SLUG not in ready


# CC BY entries whose copyright notice is still to be read (ask the Cercafonti). Each holds the
# page back; the set is empty since 21/12/2026 (the DAFF notice, read on its copyright page).
_CC_BY_NOTICE_TO_READ: set[str] = set()


def test_every_cc_by_entry_keeps_its_copyright_notice_or_records_that_it_has_none(
    build: ModuleType,
) -> None:
    # CC BY asks to keep the copyright notice the document supplies (4.0 §3(a)(1)(A)(iv)):
    # the Cercafonti read them in the Europe PMC XML (13/12, confirmed 21/12)
    shown = {work.url for work in build.sources_page.load_works(build.REPO_DIR)}
    from packages.core.domain.knowledge.source_works import WORKS

    without = {
        key
        for key, work in WORKS.items()
        if work.kind == "cc_by"
        and work.url in shown
        and not work.copyright_notice
        and not work.copyright_notice_absent
    }
    assert without == _CC_BY_NOTICE_TO_READ
    entry = build.sources_page.entry(WORKS["epmc-vaccination-and-antibody-testing-in-cats"])
    assert "© 2022 by the authors." in entry


def test_the_sources_date_is_separate_from_the_legal_texts_date(
    build: ModuleType, monkeypatch: pytest.MonkeyPatch
) -> None:
    # a new source re-dates this list only, never the privacy notice (and the other way round)
    lang = build._load_lang("it")
    monkeypatch.setitem(build._VALUES, "DATA", "13/12/2026")
    assert any("[DATA_FONTI]" in p for p in build.page_problems(lang, _page(lang)))

    monkeypatch.delitem(build._VALUES, "DATA")
    monkeypatch.setitem(build._VALUES, "DATA_FONTI", "20/12/2026")
    assert not any("DATA" in p for p in build.page_problems(lang, _page(lang)))
    privacy = next(page for page in lang.PAGES if page["slug"] == "privacy")
    assert any(p.endswith("[DATA]") for p in build.page_problems(lang, privacy))


def test_opening_text_is_normativa_s_with_the_contact_and_the_date(build: ModuleType) -> None:
    body = build.sources_page.page_body([], title="Fonti e licenze", contact_email="a@example.com")

    assert "una risposta può usarne uno, più d'uno o nessuno, e la chat non dice quale." in body
    assert 'scrivi a <a href="mailto:a@example.com">a@example.com</a>.' in body
    assert "Ultimo aggiornamento: [DATA_FONTI].</p>\n<h2>" in body


def test_what_the_law_sites_ask_to_say_is_on_the_page(build: ModuleType) -> None:
    """The answers of the chat carry only the link (owner, 31/12/2026)."""
    body = build.sources_page.page_body([], title="Fonti e licenze", contact_email="a@example.com")
    for source in ("Normattiva", "Gazzetta Ufficiale", "legislation.gov.uk", "boe.es", "DILA"):
        assert source in body


def test_boe_entries_carry_the_sentence_the_link_and_modified(build: ModuleType) -> None:
    from packages.core.domain.knowledge.source_works import WORKS

    boe = [work for work in WORKS.values() if work.via and work.via.startswith("BOE")]
    assert len(boe) == 1  # Ley 7/2023; the EU regulation comes from EUR-Lex (13/12/2026)
    for work in boe:
        text = build.sources_page.entry(work)
        assert (
            '<span lang="es">Basado en datos de la <a href="https://www.boe.es" rel="noopener">'
            "Agencia Estatal Boletín Oficial del Estado</a></span>."
        ) in text
        assert "Riassunto e tradotto da Quokka (modificato)." in text
        assert "Riassunto da Quokka." not in text
        # both are original texts whose pages show no update date (doc 20 §4.5, 13/12/2026)
        assert work.text_kind == "original" and work.update_date_absent
        assert "Ultimo aggiornamento" not in text and "[da verificare" not in text
    unlinked = boe[0].model_copy(update={"attribution_url": None})
    assert "[da verificare: collegamento chiesto dai termini del sito]" in (
        build.sources_page.entry(unlinked)
    )


@pytest.mark.parametrize(
    ("text_kind", "absent", "updated_on", "expected"),
    [
        # a consolidated text owes its update date: missing, it blocks, even if marked absent
        ("consolidated", True, None, "[da verificare: data dell'ultimo aggiornamento]"),
        ("consolidated", False, "2023-03-29", "29/03/2023"),
        # an original text may omit it only when its page is recorded as showing none
        ("original", False, None, "[da verificare: data dell'ultimo aggiornamento]"),
        ("original", True, None, None),
        ("original", False, "2026-11-21", "21/11/2026"),
        (None, True, None, "[da verificare: data dell'ultimo aggiornamento]"),
    ],
)
def test_the_last_update_date_follows_the_kind_of_text(
    build: ModuleType,
    text_kind: str | None,
    absent: bool,
    updated_on: str | None,
    expected: str | None,
) -> None:
    from packages.core.domain.knowledge.source_works import WORKS

    work = WORKS["es-ley-7-2023"].model_copy(
        update={"text_kind": text_kind, "update_date_absent": absent, "updated_on": updated_on}
    )
    text = build.sources_page.entry(work)

    if expected is None:
        assert "Ultimo aggiornamento" not in text and "[da verificare" not in text
    else:
        assert f"</span>. Ultimo aggiornamento: {expected}. " in text


@pytest.mark.parametrize(("text_kind", "ready"), [("consolidated", False), ("original", True)])
def test_an_undated_boe_text_blocks_the_release_unless_it_is_an_original(
    build: ModuleType, monkeypatch: pytest.MonkeyPatch, text_kind: str, ready: bool
) -> None:
    from packages.core.domain.knowledge.source_works import WORKS

    boe = WORKS["es-ley-7-2023"].model_copy(
        update={"text_kind": text_kind, "update_date_absent": True, "updated_on": None}
    )
    lang = _lang_with([*_complete(), boe], build, monkeypatch)
    build._VALUES.update({"DATA_FONTI": "12 dicembre 2026"})

    ready_slugs, held = build.ready_slugs(lang)

    assert (_SLUG in ready_slugs) is ready and (_SLUG in held) is not ready


def test_a_cc_by_year_is_s_d_only_where_the_data_say_there_is_none(build: ModuleType) -> None:
    cc_by = _complete()[0].model_copy(update={"year": None})

    assert "(s.d.)." in build.sources_page.entry(cc_by.model_copy(update={"no_year": True}))
    assert "([da verificare: anno])." in build.sources_page.entry(cc_by)
    assert "(2025)." in build.sources_page.entry(
        _complete()[0].model_copy(update={"no_year": True})
    )


def test_a_cc_by_entry_needs_its_copyright_notice(build: ModuleType) -> None:
    base = _complete()[0].model_copy(update={"copyright_notice": None})
    marker = "[da verificare: avviso di copyright]"

    for version in ("2.0", "3.0", "4.0"):
        work = base.model_copy(update={"licence_version": version})
        assert marker in build.sources_page.entry(work)
        assert marker not in build.sources_page.entry(
            work.model_copy(update={"copyright_notice_absent": True})
        )
        assert marker not in build.sources_page.entry(
            work.model_copy(update={"copyright_notice": "© 2013 The Authors"})
        )


def test_mattilsynet_entries_use_its_own_citation_form(build: ModuleType) -> None:
    from packages.core.domain.knowledge.source_works import WORKS

    mattilsynet = [w for w in WORKS.values() if w.body and w.body.startswith("Mattilsynet")]
    assert mattilsynet and all(work.kilde == "Mattilsynet" for work in mattilsynet)
    for work in mattilsynet:
        assert work.read_on
        year, month, day = work.read_on.split("-")
        kilde = f"(Kilde: Mattilsynet, {work.url}, {day}/{month}/{year})."
        assert kilde in build.sources_page.entry(work)
    # The date is the day each page was read (Cercafonti request log), not one date for all.
    assert len({work.read_on for work in mattilsynet}) > 1
    no_address = mattilsynet[0].model_copy(update={"url": None})
    assert "(Kilde: Mattilsynet, [da verificare: indirizzo della pagina], " in (
        build.sources_page.entry(no_address)
    )


def test_a_fact_only_entry_names_the_body_each_page_and_its_address(build: ModuleType) -> None:
    from packages.core.domain.knowledge.source_works import WORKS

    who = WORKS["oms-morsi-rabbia"].model_copy(update={"open_points": ()})
    text = build.sources_page.entry(who)

    assert text.startswith("Fonte: Organizzazione mondiale della sanità (OMS). ")
    for url, title, dated in (
        ("https://www.who.int/news-room/fact-sheets/detail/animal-bites", "Animal bites", "12/01"),
        ("https://www.who.int/news-room/fact-sheets/detail/rabies", "Rabies", "17/09"),
    ):
        # the address written out in full, as the WHO asks, not hidden behind a label
        assert f'<a href="{url}" rel="noopener">{url}</a>' in text
        assert f"«{title}»</span>, pagina del {dated}/" in text
    assert "Letto il 18/12/2026. Fatti riscritti da Quokka." in text
    # facts only: never «riassunto» or «modificato», never a word of approval
    assert "Riassunto" not in text and "modificato" not in text
    assert "approv" not in text.lower() and "[da verificare" not in text


@pytest.mark.parametrize("adapted", [False, True])
def test_a_fact_only_entry_carries_its_own_label_and_never_the_summary_ones(
    build: ModuleType, adapted: bool
) -> None:
    from packages.core.domain.knowledge.source_works import WORKS

    page = build.sources_page
    who = WORKS["oms-morsi-rabbia"].model_copy(update={"adapted": adapted})
    text = page.entry(who)

    # Normativa, 21/12: «Fatti riscritti da Quokka.» alone, once, at the end of the entry;
    # whatever the flags say, never the labels of summarised or translated documents
    assert text.endswith(page.FACTS) and text.count(page.FACTS) == 1
    assert page.SUMMARY not in text and page.MODIFIED not in text
    assert len(who.pages) == 2  # Animal bites and Rabies only


def test_an_open_point_shows_and_holds_the_page_back(
    build: ModuleType, monkeypatch: pytest.MonkeyPatch
) -> None:
    works = _complete()
    works[2] = works[2].model_copy(update={"open_points": ("la formula",)})
    lang = _lang_with(works, build, monkeypatch)
    build._VALUES.update({"DATA_FONTI": "12 dicembre 2026"})

    assert "[da verificare: la formula]" in build.sources_page.entry(works[2])
    ready, held = build.ready_slugs(lang)
    assert _SLUG in held and _SLUG not in ready


def test_the_opening_text_explains_every_label_an_entry_can_carry(build: ModuleType) -> None:
    from packages.core.domain.knowledge.source_works import WORKS

    page = build.sources_page
    intro = page.INTRO
    # owner, 21/12/2026: the opening names the three labels and says rewritten facts can be wrong
    for word in ("«riassunto»", "«modificato»", "«fatti riscritti»"):
        assert word in intro, word
    assert "dove non c'è una licenza aperta, riportiamo solo i fatti" in intro
    assert "un riassunto o una riscrittura può contenere errori" in intro
    # and no entry carries a label the opening does not explain
    labels = {page.SUMMARY: "riassunto", page.MODIFIED: "modificato", page.FACTS: "fatti riscritti"}
    for work in WORKS.values():
        text = page.entry(work)
        assert any(label in text for label in labels), work
