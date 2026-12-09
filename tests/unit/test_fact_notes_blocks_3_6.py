"""The fact notes of the Cercafonti cards, blocks 3-7 (8/12/2026): each one pinned when the
question names its topic and its animal, never for an unrelated question about the same animal."""

from __future__ import annotations

import pytest

from packages.core.domain.knowledge import fact_notes as fn
from packages.core.domain.knowledge.fact_notes import pinned_fact_notes
from packages.core.domain.knowledge.models import EvidenceSource
from packages.core.domain.knowledge.relevance import (
    names_another_animal_of_the_family,
    names_the_other_water,
)

NEW_NOTES: list[EvidenceSource] = [
    fn.RABBIT_COMPANION,
    fn.RABBIT_GUINEA_PIG_APART,
    fn.RABBIT_NO_TRANCE,
    fn.PET_HYGIENE_ZOONOSES,
    fn.PET_SALMONELLA,
    fn.PET_BIRD_ZOONOSES,
    fn.HORSE_SOCIAL_NEED,
    fn.KITTEN_EARLY_WEANING,
    fn.DOG_STAYING_ALONE,
    fn.PET_ALLERGENS_CHILDHOOD,
    fn.MARINE_TEMPERATURE_SALINITY_AT,
    fn.MARINE_WATER_CARE_AT,
    fn.MARINE_TANK_SIZE_AT,
    fn.REPTILE_LIGHT_REST_AT,
    fn.CAGE_BIRD_NIGHT_AT,
    # the notes of blocks 3-7 with no link (the 9/12 ones are tested in test_fact_notes_9_12.py)
    fn.BETTA_HOME,
    fn.BETTA_SPACE_AND_MALES,
    fn.DOG_COPROPHAGIA,
    fn.DOG_JUMPING_UP,
    fn.DOG_STRESS_SIGNS,
    fn.DOG_CHILD_SUPERVISION,
    fn.DOG_CHILD_SPACE,
]

# note, animal words, a question that pins it, an unrelated question about the same animal
CASES: list[tuple[EvidenceSource, str, str, str]] = [
    (
        fn.RABBIT_COMPANION,
        "coniglio nano",
        "Il mio coniglio può stare da solo o gli serve un compagno?",
        "Ogni quanto gli taglio le unghie?",
    ),
    (
        fn.RABBIT_GUINEA_PIG_APART,
        "coniglio",
        "Posso tenere il coniglio insieme a una cavia?",
        "Posso dargli la carota?",
    ),
    (
        fn.RABBIT_NO_TRANCE,
        "coniglio",
        "Se lo metto a pancia in su si calma, va bene?",
        "Che temperatura sopporta d'estate?",
    ),
    (
        fn.PET_HYGIENE_ZOONOSES,
        "gatto",
        "Il gatto può trasmettere malattie ai bambini?",
        "Ogni quanto devo cambiare la lettiera?",
    ),
    (
        fn.PET_SALMONELLA,
        "tartaruga",
        "Posso prendere la salmonella dalla tartaruga? Devo lavarmi le mani?",
        "Quanto deve essere grande la vasca?",
    ),
    (
        fn.PET_BIRD_ZOONOSES,
        "pappagallo",
        "Il pappagallo può contagiare le persone di casa?",
        "Cosa gli do da mangiare?",
    ),
    (
        fn.HORSE_SOCIAL_NEED,
        "cavallo",
        "Il mio cavallo può vivere da solo nel box senza altri cavalli?",
        "Ogni quanto va ferrato?",
    ),
    (
        fn.KITTEN_EARLY_WEANING,
        "gattino",
        "A quante settimane si può staccare dalla mamma, svezzato prima va bene?",
        "Quante volte al giorno mangia?",
    ),
    (
        fn.DOG_STAYING_ALONE,
        "cane",
        "Abbaia sempre quando lo lascio da solo in casa, come faccio?",
        "Ogni quanto lo spazzolo?",
    ),
    (
        fn.PET_ALLERGENS_CHILDHOOD,
        "gatto",
        "Mio figlio è allergico al gatto: rischia l'asma?",
        "Il mio gatto ha un'allergia al pollo?",
    ),
    (
        fn.MARINE_TEMPERATURE_SALINITY_AT,
        "pesci marini",
        "Che temperatura e che salinità servono nell'acquario?",
        "Cosa mangiano?",
    ),
    (
        fn.MARINE_WATER_CARE_AT,
        "pesci",
        "Acquario marino nuovo: ogni quanto misuro il nitrito e faccio il rabbocco?",
        "Acquario marino: il pesce chirurgo ha delle macchie bianche, cosa sono?",
    ),
    (
        fn.MARINE_TANK_SIZE_AT,
        "pesci",
        "Quanti litri servono per un acquario marino con pesci piccoli?",
        "Acquario marino: cosa mangiano i pesci?",
    ),
    (
        fn.REPTILE_LIGHT_REST_AT,
        "geco leopardino",
        "A che distanza metto la lampada UVB e quanto la tengo accesa di notte?",
        "Quante volte a settimana mangia?",
    ),
    (
        fn.CAGE_BIRD_NIGHT_AT,
        "canarino",
        "Devo coprire la gabbia la sera?",
        "Quanto deve essere grande la gabbia?",
    ),
    (
        fn.BETTA_HOME,
        "pesci",
        "Il mio betta può vivere in una boccia di vetro da 3 litri?",
        "Il betta ha le pinne sfilacciate, cosa faccio?",
    ),
    (
        fn.BETTA_SPACE_AND_MALES,
        "pesci",
        "Posso tenere due maschi di pesce combattente insieme?",
        "Cosa mangia il pesce combattente?",
    ),
    (
        fn.DOG_COPROPHAGIA,
        "cane",
        "Il mio cane mangia la cacca degli altri cani, come lo fermo?",
        "Mangia poco e fa la cacca molle da ieri.",
    ),
    (
        fn.DOG_JUMPING_UP,
        "cane",
        "Il cane salta addosso agli ospiti, come faccio?",
        "Il cane salta sul divano, è un problema?",
    ),
    (
        fn.DOG_STRESS_SIGNS,
        "cane",
        "Il cane ringhia al bambino, cosa devo fare?",
        "Il cane può mangiare il cibo del bambino?",
    ),
    (
        fn.DOG_CHILD_SUPERVISION,
        "cane",
        "Posso lasciare il cane con il bambino se c'è il baby monitor?",
        "Ogni quanto lo porto dal veterinario?",
    ),
    (
        fn.DOG_CHILD_SPACE,
        "cane",
        "Il bambino può giocare con il cane mentre dorme o mangia?",
        "Quanto deve mangiare al giorno?",
    ),
]


