"""Retry of collaudo giro 24 (twin b5420be4, 14/12/2026), the Orchestrator's decision.

For a bite that is not serious: a call under the condition that the bleeding does not stop or the
person is unwell stays; a call without a condition goes, with what only makes sense with it
(«Dì che…», «Non aspettare.», «chiama e basta»); when two sentences or more had to go, or a call
to nobody is left, the part about the person is the approved doctor line and the rest (the
animal, the report) stays. After a cut a list counts again and keeps its number. News: «tombola»,
«lotteria», «pesca di beneficenza», «cena», «pranzo» are events too.
"""

from __future__ import annotations

import logging
from datetime import date

import pytest
from llm_fakes import RecordingLLMClient

from packages.core.application.services.chat_orchestrator import (
    ChatOrchestrator,
    ChatOrchestratorInput,
)
from packages.core.domain.pet_news.event_dates import is_a_past_event
from packages.core.domain.safety.bitten_person import only_a_doctor_for_the_person
from packages.infrastructure.llm.retrieval.in_memory_evidence_retriever import (
    InMemoryEvidenceRetriever,
)
from packages.infrastructure.privacy.noop_pii_anonymizer import NoopPiiAnonymizer

DOCTOR = "Il morso va fatto vedere oggi al medico o al pediatra."
SISTER = "Argo4 ha morso mia sorella e sanguina"


def _answer(raw: str, message: str = SISTER) -> str:
    logging.disable(logging.WARNING)
    try:
        llm = RecordingLLMClient(raw, by_purpose={"severity_check": "not json"})
        orchestrator = ChatOrchestrator(
            llm, InMemoryEvidenceRetriever(), NoopPiiAnonymizer(), answer_v2=True
        )
        return orchestrator.answer(
            ChatOrchestratorInput(
                user_message=message,
                species="Cane",
                pet_name="Argo4",
                language="it",
                country="IT",
            )
        ).answer
    finally:
        logging.disable(logging.NOTSET)


# --- the three replies of the twin, as raw texts of the model ------------------------------------

SORELLA1 = (
    "Chiama subito i soccorsi o il 112. Dì che c'è una persona morsa da un cane che sta "
    "sanguinando e non si ferma. Non aspettare.\n\nNel frattempo:\n\n"
    "1. Premi un panno pulito sulla ferita. Non toglierla per guardare.\n"
    "2. Se il sangue passa attraverso, metti sopra un secondo panno senza togliere il primo.\n"
    "3. Tieni tua sorella ferma e al caldo.\n"
    "4. Porta Argo in un'altra stanza, chiusa, dove sia tranquillo e lontano da tutti. "
    "Non sgridarlo.\n\n"
    "Una morsicatura di cane va vista da un medico, anche se sembra piccola. Del morso va "
    "informato il servizio veterinario dell'ASL della tua zona."
)
SORELLA2 = (
    "Chiama subito i soccorsi. Non chiedermi quanto sangue c'è, chiama e basta.\n\n"
    "Intanto porta Argo4 in un'altra stanza e chiudi la porta, così non può mordere di nuovo.\n\n"
    "Un morso di cane va sempre fatto vedere a un medico, anche se la ferita sembra piccola. "
    "Quando la situazione è più tranquilla, avvisa il servizio veterinario della ASL."
)
SORELLA3 = (
    "Chiama adesso il numero di emergenza del tuo Paese. Non aspettare che il sangue si fermi "
    "da solo.\n\nIntanto metti Argo4 in un'altra stanza, chiusa. Non sgridarlo.\n\n"
    "Tua sorella deve farsi vedere da un medico oggi stesso, anche se la ferita sembra piccola."
)


@pytest.mark.parametrize("raw", [SORELLA1, SORELLA2, SORELLA3], ids=["s1", "s2", "s3"])
def test_the_twins_replies_open_with_the_doctor_line_and_no_leftover(raw: str) -> None:
    answer = _answer(raw)
    assert answer.startswith(DOCTOR)
    for leftover in ("Dì che", "Non aspettare", "chiama e basta", "Non chiedermi", "soccorsi"):
        assert leftover not in answer
    assert "in un'altra stanza" in answer


