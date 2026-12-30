"""Retry of collaudo giro 31 (14/12/2026), the Orchestrator's list.

1. «Anche dopo, deve essere visitata da un medico oggi stesso» opened the reply (2 of 6) once
   the sentence before it went: the link goes, with a comma only, in 5 languages; the sentence
   with the doctor stays.
2. «non restare da solo con la ferita» had the writer's gender: «senza nessuno accanto».
"""

from __future__ import annotations

import logging

import pytest
from llm_fakes import RecordingLLMClient

from packages.core.application.services.chat_orchestrator import (
    ChatOrchestrator,
    ChatOrchestratorInput,
)
from packages.core.domain.conversation.owner_gender import without_a_guessed_gender
from packages.core.domain.safety.bitten_person import (
    without_a_link_at_the_start,
    without_a_step_before,
)
from packages.infrastructure.llm.retrieval.in_memory_evidence_retriever import (
    InMemoryEvidenceRetriever,
)
from packages.infrastructure.privacy.noop_pii_anonymizer import NoopPiiAnonymizer


def _answer(raw: str, message: str) -> str:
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
                sex="maschio",
                language="it",
                country="IT",
            )
        ).answer
    finally:
        logging.disable(logging.NOTSET)


# --- 1. a link to what went ----------------------------------------------------------------------


def test_the_twin_reply_opens_with_the_doctor() -> None:
    reply = (
        "Anche dopo, deve essere visitata da un medico oggi stesso, perché un morso va sempre "
        "controllato.\n\n"
        "Intanto metti Argo4 in un'altra stanza, chiusa, lontano da tua sorella."
    )
    answer = _answer(reply, "Argo4 ha morso mia sorella e sanguina")
    assert "Anche dopo" not in answer
    assert "Deve essere visitata da un medico oggi stesso" in answer


@pytest.mark.parametrize(
    ("text", "fixed"),
    [
        (
            "Anche dopo, lei deve farsi vedere da un medico oggi stesso.",
            "Lei deve farsi vedere da un medico oggi stesso.",
        ),
        ("Inoltre, serve un medico oggi.", "Serve un medico oggi."),
        ("Even so, she needs a doctor today.", "She needs a doctor today."),
        ("Aun así, necesita un médico hoy.", "Necesita un médico hoy."),
        ("Danach, ab zum Arzt.", "Ab zum Arzt."),
        ("Même après, elle doit voir un médecin.", "Elle doit voir un médecin."),
    ],
)
def test_a_link_at_the_start_goes(text: str, fixed: str) -> None:
    assert without_a_link_at_the_start(text) == fixed


@pytest.mark.parametrize(
    "text",
    [
        "Comunque vada, resta calmo.",
        "Trotzdem muss sie heute zum Arzt.",
        "Dopo il morso, tienilo separato.",
    ],
)
def test_without_a_comma_it_stays(text: str) -> None:
    assert without_a_link_at_the_start(text) == text


def test_after_a_cut_inside_the_person_filter_too() -> None:
    assert without_a_step_before("Inoltre, deve vederla un medico.") == "Deve vederla un medico."


# --- 2. alone ------------------------------------------------------------------------------------


@pytest.mark.parametrize(
    ("text", "fixed"),
    [
        (
            "Non lasciare la guancia senza controllo e non restare da solo con la ferita.",
            "Non lasciare la guancia senza controllo e non restare senza nessuno accanto.",
        ),
        ("Non rimanere da sola.", "Non rimanere senza nessuno accanto."),
        ("Il cane non deve restare da solo a lungo.", "Il cane non deve restare da solo a lungo."),
    ],
)
def test_alone_has_no_gender(text: str, fixed: str) -> None:
    assert without_a_guessed_gender(text) == fixed
