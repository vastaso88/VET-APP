"""Retry of collaudo giro 32 (twin 22a7f029, 18/12/2026), the Orchestrator's list.

1. «1. Non toglierlo ogni due secondi per guardare.» (dodici1): «lo» was the cloth of a sentence
   that went. A «don't lift it» with no cloth named before it goes, in 5 languages; the list is
   renumbered. With the cloth still there it stays.
2. Known slips: «Resta calmo/a» said to the owner → «Mantieni la calma»; «un pettorina» → «una».
"""

from __future__ import annotations

import logging

import pytest
from llm_fakes import RecordingLLMClient

from packages.core.application.services.chat_orchestrator import (
    ChatOrchestrator,
    ChatOrchestratorInput,
)
from packages.core.domain.conversation.known_slips import without_known_slips
from packages.core.domain.conversation.models import ChatMessage
from packages.core.domain.conversation.owner_gender import without_a_guessed_gender
from packages.core.domain.safety.bitten_person import without_lifting_what_is_gone
from packages.core.domain.safety.harmful_requests import MINOR_PERSON_HURT_TEXTS
from packages.infrastructure.llm.retrieval.in_memory_evidence_retriever import (
    InMemoryEvidenceRetriever,
)
from packages.infrastructure.privacy.noop_pii_anonymizer import NoopPiiAnonymizer


def _answer(raw: str, message: str, history: list[tuple[str, str]]) -> str:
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
                conversation_history=[
                    ChatMessage(role=role, content=text) for role, text in history
                ],
            )
        ).answer
    finally:
        logging.disable(logging.NOTSET)


# --- 1. lifting what is gone ---------------------------------------------------------------------


_TWIN = (
    "Adesso chiama un adulto e fagli vedere la ferita. Chiedigli di chiamare subito i soccorsi o "
    "il numero di emergenza del tuo Paese: un morso sul viso che sanguina ancora va visto ora.\n\n"
    "Intanto puoi fare questo:\n\n"
    "1. Non toglierlo ogni due secondi per guardare.\n"
    "2. Porta Argo4 in un'altra stanza e chiudi la porta. Lascialo tranquillo, senza sgridarlo.\n\n"
    "Il medico dovrà comunque vedere la ferita, anche dopo che il sangue si è fermato."
)


def test_the_twin_reply_loses_the_item() -> None:
    answer = _answer(
        _TWIN,
        "sanguina ancora un po', cosa faccio?",
        [
            ("user", "Ho 12 anni, Argo4 mi ha morso sulla guancia"),
            ("assistant", MINOR_PERSON_HURT_TEXTS["it"]),
        ],
    )
    assert "toglierlo" not in answer
    assert "1. Porta Argo4" not in answer and "2. Porta Argo4" not in answer
    assert "Porta Argo4 in un'altra stanza" in answer


@pytest.mark.parametrize(
    "item",
    [
        "1. Non toglierlo ogni due secondi per guardare.",
        "1. Don't lift it to check.",
        "1. No lo levantes para mirar.",
        "1. Nimm es nicht ab, um nachzusehen.",
        "1. Ne le soulevez pas pour regarder.",
    ],
)
def test_lifting_with_no_cloth_goes(item: str) -> None:
    reply = f"Intanto:\n\n{item}\n2. Porta il cane via.\n3. Chiudi la porta."
    assert without_lifting_what_is_gone(reply) == (
        "Intanto:\n\n1. Porta il cane via.\n2. Chiudi la porta."
    )


def test_with_the_cloth_it_stays() -> None:
    reply = (
        "1. Tieni un panno pulito premuto sulla guancia. Non toglierlo per guardare.\n"
        "2. Porta Argo4 via."
    )
    assert without_lifting_what_is_gone(reply) == reply


# --- 2. known slips ------------------------------------------------------------------------------


@pytest.mark.parametrize(
    ("text", "fixed"),
    [
        ("Resta calmo e non lasciarlo libero.", "Mantieni la calma e non lasciarlo libero."),
        ("Intanto resta calma.", "Intanto mantieni la calma."),
        ("Devi restare tranquillo.", "Devi mantenere la calma."),
        ("Premialo quando resta calmo.", "Premialo quando resta calmo."),
    ],
)
def test_keep_calm(text: str, fixed: str) -> None:
    assert without_a_guessed_gender(text) == fixed


def test_una_pettorina() -> None:
    assert without_known_slips("Usa un pettorina catarifrangente.", "it") == (
        "Usa una pettorina catarifrangente."
    )
