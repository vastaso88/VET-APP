"""The billing texts reviewed on 25 November 2026 are the ones the app and the store pages show,
and the limits written in them are the ones the server enforces."""

from __future__ import annotations

import json
from pathlib import Path

import pytest

from packages.core.domain.subscription.limits import LIMITS_BY_PLAN

ROOT = Path(__file__).parents[3]
REVIEWED: dict[str, dict[str, str]] = json.loads(
    (ROOT / "tests" / "fixtures" / "billing_texts_2026_11_25.json").read_text(encoding="utf-8")
)
LANGUAGES = ["it", "en", "es", "de", "fr"]
L10N = ROOT / "apps" / "mobile_app" / "lib" / "l10n"


def _arb(language: str) -> dict[str, str]:
    strings: dict[str, str] = json.loads((L10N / f"app_{language}.arb").read_text(encoding="utf-8"))
    return strings


@pytest.mark.parametrize("language", LANGUAGES)
@pytest.mark.parametrize(
    "key",
    [
        "renewMonthly",
        "renewYearly",
        "renewCancelLine",
        "subscribeButton",
        "cancelButton",
        "cancelButtonNote",
    ],
)
def test_the_app_s_strings_are_the_reviewed_ones(key: str, language: str) -> None:
    assert _arb(language)[key] == REVIEWED[key][language]


@pytest.mark.parametrize("language", LANGUAGES)
@pytest.mark.parametrize("plan", sorted(LIMITS_BY_PLAN))
def test_the_limits_line_has_no_number_of_its_own_and_takes_the_servers(
    plan: str, language: str
) -> None:
    """The numbers are never written in the app: the words are a template, filled with the
    numbers the server enforces (weekly and monthly questions). No word about a day."""
    limits = LIMITS_BY_PLAN[plan]
    template = _arb(language)["billingLimitQuestions"]
    assert not any(character.isdigit() for character in template)
    line = template.format(perWeek=limits.weekly_questions, perMonth=limits.monthly_questions)
    assert str(limits.weekly_questions) in line and str(limits.monthly_questions) in line


def test_the_italian_line_says_week_and_month() -> None:
    assert (
        _arb("it")["billingLimitQuestions"] == "{perWeek} domande a settimana · {perMonth} al mese"
    )


@pytest.mark.parametrize(
    ("listing", "language"),
    [
        ("it", "it"),
        ("en-GB", "en"),
        ("en-US", "en"),
        ("en-AU", "en"),
        ("es", "es"),
        ("de", "de"),
        ("fr", "fr"),
    ],
)
def test_the_store_pages_say_that_the_plan_renews(listing: str, language: str) -> None:
    page = (ROOT / "docs" / "store" / "listings" / f"{listing}.md").read_text(encoding="utf-8")
    # One for the App Store, one for Google Play.
    assert page.splitlines().count(REVIEWED["storeListingRenewalLine"][language]) == 2