@pytest.mark.parametrize(
    ("note", "animal", "pinned", "unrelated"),
    CASES,
    ids=[case[0].title[:48] for case in CASES],
)
def test_each_note_comes_for_its_topic_and_animal_only(
    note: EvidenceSource, animal: str, pinned: str, unrelated: str
) -> None:
    assert note in pinned_fact_notes(pinned, animal)
    assert note not in pinned_fact_notes(unrelated, animal)


def test_every_new_note_has_a_case() -> None:
    assert {note.title for note in NEW_NOTES} == {case[0].title for case in CASES}


def test_every_snippet_fits_the_prompt_and_every_journal_names_its_licence() -> None:
    for note in NEW_NOTES:
        assert note.snippet and len(note.snippet) <= 300, note.title
        assert note.journal, note.title
        assert any(
            mark in note.journal
            for mark in ("Open Government Licence", "CC BY", "Bundesgesetzblatt")
        ), note.title


def test_the_notes_with_a_link_are_in_the_catalogue_the_others_carry_their_archive_id() -> None:
    for note in NEW_NOTES:
        if note.source_url:
            assert note in fn.FACT_CATALOG, note.title
        else:
            assert note in fn.FACT_NOTES_BY_ARCHIVE_ID, note.title
    for note in fn.FACT_NOTES_BY_ARCHIVE_ID:
        if "Animal Welfare" not in (note.journal or ""):  # the betta cards give no id
            assert " id " in (note.journal or ""), note.title


