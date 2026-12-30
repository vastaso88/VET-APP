"""The site build must refuse a publication build while any placeholder is left."""

from __future__ import annotations

import hashlib
import importlib.util
import json
import re
import shutil
import subprocess
from pathlib import Path
from types import ModuleType, SimpleNamespace
from typing import Any

import pytest

_BUILD_PATH = Path(__file__).resolve().parents[2] / "apps" / "site" / "tools" / "build.py"

_UI = {
    "skip": "Vai al contenuto",
    "nav_label": "Pagine",
    "toc_label": "Indice",
    "draft_banner": "BOZZA",
    "footer_owner": "Titolare: Mario Esempio",
    "footer_note": "Nessun cookie.",
    "footer_draft": "Sito in costruzione.",
}

_HEADER = "> BOZZA [NOME_IN_MAIUSCOLO] nell'intestazione\n\n---\n\n"
_NOTES = "\n---\n\n## Note per il revisore (da eliminare)\n\n1. Sistemare [TITOLARE].\n"


@pytest.fixture
def build(tmp_path: Path, monkeypatch: pytest.MonkeyPatch) -> ModuleType:
    spec = importlib.util.spec_from_file_location("site_build_under_test", _BUILD_PATH)
    assert spec and spec.loader
    module = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(module)
    monkeypatch.setattr(module, "REPO_DIR", tmp_path)
    monkeypatch.setattr(module, "SITE_DIR", tmp_path / "site")
    monkeypatch.setattr(module, "DRAFT", True)  # main() flips it; restored after the test
    monkeypatch.setattr(module, "OUT_DIR", None)
    monkeypatch.setattr(module, "_VALUES", {})
    # The sources of these tests are not in a git repository: the guard has its own tests.
    monkeypatch.setattr(
        module, "real_uncommitted_sources", module.uncommitted_sources, raising=False
    )
    monkeypatch.setattr(module, "uncommitted_sources", list)
    return module


def _lang(pages: list[dict[str, Any]], ui: dict[str, str] | None = None) -> SimpleNamespace:
    return SimpleNamespace(
        LANG="it",
        UI=ui or _UI,
        PAGES=pages,
        NOT_FOUND={"title": "Non trovata", "body": "<h1>Non trovata</h1>"},
    )


def _legal(tmp_path: Path, body: str, name: str = "privacy.md") -> dict[str, Any]:
    (tmp_path / name).write_text(f"{_HEADER}# Titolo\n\n{body}\n{_NOTES}", encoding="utf-8")
    return {"slug": "privacy", "nav": "Privacy", "title": "Privacy", "description": "d", "md": name}


@pytest.mark.parametrize(
    "marker",
    [
        "[TITOLARE]",
        "[CF_PIVA]",
        "[da verificare: con il legale]",
        "[da decidere: età minima]",
        "[in attesa del codice: data di nascita]",
        "[in attesa del codice]",
        "[togliere questa riga se non più usato]",
        "punto di diritto ⚖️",
    ],
)
def test_every_kind_of_open_marker_is_reported(
    build: ModuleType, tmp_path: Path, marker: str
) -> None:
    page = _legal(tmp_path, f"Prima riga pulita.\nRiga con {marker} dentro.")
    problems = build.release_problems(_lang([page]))
    assert len(problems) == 1
    assert problems[0].startswith("privacy.md:")


def test_a_note_left_in_square_brackets_blocks_the_release_but_links_do_not(
    build: ModuleType, tmp_path: Path
) -> None:
    # Normativa 21/12/2026: a sentence in brackets («[I pagamenti non sono ancora attivi…]»)
    # is a note for a decision, not text; it must never go out with its brackets.
    page = _legal(tmp_path, "Paga [I pagamenti non sono ancora attivi.] ora.")
    problems = build.page_problems(_lang([page]), page)
    assert problems == ["privacy.md:7: [I pagamenti non sono ancora attivi.]"], problems

    fine = _legal(
        tmp_path,
        "Leggi [l'informativa](/it/privacy/). Accanto c'è scritto «verificata il [data]».",
        "fine.md",
    )
    assert build.page_problems(_lang([fine]), fine) == []


def test_message_gives_the_real_line_of_the_source_file(build: ModuleType, tmp_path: Path) -> None:
    page = _legal(tmp_path, "uno\n\ndue [TITOLARE]")
    (problem,) = build.release_problems(_lang([page]))
    source_lines = (tmp_path / "privacy.md").read_text(encoding="utf-8").splitlines()
    number = int(problem.split(":")[1])
    assert "[TITOLARE]" in source_lines[number - 1]
    assert problem.endswith("[TITOLARE]")


def test_clean_pages_have_no_problems(build: ModuleType, tmp_path: Path) -> None:
    page = _legal(tmp_path, "Testo definitivo, con un [link](/it/termini/) e **grassetto**.")
    other = {"slug": "", "nav": "Home", "title": "Quokka", "description": "d", "body": "<h1>Q</h1>"}
    assert build.release_problems(_lang([page, other])) == []


def test_header_and_reviewer_notes_are_not_published_so_not_checked(
    build: ModuleType, tmp_path: Path
) -> None:
    page = _legal(tmp_path, "Testo pulito.")
    assert build.release_problems(_lang([page])) == []


def test_substitutions_that_fill_a_placeholder_resolve_it(
    build: ModuleType, tmp_path: Path
) -> None:
    page = _legal(tmp_path, "Scrivi a [EMAIL_ASSISTENZA].")
    assert build.release_problems(_lang([page]))
    page["subs"] = {"[EMAIL_ASSISTENZA]": "assistenza@example.com"}
    assert build.release_problems(_lang([page])) == []


def test_hand_written_pages_and_layout_words_are_checked(build: ModuleType) -> None:
    page = {
        "slug": "avviso-ia",
        "nav": "Avviso",
        "title": "Avviso",
        "description": "d",
        "body": "<h1>A</h1>\n<p>Durata: <mark>[da verificare: copie]</mark></p>",
    }
    ui = {**_UI, "footer_owner": "Titolare: <mark>[TITOLARE]</mark>"}
    problems = build.release_problems(_lang([page], ui))
    assert any("avviso-ia" in p and "body" in p for p in problems)
    assert any("UI[footer_owner]" in p for p in problems)


def test_draft_only_layout_words_are_not_flagged(build: ModuleType) -> None:
    ui = {**_UI, "draft_banner": "BOZZA [da compilare]", "footer_draft": "In costruzione [TODO]"}
    assert build.release_problems(_lang([], ui)) == []


