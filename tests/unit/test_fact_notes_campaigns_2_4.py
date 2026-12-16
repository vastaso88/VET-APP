"""The fact notes from the Cercafonti's campaigns 2-4 of 9/12/2026: cat and budgerigar food and
holidays (GC1-GC4, GV1-GV2, UC1-UC3, UV1), dog nails, coat and clothes (DC1-DC3), figures on
feeding and water checks (NU1-NU6), prevention, young animals and duties (PV1-PV8), signs of
illness (SG1-SG15, FP1, UR1), vaccines, worms and fleas (PA1-PA4), Dirofilaria repens (FL1).
Spaying and mammary tumours (ST1, ST2) are marked «NON USARE» on the cards: no note.
"""

from __future__ import annotations

import re

import pytest

from packages.core.domain.knowledge import fact_notes as fn
from packages.core.domain.knowledge.fact_notes import pinned_fact_notes
from packages.core.domain.knowledge.models import EvidenceSource
from packages.core.domain.knowledge.relevance import (
    names_another_animal_of_the_family,
    names_the_other_water,
)

CARDS: dict[str, tuple[EvidenceSource, tuple[str, ...]]] = {
    "CAT_MEALS_AND_DRY_FOOD": (fn.CAT_MEALS_AND_DRY_FOOD, ("GC1",)),
    "CAT_NEW_FOOD_MILK_BONES": (fn.CAT_NEW_FOOD_MILK_BONES, ("GC2", "GC3")),
    "CAT_BOWLS_AND_WATER": (fn.CAT_BOWLS_AND_WATER, ("GC4",)),
    "CAT_HOLIDAYS": (fn.CAT_HOLIDAYS, ("GV1", "GV2")),
    "BUDGIE_FOOD": (fn.BUDGIE_FOOD, ("UC1", "UC3")),
    "BUDGIE_HARMFUL_FOODS": (fn.BUDGIE_HARMFUL_FOODS, ("UC2",)),
    "BUDGIE_HOLIDAYS": (fn.BUDGIE_HOLIDAYS, ("UV1",)),
    "DOG_NAILS": (fn.DOG_NAILS, ("DC1",)),
    "DOG_COAT_CARE": (fn.DOG_COAT_CARE, ("DC2",)),
    "DOG_CLOTHES": (fn.DOG_CLOTHES, ("DC3",)),
    "RABBIT_PELLETS": (fn.RABBIT_PELLETS, ("NU1",)),
    "GUINEA_PIG_PELLETS": (fn.GUINEA_PIG_PELLETS, ("NU2",)),
    "CAGE_BIRD_SEEDS_AT": (fn.CAGE_BIRD_SEEDS_AT, ("NU3",)),
    "PARROT_VITAMINS_WATER": (fn.PARROT_VITAMINS_WATER, ("NU4",)),
    "FISH_FEEDING_AT": (fn.FISH_FEEDING_AT, ("NU5",)),
    "AQUARIUM_CHECKS_AT": (fn.AQUARIUM_CHECKS_AT, ("NU6",)),
    "RABBIT_THUMPING": (fn.RABBIT_THUMPING, ("PV1",)),
    "CAT_PERMETHRIN": (fn.CAT_PERMETHRIN, ("PV2",)),
    "PARROT_HARMFUL_FOODS": (fn.PARROT_HARMFUL_FOODS, ("PV3",)),
    "PARROT_NOT_LEFT_ALONE": (fn.PARROT_NOT_LEFT_ALONE, ("PV4",)),
    "ANIMAL_NOISE_IT_659": (fn.ANIMAL_NOISE_IT_659, ("PV5",)),
    "CAT_LITTER_PREGNANCY": (fn.CAT_LITTER_PREGNANCY, ("PV6",)),
    "CAT_NEUTERING_AGE": (fn.CAT_NEUTERING_AGE, ("PV7",)),
    "TORTOISE_HIBERNATION": (fn.TORTOISE_HIBERNATION, ("PV8",)),
    "CAGE_BIRD_SIGNS": (fn.CAGE_BIRD_SIGNS, ("SG1",)),
    "PARROT_SIGNS_AND_PEOPLE": (fn.PARROT_SIGNS_AND_PEOPLE, ("SG2",)),
    "PARROT_FEATHER_LOSS": (fn.PARROT_FEATHER_LOSS, ("SG3",)),
    "FINCH_BUDGIE_INJURIES": (fn.FINCH_BUDGIE_INJURIES, ("SG4",)),
    "BUDGIE_EGG": (fn.BUDGIE_EGG, ("SG5",)),
    "GUINEA_PIG_SIGNS": (fn.GUINEA_PIG_SIGNS, ("SG6",)),
    "RABBIT_SIGNS": (fn.RABBIT_SIGNS, ("SG7",)),
    "MOUSE_SIGNS": (fn.MOUSE_SIGNS, ("SG8",)),
    "TORTOISE_SIGNS": (fn.TORTOISE_SIGNS, ("SG9",)),
    "DOG_SIGNS_MATTILSYNET": (fn.DOG_SIGNS_MATTILSYNET, ("SG10",)),
    "DOG_SIGNS_WALES": (fn.DOG_SIGNS_WALES, ("SG11",)),
    "RABBIT_NOT_EATING": (fn.RABBIT_NOT_EATING, ("SG12",)),
    "RAT_SIGNS": (fn.RAT_SIGNS, ("SG13",)),
    "FERRET_SIGNS": (fn.FERRET_SIGNS, ("SG14",)),
    "CAT_SIGNS": (fn.CAT_SIGNS, ("SG15",)),
    "DOG_PREVENTIVE_CARE": (fn.DOG_PREVENTIVE_CARE, ("PA1", "PA2")),
    "PUPPY_FIRST_VACCINATION": (fn.PUPPY_FIRST_VACCINATION, ("PA3",)),
    "CAT_PREVENTIVE_CARE": (fn.CAT_PREVENTIVE_CARE, ("PA4",)),
    "AQUARIUM_FISH_SIGNS": (fn.AQUARIUM_FISH_SIGNS, ("FP1",)),
    "DOG_ADDER_BITE": (fn.DOG_ADDER_BITE, ("UR1",)),
    "DIROFILARIA_REPENS": (fn.DIROFILARIA_REPENS, ("FL1",)),
}
NEW_NOTES = [note for note, _cards in CARDS.values()]
SIGN_NOTES = [
    CARDS[name][0] for name, (_n, ids) in CARDS.items() if ids[0][:2] in {"SG", "FP", "UR"}
]
VACCINE_PARASITE_NOTES = [
    fn.DOG_PREVENTIVE_CARE,
    fn.PUPPY_FIRST_VACCINATION,
    fn.CAT_PREVENTIVE_CARE,
]


