"""Stories for every animal and for the less common species (owner, 24/12/2026: «non ci sono
notizie se non per cani, gatti»). The headlines are made up."""

from __future__ import annotations

import json
from datetime import UTC, datetime, timedelta
from pathlib import Path

import pytest

from packages.core.application.services.get_pet_news import GetPetNewsService, classify_entries
from packages.core.domain.pet_news.models import PetNewsEntry, PetNewsSnapshot, RawNewsEntry
from packages.core.domain.pet_news.relevance import (
    categories_for,
    is_blocked,
    is_for_all_animals,
)
from packages.infrastructure.persistence.in_memory_pet_news import InMemoryPetNewsCacheRepository

NOW = datetime(2026, 12, 24, 12, tzinfo=UTC)
CASES = json.loads(
    (Path(__file__).parents[1] / "fixtures" / "pet_news_general_cases.json").read_text("utf-8")
)


@pytest.mark.parametrize("title", CASES["general"])
def test_shared_cases_for_every_owner(title: str) -> None:
    assert is_for_all_animals(title)
    assert "Generale" in categories_for(title)
    assert "Generale" in categories_for(title, general_press=True)


@pytest.mark.parametrize("title", CASES["not_general"])
def test_shared_cases_not_for_every_owner(title: str) -> None:
    assert not is_for_all_animals(title)


@pytest.mark.parametrize(("title", "summary"), CASES["general_press_out"])
def test_a_paper_on_everything_passes_only_animals_at_home(title: str, summary: str) -> None:
    assert categories_for(title, summary, general_press=True) == []


@pytest.mark.parametrize(("title", "summary", "expected"), CASES["general_press_in"])
def test_a_paper_on_everything_keeps_what_owners_need(
    title: str, summary: str, expected: list[str]
) -> None:
    assert categories_for(title, summary, general_press=True) == expected


@pytest.mark.parametrize(
    ("title", "summary", "expected"),
    [
        (
            "Botti di fine anno: dieci consigli per cani e gatti",
            "",
            ["Cane", "Gatto", "Generale"],
        ),
        ("Notte senza petardi: una scelta che aiuta gli animali", "", ["Generale"]),
        ("Notte senza petardi per gli animali", "Il cane trema.", ["Cane", "Generale"]),
        ("Un cucciolo in regalo a Natale?", "Cani e gatti non sono doni", None),
        ("Idee regalo per chi ama gli animali", "Dal gatto al cane", ["Cane", "Gatto", "Generale"]),
        ("In aereo con animali domestici: cosa sapere", "", ["Generale"]),
        ("Caldo record: come proteggere tutti gli animali di casa", "", ["Generale"]),
        ("La nuova legge sugli animali da compagnia", "Che cosa cambia per il cane", None),
        ("Animali domestici in condominio", "", ["Generale"]),
    ],
)
def test_a_story_for_every_animal_is_general_too(
    title: str, summary: str, expected: list[str] | None
) -> None:
    found = categories_for(title, summary)
    assert found[-1] == "Generale"
    assert found == (expected or found)


@pytest.mark.parametrize(
    "title",
    [
        "Il cane e la neve: tre consigli",
        "Natale con un gatto: i cibi da evitare",
        "Microchip per i gatti: che cosa cambia per gli animali",  # one species named
        "Cani e gatti: come vivono insieme",
        "Il cane, l'animale domestico più amato",
        "Il gatto e la capra di Natale",
    ],
)
def test_a_story_on_one_species_is_not_general(title: str) -> None:
    assert "Generale" not in categories_for(title)


@pytest.mark.parametrize(
    "title",
    [
        "Caldo, gli animali selvatici cercano acqua",
        "Gli animali del circo e la nuova legge",
        "Animali da reddito: la nuova normativa",
        "Festa della carne: animali in piazza",
        "Ricette di Natale per chi ama gli animali",
        "Apertura della caccia: animali e regole",
        "Animali: convegno per veterinari a Natale",
        "Il bilancio del Comune",
    ],
)
def test_wildlife_food_hunting_and_trade_stay_out(title: str) -> None:
    assert categories_for(title) == []


@pytest.mark.parametrize(
    ("title", "expected"),
    [
        ("Criceto: quante ore dorme davvero", ["Piccoli mammiferi"]),
        ("Il porcellino d’India ama la compagnia", ["Piccoli mammiferi"]),
        ("Coniglio nano, gli spazi che gli servono", ["Piccoli mammiferi"]),
        ("Conigli: il vaccino contro la mixomatosi", ["Piccoli mammiferi"]),
        ("Perché il pappagallo ripete le parole", ["Uccello"]),
        ("Uno studio svela la memoria degli uccelli", ["Uccello"]),
        ("Geco leopardino: la muta spiegata bene", ["Rettili e anfibi"]),
        ("Tartarughe d’acqua, il letargo", ["Rettili e anfibi"]),
        ("Tartaruga salvata dai volontari e curata", ["Rettili e anfibi"]),
        ("Pesci d’acquario: la temperatura giusta", ["Pesce"]),
        ("Lo studio: i pesci riconoscono i volti", ["Pesce"]),
        ("Pony in giardino: quello che serve sapere", ["Altro"]),
        ("I cavalli leggono le nostre emozioni", ["Altro"]),
        # words with a blocked one inside
        ("Il coniglietto Biscotto cerca casa", ["Piccoli mammiferi"]),
        ("Caccia al tesoro con il cane", ["Cane"]),
        ("Sconto fiscale per chi adotta un cane", ["Cane"]),
    ],
)
def test_good_stories_of_every_species_pass(title: str, expected: list[str]) -> None:
    assert categories_for(title) == expected


