"""Retry of collaudo giro 29 (twin 9acbaa29, 14/12/2026), the Orchestrator's queue.

1. «Di che cane si tratta, e quanti anni ha?» in the chat of a dog the app knows. The profile does
   not reach the prompt there on purpose: «Come insegno al cane…» is a general question
   (general_question.py), answered for every dog without this dog's data (data minimisation). The
   general block now says so and forbids asking which animal.
2. The twelve-year-old: «Resta con l'adulto finché arrivano i soccorsi» in a reply that calls
   nobody loses «finché arrivano i soccorsi».
"""

from __future__ import annotations

import logging

import pytest
from llm_fakes import RecordingLLMClient

from packages.core.application.services.chat_orchestrator import (
    ChatOrchestrator,
    ChatOrchestratorInput,
)
from packages.core.domain.safety.bitten_person import without_who_arrives
from packages.infrastructure.llm.retrieval.in_memory_evidence_retriever import (
    InMemoryEvidenceRetriever,
)
from packages.infrastructure.privacy.noop_pii_anonymizer import NoopPiiAnonymizer


def _the_answer_request(message: str) -> str:
    logging.disable(logging.WARNING)
    try:
        llm = RecordingLLMClient("Ok.", by_purpose={"severity_check": "not json"})
        orchestrator = ChatOrchestrator(
            llm, InMemoryEvidenceRetriever(), NoopPiiAnonymizer(), answer_v2=True
        )
        orchestrator.answer(
            ChatOrchestratorInput(
                user_message=message,
                species="Cane",
                pet_name="Argo4",
                breed="Labrador",
                age_years=3,
                language="it",
                country="IT",
            )
        )
        (request,) = llm.requests_for("answer")
        return request.user_prompt
    finally:
        logging.disable(logging.NOTSET)


# --- 1. the animal the app knows -----------------------------------------------------------------


def test_a_general_question_keeps_the_data_out_and_asks_no_animal() -> None:
    prompt = _the_answer_request("Come insegno al cane a restare fermo mentre apro la porta?")
    assert "Labrador" not in prompt and "Argo4" not in prompt
    assert "never ask which animal" in prompt


def test_a_question_about_this_dog_keeps_its_data() -> None:
    prompt = _the_answer_request("Come insegno ad Argo4 a restare fermo mentre apro la porta?")
    assert "Labrador" in prompt
    assert "never ask which animal" not in prompt


# --- 2. nobody arrives ---------------------------------------------------------------------------


@pytest.mark.parametrize(
    ("reply", "fixed"),
    [
        (
            "Resta con l'adulto finché arrivano i soccorsi. Poi la ferita va vista dal medico.",
            "Resta con l'adulto. Poi la ferita va vista dal medico.",
        ),
        ("Stay with the adult until help arrives.", "Stay with the adult."),
        ("Quédate con el adulto hasta que llegue la ayuda.", "Quédate con el adulto."),
        ("Bleib bei dem Erwachsenen, bis der Rettungsdienst kommt.", "Bleib bei dem Erwachsenen."),
        ("Reste avec l'adulte jusqu'à l'arrivée des secours.", "Reste avec l'adulte."),
    ],
)
def test_until_help_arrives_goes_when_nobody_was_called(reply: str, fixed: str) -> None:
    assert without_who_arrives(reply) == fixed


def test_until_help_arrives_stays_with_a_call() -> None:
    reply = "Chiama i soccorsi. Resta con l'adulto finché arrivano i soccorsi."
    assert without_who_arrives(reply) == reply