def test_single_studies_and_austrian_law_are_said_as_such() -> None:
    for note in (
        fn.KITTEN_EARLY_WEANING,
        fn.DOG_STAYING_ALONE,
        fn.BETTA_HOME,
        fn.BETTA_SPACE_AND_MALES,
        fn.DOG_COPROPHAGIA,
        fn.DOG_JUMPING_UP,
    ):
        assert (note.snippet or "").startswith("One "), note.title
        assert "study" in (note.snippet or ""), note.title
    for note in (
        fn.MARINE_TEMPERATURE_SALINITY_AT,
        fn.MARINE_WATER_CARE_AT,
        fn.MARINE_TANK_SIZE_AT,
        fn.REPTILE_LIGHT_REST_AT,
        fn.CAGE_BIRD_NIGHT_AT,
    ):
        assert (note.snippet or "").startswith("Austrian law"), note.title
    for note in (fn.DOG_CHILD_SUPERVISION, fn.DOG_CHILD_SPACE):
        assert "breeds banned in England" in (note.snippet or ""), note.title
    assert "UVB lamp" in (fn.REPTILE_LIGHT_REST_AT.snippet or "")


MARINE = [fn.MARINE_TEMPERATURE_SALINITY_AT, fn.MARINE_WATER_CARE_AT, fn.MARINE_TANK_SIZE_AT]


@pytest.mark.parametrize(
    ("message", "animal"),
    [
        ("Che temperatura per l'acquario d'acqua dolce? Ogni quanto il cambio d'acqua?", "pesci"),
        ("How many litres for a freshwater tank, and what temperature?", "fish"),
        ("Quanti litri servono e che temperatura?", "pesci d'acqua dolce"),
    ],
)
def test_the_marine_notes_never_come_for_freshwater(message: str, animal: str) -> None:
    notes = pinned_fact_notes(message, animal)
    assert not [note for note in MARINE if note in notes]


def test_a_marine_note_named_by_the_question_passes_the_water_filter() -> None:
    message = "Che temperatura serve nell'acquario marino?"
    notes = pinned_fact_notes(message, "pesci")
    assert fn.MARINE_TEMPERATURE_SALINITY_AT in notes
    # a profile that says freshwater only: the orchestrator's water filter drops it
    assert names_the_other_water(fn.MARINE_TEMPERATURE_SALINITY_AT, "pesci acqua dolce")
    assert not names_the_other_water(fn.MARINE_TEMPERATURE_SALINITY_AT, f"pesci {message}")


def test_rabbit_and_guinea_pig_named_together_get_the_note_for_either_animal() -> None:
    for animal, message in (
        ("coniglio", "Può vivere con una cavia?"),
        ("cavia", "Posso metterla nello stesso recinto del coniglio?"),
        ("rabbit", "Can my rabbit live with a guinea pig?"),
    ):
        notes = pinned_fact_notes(message, animal)
        assert fn.RABBIT_GUINEA_PIG_APART in notes, message
        assert not names_another_animal_of_the_family(fn.RABBIT_GUINEA_PIG_APART, animal)
    assert fn.RABBIT_GUINEA_PIG_APART not in pinned_fact_notes("Può vivere con un altro?", "cavia")


def test_the_titles_pass_the_animal_filter_of_their_own_animals() -> None:
    for note, animal in (
        (fn.RABBIT_COMPANION, "coniglio nano"),
        (fn.PET_SALMONELLA, "tartaruga"),
        (fn.PET_SALMONELLA, "geco leopardino"),
        (fn.PET_SALMONELLA, "pappagallo"),
        (fn.PET_SALMONELLA, "criceto"),
        (fn.PET_BIRD_ZOONOSES, "canarino"),
        (fn.PET_BIRD_ZOONOSES, "pappagallo"),
        (fn.REPTILE_LIGHT_REST_AT, "tartaruga"),
        (fn.REPTILE_LIGHT_REST_AT, "geco"),
        (fn.CAGE_BIRD_NIGHT_AT, "cocorita"),
        (fn.CAGE_BIRD_NIGHT_AT, "canarino"),
    ):
        assert not names_another_animal_of_the_family(note, animal), (note.title, animal)
    # a rabbit's companion note never reaches a guinea pig
    assert names_another_animal_of_the_family(fn.RABBIT_COMPANION, "cavia")


def test_the_zoonosis_notes_put_the_animal_specific_one_first() -> None:
    bird = pinned_fact_notes("Il pappagallo può trasmettere malattie a mio figlio?", "pappagallo")
    assert bird[:2] == [fn.PET_BIRD_ZOONOSES, fn.PET_HYGIENE_ZOONOSES]
    reptile = pinned_fact_notes("Posso prendere infezioni dalla tartaruga? Ho bambini", "tartaruga")
    assert reptile[:2] == [fn.PET_SALMONELLA, fn.PET_HYGIENE_ZOONOSES]
    assert pinned_fact_notes("Can my dog make me sick?", "dog")[0] == fn.PET_HYGIENE_ZOONOSES