@pytest.mark.parametrize(
    "title",
    [
        "Fare da cavia: lo studio sul sonno",
        "Cavie umane per un vaccino",
        "Il pesce in tavola: lo studio sui consumi",
        "Pesca, lo studio: meno pesci in mare",
        "Il cavallo di battaglia del cantante, tra studio e palco",
        "A cavallo tra due secoli: la scoperta",
        "Sulla ruota del criceto: lo studio sullo stress",
        "Api di pagamento, lo studio sulla sicurezza",
        "Coniglio ripieno in padella",
        "Coniglio in tavola: curiosità di una tradizione",
        "Rane fritte, la festa del paese",
    ],
)
def test_idioms_and_food_do_not_pass(title: str) -> None:
    assert categories_for(title) == []


@pytest.mark.parametrize(
    ("title", "expected"),
    [
        ("I pericoli dell'inverno per i conigli in giardino", ["Piccoli mammiferi"]),
        ("Cavie: che cosa mettere nel fieno", ["Piccoli mammiferi"]),
        ("Pesci pagliaccio, una casa per due", ["Pesce"]),
    ],
)
def test_a_pet_magazine_needs_no_other_word(title: str, expected: list[str]) -> None:
    assert categories_for(title) == []
    assert categories_for(title, pet_source=True) == expected


@pytest.mark.parametrize(
    ("title", "summary", "expected"),
    [
        ("Il gatto può mangiare il pesce crudo?", "Lo dice il veterinario", "Gatto"),
        ("Crocchette al coniglio per cani sensibili", "", "Cane"),
        ("Il gatto ha portato a casa un uccellino", "", "Gatto"),
        ("Il cane può mangiare il pesce?", "Uno studio", "Cane"),
    ],
)
def test_food_and_prey_of_a_dog_or_a_cat_are_not_their_own_story(
    title: str, summary: str, expected: str
) -> None:
    assert categories_for(title, summary, pet_source=True) == [expected]


@pytest.mark.parametrize(
    "title",
    ["Coniglio in tavola a Pasqua", "Cavie da laboratorio", "Acquari: 20% di sconto solo oggi"],
)
def test_a_pet_magazine_has_its_limits_too(title: str) -> None:
    assert categories_for(title, pet_source=True) == []


def test_the_stories_of_the_rare_species_last_longer() -> None:
    def expired(category: str, days: int) -> bool:
        return PetNewsEntry(
            category=category,
            title="t",
            source="Fonte",
            url="https://example.com/1",
            published_at=NOW - timedelta(days=days),
        ).is_expired(NOW)

    assert expired("Cane", 22) and expired("Generale", 22) and not expired("Uccello", 22)
    assert expired("Uccello", 91)


def test_blocked_words_are_read_from_their_start() -> None:
    assert is_blocked("Brodo di verdure cotto a lungo")
    assert not is_blocked("Biscotto cerca casa")


def test_a_saved_copy_gains_its_general_stories_once() -> None:
    """The copy written by the version before has nothing under «Generale»."""

    class NoReader:
        def has_feeds(self, country: str) -> bool:
            return True

        def read_next(self, country: str) -> list[RawNewsEntry]:
            return []

        def mark_saved(self, entries: list[RawNewsEntry]) -> None: ...

    cache = InMemoryPetNewsCacheRepository()

    def entry(category: str, title: str, hours: int) -> PetNewsEntry:
        return PetNewsEntry(
            category=category,
            title=title,
            source="Fonte",
            url=f"https://example.com/{hours}",
            published_at=NOW - timedelta(hours=hours),
        )

    cache.put(
        PetNewsSnapshot(
            key="it",
            fetched_at=NOW,
            items=[
                entry("Cane", "Botti: come aiutare cani e gatti", 1),
                entry("Gatto", "Botti: come aiutare cani e gatti", 1),
                entry("Cane", "Il cane e la neve", 2),
                entry("Cane", "Viaggi con animali domestici", 3),
            ],
        )
    )
    service = GetPetNewsService(cache, NoReader(), ttl=timedelta(hours=2), clock=lambda: NOW)
    served = service.get().categories
    assert [i.title for i in served["Generale"]] == [
        "Botti: come aiutare cani e gatti",
        "Viaggi con animali domestici",
    ]
    assert len(served["Cane"]) == 3


def test_a_general_story_is_one_entry_per_category() -> None:
    raw = RawNewsEntry(
        title="Botti: come aiutare cani e gatti", source="Fonte", url="https://example.com/1"
    )
    categories = [item.category for item in classify_entries([raw, raw])]
    assert sorted(set(categories)) == ["Cane", "Gatto", "Generale"]
