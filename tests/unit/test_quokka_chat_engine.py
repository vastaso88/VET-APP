"""The adapter to the `quokka_chat` package, with a package that is not the real one."""

from __future__ import annotations

from collections.abc import Iterator
from datetime import date, datetime
from types import SimpleNamespace
from typing import Any

import pytest

from packages.bootstrap.container import ApplicationContainer
from packages.core.application.ports.new_chat_engine import (
    NewChatEntry,
    NewChatError,
    NewChatRecord,
    NewChatRequest,
    NewChatTurn,
)
from packages.core.domain.llm_usage.pricing import price_for, spend_usd
from packages.core.domain.medical_record.models import ClinicalEvent, PetCondition
from packages.core.domain.pet_profile.models import FishStock, HabitatDetails, PetProfile
from packages.core.domain.pet_profile.weight_measurement import WeightMeasurement
from packages.core.domain.reminders.models import Reminder
from packages.infrastructure.llm.providers import quokka_chat_engine
from packages.infrastructure.llm.providers.quokka_chat_engine import QuokkaChatEngine
from packages.infrastructure.llm.providers.quokka_chat_record import pet_sheet
from packages.shared.config.settings import Settings

TOKENS = {"ingresso": 10, "scritti_in_memoria": 20, "letti_da_memoria": 30, "uscita": 40}


class ErroreQuokka(Exception):
    def __init__(self, gettoni: dict[str, int] | None = None) -> None:
        super().__init__("parole della persona")
        self.gettoni = gettoni or {}


class DatoPersonale(ErroreQuokka): ...


class TempoScaduto(ErroreQuokka): ...


class DifettoMaiVisto(ErroreQuokka): ...


class FakePackage:
    ErroreQuokka = ErroreQuokka
    config = SimpleNamespace(MODELLO_FORTE="claude-sonnet-5-6")

    def __init__(self, error: Exception | None = None) -> None:
        self.error = error
        self.calls: list[dict[str, Any]] = []

    def rispondi(self, *, area: str = "global", **arguments: Any) -> Iterator[Any]:
        self.calls.append({"area": area, **arguments})
        yield SimpleNamespace(testo="Ecco")
        if self.error is not None:
            raise self.error
        law = SimpleNamespace(nome="Codice", collegamenti=("https://example.com/c",), dicitura="")
        yield SimpleNamespace(
            testo="Ecco la risposta.",
            completa=True,
            gettoni=TOKENS,
            leggi=(
                SimpleNamespace(**vars(law), citata=True),
                SimpleNamespace(**{**vars(law), "nome": "Non citata"}, citata=False),
            ),
        )


def _engine(package: Any) -> QuokkaChatEngine:
    return QuokkaChatEngine(api_key="k", inference_geo="us", package=package)


def _request() -> NewChatRequest:
    pet = PetProfile(owner_id="user-1", name="Milo", species="Cane")
    return NewChatRequest(
        text="Ciao",
        record=NewChatRecord(pet=pet),
        history=(NewChatTurn(True, "prima"), NewChatTurn(False, "sì")),
        country="IT",
        known_personal_data=("Anna",),
    )


def test_the_answer_its_cost_and_the_cited_laws_come_back() -> None:
    package = FakePackage()
    reply = _engine(package).answer(_request())
    assert reply.text == "Ecco la risposta."
    assert (reply.usage.prompt_tokens, reply.usage.output_tokens) == (60, 40)
    assert reply.usage.model == "claude-sonnet-5-6"
    assert [law.name for law in reply.laws] == ["Codice"]
    call = package.calls[0]
    assert (call["area"], call["paese"], call["noti"]) == ("us", "IT", ("Anna",))
    assert [m["ruolo"] for m in call["messaggi"]] == ["utente", "chat"]


@pytest.mark.parametrize(
    ("error", "kind"),
    [
        (DatoPersonale(), "personal_data"),
        (TempoScaduto(TOKENS), "timeout"),
        (DifettoMaiVisto(), "invalid"),
    ],
)
def test_errors_are_known_by_kind_and_carry_no_words(error: ErroreQuokka, kind: str) -> None:
    with pytest.raises(NewChatError) as caught:
        _engine(FakePackage(error)).answer(_request())
    assert caught.value.kind == kind
    assert "parole della persona" not in str(caught.value)
    assert (caught.value.usage is None) == (not error.gettoni)


def test_what_is_kept_for_an_hour_is_counted_at_its_own_price() -> None:
    tokens = {"ingresso": 100, "scritti_in_memoria": 2000, "letti_da_memoria": 0, "uscita": 200}
    tokens |= {"scritti_un_ora": 1500, "scritti_5_minuti": 500}
    usage = _engine(FakePackage())._usage(tokens)
    assert usage is not None
    spent = spend_usd(
        price_for("claude-sonnet-5-6"),
        prompt_tokens=usage.prompt_tokens,
        completion_tokens=usage.output_tokens,
        cached_prompt_tokens=usage.cache_read_tokens,
        cache_write_tokens=usage.cache_write_tokens,
    )
    assert spent == pytest.approx((100 * 2 + 1500 * 4 + 500 * 2.5 + 200 * 10) / 1_000_000)


