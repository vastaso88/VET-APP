"""The fact notes from the Cercafonti's cards of 9/12/2026: rabbit nails (UN1-UN5), freshwater
aquarium (AQ1-AQ7, Sarah's Grave: how much and how often to change the water), harmful foods and
meals for dogs (CD1-CD3), older dogs and slippery floors (AR1-AR3), a safe home and first lessons
(CP1, CP2, E2); and the Cercafonti's warning on the Austrian figures.
"""

from __future__ import annotations

from packages.core.domain.knowledge.fact_notes import (
    _AUSTRIAN,
    DOG_FIRST_LESSONS,
    DOG_HARMFUL_FOODS,
    DOG_HOME_DANGERS,
    DOG_MEALS,
    FACT_CATALOG,
    FACT_NOTES_BY_ARCHIVE_ID,
    FRESHWATER_FEEDING_AND_HOLIDAYS,
    FRESHWATER_TEMPERATURE_AND_TESTS,
    FRESHWATER_WATER_CHANGE,
    MARINE_WATER_CARE_AT,
    OLDER_DOG_FLOORS,
    RABBIT_NAILS,
    pinned_fact_notes,
)


def test_sarahs_freshwater_water_change_has_its_note() -> None:
    notes = pinned_fact_notes(
        "Ogni quanto e quanta acqua devo cambiare nell'acquario d'acqua dolce?", "pesci"
    )
    assert notes[0] is FRESHWATER_WATER_CHANGE
    assert "1/5 of the volume" in FRESHWATER_WATER_CHANGE.snippet  # type: ignore[operator]
    assert "Mattilsynet recommends" in FRESHWATER_WATER_CHANGE.snippet  # type: ignore[operator]


def test_a_marine_tank_never_gets_the_freshwater_notes() -> None:
    notes = pinned_fact_notes("Ogni quanto cambio l'acqua dell'acquario marino?", "pesci")
    assert MARINE_WATER_CARE_AT in notes
    for note in notes:
        assert "Freshwater" not in note.title


def test_each_new_note_comes_for_its_topic_and_its_animal_only() -> None:
    cases = (
        ("Ogni quanto gli taglio le unghie?", "coniglio", RABBIT_NAILS),
        ("Posso andare in vacanza due settimane?", "pesci", FRESHWATER_FEEDING_AND_HOLIDAYS),
        ("Che temperatura deve avere l'acquario?", "pesci", FRESHWATER_TEMPERATURE_AND_TESTS),
        ("Il cane può mangiare l'uva?", "cane", DOG_HARMFUL_FOODS),
        ("Quante volte al giorno deve mangiare?", "cane", DOG_MEALS),
        ("Il mio cane ha l'artrosi e scivola sul pavimento", "cane", OLDER_DOG_FLOORS),
        ("Come rendo la casa sicura? Abbiamo un balcone.", "cane", DOG_HOME_DANGERS),
        ("Il cucciolo mi pizzica le mani, come gli insegno?", "cane", DOG_FIRST_LESSONS),
    )
    for question, animal, note in cases:
        assert note in pinned_fact_notes(question, animal), question
    assert pinned_fact_notes("Ogni quanto lo spazzolo?", "cane") == []
    assert RABBIT_NAILS not in pinned_fact_notes("Ogni quanto gli taglio le unghie?", "cane")
    assert DOG_HARMFUL_FOODS not in pinned_fact_notes("Il gatto può mangiare l'uva?", "gatto")


def test_the_nails_note_says_what_the_card_says_and_no_interval() -> None:
    snippet = RABBIT_NAILS.snippet or ""
    assert "No fixed interval" in snippet and "weekly" in snippet
    assert "ask the vet to show you" in snippet
    assert "4-6" not in snippet


def test_every_new_note_is_short_and_names_its_source() -> None:
    for note in [*FACT_CATALOG, *FACT_NOTES_BY_ARCHIVE_ID]:
        assert note.snippet and len(note.snippet) <= 300, note.title
        assert note.journal, note.title
    assert "minimums" in _AUSTRIAN and "the right size" in _AUSTRIAN