def test_other_languages() -> None:
    for note, animal, message in (
        (fn.RABBIT_COMPANION, "rabbit", "Is my rabbit lonely on its own?"),
        (fn.RABBIT_COMPANION, "conejo", "¿Mi conejo puede vivir solo en casa? ¿Necesita pareja?"),
        (fn.RABBIT_COMPANION, "Kaninchen", "Braucht mein Kaninchen Gesellschaft?"),
        (fn.RABBIT_COMPANION, "lapin", "Mon lapin peut-il vivre seul ?"),
        (fn.DOG_COPROPHAGIA, "dog", "Why does my dog eat poop?"),
        (fn.DOG_COPROPHAGIA, "perro", "Mi perro come caca, ¿qué hago?"),
        (fn.DOG_COPROPHAGIA, "Hund", "Mein Hund frisst Kot"),
        (fn.DOG_COPROPHAGIA, "chien", "Mon chien mange ses crottes"),
        (fn.DOG_JUMPING_UP, "dog", "My dog keeps jumping up on guests"),
        (fn.DOG_JUMPING_UP, "Hund", "Mein Hund springt Besucher an"),
        (fn.BETTA_SPACE_AND_MALES, "fish", "Can two male Siamese fighting fish live together?"),
        (fn.CAGE_BIRD_NIGHT_AT, "budgie", "Should I cover the cage at night?"),
        (fn.REPTILE_LIGHT_REST_AT, "bearded dragon", "How many hours of UVB light a day?"),
        (fn.MARINE_TANK_SIZE_AT, "fish", "What size reef tank do I need, how many litres?"),
        (fn.DOG_STRESS_SIGNS, "dog", "My dog growls at my baby, is it safe?"),
        (fn.PET_HYGIENE_ZOONOSES, "cat", "Can my cat pass diseases to my children?"),
        (fn.HORSE_SOCIAL_NEED, "horse", "Can a horse live alone without a herd?"),
    ):
        assert note in pinned_fact_notes(message, animal), message


@pytest.mark.parametrize(
    ("message", "animal"),
    [
        ("Il cane dorme più del solito da ieri.", "cane"),
        ("Il coniglio di solito mangia la sera, oggi no.", "coniglio"),
        ("Il cavallo di solito è tranquillo, oggi scalcia.", "cavallo"),
        ("My dog has an ear infection, can you help me?", "dog"),
        ("The vet told us our cat has kidney disease.", "cat"),
        ("Il mio cane ha un'infezione, cosa possiamo fare noi?", "cane"),
        ("Personalmente credo abbia un'infezione all'orecchio.", "gatto"),
        ("Il gatto è contagioso per gli altri gatti?", "gatto"),
        ("My rabbit has a scab on its back.", "rabbit"),
        ("Posso dare fieno e pellet insieme al coniglio?", "coniglio"),
        ("Il cane ha la cacca molle e mangia poco.", "cane"),
        ("Il mio cane è allergico al pollo.", "cane"),
        ("Il gatto ha l'asma, cosa faccio?", "gatto"),
        ("Il pappagallo si strappa le piume.", "pappagallo"),
    ],
)
def test_common_questions_about_the_animal_itself_pin_nothing_new(
    message: str, animal: str
) -> None:
    assert not [note for note in pinned_fact_notes(message, animal) if note in NEW_NOTES]


def test_salmonella_named_for_an_animal_outside_the_review_gets_only_the_general_note() -> None:
    notes = pinned_fact_notes("Il cavallo può trasmettermi la salmonella? Ho bambini", "cavallo")
    assert fn.PET_HYGIENE_ZOONOSES in notes
    assert fn.PET_SALMONELLA not in notes


def test_the_existing_notes_come_first_and_unchanged() -> None:
    assert pinned_fact_notes("Quanto fieno deve mangiare?", "coniglio nano") == [fn.RABBIT_HAY]
    assert pinned_fact_notes("Ogni quanto lo spazzolo?", "cane") == []
    assert pinned_fact_notes("Come si lava un gatto?", "gatto") == []
    assert pinned_fact_notes("Ogni quanto devo cambiare la lettiera?", "gatto") == []
    assert pinned_fact_notes("Quanto vive un criceto?", "criceto") == []