def test_a_package_that_cannot_choose_the_region_is_refused() -> None:
    class Old(FakePackage):
        def rispondi(self, *, testo: str) -> Iterator[Any]:  # type: ignore[override]
            yield testo

    with pytest.raises(RuntimeError, match="too old"):
        _engine(Old())


def test_switched_on_without_the_package_the_server_does_not_start(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    monkeypatch.setattr(quokka_chat_engine, "PACKAGE", "quokka_chat_that_is_not_here")
    with pytest.raises(RuntimeError, match="NEW_CHAT_ENABLED"):
        ApplicationContainer(Settings(NEW_CHAT_ENABLED=True, ANTHROPIC_API_KEY="k"))


def test_switched_off_the_chat_of_today_answers() -> None:
    container = ApplicationContainer(Settings())
    assert container.chat_answerer is container.chat_orchestrator


def test_switched_on_it_needs_the_providers_key() -> None:
    with pytest.raises(ValueError, match="ANTHROPIC_API_KEY"):
        Settings(NEW_CHAT_ENABLED=True, ANTHROPIC_API_KEY="")


def test_the_sheet_speaks_the_words_of_the_package() -> None:
    pet = PetProfile(
        owner_id="user-1",
        name="Luna",
        species="Piccoli mammiferi",
        breed="Coniglio nano",
        sex="Femmina",
        is_sterilized=True,
        birth_date_label="05 mag 2021",
        coat_color="bianco",
        activity_level="active",
        notes="nota",
    )
    sheet = pet_sheet(
        NewChatRecord(
            pet=pet,
            record_allowed=True,
            body_condition="normal",
            weighings=(
                WeightMeasurement(
                    pet_id="p", measured_at=date(2026, 12, 1), weight_kg=1.4, body_condition=4
                ),
            ),
            entries=(
                NewChatEntry(
                    ClinicalEvent(
                        pet_id="p",
                        title="Vaccino",
                        category="vaccine",
                        event_date=date(2026, 11, 2),
                        summary="mixomatosi",
                    ),
                    "lotto 12",
                ),
                NewChatEntry(ClinicalEvent(pet_id="p", title="Foto", attachment_id="a")),
            ),
            conditions=(PetCondition(pet_id="p", name="Otite", therapy="gocce", notes="n"),),
            reminders=(
                Reminder(
                    owner_id="user-1",
                    pet_id="p",
                    title="Gocce",
                    kind="course",
                    due_date=date(2026, 12, 28),
                    due_at=datetime(2026, 12, 28, 8, 30),
                    course_duration_days=7,
                ),
            ),
        )
    )
    assert (sheet["specie"], sheet["sesso"], sheet["attivita"]) == ("coniglio", "femmina", "alta")
    assert (sheet["data_di_nascita"], sheet["corporatura"]) == ("2021-05-05", "nella norma")
    assert sheet["peso"][0]["corporatura"] == "leggermente sovrappeso"
    events = sheet["cartella_clinica"]["eventi"]
    assert events[0]["riassunto"] == "mixomatosi — testo del documento: lotto 12"
    assert "non è stato letto" in events[1]["riassunto"]
    assert sheet["cartella_clinica"]["malattie"] == [
        {"nome": "Otite", "inizio": None, "stato": "in corso"}
    ]
    reminder = sheet["promemoria"][0]
    assert (reminder["ora"], reminder["tipo"], reminder["durata_giorni"]) == (
        "08:30",
        "ciclo di terapia",
        7,
    )


@pytest.mark.parametrize(
    ("stored", "told"),
    [
        ("Maschio", "maschio"),
        ("Femmina sterilizzata", "femmina"),
        ("Maschio intero", "maschio"),
        ("Sconosciuto", "sconosciuto"),
        (None, None),
    ],
)
def test_the_sex_is_the_exact_word_the_package_looks_for(
    stored: str | None, told: str | None
) -> None:
    pet = PetProfile(owner_id="user-1", name="Milo", species="Cane", sex=stored)

    assert pet_sheet(NewChatRecord(pet=pet, record_allowed=False))["sesso"] == told


def test_without_consent_the_sheet_says_so_and_carries_no_record() -> None:
    pet = PetProfile(owner_id="user-1", name="Milo", species="Cane", weight_label="17,8 kg")
    sheet = pet_sheet(NewChatRecord(pet=pet))
    assert sheet["cartella_clinica"] == {"consenso": False}
    assert "note" not in sheet and "promemoria" not in sheet
    assert sheet["peso"] == [{"data": None, "kg": 17.8}]


def test_an_aquarium_is_described_with_its_fish() -> None:
    pet = PetProfile(
        owner_id="user-1",
        name="Salotto",
        species="Pesce",
        habitat=HabitatDetails(length_cm=60, width_cm=30, height_cm=35, volume_liters=60),
        aquarium_stock=[FishStock(species="Guppy", male_count=2, female_count=4)],
    )
    habitat = pet_sheet(NewChatRecord(pet=pet))["habitat"]
    assert (habitat["tipo"], habitat["dimensioni"], habitat["litri"]) == (
        "acquario",
        "60 x 30 x 35 cm",
        60,
    )
    assert habitat["pesci"] == [{"specie": "Guppy", "maschi": 2, "femmine": 4}]
