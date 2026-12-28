"""The official pages behind «Stai partendo?» (docs/product/18 §13): one list, which the
app carries inside and the admin portal reads from the server."""

import json
import re
from datetime import date
from pathlib import Path
from typing import Any

from packages.core.domain.travel.documentation import TRAVEL_COUNTRIES_FILE

ROOT = Path(__file__).resolve().parents[2]
APP_FILE = ROOT / "apps/mobile_app/assets/travel/countries.json"
PORTAL_FILE = ROOT / "apps/admin_portal/lib/travel-documentation.ts"
DATA: dict[str, Any] = json.loads(TRAVEL_COUNTRIES_FILE.read_text("utf-8"))
PAGES: list[dict[str, Any]] = [
    *DATA["eu_pages"].values(),
    *(page for country in DATA["countries"].values() for page in country["pages"]),
]


def test_the_app_and_the_portal_read_the_same_list() -> None:
    assert json.loads(APP_FILE.read_text("utf-8")) == DATA


def test_every_page_is_https_and_its_dates_are_dates() -> None:
    for page in PAGES:
        assert page["url"].startswith("https://"), page
        assert page["name"].strip()
        for key in ("checked_on", "rules_changed_on"):
            if page.get(key) is not None:
                assert date.fromisoformat(page[key]) <= date.today(), page


def test_the_common_pages_of_the_union_are_checked() -> None:
    # The app cannot open the section without them.
    assert all(page["checked_on"] for page in DATA["eu_pages"].values())


def test_the_certificates_are_the_official_ones_and_say_no_more_than_their_subjects() -> None:
    subjects = {
        *("chip", "rabies", "certificate", "antibody", "permit", "quarantine", "parasites"),
        *("other_vaccines", "other_tests", "exam", "breeds"),
    }
    for code, forms in DATA["entry_forms"].items():
        species = [one for form in forms for one in form["asks"]]
        assert len(species) == len(set(species)), f"{code}: two certificates for one species"
        for form in forms:
            assert set(form) <= {"name", "url", "read_on", "year", "asks"}, code
            assert form["url"].startswith("https://www.gov.si/"), code
            assert date.fromisoformat(form["read_on"]) <= date.today(), code
            assert 2000 < form.get("year", 2026) <= date.today().year, code
            assert set(form["asks"]) <= {"dog", "cat", "ferret"}, code
            for asked in form["asks"].values():
                assert asked and set(asked) <= subjects and len(asked) == len(set(asked)), code


def test_codes_are_two_capital_letters_and_every_country_has_its_dot() -> None:
    codes = {*DATA["countries"], *DATA["entry_forms"], *DATA["laws"]} - {"EU"}
    assert all(re.fullmatch(r"[A-Z]{2}", code) for code in codes)
    dots = set(re.findall(r"^  ([A-Z]{2}): \[", PORTAL_FILE.read_text("utf-8"), re.MULTILINE))
    assert codes == dots
