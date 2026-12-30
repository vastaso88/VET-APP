"""Home news, the owner's decision of 13/12/2026: «concentriamoci sulle notizie positive (se non è
troppo complesso) oltre a quelle istituzionali». Raw accounts of cruelty go (an alert stays when a
public body writes it); every headline carries its tone, and the app shows the positive ones
first. A count of the headlines of the last 24 hours by tone, numbers only, can be logged on
the twin. Synthetic
headlines only."""

from __future__ import annotations

import logging
from datetime import UTC, datetime, timedelta

import pytest
from fastapi.testclient import TestClient
from test_pet_news import _Clock, _raw, _Reader

from packages.core.application.services.get_pet_news import (
    GetPetNewsService,
    classify_entries,
    tone_counts,
)
from packages.core.domain.pet_news.models import PetNewsEntry, PetNewsSnapshot, RawNewsEntry
from packages.core.domain.pet_news.relevance import tone_for
from packages.infrastructure.persistence.in_memory_pet_news import InMemoryPetNewsCacheRepository

NOW = datetime(2026, 12, 13, 12, tzinfo=UTC)


@pytest.mark.parametrize(
    ("title", "source", "tone"),
    [
        ("Cane adottato dopo tre anni in canile: il lieto fine", "Petsblog", "positive"),
        ("Gattina ritrovata dai volontari dopo una settimana", "Amoreaquattrozampe", "positive"),
        ("Pet therapy in ospedale: i cani fanno visita ai bambini", "Dogalize", "positive"),
        ("Anagrafe canina: la campagna gratuita di microchip", "Petsblog", "institutional"),
        ("Leishmaniosi, i dati della sorveglianza", "IZS delle Venezie", "institutional"),
        ("Come spazzolare il pelo del gatto in inverno", "Petsblog", "neutral"),
        # raw accounts: out
        ("Cane ucciso a bastonate nel cortile, choc in paese", "Amoreaquattrozampe", "crude"),
        ("Gatti avvelenati in un quartiere: trovate le carcasse", "OIPA Italia", "crude"),
        ("Maltrattamenti in un allevamento abusivo, 40 cani sequestrati", "OIPA Italia", "crude"),
        # an alert from a public body, a law on cruelty: they stay, as institutional
        (
            "Bocconi avvelenati segnalati in zona: attenzione ai cani",
            "IZS delle Venezie",
            "institutional",
        ),
        (
            "Maltrattamento di animali: approvata la legge che inasprisce le pene",
            "Petsblog",
            "institutional",
        ),
        # a rescue story ends well and nobody was killed: positive; a killing stays out
        ("Cane maltrattato salvato dai volontari, ora adottato", "OIPA Italia", "positive"),
        ("Gatto torturato e ucciso, i volontari chiedono giustizia", "OIPA Italia", "crude"),
        # a sad story is positive only with a good end
        ("Estate da record di abbandoni nei canili", "Petsblog", "neutral"),
        ("Cane abbandonato in autostrada ritrovato e adottato", "Petsblog", "positive"),
        # «salvato», «ritrovato» alone open nothing: the crudest reports stay out
        ("Cane torturato ritrovato in un fosso", "Petsblog", "crude"),
        ("Cucciolo seviziato salvato in condizioni gravissime", "Petsblog", "crude"),
        ("Cane maltrattato ritrovato senza vita", "Petsblog", "crude"),
    ],
)
def test_the_tone_of_a_headline(title: str, source: str, tone: str) -> None:
    assert tone_for(title, "", source) == tone


def test_a_raw_account_never_becomes_a_headline_and_the_rest_carry_their_tone() -> None:
    entries = [
        RawNewsEntry(title=t, source="Fonte", url=f"https://example.com/{k}", published_at=NOW)
        for k, t in (
            ("a", "Cane ucciso a bastonate nel cortile"),
            ("b", "Cane adottato dopo tre anni in canile"),
            ("c", "Come spazzolare il pelo del cane"),
        )
    ]
    tones = {item.url[-1]: item.tone for item in classify_entries(entries)}
    assert tones == {"b": "positive", "c": "neutral"}


