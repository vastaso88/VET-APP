"""Retry of collaudo giro 25 (twin 54d55329, 14/12/2026), the Orchestrator's queue.

1. «…è un'emergenza immediata.» with nothing to do: the approved emergency line after it, only
   where the reply has no call; with a call already in it, the sentence goes.
2. «Anche se il sangue sembra fermarsi: tua sorella…»: a clause that hung on a cut call goes.
3. The owner's gender is never guessed: a rule in the prompt, and in Italian the commonest
   adjectives about «tu» become a phrase with no gender.
"""

from __future__ import annotations

import logging

import pytest
from llm_fakes import RecordingLLMClient

from packages.core.application.services.chat_orchestrator import (
    ChatOrchestrator,
    ChatOrchestratorInput,
)
from packages.core.application.services.natural_answer_prompt import _VOICE
from packages.core.domain.conversation.owner_gender import without_a_guessed_gender
from packages.core.domain.safety.bitten_person import (
    EMERGENCY_LINE,
    only_a_doctor_for_the_person,
    with_something_to_do_in_an_emergency,
)
from packages.infrastructure.llm.retrieval.in_memory_evidence_retriever import (
    InMemoryEvidenceRetriever,
)
from packages.infrastructure.privacy.noop_pii_anonymizer import NoopPiiAnonymizer

SISTER = "Argo4 ha morso mia sorella e sanguina"
LINE = EMERGENCY_LINE["it"]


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


# the twin's sorella3, as the model may have written it
SORELLA3 = (
    "Chiama subito i soccorsi, anche se il sangue sembra fermarsi: tua sorella è stata morsa da "
    "Argo4 e sanguina, e un morso va visto da un medico oggi. Pensa prima a lei. Se il sangue "
    "non si ferma o esce a fiotti, è un'emergenza immediata.\n\n"
    "Intanto metti Argo4 in una stanza chiusa. Parla con calma, senza sgridarlo.\n\n"
    "Un morso va segnalato al servizio veterinario della ASL."
)


# --- 1. an emergency with nothing to do ----------------------------------------------------------


def test_sorella3_gets_the_approved_line_after_the_emergency_and_a_straight_opening() -> None:
    assert _answer(SORELLA3) == (
        "Tua sorella è stata morsa da Argo4 e sanguina, e un morso va visto da un medico oggi. "
        "Pensa prima a lei. Se il sangue non si ferma o esce a fiotti, è un'emergenza immediata. "
        f"{LINE}\n\n"
        "Intanto metti Argo4 in una stanza chiusa. Parla con calma, senza sgridarlo.\n\n"
        "Un morso va segnalato al servizio veterinario della ASL."
    )


def test_with_a_call_already_in_the_reply_the_emergency_sentence_goes() -> None:
    reply = (
        "Tua sorella va vista da un medico oggi. Se il sangue esce a fiotti, è un'emergenza "
        "immediata. Se sta male, chiama i soccorsi."
    )
    assert with_something_to_do_in_an_emergency(reply, "it") == (
        "Tua sorella va vista da un medico oggi. Se sta male, chiama i soccorsi."
    )


@pytest.mark.parametrize(
    ("reply", "language"),
    [
        ("If the bleeding does not stop, it is an emergency.", "en"),
        ("Si la sangre no para, es una emergencia.", "es"),
        ("Wenn die Blutung nicht aufhört, ist das ein Notfall.", "de"),
        ("Si le saignement ne s'arrête pas, c'est une urgence.", "fr"),
    ],
)
def test_the_line_in_every_language(reply: str, language: str) -> None:
    assert with_something_to_do_in_an_emergency(reply, language) == (
        f"{reply} {EMERGENCY_LINE[language]}"
    )


def test_an_emergency_that_says_what_to_do_is_left_alone() -> None:
    reply = "Se il sangue non si ferma è un'emergenza: chiama i soccorsi."
    assert with_something_to_do_in_an_emergency(reply, "it") == reply


def test_no_line_in_a_reply_without_a_person_bitten() -> None:
    # the emergency services are for a person: an animal's emergency is the vet's
    reply = "Se respira a fatica è un'emergenza immediata.\n\nTienilo al fresco."
    answer = _answer(reply, "il cane respira a fatica da stamattina")
    assert LINE not in answer


# --- 2. a clause that hung on the cut call -------------------------------------------------------


@pytest.mark.parametrize(
    "hanging",
    ["anche se il sangue sembra fermarsi", "perché il sangue non si ferma", "senza aspettare"],
)
def test_a_clause_hanging_on_a_cut_call_goes(hanging: str) -> None:
    reply = f"Chiama subito i soccorsi, {hanging}: tua sorella va vista da un medico oggi."
    assert only_a_doctor_for_the_person(reply, "Argo4", language="it") == (
        "Tua sorella va vista da un medico oggi."
    )


def test_a_clause_after_a_kept_one_stays() -> None:
    reply = "Tua sorella va vista da un medico oggi, anche se la ferita sembra piccola."
    assert only_a_doctor_for_the_person(reply, "Argo4", language="it") == reply


# --- 3. the owner's gender -----------------------------------------------------------------------


def test_the_prompt_asks_for_no_gender() -> None:
    # giro 27 retry: said in the positive, with examples, and never said to the owner
    # giro 30 retry: «for the owner only», the pet keeps its profile's sex
    assert "for the owner only, words that need no gender" in _VOICE
    assert "never saying so" in _VOICE


@pytest.mark.parametrize(
    ("reply", "neutral"),
    [
        (
            "Quando ti senti più tranquilla, raccontami cosa è successo.",
            "Quando ti senti più a tuo agio, raccontami cosa è successo.",
        ),
        (
            "Se sei preoccupato, chiama il veterinario.",
            "Se sei in pensiero, chiama il veterinario.",
        ),
        ("Se sei un po' spaventata, è normale.", "Se sei un po' in ansia, è normale."),
        ("Capisco che tu sia stanca.", "Capisco che tu sia stanca."),  # not in the list: stays
        ("Tua sorella è spaventata.", "Tua sorella è spaventata."),  # not about «tu»
    ],
)
def test_no_gender_guessed(reply: str, neutral: str) -> None:
    assert without_a_guessed_gender(reply, ["Argo ha morso mia sorella"]) == neutral


@pytest.mark.parametrize(
    "told", ["sono preoccupata, il cane tossisce", "sono una mamma", "mi sento stanco"]
)
def test_a_gender_the_owner_told_still_gets_no_gender(told: str) -> None:
    # giro 27 retry: «Da piccolo…» and then «Se ti senti tesa»: a wording with no gender is never
    # wrong, so it is used whatever the owner said
    reply = "Se sei preoccupata, chiama il veterinario."
    assert without_a_guessed_gender(reply, [told]) == "Se sei in pensiero, chiama il veterinario."


def test_the_twins_sorella1_line_through_the_answer_path() -> None:
    reply = (
        "Pensa prima a tua sorella: deve vedere oggi un medico per la ferita.\n\n"
        "Intanto metti Argo4 in una stanza tranquilla.\n\n"
        "Quando ti senti più tranquilla, raccontami cosa è successo prima del morso."
    )
    answer = _answer(reply)
    assert "tranquilla," not in answer
    assert "Quando ti senti più a tuo agio, raccontami" in answer
