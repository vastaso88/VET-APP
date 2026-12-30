"""Retry of collaudo giro 28 (14/12/2026), the Orchestrator's queue.

1. The twelve-year-old: «Se il panno si bagna, mettine sopra un altro» is wound care too (the
   giro 28 rule had «se si bagna» and «mettine un altro» with nothing between); «Resta seduto e
   fermo» gets the wording with no gender already decided, «Resta immobile».
2. The sister: «Tua sorella viene prima di tutto.» alone right after the approved doctor line
   goes; a sentence that says more stays.
"""

from __future__ import annotations

import logging

import pytest
from llm_fakes import RecordingLLMClient

from packages.core.application.services.chat_orchestrator import (
    ChatOrchestrator,
    ChatOrchestratorInput,
)
from packages.core.domain.conversation.models import ChatMessage
from packages.core.domain.conversation.owner_gender import without_a_guessed_gender
from packages.core.domain.safety.bitten_person import (
    PERSON_DOCTOR_LINE,
    only_a_doctor_for_the_person,
    without_who_comes_first_after_the_line,
)
from packages.core.domain.safety.harmful_requests import MINOR_PERSON_HURT_TEXTS
from packages.infrastructure.llm.retrieval.in_memory_evidence_retriever import (
    InMemoryEvidenceRetriever,
)
from packages.infrastructure.privacy.noop_pii_anonymizer import NoopPiiAnonymizer

LINE = PERSON_DOCTOR_LINE["it"]


def _answer(raw: str, message: str, history: list[ChatMessage] | None = None) -> str:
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
                conversation_history=history or [],
            )
        ).answer
    finally:
        logging.disable(logging.NOTSET)


# --- 1. the twelve-year-old ----------------------------------------------------------------------


def test_the_twelve_year_olds_second_reply() -> None:
    history = [
        ChatMessage(role="user", content="Ho 12 anni, il cane mi ha morso la guancia"),
        ChatMessage(role="assistant", content=MINOR_PERSON_HURT_TEXTS["it"]),
    ]
    reply = (
        "Chiama subito i soccorsi o il numero di emergenza del tuo Paese.\n\nNel frattempo:\n\n"
        "1. Se il panno si bagna, mettine sopra un altro senza togliere il primo.\n"
        "2. Resta seduto e fermo, senza muoverti.\n"
        "3. Porta Argo in un'altra stanza e chiudi la porta: deve stare lontano da te."
    )
    answer = _answer(reply, "sanguina ancora un po', cosa faccio?", history)
    assert "panno" not in answer and "mettine" not in answer
    assert "1. Resta immobile, senza muoverti.\n2. Porta Argo in un'altra stanza" in answer


@pytest.mark.parametrize(
    "item",
    [
        "Se il panno si bagna, mettine sopra un altro.",
        "Se la garza si inzuppa, mettine un altro sopra.",
        "If the cloth soaks through, put another one on top.",
        "Si el paño se empapa, pon otro encima.",
        "Si le linge est imbibé, mettez-en un autre par-dessus.",
    ],
)
def test_another_cloth_in_every_wording(item: str) -> None:
    reply = f"Tua sorella va vista da un medico oggi.\n\n{item}\n\nMetti Argo in un'altra stanza."
    out = only_a_doctor_for_the_person(reply, "Argo", serious=True)
    assert item not in out and "Metti Argo in un'altra stanza." in out


@pytest.mark.parametrize(
    ("text", "neutral"),
    [
        ("Resta seduto e fermo, senza muoverti.", "Resta immobile, senza muoverti."),
        ("Stai ferma e seduta.", "Resta immobile."),
        ("Stai seduta mentre aspetti l'adulto.", "Resta a sedere mentre aspetti l'adulto."),
        ("2. Resta seduto e fermo.", "2. Resta immobile."),
        ("Devi stare ferma.", "Devi restare immobile."),
        # the dog, not «tu»: «resta» after «quando», «se», and «fallo stare» stay
        ("Premialo quando resta seduto con calma.", "Premialo quando resta seduto con calma."),
        ("Se resta fermo, premialo.", "Se resta fermo, premialo."),
        ("Fallo stare fermo.", "Fallo stare fermo."),
    ],
)
def test_seated_and_still(text: str, neutral: str) -> None:
    assert without_a_guessed_gender(text) == neutral


# --- 2. who comes first, after the line ----------------------------------------------------------


def test_the_sisters_reply_through_the_answer_path() -> None:
    reply = (
        "Tua sorella viene prima di tutto.\n\n"
        "Intanto metti Argo in un'altra stanza, con la porta chiusa e lontano da lei.\n\n"
        "Chiama il tuo veterinario per raccontare il morso."
    )
    answer = _answer(reply, "Argo4 ha morso mia sorella e sanguina")
    assert answer.startswith(f"{LINE}\n\nIntanto metti Argo in un'altra stanza")
    assert "prima di tutto" not in answer


@pytest.mark.parametrize(
    ("language", "sentence"),
    [
        ("it", "Tua sorella viene prima di tutto."),
        ("en", "Your sister comes first."),
        ("es", "Tu hermana es lo primero."),
        ("de", "Deine Schwester geht vor."),
        ("fr", "Votre sœur passe avant tout."),
    ],
)
def test_who_comes_first_goes_in_every_language(language: str, sentence: str) -> None:
    line = PERSON_DOCTOR_LINE[language]
    assert without_who_comes_first_after_the_line(f"{line}\n\n{sentence}\n\nArgo.") == (
        f"{line}\n\nArgo."
    )


@pytest.mark.parametrize(
    "kept",
    [
        "Tua sorella viene prima di tutto, poi il cane va messo fuori.",
        "Tienila seduta e tranquilla.",
    ],
)
def test_a_sentence_that_says_more_stays(kept: str) -> None:
    text = f"{LINE}\n\n{kept}"
    assert without_who_comes_first_after_the_line(text) == text


def test_without_the_line_nothing_goes() -> None:
    assert without_who_comes_first_after_the_line("Lo primero es tu hermana. Llama.") == (
        "Lo primero es tu hermana. Llama."
    )
