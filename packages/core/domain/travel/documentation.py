"""Which countries we have documents for: the owner's map in the admin portal
(docs/product/18 §13).

It reads the same list the app carries for «Stai partendo?» and adds the pages found but
not opened by a person yet, which the app never shows. Countries only: no traveller, no
trip, no user."""

from __future__ import annotations

import json
from datetime import date
from pathlib import Path

from pydantic import BaseModel

from packages.core.domain.travel.cards import EU_CODE, TravelCard

TRAVEL_COUNTRIES_FILE = (
    Path(__file__).resolve().parents[4] / "data" / "manuale" / "viaggi" / "paesi.json"
)


class DocumentedPage(BaseModel):
    name: str
    url: str
    # None = found, but nobody has opened it yet.
    checked_on: date | None = None


class EntryForm(BaseModel):
    """The certificate Slovenia uses for a destination: the app names its subjects."""

    name: str
    url: str
    read_on: date
    year: int | None = None


class CountryLaws(BaseModel):
    """The national rules on animals gathered for the chat: how many, not which."""

    files: int
    checked_on: date
    ready: bool


class CountryDocumentation(BaseModel):
    # An ISO 3166 code, or "EU" for what holds in every member state.
    code: str
    pages: tuple[DocumentedPage, ...] = ()
    forms: tuple[EntryForm, ...] = ()
    laws: CountryLaws | None = None
    cards_approved: int = 0
    cards_draft: int = 0


def load_travel_documentation(
    cards: list[TravelCard], path: Path = TRAVEL_COUNTRIES_FILE
) -> list[CountryDocumentation]:
    """One entry per country, in the order of the codes. [cards] with the drafts."""
    raw = json.loads(path.read_text("utf-8"))
    pages = {code: entry["pages"] for code, entry in raw["countries"].items()}
    pages[EU_CODE] = list(raw["eu_pages"].values())
    laws = raw["laws"]
    forms = raw["entry_forms"]
    codes = sorted({*pages, *laws, *forms, *(card.country for card in cards)})
    return [
        CountryDocumentation(
            code=code,
            pages=tuple(DocumentedPage.model_validate(page) for page in pages.get(code, [])),
            forms=tuple(EntryForm.model_validate(form) for form in forms.get(code, [])),
            laws=CountryLaws.model_validate(laws[code]) if code in laws else None,
            cards_approved=_count(cards, code, "approved"),
            cards_draft=_count(cards, code, "draft"),
        )
        for code in codes
    ]


def _count(cards: list[TravelCard], code: str, status: str) -> int:
    return sum(card.country == code and card.status == status for card in cards)