def _expected_cards() -> set[str]:
    def span(prefix: str, last: int) -> set[str]:
        return {f"{prefix}{number}" for number in range(1, last + 1)}

    return (
        span("GC", 4)
        | span("GV", 2)
        | span("UC", 3)
        | span("UV", 1)
        | span("DC", 3)
        | span("NU", 6)
        | span("PV", 8)
        | span("SG", 15)
        | span("PA", 4)
        | {"FP1", "UR1", "FL1"}
    )


def test_every_card_of_the_campaigns_has_its_note() -> None:
    covered = [card for _note, ids in CARDS.values() for card in ids]
    assert len(covered) == len(set(covered)) == 49
    assert set(covered) == _expected_cards()


# (note, animal, a question that pins it, an unrelated question for the same animal)
CASES: list[tuple[EvidenceSource, str, str, str]] = [
    (
        fn.CAT_MEALS_AND_DRY_FOOD,
        "gatto",
        "Quante volte al giorno deve mangiare? Le crocchette sempre a disposizione?",
        "Perché il gatto fa le fusa?",
    ),
    (fn.CAT_NEW_FOOD_MILK_BONES, "gatto", "Posso dare il latte al gatto?", "Perché fa le fusa?"),
    (
        fn.CAT_BOWLS_AND_WATER,
        "gatto",
        "Dove metto le ciotole? Ho due gatti.",
        "Il gatto graffia il divano, cosa faccio?",
    ),
    (
        fn.CAT_HOLIDAYS,
        "gatto",
        "Vado in vacanza due settimane, lo porto o chiamo un cat sitter?",
        "Perché il gatto fa le fusa?",
    ),
    (
        fn.BUDGIE_FOOD,
        "cocorita",
        "Cosa mangia la cocorita? Che miscela di semi?",
        "La cocorita canta tutto il giorno, è normale?",
    ),
    (
        fn.BUDGIE_HARMFUL_FOODS,
        "cocorita",
        "La cocorita può mangiare l'avocado?",
        "La cocorita canta tutto il giorno, è normale?",
    ),
    (
        fn.BUDGIE_HOLIDAYS,
        "cocorita",
        "Vado in vacanza, a chi lascio le cocorite?",
        "La cocorita canta tutto il giorno, è normale?",
    ),
    (fn.DOG_NAILS, "cane", "Come taglio le unghie al cane?", "Il cane tira al guinzaglio."),
    (
        fn.DOG_COAT_CARE,
        "cane",
        "Il mio cane a pelo lungo ha tanti nodi dietro le orecchie",
        "Ogni quanto lo spazzolo?",  # pinned to nothing by the earlier tests: kept
    ),
    (
        fn.DOG_CLOTHES,
        "cane",
        "Devo mettere il cappottino al cane quando piove?",
        "Il cane tira al guinzaglio.",
    ),
    (
        fn.RABBIT_PELLETS,
        "coniglio",
        "Quanti pellet posso dare al coniglio al giorno?",
        "Quanto fieno deve mangiare?",
    ),
    (
        fn.GUINEA_PIG_PELLETS,
        "cavia",
        "Quanti pellet con vitamina C le do?",
        "Quanto fieno deve mangiare?",
    ),
    (
        fn.CAGE_BIRD_SEEDS_AT,
        "canarino",
        "Il canarino può mangiare solo semi?",
        "Il canarino canta poco, è normale?",
    ),
    (
        fn.PARROT_VITAMINS_WATER,
        "pappagallo",
        "Posso mettere le vitamine nell'acqua del pappagallo?",
        "Il pappagallo parla, come gli insegno nuove parole?",
    ),
    (
        fn.FISH_FEEDING_AT,
        "pesci",
        "Quante volte al giorno devo dare da mangiare ai pesci? Il digiuno va bene?",
        "Che piante metto nell'acquario?",
    ),
    (
        fn.AQUARIUM_CHECKS_AT,
        "pesci",
        "Ogni quanto devo misurare i nitrati?",
        "Che piante metto nell'acquario?",
    ),
    (
        fn.RABBIT_THUMPING,
        "coniglio",
        "Perché il coniglio batte forte la zampa per terra?",
        "Quanto fieno deve mangiare?",
    ),
    (
        fn.CAT_PERMETHRIN,
        "gatto",
        "Posso usare sul gatto la pipetta antiparassitaria del cane?",
        "Perché il gatto fa le fusa?",
    ),
    (
        fn.PARROT_HARMFUL_FOODS,
        "pappagallo",
        "Il pappagallo può mangiare il cioccolato?",
        "Il pappagallo parla, come gli insegno nuove parole?",
    ),
    (
        fn.PARROT_NOT_LEFT_ALONE,
        "pappagallo",
        "Posso lasciare il pappagallo da solo in casa per il weekend?",
        "Il pappagallo parla, come gli insegno nuove parole?",
    ),
    (
        fn.ANIMAL_NOISE_IT_659,
        "cane",
        "Il mio cane abbaia e i vicini si lamentano, cosa rischio?",
        "Il cane abbaia quando suonano alla porta.",
    ),
    (
        fn.CAT_LITTER_PREGNANCY,
        "gatto",
        "Sono incinta, posso pulire la lettiera?",
        "Ogni quanto devo cambiare la lettiera?",
    ),
    (fn.CAT_NEUTERING_AGE, "gatta", "A che età sterilizzare la gatta?", "Perché fa le fusa?"),
    (
        fn.TORTOISE_HIBERNATION,
        "tartaruga",
        "La mia tartaruga può andare in letargo?",
        "Cosa mangia la tartaruga?",
    ),
    (
        fn.CAGE_BIRD_SIGNS,
        "canarino",
        "Il canarino ha le piume gonfie e dorme molto",
        "Il canarino canta poco, è normale?",
    ),
    (
        fn.PARROT_SIGNS_AND_PEOPLE,
        "pappagallo",
        "Il pappagallo ha il naso che cola e starnutisce",
        "Il pappagallo parla, come gli insegno nuove parole?",
    ),
    (
        fn.PARROT_FEATHER_LOSS,
        "pappagallo",
        "Il pappagallo si strappa le piume",
        "Il pappagallo parla, come gli insegno nuove parole?",
    ),
    (
        fn.FINCH_BUDGIE_INJURIES,
        "canarino",
        "Il canarino ha una zampa rotta?",
        "Il canarino canta poco, è normale?",
    ),
    (
        fn.BUDGIE_EGG,
        "cocorita",
        "La cocorita femmina non riesce a deporre l'uovo",
        "La cocorita canta tutto il giorno, è normale?",
    ),
    (
        fn.GUINEA_PIG_SIGNS,
        "cavia",
        "La cavia non mangia da stamattina",
        "Quanto fieno deve mangiare?",
    ),
    (
        fn.RABBIT_SIGNS,
        "coniglio",
        "Il coniglio sbava e ha gli occhi che colano",
        "Quanto fieno deve mangiare?",
    ),
    (
        fn.MOUSE_SIGNS,
        "topolino",
        "Il topolino ha un grumo sulla pancia",
        "Quanto vive un topolino?",
    ),
    (
        fn.TORTOISE_SIGNS,
        "tartaruga",
        "La tartaruga ha le bolle al naso e respira rumorosamente",
        "Cosa mangia la tartaruga?",
    ),
    (
        fn.DOG_SIGNS_MATTILSYNET,
        "cane",
        "Il cane ha l'alito cattivo all'improvviso",
        "Il cane tira al guinzaglio.",
    ),
    (
        fn.DOG_SIGNS_WALES,
        "cane",
        "Il cane beve molto più del solito",
        "Il cane tira al guinzaglio.",
    ),
    (
        fn.RABBIT_NOT_EATING,
        "coniglio",
        "Il coniglio non mangia e non fa la cacca da ieri",
        "Quanto fieno deve mangiare?",
    ),
    (fn.RAT_SIGNS, "ratto", "Il ratto ha la schiena curva e mangia poco", "Quanto vive un ratto?"),
    (
        fn.FERRET_SIGNS,
        "furetto",
        "Il furetto ha le feci molli da ieri",
        "Il furetto morde le caviglie, come faccio?",
    ),
    (fn.CAT_SIGNS, "gatto", "Il gatto respira con affanno", "Perché il gatto fa le fusa?"),
    (
        fn.DOG_PREVENTIVE_CARE,
        "cane",
        "Ogni quanto devo fare il vermifugo al cane?",
        "Rex: vaccini, quali e ogni quanto?",
    ),
    (
        fn.PUPPY_FIRST_VACCINATION,
        "cucciolo di cane",
        "Dopo il primo vaccino posso portarlo fuori a passeggio?",
        "Rex: vaccini, quali e ogni quanto?",
    ),
    (
        fn.CAT_PREVENTIVE_CARE,
        "gatto",
        "Il gatto ha le pulci, cosa devo fare?",
        "Quali vaccini deve fare?",
    ),
    (
        fn.AQUARIUM_FISH_SIGNS,
        "pesci",
        "Il pesce nuota di lato e ha la pancia gonfia",
        "Che piante metto nell'acquario?",
    ),
    (
        fn.DOG_ADDER_BITE,
        "cane",
        "Il cane può essere stato morso da una vipera?",
        "Il cane tira al guinzaglio.",
    ),
    (
        fn.DIROFILARIA_REPENS,
        "cane",
        "Come si previene la filaria nel cane?",
        "Quali insetti lo mettono a rischio?",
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


def test_other_languages() -> None:
    for note, animal, message in (
        (fn.DOG_NAILS, "dog", "How do I trim my dog's nails?"),
        (fn.CAT_HOLIDAYS, "Katze", "Wir fahren in den Urlaub, was mache ich mit der Katze?"),
        (fn.RABBIT_NOT_EATING, "conejo", "Mi conejo no come desde ayer"),
        (fn.BUDGIE_HARMFUL_FOODS, "perruche ondulée", "Ma perruche peut-elle manger de l'avocat ?"),
        (fn.DIROFILARIA_REPENS, "Hund", "Wie schütze ich meinen Hund vor Filarien?"),
        (fn.GUINEA_PIG_SIGNS, "guinea pig", "My guinea pig stopped eating"),
        (fn.DOG_ADDER_BITE, "dog", "My dog was bitten by an adder"),
        (fn.FISH_FEEDING_AT, "poissons", "Combien de fois nourrir mes poissons ?"),
        (fn.PARROT_FEATHER_LOSS, "Papagei", "Mein Papagei rupft sich die Federn aus"),
        (fn.CAT_PREVENTIVE_CARE, "gato", "¿Cada cuánto desparasitar a mi gato?"),
    ):
        assert note in pinned_fact_notes(message, animal), message


def test_narrow_pins() -> None:
    # vaccines alone: the core vaccine notes only, never the prevention notes
    for animal in ("cane", "gatto", "cucciolo"):
        notes = pinned_fact_notes("Quali vaccini deve fare?", animal)
        assert not [note for note in VACCINE_PARASITE_NOTES if note in notes], animal
    # heart and lungs are another filaria: no note on Dirofilaria repens
    notes = pinned_fact_notes("Il cane può prendere la filariosi cardiopolmonare?", "cane")
    assert fn.DIROFILARIA_REPENS not in notes
    assert fn.DIROFILARIA_REPENS not in pinned_fact_notes("What about heartworm?", "dog")
    # the neutering card is about a female cat
    assert fn.CAT_NEUTERING_AGE not in pinned_fact_notes(
        "Quando castrare il gatto maschio?", "gatto"
    )
    # dog food against cat food stays the taurine note's question
    notes = pinned_fact_notes("Posso dare al gatto le crocchette del cane?", "gatto")
    assert fn.CAT_TAURINE in notes and fn.CAT_MEALS_AND_DRY_FOOD not in notes
    # a sick bird gets the signs, not the food notes
    notes = pinned_fact_notes("La cocorita non mangia e ha le piume gonfie", "cocorita")
    assert fn.CAGE_BIRD_SIGNS in notes and fn.BUDGIE_FOOD not in notes
    # brushing alone pins nothing (earlier tests), knots and moult do
    assert fn.DOG_COAT_CARE not in pinned_fact_notes("How often should I brush my dog?", "dog")
    # the hay question keeps its single note
    assert pinned_fact_notes("Quanto fieno deve mangiare?", "coniglio nano") == [fn.RABBIT_HAY]


def test_every_snippet_fits_and_every_source_is_named() -> None:
    for note in NEW_NOTES:
        assert note.snippet and len(note.snippet) <= 300, (note.title, len(note.snippet or ""))
        assert note.journal, note.title
        if note.source_url:
            assert note in fn.FACT_CATALOG, note.title
            assert any(
                mark in note.journal
                for mark in ("Open Government Licence", "CC BY", "Bundesgesetzblatt", "Mattilsynet")
            ), note.title
        else:
            assert note in fn.FACT_NOTES_BY_ARCHIVE_ID, note.title
            assert " id " in note.journal, note.title
    for note in fn.FACT_CATALOG:
        assert note.source_url, note.title


def test_how_each_kind_of_source_is_said() -> None:
    for note in NEW_NOTES:
        journal = note.journal or ""
        snippet = note.snippet or ""
        if "Mattilsynet" in journal:
            assert "Mattilsynet" in snippet, note.title
            assert "guida e non un obbligo" in journal, note.title
            # a guide, said as «Mattilsynet recommends»; PV1 is a fact on behaviour, said as
            # the guide's, «a guide, not a duty»
            if note is fn.RABBIT_THUMPING:
                assert "a guide, not a duty" in snippet
            else:
                assert "Mattilsynet recommends" in snippet, note.title
        if "Welsh" in journal:
            assert "Welsh" in snippet, note.title
        if "Bundesgesetzblatt" in journal:
            assert snippet.startswith("Austrian legal minimums"), note.title
            assert "Never an Italian rule" in snippet, note.title
    assert "may apply" in (fn.ANIMAL_NOISE_IT_659.snippet or "")
    assert "Not a judgement" in (fn.ANIMAL_NOISE_IT_659.snippet or "")
    assert "the vet chooses the age" in (fn.CAT_NEUTERING_AGE.snippet or "")
    assert "England" in (fn.DOG_ADDER_BITE.snippet or "")
    assert "immediately" in (fn.DOG_ADDER_BITE.snippet or "")
    assert "Never release aquarium fish" in (fn.AQUARIUM_FISH_SIGNS.snippet or "")
    assert "not given here as safe" in (fn.CAT_NEW_FOOD_MILK_BONES.snippet or "")
    assert "No interval" in (fn.DOG_NAILS.snippet or "")


def test_the_figures_are_the_cards_figures() -> None:
    rabbit = fn.RABBIT_PELLETS.snippet or ""
    for figure in ("80%", "5-10%", "25 g", "per kg"):
        assert figure in rabbit, figure
    assert "1-2 spoons (tablespoons)" in (fn.GUINEA_PIG_PELLETS.snippet or "")
    checks = fn.AQUARIUM_CHECKS_AT.snippet or ""
    for figure in ("14 days", "6 weeks", "50 mg/l"):
        assert figure in checks, figure


_REMEDY = re.compile(
    r"\b(?:oil|olio|warm\w*|heat\w*|ice|medicine\w*|medicat\w*|drugs?|dose\w*|dosage|"
    r"cream|ointment|bandage\w*|calm|keep (?:it|him|her) still|tourniquet)\b",
    re.IGNORECASE,
)
_PHONE = re.compile(r"(?:\d[\s./-]?){6,}|\+\d")


@pytest.mark.parametrize(
    "note",
    SIGN_NOTES + VACCINE_PARASITE_NOTES,
    ids=[note.title[:48] for note in SIGN_NOTES + VACCINE_PARASITE_NOTES],
)
def test_sign_and_prevention_notes_carry_no_remedy_no_phone(note: EvidenceSource) -> None:
    text = f"{note.title} {note.snippet}"
    assert not _REMEDY.search(text), (note.title, _REMEDY.search(text))
    assert not _PHONE.search(note.snippet or ""), note.title
    if note is not fn.RABBIT_SIGNS:  # SG7: the card names the signs only, no «at once»
        assert "vet" in (note.snippet or "").lower(), note.title


# questions that name a word of a pattern in another sense: none may pin the note
NEVER_PINS: list[tuple[str, str, EvidenceSource]] = [
    ("My cat has bad breath", "cat", fn.CAT_SIGNS),
    ("Se no come faccio a tagliargli le unghie?", "coniglio", fn.RABBIT_NOT_EATING),
    ("La cocorita ha il naso che cola", "cocorita", fn.BUDGIE_HARMFUL_FOODS),
    ("¿Cómo limpio la jaula de mi canario?", "canario", fn.FINCH_BUDGIE_INJURIES),
    ("Mon chat souffre de la chaleur", "chat", fn.CAT_NEUTERING_AGE),
    ("Mon chien doit-il avoir une puce électronique ?", "chien", fn.DOG_PREVENTIVE_CARE),
    ("La mia gatta è incinta", "gatta", fn.CAT_LITTER_PREGNANCY),
    ("Che misure deve avere la vasca per i pesci rossi?", "pesci", fn.AQUARIUM_CHECKS_AT),
    ("Posso dare l'uovo sodo alla cocorita?", "cocorita", fn.BUDGIE_EGG),
    ("Che latte do a un gattino di tre settimane?", "gatto", fn.CAT_NEW_FOOD_MILK_BONES),
    (
        "Il cane e il gatto sono inseparabili, posso lasciarli soli in vacanza?",
        "cane",
        fn.PARROT_NOT_LEFT_ALONE,
    ),
    ("Ponte dell'8 dicembre: a chi lascio la cocorita?", "cocorita", fn.BUDGIE_EGG),
    ("Il gatto cenerino può mangiare il cioccolato?", "gatto", fn.PARROT_HARMFUL_FOODS),
]


@pytest.mark.parametrize(
    ("message", "animal", "note"), NEVER_PINS, ids=[m for m, _a, _n in NEVER_PINS]
)
def test_a_word_in_another_sense_never_pins_the_note(
    message: str, animal: str, note: EvidenceSource
) -> None:
    assert note not in pinned_fact_notes(message, animal)


def test_the_rabbit_signs_say_no_at_once_and_the_egg_note_no_home_remedy() -> None:
    assert "at once" not in (fn.RABBIT_SIGNS.snippet or "")
    egg = (fn.BUDGIE_EGG.snippet or "").lower()
    assert "heat" not in egg and "oil" not in egg


_INTERVAL = re.compile(
    r"\b(?:every|months?|monthly|weeks?|weekly|years?|yearly|annual\w*|days?|daily)\b",
    re.IGNORECASE,
)


def test_vaccine_and_parasite_notes_give_no_schedule() -> None:
    for note in VACCINE_PARASITE_NOTES:
        snippet = note.snippet or ""
        assert not _INTERVAL.search(snippet), (note.title, _INTERVAL.search(snippet))
        assert "vet" in snippet, note.title


def test_the_filaria_note_is_dirofilaria_repens_only() -> None:
    text = f"{fn.DIROFILARIA_REPENS.title} {fn.DIROFILARIA_REPENS.snippet}".lower()
    assert "dirofilaria repens" in text
    for word in ("heart", "lung", "leishman", "cardio", "immitis"):
        assert word not in text, word
    assert "mosquitoes" in text and "people" in text and "europe" in text
    assert "the vet decides" in text


def test_the_cards_marked_non_usare_are_left_out() -> None:
    for note in NEW_NOTES:
        text = f"{note.title} {note.snippet}".lower()
        assert "mammary" not in text and "tumour" not in text and "tumor" not in text, note.title


def test_the_titles_pass_the_animal_filter_of_their_own_animals_only() -> None:
    for note, animal in (
        (fn.CAGE_BIRD_SIGNS, "canarino"),
        (fn.CAGE_BIRD_SIGNS, "cocorita"),
        (fn.CAGE_BIRD_SIGNS, "pappagallo"),
        (fn.FINCH_BUDGIE_INJURIES, "canarino"),
        (fn.FINCH_BUDGIE_INJURIES, "cocorita"),
        (fn.BUDGIE_FOOD, "cocorita"),
        (fn.BUDGIE_EGG, "cocorita"),
        (fn.CAGE_BIRD_SEEDS_AT, "canarino"),
        (fn.CAGE_BIRD_SEEDS_AT, "pappagallo"),
        (fn.PARROT_FEATHER_LOSS, "pappagallo"),
        (fn.MOUSE_SIGNS, "topolino"),
        (fn.RAT_SIGNS, "ratto"),
        (fn.FERRET_SIGNS, "furetto"),
        (fn.GUINEA_PIG_SIGNS, "cavia"),
        (fn.RABBIT_SIGNS, "coniglio"),
        (fn.TORTOISE_SIGNS, "tartaruga"),
        (fn.TORTOISE_HIBERNATION, "testuggine"),
    ):
        assert not names_another_animal_of_the_family(note, animal), (note.title, animal)
    for note, animal in (
        (fn.BUDGIE_FOOD, "canarino"),
        (fn.PARROT_FEATHER_LOSS, "canarino"),
        (fn.MOUSE_SIGNS, "hamster"),
        (fn.RAT_SIGNS, "topolino"),
        (fn.RABBIT_SIGNS, "cavia"),
        (fn.GUINEA_PIG_SIGNS, "coniglio"),
        (fn.FERRET_SIGNS, "coniglio"),
        (fn.TORTOISE_SIGNS, "geco"),
    ):
        assert names_another_animal_of_the_family(note, animal), (note.title, animal)


def test_the_fish_notes_serve_both_waters() -> None:
    for note in (fn.FISH_FEEDING_AT, fn.AQUARIUM_CHECKS_AT, fn.AQUARIUM_FISH_SIGNS):
        assert "Freshwater" not in note.title
        assert not names_the_other_water(note, "pesci acqua dolce")
        assert not names_the_other_water(note, "pesci acquario marino")
