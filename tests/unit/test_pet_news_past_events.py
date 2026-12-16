"""Collaudo, 14/12/2026 (phone, twin): Home → Notizie kept six headlines of OIPA Italia events
already over («Mercatini di Natale – Padova – 11/13 dicembre», «Raccolta alimentare… 12
dicembre»). They come from /news (the RSS feeds): a headline that announces an event whose dates
have all passed (Italian time) is no longer served; an event of today or later stays, and a date
that names no event («il 12 dicembre il Parlamento ha approvato…») keeps its headline."""

from __future__ import annotations

from datetime import UTC, date, datetime, timedelta

import pytest

from packages.core.application.ports.pet_news import PetNewsUnavailableError
from packages.core.application.services.get_pet_news import GetPetNewsService, classify_entries
from packages.core.domain.pet_news.event_dates import (
    event_ends_on,
    is_a_past_event,
    italian_date,
)
from packages.core.domain.pet_news.models import PetNewsEntry, PetNewsSnapshot, RawNewsEntry
from packages.infrastructure.persistence.in_memory_pet_news import InMemoryPetNewsCacheRepository

TODAY = date(2026, 12, 14)
PUBLISHED = datetime(2026, 12, 5, 9, tzinfo=UTC)


@pytest.mark.parametrize(
    "title",
    [
        "Mercatini di Natale – Padova – 11/13 dicembre",
        "Raccolta alimentare per i rifugi: sabato 12 dicembre",
        "Mercatino solidale 11-13 dicembre",
        "Open day al rifugio 12/12",
        "Raccolta alimentare dall'11 al 13 dicembre",
        "Adoption day December 12-13",
        "Tag der offenen Tür am 12. Dezember",
        "Journée portes ouvertes le 12 décembre",
        "Jornada de adopción el 12 de diciembre",
        "Corso per proprietari 11/12 dicembre",
        "Mercatino 13 dicembre 2025",
    ],
)
def test_an_event_already_over_is_past(title: str) -> None:
    assert is_a_past_event(title, today=TODAY, published_at=PUBLISHED)


@pytest.mark.parametrize(
    "title",
    [
        "Giornata delle adozioni 14 dicembre",  # today stays
        "Festa del gatto sabato 20 dicembre",
        "Mercatino dal 30 novembre al 15 dicembre",  # not over yet
        "Il 12 dicembre il Parlamento ha approvato la legge sugli animali",  # no event
        "Corso di educazione cinofila aperto 24/7",  # a timetable, not a date
        "Mercatino di Natale per i rifugi",  # no date
    ],
)
def test_today_the_future_and_dates_without_an_event_stay(title: str) -> None:
    assert not is_a_past_event(title, today=TODAY, published_at=PUBLISHED)


def test_the_year_is_the_nearest_to_the_publication() -> None:
    # «12 dicembre» read in January is the December just gone, not the next one
    assert is_a_past_event("Mercatino 12 dicembre", today=date(2027, 1, 5))
    assert is_a_past_event(
        "Mercatino 12 dicembre", today=date(2027, 1, 5), published_at=datetime(2026, 12, 1)
    )
    # «3 gennaio» announced in December is next January
    assert not is_a_past_event(
        "Mercatino 3 gennaio", today=date(2026, 12, 28), published_at=datetime(2026, 12, 20)
    )


def test_the_day_is_the_italian_one() -> None:
    def at(text: str) -> date:
        return italian_date(datetime.fromisoformat(text).replace(tzinfo=UTC))

    assert at("2026-12-19T22:59") == date(2026, 12, 19)  # winter, UTC+1
    assert at("2026-12-19T23:00") == date(2026, 12, 20)
    assert at("2026-07-01T21:59") == date(2026, 7, 1)  # summer, UTC+2
    assert at("2026-07-01T22:00") == date(2026, 7, 2)


def test_the_summary_counts_when_the_title_has_no_date() -> None:
    assert event_ends_on("Raccolta alimentare per i rifugi", "Sabato 12 dicembre a Padova", TODAY)
    # a summary date without an event word in the title keeps the headline
    assert (
        event_ends_on("Approvata la legge", "Il 12 dicembre, in una giornata storica", TODAY)
        is None
    )


# --- through the service -------------------------------------------------------------------------


class _Reader:
    def __init__(self, entries: list[RawNewsEntry]) -> None:
        self.entries = entries

    def has_feeds(self, country: str) -> bool:
        return country == "IT"

    def read_all(self, country: str) -> list[RawNewsEntry]:
        if not self.entries:
            raise PetNewsUnavailableError("down")
        return self.entries


def _raw(title: str, summary: str = "") -> RawNewsEntry:
    return RawNewsEntry(
        title=title,
        summary=summary,
        source="OIPA Italia",
        url="https://ex.test/" + title.replace(" ", "-").replace("/", "-"),
        published_at=PUBLISHED,
    )


def _titles(service: GetPetNewsService) -> list[str]:
    result = service.get(limit=30)
    return sorted({item.title for items in result.categories.values() for item in items})


def test_news_serves_no_event_already_over() -> None:
    reader = _Reader(
        [
            _raw("Mercatini di Natale per i cani del rifugio – Padova – 11/13 dicembre"),
            _raw("Raccolta alimentare per cani e gatti", "Sabato 12 dicembre nei supermercati"),
            _raw("Giornata delle adozioni di cani e gatti sabato 20 dicembre"),
            _raw("Il cane e il gatto in inverno: i consigli"),
        ]
    )
    noon = datetime(2026, 12, 14, 11, tzinfo=UTC)
    service = GetPetNewsService(
        InMemoryPetNewsCacheRepository(), reader, ttl=timedelta(hours=2), clock=lambda: noon
    )
    assert _titles(service) == [
        "Giornata delle adozioni di cani e gatti sabato 20 dicembre",
        "Il cane e il gatto in inverno: i consigli",
    ]


def test_a_day_passing_within_the_snapshot_hides_the_event() -> None:
    entries = classify_entries([_raw("Festa dei cani del rifugio sabato 19 dicembre")])
    cache = InMemoryPetNewsCacheRepository()
    cache.put(
        PetNewsSnapshot(key="it", fetched_at=datetime(2026, 12, 19, 22, tzinfo=UTC), items=entries)
    )
    late = {"now": datetime(2026, 12, 19, 22, 30, tzinfo=UTC)}  # 23:30 in Rome: still the 19th
    service = GetPetNewsService(
        cache, _Reader([]), ttl=timedelta(hours=12), clock=lambda: late["now"]
    )
    assert _titles(service)
    late["now"] = datetime(2026, 12, 19, 23, 30, tzinfo=UTC)  # 00:30 in Rome, the 20th
    assert _titles(service) == []


def test_a_copy_saved_before_is_read_from_its_title() -> None:
    cache = InMemoryPetNewsCacheRepository()
    cache.put(
        PetNewsSnapshot(
            key="it",
            fetched_at=datetime(2026, 12, 14, 10, tzinfo=UTC),
            items=[
                PetNewsEntry(
                    category="Cane",
                    title="Mercatini di Natale – Padova – 11/13 dicembre",
                    source="OIPA Italia",
                    url="https://ex.test/old",
                    published_at=PUBLISHED,
                )
            ],
        )
    )
    service = GetPetNewsService(
        cache,
        _Reader([]),
        ttl=timedelta(hours=12),
        clock=lambda: datetime(2026, 12, 14, 11, tzinfo=UTC),
    )
    assert _titles(service) == []