def test_release_build_stops_and_writes_nothing_while_markers_remain(
    build: ModuleType,
    tmp_path: Path,
    monkeypatch: pytest.MonkeyPatch,
    capsys: pytest.CaptureFixture[str],
) -> None:
    page = _legal(tmp_path, "Titolare [TITOLARE].")
    monkeypatch.setattr(build, "LANGS", ["it"])
    monkeypatch.setattr(build, "_load_lang", lambda _lang_code: _lang([page]))

    assert build.main(["--release"]) == 1

    err = capsys.readouterr().err
    assert "Release blocked: 1 open marker" in err
    assert "privacy.md:" in err
    assert not (tmp_path / "site").exists()
    assert build.DRAFT is True


def test_release_build_with_everything_settled_publishes_without_draft_marks(
    build: ModuleType, tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    page = _legal(tmp_path, "Testo definitivo.")
    monkeypatch.setattr(build, "LANGS", ["it"])
    monkeypatch.setattr(build, "_load_lang", lambda _lang_code: _lang([page]))

    assert build.main(["--release"]) == 0

    site = tmp_path / "site"
    html = (site / "it" / "privacy" / "index.html").read_text(encoding="utf-8")
    assert "noindex" not in html
    assert 'class="draft"' not in html
    assert "Sito in costruzione" not in html
    assert (site / "robots.txt").read_text(encoding="utf-8") == "User-agent: *\nAllow: /\n"


def test_default_build_stays_a_draft_even_with_markers(
    build: ModuleType, tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    page = _legal(tmp_path, "Titolare [TITOLARE].")
    monkeypatch.setattr(build, "LANGS", ["it"])
    monkeypatch.setattr(build, "_load_lang", lambda _lang_code: _lang([page]))

    assert build.main([]) == 0

    site = tmp_path / "site"
    html = (site / "it" / "privacy" / "index.html").read_text(encoding="utf-8")
    assert "noindex" in html
    assert 'class="draft"' in html
    assert "<mark>[TITOLARE]</mark>" in html
    assert (site / "robots.txt").read_text(encoding="utf-8") == "User-agent: *\nDisallow: /\n"


_OWNER = {
    "QUOKKA_SITE_TITOLARE": "Esempio & Figli S.r.l.",
    "QUOKKA_SITE_SEDE": "Via Esempio 1, 00100 Roma",
}


def _footer_lang(page: dict[str, Any]) -> SimpleNamespace:
    return _lang([page], {**_UI, "footer_owner": "Titolare: [TITOLARE], [SEDE]."})


def test_environment_values_fill_placeholders_in_texts_and_footer(
    build: ModuleType, tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    page = _legal(tmp_path, "Titolare: **[TITOLARE]**, sede [SEDE].")
    monkeypatch.setattr(build, "LANGS", ["it"])
    monkeypatch.setattr(build, "_load_lang", lambda _code: _footer_lang(page))

    assert build.main(["--release"], _OWNER) == 0

    html = (tmp_path / "site" / "it" / "privacy" / "index.html").read_text(encoding="utf-8")
    assert "<strong>Esempio &amp; Figli S.r.l.</strong>" in html  # escaped, never raw markup
    assert "Via Esempio 1, 00100 Roma" in html
    assert "Titolare: Esempio &amp; Figli S.r.l., Via Esempio 1, 00100 Roma." in html
    assert "[TITOLARE]" not in html
    assert "<mark>" not in html


def test_release_stops_naming_the_variables_that_are_missing(
    build: ModuleType,
    tmp_path: Path,
    monkeypatch: pytest.MonkeyPatch,
    capsys: pytest.CaptureFixture[str],
) -> None:
    page = _legal(tmp_path, "Titolare [TITOLARE], sede [SEDE], PEC [PEC].")
    monkeypatch.setattr(build, "LANGS", ["it"])
    monkeypatch.setattr(build, "_load_lang", lambda _code: _footer_lang(page))

    assert build.main(["--release"], {"QUOKKA_SITE_TITOLARE": "Esempio S.r.l."}) == 1

    err = capsys.readouterr().err
    assert "QUOKKA_SITE_<NAME>" in err
    assert "SEDE" in err and "PEC" in err
    assert "Open names: SEDE, PEC" in err  # TITOLARE is set, so it is not open
    assert "Esempio S.r.l." not in err
    assert not (tmp_path / "site").exists()


@pytest.mark.parametrize("value", ["a | b", "[x]", "riga\ndue", "<b>", "`x`", "*x*"])
def test_unusable_values_are_refused_without_echoing_them(
    build: ModuleType,
    tmp_path: Path,
    monkeypatch: pytest.MonkeyPatch,
    capsys: pytest.CaptureFixture[str],
    value: str,
) -> None:
    values, errors = build.values_from_environ({"QUOKKA_SITE_TITOLARE": value})
    assert values == {}
    assert errors and value not in errors[0]

    page = _legal(tmp_path, "Testo definitivo.")
    monkeypatch.setattr(build, "_load_lang", lambda _code: _lang([page]))
    monkeypatch.setattr(build, "LANGS", ["it"])
    assert build.main(["--release"], {"QUOKKA_SITE_TITOLARE": value}) == 1
    assert "unusable environment variable" in capsys.readouterr().err


def test_environment_reading_ignores_other_variables_and_blank_values(build: ModuleType) -> None:
    values, errors = build.values_from_environ(
        {
            "QUOKKA_SITE_SEDE": "  Via Esempio 1  ",
            "QUOKKA_SITE_PEC": "   ",
            "PATH": "/usr/bin",
            "QUOKKA_OTHER": "x",
        }
    )
    assert values == {"SEDE": "Via Esempio 1"}
    assert errors == []


def test_draft_build_ignores_the_environment_and_keeps_placeholders(
    build: ModuleType, tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    page = _legal(tmp_path, "Titolare [TITOLARE].")
    monkeypatch.setattr(build, "LANGS", ["it"])
    monkeypatch.setattr(build, "_load_lang", lambda _code: _footer_lang(page))

    assert build.main([], _OWNER) == 0

    html = (tmp_path / "site" / "it" / "privacy" / "index.html").read_text(encoding="utf-8")
    assert "Esempio" not in html
    assert html.count("<mark>[TITOLARE]</mark>") == 2  # text and footer


def test_out_directory_gets_the_whole_site_and_leaves_the_sources_alone(
    build: ModuleType, tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    (tmp_path / "site" / "assets").mkdir(parents=True)
    (tmp_path / "site" / "assets" / "style.css").write_text("body{}", encoding="utf-8")
    page = _legal(tmp_path, "Testo definitivo.")
    monkeypatch.setattr(build, "LANGS", ["it"])
    monkeypatch.setattr(build, "_load_lang", lambda _code: _lang([page]))
    out = tmp_path / "dist"

    assert build.main(["--release", "--out", str(out)], {}) == 0

    for name in (
        "index.html",
        "404.html",
        "robots.txt",
        "it/privacy/index.html",
        "assets/style.css",
    ):
        assert (out / name).is_file(), name
    assert not (tmp_path / "site" / "it").exists()


@pytest.mark.parametrize(
    ("vercel_env", "expect_release"), [("production", True), ("preview", False), (None, False)]
)
def test_vercel_mode_releases_only_for_production(
    build: ModuleType,
    tmp_path: Path,
    monkeypatch: pytest.MonkeyPatch,
    vercel_env: str | None,
    expect_release: bool,
) -> None:
    (tmp_path / "site" / "assets").mkdir(parents=True)
    page = _legal(tmp_path, "Titolare [TITOLARE].")
    monkeypatch.setattr(build, "LANGS", ["it"])
    monkeypatch.setattr(build, "_load_lang", lambda _code: _lang([page]))
    environ = {"VERCEL_ENV": vercel_env} if vercel_env else {}
    out = tmp_path / "dist"

    code = build.main(["--vercel", "--out", str(out)], environ)

    if expect_release:
        assert code == 1  # the placeholder is open: production must not go out
        assert not out.exists()
    else:
        assert code == 0
        assert "noindex" in (out / "it" / "privacy" / "index.html").read_text(encoding="utf-8")


_FOOTER = (
    "Titolare: [TITOLARE]. Capitale sociale versato: [CAPITALE_SOCIALE_VERSATO]. "
    "[SOCIO_UNICO_O_VUOTO]"
)


def _footer_of(build: ModuleType, tmp_path: Path) -> str:
    html = (tmp_path / "site" / "it" / "privacy" / "index.html").read_text(encoding="utf-8")
    return str(html.split('<footer class="site-footer">')[1].split("</p>")[0])


def _company_lang(page: dict[str, Any]) -> SimpleNamespace:
    return _lang([page], {**_UI, "footer_owner": _FOOTER})


def test_optional_placeholder_without_value_is_left_out_and_never_blocks(
    build: ModuleType, tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    page = _legal(tmp_path, "Testo definitivo.")
    monkeypatch.setattr(build, "LANGS", ["it"])
    monkeypatch.setattr(build, "_load_lang", lambda _code: _company_lang(page))
    environ = {
        "QUOKKA_SITE_TITOLARE": "Esempio S.r.l.",
        "QUOKKA_SITE_CAPITALE_SOCIALE_VERSATO": "10.000 euro",
    }

    assert build.main(["--release"], environ) == 0

    footer = _footer_of(build, tmp_path)
    assert footer.endswith("Capitale sociale versato: 10.000 euro.")
    assert "SOCIO_UNICO" not in footer


def test_optional_placeholder_with_value_is_shown_as_given(
    build: ModuleType, tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    page = _legal(tmp_path, "Testo definitivo.")
    monkeypatch.setattr(build, "LANGS", ["it"])
    monkeypatch.setattr(build, "_load_lang", lambda _code: _company_lang(page))
    environ = {
        "QUOKKA_SITE_TITOLARE": "Esempio S.r.l.",
        "QUOKKA_SITE_CAPITALE_SOCIALE_VERSATO": "10.000 euro",
        "QUOKKA_SITE_SOCIO_UNICO_O_VUOTO": "Società con socio unico.",
    }

    assert build.main(["--release"], environ) == 0

    assert _footer_of(build, tmp_path).endswith("10.000 euro. Società con socio unico.")


def test_required_company_facts_still_block_while_optional_ones_do_not(
    build: ModuleType,
    tmp_path: Path,
    monkeypatch: pytest.MonkeyPatch,
    capsys: pytest.CaptureFixture[str],
) -> None:
    page = _legal(tmp_path, "Testo definitivo.")
    monkeypatch.setattr(build, "LANGS", ["it"])
    monkeypatch.setattr(build, "_load_lang", lambda _code: _company_lang(page))

    assert build.main(["--release"], {"QUOKKA_SITE_TITOLARE": "Esempio S.r.l."}) == 1

    err = capsys.readouterr().err
    assert "Open names: CAPITALE_SOCIALE_VERSATO." in err
    assert "SOCIO_UNICO" not in err


def test_draft_keeps_the_optional_placeholder_visible(
    build: ModuleType, tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    page = _legal(tmp_path, "Testo definitivo.")
    monkeypatch.setattr(build, "LANGS", ["it"])
    monkeypatch.setattr(build, "_load_lang", lambda _code: _company_lang(page))

    assert build.main([], {}) == 0

    assert "<mark>[SOCIO_UNICO_O_VUOTO]</mark>" in _footer_of(build, tmp_path)


def test_real_footer_has_the_company_register_data_and_each_name_is_documented(
    build: ModuleType,
) -> None:
    footer = build._load_lang("it").UI["footer_owner"]
    names = set(re.findall(r"\[([A-Z][A-Z0-9_]+)\]", footer))
    assert {
        "TITOLARE",
        "SEDE",
        "CF_PIVA",
        "REA_REGISTRO_IMPRESE_SE_SOCIETA",
        "CAPITALE_SOCIALE_VERSATO",
    } <= names
    example = (_BUILD_PATH.parents[1] / ".env.example").read_text(encoding="utf-8")
    for name in names:
        assert f"QUOKKA_SITE_{name}=" in example, name


# --- partial publication: only the pages that are ready go out -------------------------

_HOME = {
    "slug": "",
    "nav": "Home",
    "title": "Quokka",
    "description": "d",
    "body": "<h1>Quokka</h1>\n<!--PLAY-->\n<!--CARDS-->",
}
_PLAY_UI = {
    **_UI,
    "play_soon": "<p>Presto su Google Play</p>",
    "play_button": '<a href="{url}">Scarica</a>',
}


def _partial_lang(pages: list[dict[str, Any]], **extra: Any) -> SimpleNamespace:
    lang = _lang([_HOME, *pages], _PLAY_UI)
    for key, value in extra.items():
        setattr(lang, key, value)
    return lang


def _hand_page(slug: str, body: str = "<h1>P</h1>") -> dict[str, Any]:
    return {
        "slug": slug,
        "nav": slug,
        "title": slug.title(),
        "description": "d",
        "body": body,
        "card": f"card {slug}",
    }


def test_partial_release_publishes_ready_pages_and_holds_back_the_others(
    build: ModuleType, tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    privacy = _legal(tmp_path, "Titolare [TITOLARE] [in attesa del codice].")
    privacy["card"] = "card privacy"
    help_page = _hand_page("supporto")
    monkeypatch.setattr(build, "LANGS", ["it"])
    monkeypatch.setattr(build, "_load_lang", lambda _code: _partial_lang([privacy, help_page]))
    (tmp_path / "site" / "assets").mkdir(parents=True)
    out = tmp_path / "dist"

    assert build.main(["--release", "--partial", "--out", str(out)], {}) == 0

    assert not (out / "it" / "privacy").exists()
    home = (out / "it" / "index.html").read_text(encoding="utf-8")
    assert "noindex" not in home
    assert '/it/supporto/"' in home and "card supporto" in home
    assert "/it/privacy/" not in home  # neither in the menu nor among the cards
    assert "Presto su Google Play" in home


def test_partial_release_holds_back_a_clean_page_that_links_to_a_held_one(
    build: ModuleType, tmp_path: Path
) -> None:
    privacy = _legal(tmp_path, "[da verificare: tutto]")
    notice = _hand_page("avviso-ia", '<h1>A</h1><a href="/it/privacy/">informativa</a>')
    ready, held = build.ready_slugs(_partial_lang([privacy, notice]))
    assert ready == {""}
    assert "privacy" in held["avviso-ia"][0]


def test_partial_release_still_needs_the_home_and_the_footer(
    build: ModuleType,
    tmp_path: Path,
    monkeypatch: pytest.MonkeyPatch,
    capsys: pytest.CaptureFixture[str],
) -> None:
    lang = _partial_lang([])
    lang.UI = {**_PLAY_UI, "footer_owner": "Quokka è un servizio di [TITOLARE]."}
    monkeypatch.setattr(build, "LANGS", ["it"])
    monkeypatch.setattr(build, "_load_lang", lambda _code: lang)
    out = tmp_path / "dist"

    assert build.main(["--release", "--partial", "--out", str(out)], {}) == 1
    assert "Open names: TITOLARE" in capsys.readouterr().err
    assert not out.exists()


def test_a_corrected_copy_replaces_the_text_a_page_names_for_that_build_only(
    build: ModuleType, tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    # Normativa corrects a legal text in a copy outside docs/ (21/12: the privacy notice
    # still described a removed cache): the release reads the copy, the draft the original.
    page = _legal(tmp_path, "Testo vecchio, con la cache.")
    copy = tmp_path / "outside" / "copia.md"
    copy.parent.mkdir()
    copy.write_text(f"{_HEADER}# Titolo\n\nTesto corretto.\n{_NOTES}", encoding="utf-8")
    (tmp_path / "site" / "assets").mkdir(parents=True)
    monkeypatch.setattr(build, "LANGS", ["it"])
    monkeypatch.setattr(build, "_load_lang", lambda _code: _lang([page]))
    out = tmp_path / "dist"

    assert build.main(["--release", "--out", str(out), "--md-from", f"privacy.md={copy}"]) == 0
    html = (out / "it" / "privacy" / "index.html").read_text(encoding="utf-8")
    assert "Testo corretto." in html and "cache" not in html

    assert build.main([]) == 0  # without the option the page names its own file again
    assert "cache" in (tmp_path / "site" / "it" / "privacy" / "index.html").read_text("utf-8")

    for bad in (f"altro.md={copy}", "privacy.md=" + str(tmp_path / "missing.md")):
        with pytest.raises(SystemExit):
            build.main(["--release", "--md-from", bad])


def test_partial_needs_release(build: ModuleType) -> None:
    with pytest.raises(SystemExit):
        build.main(["--partial"], {})


def test_store_link_turns_the_notice_into_the_download_button(
    build: ModuleType, tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    url = "https://play.google.com/store/apps/details?id=net.example.app&hl=it"
    monkeypatch.setattr(build, "LANGS", ["it"])
    monkeypatch.setattr(build, "_load_lang", lambda _code: _partial_lang([], PLAY_STORE_URL=url))
    (tmp_path / "site" / "assets").mkdir(parents=True)
    out = tmp_path / "dist"

    assert build.main(["--release", "--partial", "--out", str(out)], {}) == 0

    home = (out / "it" / "index.html").read_text(encoding="utf-8")
    assert 'href="https://play.google.com/store/apps/details?id=net.example.app&amp;hl=it"' in home
    assert "Presto su Google Play" not in home


def test_env_file_fills_owner_data_and_ignores_other_lines(
    build: ModuleType, tmp_path: Path
) -> None:
    env = tmp_path / "owner.env"
    env.write_text(
        '# commento\nQUOKKA_SITE_TITOLARE="Esempio S.r.l."\nALTRO=x\n\n'
        "QUOKKA_SITE_SEDE = Via Esempio 1\n",
        encoding="utf-8",
    )
    assert build.read_env_file(env) == {
        "QUOKKA_SITE_TITOLARE": "Esempio S.r.l.",
        "QUOKKA_SITE_SEDE": "Via Esempio 1",
    }


def test_real_home_is_ready_except_for_owner_data(
    build: ModuleType, monkeypatch: pytest.MonkeyPatch
) -> None:
    monkeypatch.setattr(build, "REPO_DIR", _BUILD_PATH.parents[3])
    lang = build._load_lang("it")
    ready, held = build.ready_slugs(lang)
    assert "" in ready, held.get("")
    assert "<!--PLAY-->" in lang.PAGES[0]["body"] and "<!--CARDS-->" in lang.PAGES[0]["body"]


def test_release_output_starts_empty_so_old_pages_are_never_uploaded(
    build: ModuleType, tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    monkeypatch.setattr(build, "LANGS", ["it"])
    monkeypatch.setattr(build, "_load_lang", lambda _code: _partial_lang([]))
    (tmp_path / "site" / "assets").mkdir(parents=True)
    out = tmp_path / "dist"
    (out / "it" / "privacy").mkdir(parents=True)
    (out / "it" / "privacy" / "index.html").write_text("bozza vecchia", encoding="utf-8")

    assert build.main(["--release", "--partial", "--out", str(out)], {}) == 0

    assert not (out / "it" / "privacy").exists()
    assert (out / "it" / "index.html").is_file()


def test_the_footer_links_every_published_document_and_never_a_held_one(
    build: ModuleType, tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    privacy = _legal(tmp_path, "Titolare [TITOLARE] [in attesa del codice].")
    privacy["footer"] = "docs"
    cookie = {**_hand_page("cookie"), "footer": "docs"}
    access = {**_hand_page("accessibilita"), "footer": "site"}
    ui = {**_PLAY_UI, "footer_docs": "Documenti", "footer_site": "Il sito"}
    lang = _lang([_HOME, privacy, cookie, access], ui)
    monkeypatch.setattr(build, "LANGS", ["it"])
    monkeypatch.setattr(build, "_load_lang", lambda _code: lang)
    (tmp_path / "site" / "assets").mkdir(parents=True)
    out = tmp_path / "dist"

    assert build.main(["--release", "--partial", "--out", str(out)], {}) == 0

    page = (out / "it" / "cookie" / "index.html").read_text(encoding="utf-8")
    footer = page.split('<footer class="site-footer">', 1)[1]
    assert '<nav aria-label="Documenti"><h2>Documenti</h2>' in footer
    assert 'href="/it/cookie/" aria-current="page"' in footer
    assert 'href="/it/accessibilita/"' in footer
    assert "/it/privacy/" not in page  # held back: in no menu, card or footer


_REAL_SITE = _BUILD_PATH.parents[1]


def test_the_real_site_loads_nothing_from_other_sites_and_runs_no_script(
    build: ModuleType, tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    import re

    monkeypatch.setattr(build, "REPO_DIR", _BUILD_PATH.parents[3])
    monkeypatch.setattr(build, "SITE_DIR", _REAL_SITE)
    monkeypatch.setattr(build, "OUT_DIR", tmp_path / "draft")
    build.build_lang("it")
    build.build_root()

    pages = list((tmp_path / "draft").rglob("*.html"))
    assert len(pages) > 10
    for path in pages:
        text = path.read_text(encoding="utf-8")
        assert "<script" not in text.lower(), path
        assert 'lang="it"' in text, path
        if path.parent != tmp_path / "draft":  # the root page only redirects to /it/
            assert 'class="skip"' in text, path
        # what the browser fetches by itself (styles, images, fonts) is always on this site
        for url in re.findall(r'<(?:link|img|source)[^>]+(?:href|src)="([^"]+)"', text):
            assert url.startswith("/"), (path, url)
    css = (_REAL_SITE / "assets" / "style.css").read_text(encoding="utf-8")
    assert re.findall(r"url\(([^)]+)\)", css) and all(
        u.strip("\"'").startswith("/assets/fonts/") for u in re.findall(r"url\(([^)]+)\)", css)
    )
    for font in re.findall(r'url\("(/assets/fonts/[^"]+)"\)', css):
        assert (_REAL_SITE / font.lstrip("/")).is_file(), font
    for licence in ("OFL-Figtree.txt", "OFL-Fraunces.txt"):
        assert "SIL Open Font License" in (_REAL_SITE / "assets" / "fonts" / licence).read_text(
            encoding="utf-8"
        )


@pytest.mark.parametrize("config", ["firebase.json", "vercel.json"])
def test_the_security_policy_lets_the_site_fonts_in_and_nothing_else(config: str) -> None:
    text = (_REAL_SITE / config).read_text(encoding="utf-8")
    assert "default-src 'none'" in text
    assert "font-src 'self'" in text and "script-src" not in text


# --- languages -------------------------------------------------------------------------------

_EN_UI = {
    **_PLAY_UI,
    "skip": "Skip to content",
    "lang_label": "Language",
    "in_italian": "(in Italian)",
    "pointer": (
        '<h1>{title}</h1><p>Italian only.</p><p><a href="{url}" hreflang="it">Italian</a></p>'
    ),
}


def _en(reviewed: set[str], released: dict[str, str] | None = None) -> SimpleNamespace:
    home = {**_HOME, "body": "<h1>Quokka EN</h1>\n<!--PLAY-->\n<!--CARDS-->"}
    privacy = {
        "slug": "privacy",
        "legal": True,
        "title": "Privacy policy",
        "description": "d",
        "card": "card privacy en",
        "footer": "docs",
        "body": "<h1>Privacy policy</h1><p>English text.</p>",
        "translation_note": "Translation of the Italian text.",
    }
    cookie = {
        **_hand_page("cookie", '<h1>Cookies</h1><a href="/en/privacy/">p</a>'),
        "footer": "docs",
    }
    return SimpleNamespace(
        LANG="en",
        UI=_EN_UI,
        PAGES=[home, privacy, cookie],
        NOT_FOUND={"title": "Not found", "body": "<h1>Not found</h1>"},
        REVIEWED=frozenset(reviewed),
        LEGAL_RELEASED=released or {},
    )


def _two_languages(
    build: ModuleType, tmp_path: Path, monkeypatch: pytest.MonkeyPatch, en: SimpleNamespace
) -> Path:
    privacy = _hand_page("privacy")
    privacy["legal"] = True
    italian = _partial_lang([privacy, {**_hand_page("cookie"), "footer": "docs"}])
    modules = {"it": italian, "en": en}
    monkeypatch.setattr(build, "LANGS", ["it", "en"])
    monkeypatch.setattr(build, "_load_lang", lambda code: modules[code])
    (tmp_path / "site" / "assets").mkdir(parents=True, exist_ok=True)
    out = tmp_path / "dist"
    assert build.main(["--release", "--partial", "--out", str(out)], {}) == 0
    return out


def test_a_translation_not_yet_reviewed_is_not_published_at_all(
    build: ModuleType, tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    out = _two_languages(build, tmp_path, monkeypatch, _en(reviewed=set()))

    assert not (out / "en").exists() and not (out / "intl").exists()
    home = (out / "it" / "index.html").read_text(encoding="utf-8")
    # one language only: no language menu, no hreflang
    assert 'class="langs"' not in home and "hreflang" not in home


def test_a_reviewed_translation_goes_out_and_legal_texts_lead_to_the_italian_one(
    build: ModuleType, tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    out = _two_languages(build, tmp_path, monkeypatch, _en(reviewed={"", "cookie"}))

    home = (out / "en" / "index.html").read_text(encoding="utf-8")
    assert '<html lang="en">' in home and "Quokka EN" in home
    # the language menu: each language named in its own language, the current one marked
    assert '<nav class="langs" aria-label="Language">' in home
    assert 'href="/it/" hreflang="it" lang="it">Italiano</a>' in home
    assert 'href="/en/" hreflang="en" lang="en" aria-current="true">English</a>' in home
    # the same page in both languages: hreflang both ways, Italian as x-default
    assert '<link rel="alternate" hreflang="en" href="https://quokkapet.net/en/">' in home
    assert '<link rel="alternate" hreflang="x-default" href="https://quokkapet.net/it/">' in home
    # the legal text is not released in English: a pointer page to the Italian text
    pointer = (out / "en" / "privacy" / "index.html").read_text(encoding="utf-8")
    assert 'href="/it/privacy/" hreflang="it"' in pointer and "Italian only." in pointer
    assert '<link rel="canonical" href="https://quokkapet.net/it/privacy/">' in pointer
    assert 'content="noindex, follow"' in pointer
    assert "Privacy policy (in Italian)" in home  # its card says so
    # no hreflang to a pointer from the Italian page
    italian_privacy = (out / "it" / "privacy" / "index.html").read_text(encoding="utf-8")
    assert 'hreflang="en" href=' not in italian_privacy
    # / leads an English browser to /en/ (Firebase i18n folder), everyone else to /it/
    assert 'url=/en/"' in (out / "intl" / "en_ALL" / "index.html").read_text(encoding="utf-8")
    assert 'url=/it/"' in (out / "index.html").read_text(encoding="utf-8")


def test_a_released_legal_translation_opens_with_its_note_until_the_italian_text_changes(
    build: ModuleType,
    tmp_path: Path,
    monkeypatch: pytest.MonkeyPatch,
    capsys: pytest.CaptureFixture[str],
) -> None:
    # the Italian privacy page of _two_languages is the hand page "<h1>P</h1>"
    fingerprint = hashlib.sha256(b"<h1>P</h1>").hexdigest()[:12]
    en = _en(reviewed={""}, released={"privacy": fingerprint})
    out = _two_languages(build, tmp_path, monkeypatch, en)

    page = (out / "en" / "privacy" / "index.html").read_text(encoding="utf-8")
    assert "English text." in page and "noindex" not in page
    assert '</h1>\n<p class="notice" role="note">Translation of the Italian text.' in page
    assert '<link rel="alternate" hreflang="en" href="https://quokkapet.net/en/privacy/">' in page
    assert "(in Italian)" not in (out / "en" / "index.html").read_text(encoding="utf-8")

    # the Italian text changes: the translation is out of date and the pointer is back
    en.LEGAL_RELEASED = {"privacy": "0" * 12}
    out = _two_languages(build, tmp_path, monkeypatch, en)
    page = (out / "en" / "privacy" / "index.html").read_text(encoding="utf-8")
    assert "English text." not in page and "Italian only." in page
    assert "en/privacy: the Italian text changed" in capsys.readouterr().out


def test_a_released_legal_translation_needs_its_note(build: ModuleType) -> None:
    en = _en(reviewed={""})
    privacy = next(p for p in en.PAGES if p["slug"] == "privacy")
    del privacy["translation_note"]
    assert build.page_problems(en, privacy) == []  # still a pointer: nothing to settle
    with pytest.MonkeyPatch.context() as patch:
        patch.setattr(build, "is_pointer", lambda *_args: False)
        assert any("nota di traduzione mancante" in p for p in build.page_problems(en, privacy))


def test_a_translated_page_still_under_review_stays_out_and_so_do_links_to_it(
    build: ModuleType, tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    out = _two_languages(build, tmp_path, monkeypatch, _en(reviewed={""}))

    assert (out / "en" / "index.html").is_file()
    assert not (out / "en" / "cookie").exists()
    cookie_it = (out / "it" / "cookie" / "index.html").read_text(encoding="utf-8")
    # the language menu leads to the English home where the page has no English version
    assert 'href="/en/" hreflang="en" lang="en">English</a>' in cookie_it


def test_a_pointer_waits_for_the_italian_text_it_leads_to(
    build: ModuleType, tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    privacy = _legal(tmp_path, "Titolare [TITOLARE].")
    privacy["legal"] = True
    italian = _partial_lang([privacy])
    modules = {"it": italian, "en": _en(reviewed={"", "cookie"})}
    monkeypatch.setattr(build, "LANGS", ["it", "en"])
    monkeypatch.setattr(build, "_load_lang", lambda code: modules[code])

    ready, held = build.ready_slugs(modules["en"], base={""})

    assert "privacy" in held and "cookie" in held  # cookie links to the held privacy page
    assert "" in ready


_TOOLS = _BUILD_PATH.parent


def _real(build: ModuleType, code: str) -> Any:
    return build._load_lang(code)


@pytest.mark.parametrize("code", ["it", "en", "es", "de", "fr"])
def test_the_home_emergency_notice_is_the_apps_own_reviewed_sentence(
    build: ModuleType, code: str
) -> None:
    # A safety text: the site repeats the app's emergencyNoticeShort word for word (French
    # no-break spaces included), never a retyped version that could drift from it.
    arb = Path(__file__).resolve().parents[2] / "apps/mobile_app/lib/l10n" / f"app_{code}.arb"
    sentence = json.loads(arb.read_text(encoding="utf-8"))["emergencyNoticeShort"]
    home = _real(build, code).PAGES[0]
    notice = re.search(r'<p class="notice">(.*?)</p>', home["body"], re.S)
    assert notice is not None
    assert re.sub(r"<[^>]+>", "", notice.group(1)).endswith(" " + sentence)


@pytest.mark.parametrize("code", ["en", "es", "de", "fr"])
def test_each_translation_has_the_italian_pages_and_shared_words(
    build: ModuleType, code: str
) -> None:
    italian, other = _real(build, "it"), _real(build, code)

    assert [p["slug"] for p in other.PAGES] == [p["slug"] for p in italian.PAGES]
    assert other.CONTACT_EMAIL == italian.CONTACT_EMAIL
    for it_page, page in zip(italian.PAGES, other.PAGES, strict=True):
        # the same pages are legal texts in every language (they wait for Normativa)
        assert bool(page.get("legal")) == bool(it_page.get("legal")), page["slug"]
        for key in ("nav", "footer", "card"):
            assert bool(page.get(key)) == bool(it_page.get(key)), (page["slug"], key)
        if not page.get("legal"):
            # same sections (heading ids) and the same open points as the Italian page
            ids = re.findall(r'id="([a-z-]+)"', it_page["body"])
            assert re.findall(r'id="([a-z-]+)"', page["body"]) == ids, page["slug"]
            assert re.findall(r"\[[^\]]+\]", page["body"]) == re.findall(
                r"\[[^\]]+\]", it_page["body"]
            ), page["slug"]
            # a translated page links within its own language
            assert "/it/" not in page["body"], page["slug"]
    shared = set(italian.UI) - {"play_button"} | {"in_italian", "pointer"}
    assert shared <= set(other.UI), shared - set(other.UI)
    assert "{title}" in other.UI["pointer"] and 'href="{url}" hreflang="it"' in other.UI["pointer"]
    # nothing goes public before review (reviewers) and release (Normativa)
    assert isinstance(other.REVIEWED, frozenset) and isinstance(other.LEGAL_RELEASED, dict)


_PREVAILS = {"en": "prevails", "es": "prevalece", "de": "gilt der italienische", "fr": "prévaut"}
_LONG_NOTE_SLUGS = {"privacy", "termini"}
_SHORT_NOTE_SLUGS = {"cancellazione-account", "avviso-ia"}


@pytest.mark.parametrize("lang", ["en", "es", "de", "fr"])
def test_legal_translation_notes_are_the_two_versions_the_owner_and_normativa_agreed(
    build: ModuleType, lang: str
) -> None:
    lang_mod = build._load_lang(lang)
    pages = {p["slug"]: p for p in lang_mod.PAGES if p.get("legal")}
    assert _LONG_NOTE_SLUGS | _SHORT_NOTE_SLUGS <= set(pages)
    for slug in _LONG_NOTE_SLUGS:
        note = pages[slug]["translation_note"]
        assert _PREVAILS[lang] in note and "[DATA]" in note, (lang, slug)
        assert pages[slug].get("translation_link") is True, (lang, slug)
    for slug in _SHORT_NOTE_SLUGS:
        note = pages[slug]["translation_note"]  # the owner decided «prevale» for these two only
        assert _PREVAILS[lang] not in note and "[DATA]" in note, (lang, slug)
        assert not pages[slug].get("translation_link"), (lang, slug)
    for page in pages.values():
        assert "[da verificare" not in page.get("translation_note", ""), (lang, page["slug"])
    assert lang_mod.UI["italian_text_link"]


def test_the_long_note_links_to_the_italian_text_and_the_short_one_does_not(
    build: ModuleType, tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    fingerprint = hashlib.sha256(b"<h1>P</h1>").hexdigest()[:12]
    en = _en(reviewed={""}, released={"privacy": fingerprint})
    en.UI = {**_EN_UI, "italian_text_link": "Read the Italian text"}
    privacy = next(p for p in en.PAGES if p["slug"] == "privacy")
    privacy["translation_link"] = True

    page = _two_languages(build, tmp_path, monkeypatch, en) / "en" / "privacy" / "index.html"
    html = page.read_text(encoding="utf-8")
    assert (
        'Translation of the Italian text. <a href="/it/privacy/" hreflang="it" lang="it">' in html
    )
    assert "Read the Italian text</a></p>" in html

    del privacy["translation_link"]
    page = (
        _two_languages(build, tmp_path / "again", monkeypatch, en) / "en" / "privacy" / "index.html"
    )
    assert "Read the Italian text" not in page.read_text(encoding="utf-8")


# --- A public page is built from committed text only -----------------------------------------

_GIT = ["git", "-c", "user.name=t", "-c", "user.email=t@example.com", "-c", "commit.gpgsign=false"]


def _committed_repo(build: ModuleType, tmp_path: Path, monkeypatch: pytest.MonkeyPatch) -> Path:
    """A real temporary repository holding one committed legal text; the build reads it."""
    page = _legal(tmp_path, "Testo definitivo.")
    monkeypatch.setattr(build, "LANGS", ["it"])
    monkeypatch.setattr(build, "_load_lang", lambda _lang_code: _lang([page]))
    monkeypatch.setattr(build, "uncommitted_sources", build.real_uncommitted_sources)
    subprocess.run([*_GIT, "init", "-q"], cwd=tmp_path, check=True)
    subprocess.run([*_GIT, "add", "privacy.md"], cwd=tmp_path, check=True)
    subprocess.run([*_GIT, "commit", "-q", "-m", "text"], cwd=tmp_path, check=True)
    return tmp_path / "privacy.md"


@pytest.mark.skipif(shutil.which("git") is None, reason="git is not installed")
def test_a_release_from_committed_text_goes_out(
    build: ModuleType, tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    _committed_repo(build, tmp_path, monkeypatch)

    assert build.main(["--release"]) == 0
    assert (tmp_path / "site" / "it" / "privacy" / "index.html").is_file()


@pytest.mark.skipif(shutil.which("git") is None, reason="git is not installed")
def test_a_release_stops_naming_the_source_with_changes_not_committed(
    build: ModuleType,
    tmp_path: Path,
    monkeypatch: pytest.MonkeyPatch,
    capsys: pytest.CaptureFixture[str],
) -> None:
    text = _committed_repo(build, tmp_path, monkeypatch)
    text.write_text(text.read_text(encoding="utf-8") + "\nUna riga ancora in lavorazione.\n")

    assert build.main(["--release"]) == 1

    err = capsys.readouterr().err
    assert "committed text only" in err
    assert "privacy.md: changes not committed" in err
    assert not (tmp_path / "site").exists()


@pytest.mark.skipif(shutil.which("git") is None, reason="git is not installed")
def test_a_draft_only_warns_about_the_source_with_changes_not_committed(
    build: ModuleType,
    tmp_path: Path,
    monkeypatch: pytest.MonkeyPatch,
    capsys: pytest.CaptureFixture[str],
) -> None:
    text = _committed_repo(build, tmp_path, monkeypatch)
    text.write_text(text.read_text(encoding="utf-8") + "\nUna riga in lavorazione.\n")

    assert build.main([]) == 0

    assert "privacy.md: changes not committed" in capsys.readouterr().err
    assert (tmp_path / "site" / "it" / "privacy" / "index.html").is_file()


@pytest.mark.skipif(shutil.which("git") is None, reason="git is not installed")
def test_a_source_never_committed_counts_as_not_committed(
    build: ModuleType, tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    _committed_repo(build, tmp_path, monkeypatch)
    subprocess.run([*_GIT, "rm", "-q", "--cached", "privacy.md"], cwd=tmp_path, check=True)

    assert build.main(["--release"]) == 1


def test_a_release_stops_when_git_is_missing_but_a_draft_does_not(
    build: ModuleType, tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    page = _legal(tmp_path, "Testo definitivo.")
    monkeypatch.setattr(build, "LANGS", ["it"])
    monkeypatch.setattr(build, "_load_lang", lambda _lang_code: _lang([page]))
    monkeypatch.setattr(build, "uncommitted_sources", build.real_uncommitted_sources)

    def no_git(*_args: Any, **_kwargs: Any) -> None:
        raise FileNotFoundError("git")

    monkeypatch.setattr(build.subprocess, "run", no_git)

    assert build.main(["--release"]) == 1
    assert build.main([]) == 0


def test_a_corrected_copy_outside_the_repository_is_not_checked(
    build: ModuleType, tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    page = _legal(tmp_path, "Testo definitivo.")
    monkeypatch.setattr(build, "LANGS", ["it"])
    monkeypatch.setattr(build, "_load_lang", lambda _lang_code: _lang([page]))
    monkeypatch.setitem(build._MD_FROM, "privacy.md", tmp_path / "copy.md")

    assert build._source_files() == []


# --- Facts a translated page writes in its own language ----------------------------------------


def test_a_translated_page_takes_date_and_dpo_only_in_its_own_language(
    build: ModuleType, monkeypatch: pytest.MonkeyPatch
) -> None:
    monkeypatch.setattr(
        build,
        "_VALUES",
        {
            "DATA": "23 dicembre 2026",
            "DPO_O_NON_DESIGNATO": "non designato",
            "DATA_EN": "23 December 2026",
            "DPO_O_NON_DESIGNATO_EN": "not designated",
            "TITOLARE": "Esempio S.r.l.",
        },
    )
    text = "[DATA] / [DPO_O_NON_DESIGNATO] / [TITOLARE]"

    assert build._fill(text, escape=False) == "23 dicembre 2026 / non designato / Esempio S.r.l."
    assert build._fill(text, escape=False, lang="en") == (
        "23 December 2026 / not designated / Esempio S.r.l."
    )
    # no value in that language: the marker stays open, the Italian word is never used
    assert (
        build._fill(text, escape=False, lang="fr")
        == "[DATA] / [DPO_O_NON_DESIGNATO] / Esempio S.r.l."
    )


def test_a_translation_without_its_own_date_blocks_the_release_and_names_the_variable(
    build: ModuleType,
    tmp_path: Path,
    monkeypatch: pytest.MonkeyPatch,
    capsys: pytest.CaptureFixture[str],
) -> None:
    italian = _partial_lang([])
    english = _en(reviewed={"", "privacy", "cookie"})
    english.UI = {**_EN_UI, "footer_owner": "Owner: [TITOLARE]. Updated [DATA]."}
    modules = {"it": italian, "en": english}
    monkeypatch.setattr(build, "LANGS", ["it", "en"])
    monkeypatch.setattr(build, "_load_lang", lambda code: modules[code])
    (tmp_path / "site" / "assets").mkdir(parents=True)
    italian.UI = {**_PLAY_UI, "footer_owner": "Titolare: [TITOLARE]. Aggiornato [DATA]."}
    env = {"QUOKKA_SITE_TITOLARE": "Esempio S.r.l.", "QUOKKA_SITE_DATA": "23 dicembre 2026"}

    assert build.main(["--release", "--out", str(tmp_path / "dist")], env) == 1
    err = capsys.readouterr().err
    assert "pages_en.py UI[footer_owner]" in err and "[DATA]" in err
    assert "QUOKKA_SITE_DATA_EN" in err

    assert (
        build.main(
            ["--release", "--out", str(tmp_path / "dist")],
            {**env, "QUOKKA_SITE_DATA_EN": "23 December 2026"},
        )
        == 0
    )
    footer = (tmp_path / "dist" / "en" / "index.html").read_text(encoding="utf-8")
    assert "Updated 23 December 2026." in footer


def test_the_env_example_documents_the_per_language_names(build: ModuleType) -> None:
    example = (_BUILD_PATH.parents[1] / ".env.example").read_text(encoding="utf-8")
    for lang in build.LANGS[1:]:
        for name in sorted(build._PER_LANGUAGE):
            assert f"QUOKKA_SITE_{name}_{lang.upper()}=" in example


# --- Anchors without accents, and the security address in the privacy notice ---------------------


def test_heading_anchors_have_no_accents() -> None:
    spec = importlib.util.spec_from_file_location(
        "mdlite_under_test", _BUILD_PATH.parent / "mdlite.py"
    )
    assert spec and spec.loader
    mdlite = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mdlite)

    assert mdlite.slug("4. Wer die Daten erhält") == "4-wer-die-daten-erhalt"
    assert mdlite.slug("3. Perché trattiamo i dati") == "3-perche-trattiamo-i-dati"
    assert mdlite.slug("5. Transferts hors de l'UE/EEE") == "5-transferts-hors-de-l-ue-eee"
    assert mdlite.slug("Größe und Maß") == "grosse-und-mass"
    assert mdlite.slug("¿Qué datos? — ñandú") == "que-datos-nandu"
    assert mdlite.slug("???") == "sezione"


def test_the_privacy_notice_shows_the_contact_address_as_the_security_address_in_every_language(
    build: ModuleType,
) -> None:
    spec = importlib.util.spec_from_file_location("site_build_real", _BUILD_PATH)
    assert spec and spec.loader
    real = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(real)
    for lang in real.LANGS:
        lang_mod = real._load_lang(lang)
        page = next(p for p in lang_mod.PAGES if p["slug"] == "privacy")
        text, _ = real._legal_source(page, lang)
        assert "[EMAIL_SICUREZZA]" not in text, lang
        assert f"(mailto:{lang_mod.CONTACT_EMAIL})" in text, lang


def test_a_substitution_does_not_change_the_fingerprint_of_the_italian_text() -> None:
    spec = importlib.util.spec_from_file_location("site_build_real2", _BUILD_PATH)
    assert spec and spec.loader
    real = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(real)
    page = next(p for p in real._load_lang("it").PAGES if p["slug"] == "privacy")
    assert real._legal_raw(page)[0] != real._legal_raw(page, subs=False)[0]
    plain = real._legal_raw(page, subs=False)[0]
    assert real.italian_fingerprint("privacy") == hashlib.sha256(plain.encode()).hexdigest()[:12]
