"""The documents behind the chat's notes, once each, from structured data: the source of the site
page «Fonti e licenze» (docs/compliance/20 §4.5). Nothing of this reaches the chat."""

import pytest

from packages.core.application.services.chat_sources import (
    FIXED_TEXT_WORKS,
    chat_notes,
    chat_sources,
)
from packages.core.domain.knowledge.models import EvidenceSource
from packages.core.domain.knowledge.product_notes import ProductNote
from packages.core.domain.knowledge.source_works import (
    CC_BY_LICENCE_URLS,
    OGL_LICENCE_URL,
    WORKS,
    SourceWork,
)


def test_every_note_names_its_documents_and_every_document_is_used() -> None:
    used = {work_id for note in chat_notes() for work_id in note.work_ids} | set(FIXED_TEXT_WORKS)

    assert all(note.work_ids for note in chat_notes())
    assert used <= set(WORKS)
    assert set(WORKS) <= used, "a document no note uses would sit on the page for nothing"


def test_one_entry_per_document_in_the_order_the_notes_name_them() -> None:
    sources = chat_sources(products=())

    assert len(sources) == len(WORKS)
    urls = [work.url for work in sources if work.url]
    assert len(urls) == len(set(urls))
    first = next(note for note in chat_notes())
    assert sources[0] is WORKS[first.work_ids[0]]
    # notes of one document collapse into one entry; a note citing two documents gives two
    assert len(sources) < len(chat_notes())


def test_the_licence_of_each_note_matches_its_documents() -> None:
    for note in chat_notes():
        kinds = {WORKS[work_id].kind for work_id in note.work_ids}
        line = note.journal or ""
        if "Open Government Licence" in line:
            assert kinds == {"ogl"}, note.title
        elif "CC BY" in line:
            assert kinds == {"cc_by"}, note.title
        else:
            assert kinds == {"official"}, note.title


def test_licence_links_come_only_from_a_recorded_version() -> None:
    assert SourceWork(kind="cc_by").licence_url is None
    assert SourceWork(kind="cc_by", licence_version="4.0").licence_url == CC_BY_LICENCE_URLS["4.0"]
    assert SourceWork(kind="ogl").licence_url == OGL_LICENCE_URL
    assert SourceWork(kind="official").licence_url is None


def test_a_note_without_documents_or_with_an_unknown_one_is_refused() -> None:
    with pytest.raises(ValueError, match="without work_ids"):
        chat_sources(notes=[EvidenceSource(title="x")], products=())
    with pytest.raises(ValueError, match="unknown work id"):
        chat_sources(notes=[EvidenceSource(title="x", work_ids=("nope",))], products=())


def test_usable_product_notes_are_listed_and_broken_ones_are_not() -> None:
    good = ProductNote(
        product="Calcium powder",
        maker="Example Maker",
        species=("reptile_amphibian",),
        words=("calcium",),
        says="One pinch on the food twice a week.",
        source_kind="manufacturer",
        source_url="https://example.com/calcium",
        read_on="2026-12-01",
    )
    broken = good.model_copy(update={"source_url": "http://example.com/calcium"})

    sources = chat_sources(notes=[], products=[good, broken], fixed_texts=())

    assert [(s.kind, s.body, s.title, s.via, s.url) for s in sources] == [
        ("official", "Example Maker", "Calcium powder", "example.com", good.source_url)
    ]


def test_document_ids_never_leave_the_server() -> None:
    note = EvidenceSource(title="x", work_ids=("scot-conigli-dieta",))

    assert "work_ids" not in note.model_dump()
    assert "work_ids" not in note.model_dump_json()


def test_documents_behind_fixed_texts_follow_the_notes_once_each() -> None:
    sources = chat_sources(products=())

    assert sources[-1] is WORKS["oms-morsi-rabbia"]
    assert sum(work is WORKS["oms-morsi-rabbia"] for work in sources) == 1
    with pytest.raises(ValueError, match="FIXED_TEXT_WORKS"):
        chat_sources(notes=[], products=(), fixed_texts=("nope",))