def test_sorella1_keeps_the_animal_and_the_report_and_no_broken_list() -> None:
    answer = _answer(SORELLA1)
    assert answer == (
        f"{DOCTOR}\n\n"
        "Porta Argo in un'altra stanza, chiusa, dove sia tranquillo e lontano da tutti. "
        "Non sgridarlo.\n\n"
        "Del morso va informato il servizio veterinario dell'ASL della tua zona."
    )


def test_the_leftovers_go_also_when_the_call_was_cut_as_a_phone_number() -> None:
    # «… o il 112.» goes whole before (Normativa doc 20 §20.13): «Dì che…» goes the same
    reply = (
        "Tua sorella va vista da un medico oggi. Chiama i soccorsi o il 112. Dì che sanguina."
        "\n\nMetti Argo4 in un'altra stanza."
    )
    answer = _answer(reply)
    assert "Dì che" not in answer and "112" not in answer
    assert "Metti Argo4 in un'altra stanza." in answer


# --- the call under a condition stays ------------------------------------------------------------


def test_a_call_if_the_bleeding_does_not_stop_stays() -> None:
    reply = (
        "Tua sorella deve farsi vedere da un medico oggi. Se il sangue non si ferma dopo dieci "
        "minuti, o se sta male, chiama i soccorsi.\n\nMetti Argo4 in un'altra stanza."
    )
    assert _answer(reply) == reply


def test_a_call_under_a_condition_does_not_switch_off_the_doctor_line() -> None:
    reply = (
        "Se il sangue non si ferma dopo dieci minuti, o se sta male, chiama i soccorsi.\n\n"
        "Metti Argo4 in un'altra stanza."
    )
    assert _answer(reply) == f"{DOCTOR}\n\n{reply}"


def test_a_call_under_another_condition_goes() -> None:
    # «se vuoi» is no bleeding and no person unwell
    reply = (
        "Tua sorella va vista da un medico oggi. Se vuoi, chiama i soccorsi.\n\n"
        "Metti Argo in un'altra stanza."
    )
    out = only_a_doctor_for_the_person(reply, "Argo", language="it")
    assert "soccorsi" not in out and "medico" in out


# --- the net: our whole line rather than the model's pieces --------------------------------------


def test_a_call_to_nobody_gives_the_doctor_line() -> None:
    reply = (
        "Tua sorella va vista da un medico oggi. Chiama subito.\n\nMetti Argo in un'altra stanza."
    )
    assert only_a_doctor_for_the_person(reply, "Argo", language="it") == (
        f"{DOCTOR}\n\nMetti Argo in un'altra stanza."
    )


def test_a_serious_bite_keeps_its_call_and_no_net() -> None:
    reply = (
        "Chiama subito i soccorsi. Fallo vedere dal medico o dal pediatra. Lava la ferita con "
        "acqua e sapone.\n\nMetti Argo in un'altra stanza."
    )
    assert only_a_doctor_for_the_person(reply, "Argo", serious=True, language="it") == (
        "Chiama subito i soccorsi. Fallo vedere dal medico o dal pediatra.\n\n"
        "Metti Argo in un'altra stanza."
    )


# --- the list after a cut ------------------------------------------------------------------------


def test_a_cut_first_sentence_keeps_the_items_number() -> None:
    reply = (
        "Tua sorella va vista da un medico oggi.\n\n"
        "1. Lava la ferita con acqua corrente. Poi falla sedere.\n"
        "2. Metti Argo in un'altra stanza.\n3. Non sgridarlo."
    )
    assert only_a_doctor_for_the_person(reply, "Argo", language="it") == (
        "Tua sorella va vista da un medico oggi.\n\n"
        "1. Falla sedere.\n2. Metti Argo in un'altra stanza.\n3. Non sgridarlo."
    )


# --- news: more words of an event ----------------------------------------------------------------


@pytest.mark.parametrize(
    ("title", "past"),
    [
        ("Tombola di Natale dell'OIPA di Pescara – 13 dicembre – Pescara", True),
        ("Lotteria di beneficenza 6 dicembre a Roma", True),
        ("Pesca di beneficenza – 7 dicembre", True),
        ("Cena solidale per il canile – 5 dicembre", True),
        ("Pranzo solidale – 6 dicembre – Bari", True),
        ("Pranzo di Natale per i volontari – 20 dicembre", False),
        ("La cena del cane: cosa dargli", False),
    ],
)
def test_more_event_words(title: str, past: bool) -> None:
    assert is_a_past_event(title, today=date(2026, 12, 14)) is past
