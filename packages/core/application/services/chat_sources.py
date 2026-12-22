"""The documents behind the chat's fixed notes, once each: the single source of the site page
«Fonti e licenze» (apps/site/tools/sources_page.py; docs/compliance/20 §4.5).

The chat does not show sources (owner, 21/11/2026, and 12/12/2026: nothing in the chat). The CC BY
and Open Government Licence notes require an attribution, and Mattilsynet and Normattiva ask for
the source: the page carries it, generated from this list so it never falls behind the notes.

The notes are those the chat can pin (`fact_notes`), the official acts of `end_of_life` and the
product notes. Left out, because there is no outside document to credit: the duty, awareness and
husbandry notes written by Quokka, and the live literature search, whose results change per
question (§4.5, «Non coperta»).
"""

from __future__ import annotations

from collections.abc import Iterable
from urllib.parse import urlparse

from packages.core.domain.knowledge.fact_notes import FACT_CATALOG, FACT_NOTES_BY_ARCHIVE_ID
from packages.core.domain.knowledge.models import EvidenceSource
from packages.core.domain.knowledge.product_notes import PRODUCT_NOTES, ProductNote
from packages.core.domain.knowledge.source_works import WORKS, SourceWork
from packages.core.domain.safety.end_of_life import official_sources


def chat_notes() -> list[EvidenceSource]:
    """Every fixed note with an outside source that can reach the chat's prompt."""
    return [
        *FACT_CATALOG,
        *FACT_NOTES_BY_ARCHIVE_ID,
        *official_sources("dog"),
        *official_sources("other"),
    ]


def _from_product(note: ProductNote) -> SourceWork:
    return SourceWork(
        kind="official",
        body=note.maker,
        title=note.product,
        via=urlparse(note.source_url).hostname,
        read_on=note.read_on,
        url=note.source_url,
    )


# Documents behind fixed texts of ours that are not notes: the WHO fact sheets for a person
# bitten or scratched (owner, 21/12/2026). The entry holds the page back until Normativa confirms
# its form (`open_points`); the texts with WHO facts reach `main` only with the page online.
FIXED_TEXT_WORKS: tuple[str, ...] = ("oms-morsi-rabbia",)


def chat_sources(
    notes: Iterable[EvidenceSource] | None = None,
    products: Iterable[ProductNote] = PRODUCT_NOTES,
    fixed_texts: Iterable[str] = FIXED_TEXT_WORKS,
) -> list[SourceWork]:
    """Every document the chat's notes come from, once, in the order the notes first name it,
    then the documents behind fixed texts, then the products.

    A note without `work_ids`, or naming an unknown id, is an error: the page would miss it.
    """
    ids: dict[str, None] = {}
    for note in chat_notes() if notes is None else notes:
        if not note.work_ids:
            raise ValueError(f"note without work_ids: {note.title}")
        for work_id in note.work_ids:
            if work_id not in WORKS:
                raise ValueError(f"unknown work id {work_id!r} in note {note.title}")
            ids.setdefault(work_id)
    for work_id in fixed_texts:
        if work_id not in WORKS:
            raise ValueError(f"unknown work id {work_id!r} in FIXED_TEXT_WORKS")
        ids.setdefault(work_id)
    usable = [product for product in products if product.problem() is None]
    return [*(WORKS[work_id] for work_id in ids), *(_from_product(p) for p in usable)]
