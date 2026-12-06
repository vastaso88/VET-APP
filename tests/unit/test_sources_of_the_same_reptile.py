"""Collaudo round 2, K02 (6/12/2026): a question on a tortoise got sources on geckos. The species
filter of the sources works by family ("reptile_amphibian"): within it, a source whose title names
another group of reptiles or amphibians is left out."""

from __future__ import annotations

import pytest

from packages.core.application.services.chat_orchestrator import (
    ChatOrchestrator,
    ChatOrchestratorInput,
)
from packages.core.domain.knowledge.relevance import names_another_animal_of_the_family
from packages.infrastructure.llm.retrieval.curated_awareness_evidence_retriever import (
    AWARENESS_CATALOG,
)
from packages.infrastructure.llm.retrieval.curated_husbandry_evidence_retriever import (
    HUSBANDRY_CATALOG,
)

GECKO = next(s for s in HUSBANDRY_CATALOG if "leopard geckos" in s.title)
CHAMELEON = next(s for s in HUSBANDRY_CATALOG if "chameleons" in s.title)
GENERAL = next(s for s in HUSBANDRY_CATALOG if "captive reptiles (general)" in s.title)


@pytest.mark.parametrize(
    ("animal", "gecko", "chameleon", "general"),
    [
        ("tartaruga di terra", True, True, False),
        ("Testuggine palustre", True, True, False),
        ("geco leopardino", False, True, False),
        ("camaleonte", True, False, False),
        ("", False, False, False),  # no animal named: nothing is left out
    ],
)
def test_a_note_on_another_reptile_is_left_out(
    animal: str, gecko: bool, chameleon: bool, general: bool
) -> None:
    assert names_another_animal_of_the_family(GECKO, animal) is gecko
    assert names_another_animal_of_the_family(CHAMELEON, animal) is chameleon
    assert names_another_animal_of_the_family(GENERAL, animal) is general


@pytest.mark.parametrize(
    ("species", "breed", "expected"),
    [
        ("Rettili e anfibi", "Tartaruga di terra", "tartaruga di terra"),
        ("Rettili e anfibi", None, ""),  # the group label names no animal
        ("Tartaruga", None, "tartaruga"),
    ],
)
def test_the_animal_is_read_from_the_profile_without_the_group_label(
    species: str, breed: str | None, expected: str
) -> None:
    data = ChatOrchestratorInput(user_message="x", species=species, breed=breed, pet_name="Tito")
    assert ChatOrchestrator._animal_words(data, species) == expected


# --- the round-2 profiles (scripts/collaudo/persone.json) and the catalogue's own notes --------

_ALL_NOTES = [
    s
    for s in [*HUSBANDRY_CATALOG, *AWARENESS_CATALOG]
    if s.species in ("reptile_amphibian", "bird")
]


def _left_out(species: str, breed: str) -> set[str]:
    data = ChatOrchestratorInput(user_message="x", species=species, breed=breed, pet_name="P")
    words = ChatOrchestrator._animal_words(data, species)
    family = "bird" if species == "Uccello" else "reptile_amphibian"
    return {
        s.title
        for s in _ALL_NOTES
        if s.species == family and names_another_animal_of_the_family(s, words)
    }


def test_kurt_the_water_turtle_gets_no_gecko_or_chameleon_note() -> None:
    out = _left_out("Rettili e anfibi", "tartaruga acquatica")
    assert {GECKO.title, CHAMELEON.title} <= out
    assert GENERAL.title not in out
    assert not any("reptiles and amphibians" in title for title in out)  # the family's own note


def test_laying_hens_get_no_note_on_cage_birds_and_a_budgie_keeps_it() -> None:
    hens = _left_out("Uccello", "galline ovaiole")
    assert any("budgerigar" in title for title in hens)
    assert _left_out("Uccello", "cocorita") == set()