def test_a_copy_saved_before_the_tones_loses_its_raw_accounts() -> None:
    cache = InMemoryPetNewsCacheRepository()
    items = [
        PetNewsEntry(
            category="Cane",
            title=t,
            source="Fonte",
            url=f"https://example.com/{k}",
            published_at=NOW,
        )
        for k, t in (("a", "Cane ucciso a bastonate nel cortile"), ("b", "Il cane corre"))
    ]
    cache.put(PetNewsSnapshot(key="it", fetched_at=NOW, items=items))
    clock = _Clock()
    service = GetPetNewsService(cache, _Reader([]), ttl=timedelta(hours=2), clock=clock)
    served = service.get(categories=["Cane"])
    assert [item.title for item in served.categories["Cane"]] == ["Il cane corre"]
    # no tone saved: neutral
    assert served.categories["Cane"][0].tone == "neutral"


def test_the_counts_are_of_the_last_24_hours_one_per_link() -> None:
    from test_pet_news import NOW as FEED_NOW

    entries = [
        _raw("Cane adottato dopo tre anni in canile"),
        _raw("Cane adottato dopo tre anni in canile"),  # the same link twice
        _raw("Cane ucciso a bastonate nel cortile"),
        _raw("Come spazzolare il pelo del cane"),
        _raw("Il cane corre", hours_ago=30),  # before the last 24 hours
        _raw("Ricetta della torta di mele"),  # off topic: not counted
    ]
    assert tone_counts(entries, since=FEED_NOW - timedelta(hours=24)) == {
        "positive": 1,
        "institutional": 0,
        "neutral": 1,
        "crude": 1,
    }


def test_the_count_is_logged_only_when_asked_with_numbers_only(
    caplog: pytest.LogCaptureFixture,
) -> None:
    reader = _Reader([_raw("Cane adottato dopo tre anni in canile"), _raw("Il cane corre")])
    for asked in (False, True):
        caplog.clear()
        service = GetPetNewsService(
            InMemoryPetNewsCacheRepository(),
            reader,
            ttl=timedelta(hours=2),
            clock=_Clock(),
            count_tones=asked,
        )
        with caplog.at_level(logging.INFO):
            service.refresh_step()
        lines = [r.getMessage() for r in caplog.records if "by tone" in r.getMessage()]
        if not asked:
            assert lines == []
            continue
        assert lines == [
            "pet_news headlines of the last 24 h by tone (it): positive=1 institutional=0 "
            "neutral=1 crude=0"
        ]
        assert "adottato" not in lines[0] and "ex.test" not in lines[0]


def test_the_api_sends_the_tone(monkeypatch: pytest.MonkeyPatch) -> None:
    from apps.api.main import app
    from apps.api.routes import news

    class _Container:
        def pet_news_service(self) -> GetPetNewsService:
            return service

    service = GetPetNewsService(
        InMemoryPetNewsCacheRepository(),
        _Reader([_raw("Cane adottato dopo tre anni in canile")]),
        ttl=timedelta(hours=2),
        clock=_Clock(),
    )
    service.refresh_step()

    monkeypatch.setattr(news, "get_container", lambda: _Container())
    body = TestClient(app).get("/news", params={"category": "Cane"}).json()
    assert body["categories"]["Cane"][0]["tone"] == "positive"


def test_the_server_puts_the_positive_ones_first_before_the_cut() -> None:
    """The app reads the first 4 of a category: the order must be the server's."""
    items = [
        PetNewsEntry(
            category="Cane",
            title=f"Neutra {i}",
            source="Fonte",
            url=f"https://example.com/n{i}",
            published_at=NOW,
            tone="neutral",
        )
        for i in range(5)
    ] + [
        PetNewsEntry(
            category="Cane",
            title="Positiva",
            source="Fonte",
            url="https://example.com/p",
            published_at=NOW - timedelta(days=3),
            tone="positive",
        ),
        PetNewsEntry(
            category="Cane",
            title="Istituzionale",
            source="IZS",
            url="https://example.com/i",
            published_at=NOW - timedelta(days=2),
            tone="institutional",
        ),
    ]
    snapshot = PetNewsSnapshot(key="it", fetched_at=NOW, items=items)
    assert [item.title for item in snapshot.for_category("Cane", 4)] == [
        "Positiva",
        "Istituzionale",
        "Neutra 0",
        "Neutra 1",
    ]
