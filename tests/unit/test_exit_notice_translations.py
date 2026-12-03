"""The exit e-mails in English, Spanish, German and French: the same sentences as the Italian
approved by the owner (2 December 2026), the same {fields}, the app's own button label, and a
layout that reads right in each language."""

import json
import re
import string
from datetime import UTC, datetime
from pathlib import Path

import pytest

from packages.core.domain.exit_notices import layout, texts, translations
from packages.core.domain.localization import SupportedLocale

LANGUAGES: tuple[SupportedLocale, ...] = ("en", "es", "de", "fr")
ARB = Path("apps/mobile_app/lib/l10n")
VARIABLES = {
    "saluto": "",
    "data": "",
    "data_fine": "",
    "link_recupera": "https://app.example.com/accedi",
    "link_informativa": "https://example.com/privacy",
    "anni_registro": "5",
    "titolare": "Quokka Test S.r.l.",
    "contatto": "support@example.com",
}


def _fields(text: str) -> list[str]:
    return sorted(name for _, name, _, _ in string.Formatter().parse(text) if name)


def _sentences(text: str) -> int:
    return len(re.findall(r"[.!?](?:\s|$)", text))


@pytest.mark.parametrize("language", LANGUAGES)
def test_every_notice_exists_with_the_same_fields_as_the_italian(language: str) -> None:
    assert set(translations.TEXTS[language]) == set(texts.TEXTS)
    for template_id, italian in texts.TEXTS.items():
        subject, body = translations.TEXTS[language][template_id]
        assert _fields(subject) == _fields(italian.subject), (language, template_id)
        assert _fields(body) == _fields(italian.body), (language, template_id)
    assert _fields(translations.BLOCKS[language]) == _fields(
        texts.blocks_for("it")["blocco_cosa_resta"]
    )


@pytest.mark.parametrize("language", LANGUAGES)
def test_the_button_named_in_the_text_is_the_apps_own(language: str) -> None:
    label = json.loads((ARB / f"app_{language}.arb").read_text(encoding="utf-8"))[
        "accountRestoreCancel"
    ]
    for template_id in ("D1", "D2", "D3", "D_LATE"):
        assert label in translations.TEXTS[language][template_id][1], (language, template_id)


@pytest.mark.parametrize("language", LANGUAGES)
def test_the_layout_finds_its_words_in_every_text(language: str) -> None:
    words = translations.LAYOUT[language]
    for template_id, (_, body) in translations.TEXTS[language].items():
        italian = texts.TEXTS[template_id].body
        if "{link_recupera}" in body:
            assert f"{words['link_phrase']} {{link_recupera}}" in body, (language, template_id)
        if "Hai cambiato idea?" in italian:
            assert words["question"] in body, (language, template_id)
    assert f"{words['privacy_word']} {{link_informativa}}" in translations.BLOCKS[language]


def test_the_register_of_each_language() -> None:
    german = " ".join(body for _, body in translations.TEXTS["de"].values())
    spanish = " ".join(body for _, body in translations.TEXTS["es"].values())
    french = " ".join(body for _, body in translations.TEXTS["fr"].values())
    assert not re.search(r"\b(du|dich|dein|deine)\b", german)  # Sie
    assert not re.search(r"\b(usted|su cuenta)\b", spanish)  # tú
    assert not re.search(r"\b(tu|ton|ta|tes)\b", french)  # vous


@pytest.mark.parametrize("language", LANGUAGES)
@pytest.mark.parametrize("template_id", sorted(texts.TEXTS))
def test_every_notice_renders_whole_in_every_language(
    language: SupportedLocale, template_id: str
) -> None:
    end = datetime(2026, 12, 16, 9, 0, tzinfo=UTC)
    variables = {
        **VARIABLES,
        "saluto": texts.greeting("Anna", language),
        "data": texts.format_date(datetime(2026, 11, 16, tzinfo=UTC), language),
        "data_fine": texts.format_date(end, language),
    }
    email = layout.render_email(
        template_id, variables, login_url="https://app.example.com/accedi", language=language
    )
    assert email.subject == translations.TEXTS[language][template_id][0]
    assert "{" not in email.text and "\x00" not in email.text
    assert texts.greeting("Anna", language) in email.text
    assert f'lang="{language}"' in (email.html or "")
    words = translations.LAYOUT[language]
    if "{link_recupera}" in texts.TEXTS[template_id].body:
        assert words["link_words"] in email.text
        assert email.button_label == words["button_cancel"]
    if "{data_fine}" in texts.TEXTS[template_id].body:
        # A German date holds a full stop: it stays whole, inside its sentence.
        assert texts.format_date(end, language) in email.text


def test_the_dates_are_written_as_each_language_writes_them() -> None:
    first = datetime(2026, 12, 1, tzinfo=UTC)
    assert texts.format_date(first, "it") == "1 dicembre 2026"
    assert texts.format_date(first, "en") == "1 December 2026"
    assert texts.format_date(first, "es") == "1 de diciembre de 2026"
    assert texts.format_date(first, "de") == "1. Dezember 2026"
    assert texts.format_date(first, "fr") == "1er décembre 2026"


def test_the_question_opens_its_own_paragraph_in_every_language() -> None:
    every: tuple[SupportedLocale, ...] = ("it", *LANGUAGES)
    for language in every:
        variables = {
            **VARIABLES,
            "saluto": texts.greeting("Anna", language),
            "data": texts.format_date(datetime(2026, 11, 16, tzinfo=UTC), language),
            "data_fine": texts.format_date(datetime(2026, 12, 16, tzinfo=UTC), language),
        }
        email = layout.render_email(
            "D1", variables, login_url="https://app.example.com/accedi", language=language
        )
        words = translations.LAYOUT.get(language, {"question": "Hai cambiato idea?"})
        assert "\n\n" + words["question"] + " " in email.text, language


def test_french_keeps_its_no_break_spaces() -> None:
    email = layout.render_email(
        "D2",
        {**VARIABLES, "saluto": "Bonjour,", "data_fine": "16 décembre 2026"},
        login_url="https://app.example.com/accedi",
        language="fr",
    )
    assert "avis\u00a0?" in email.text
    assert "suppression\u00a0»" in email.text
