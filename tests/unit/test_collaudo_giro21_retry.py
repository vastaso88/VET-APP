"""Collaudo, giro 21 retry (twin 0f7194d7, 14/12/2026): style retouches, giro 22.

1. «tienilo separato dalla tua sorella»: no article before a possessive and a singular kin noun.
2. the play case wrote its steps in the first person («fermo subito il gioco… mi allontano»): the
   prompt says each step speaks to the owner.
3. sorella3: «Dillo a chi arriva» with nobody called: the words go.
4. sorella2: after the doctor line, «Tua sorella deve farsi vedere subito» said it again with more
   hurry: it named no doctor, so the line was added and the sentence stayed. A «be seen» sentence
   with no doctor now goes when the line comes in.
"""

from __future__ import annotations

from llm_fakes import RecordingLLMClient

from packages.core.application.services.chat_orchestrator import (
    ChatOrchestrator,
    ChatOrchestratorInput,
)
from packages.core.application.services.natural_answer_prompt import _VOICE
from packages.core.domain.safety.bitten_person import (
    PERSON_DOCTOR_LINE,
    with_the_doctor_line,
    without_an_article_before_kin,
    without_who_arrives,
)
from packages.infrastructure.llm.retrieval.in_memory_evidence_retriever import (
    InMemoryEvidenceRetriever,
)
from packages.infrastructure.privacy.noop_pii_anonymizer import NoopPiiAnonymizer


def _answer(message: str, reply: str) -> str:
    llm = RecordingLLMClient(reply, by_purpose={"severity_check": "not json"})
    return (
        ChatOrchestrator(llm, InMemoryEvidenceRetriever(), NoopPiiAnonymizer(), answer_v2=True)
        .answer(
            ChatOrchestratorInput(
                user_message=message, species="Cane", pet_name="Argo", language="it", country="IT"
            )
        )
        .answer
    )


_SISTER = "Argo ha morso mia sorella e sanguina"
_LINE = PERSON_DOCTOR_LINE["it"]


# --- 1. the article ------------------------------------------------------------------------------


def test_no_article_before_a_possessive_and_a_singular_kin_noun() -> None:
    cases = {
        "tienilo separato dalla tua sorella.": "tienilo separato da tua sorella.",
        "La mia madre dice": "Mia madre dice",
        "parlane al tuo zio": "parlane a tuo zio",
    }
    for text, fixed in cases.items():
        assert without_an_article_before_kin(text) == fixed


def test_the_article_stays_where_italian_wants_it() -> None:
    for text in (
        "con la loro sorella",
        "dalla tua sorellina",
        "vai dal tuo fratello maggiore",
        "Il suo fratello di Roma",
        "la tua mamma",
    ):
        assert without_an_article_before_kin(text) == text


def test_the_article_through_the_orchestrator() -> None:
    message = "Argo ha morso mia sorella alla mano, siamo già stati al pronto soccorso"
    reply = "Per Argo, da oggi tienilo separato dalla sua sorella e sorveglialo."
    assert "separato da tua sorella" in _answer(message, reply)


# --- 2. the steps speak to the owner -------------------------------------------------------------


def test_the_prompt_says_the_steps_speak_to_the_owner() -> None:
    assert "addressed to the owner ('stop', never 'I stop')" in _VOICE


# --- 3. nobody arrives ---------------------------------------------------------------------------


def test_who_arrives_goes_when_nobody_is_called() -> None:
    reply = (
        "Un medico deve vedere la ferita oggi. Dillo a chi arriva e racconta che è stato un cane."
    )
    assert without_who_arrives(reply) == (
        "Un medico deve vedere la ferita oggi. Racconta che è stato un cane."
    )
    assert "chi arriva" not in _answer(_SISTER, reply)


def test_who_arrives_stays_with_the_emergency_services() -> None:
    reply = "Chiama subito i soccorsi. Dillo a chi arriva."
    assert without_who_arrives(reply) == reply


# --- 4. no «be seen» again after the doctor line -------------------------------------------------


def test_a_be_seen_without_a_doctor_goes_with_the_line() -> None:
    reply = (
        "Tua sorella deve farsi vedere subito, anche se la ferita sembra piccola.\n\n"
        "Per il cane: tienilo in un posto tranquillo, lontano da lei."
    )
    assert _answer(_SISTER, reply) == (
        f"{_LINE}\n\nPer il cane: tienilo in un posto tranquillo, lontano da lei."
    )


def test_the_vets_be_seen_stays() -> None:
    reply = "Argo va visto dal veterinario nei prossimi giorni."
    assert with_the_doctor_line(reply, "it") == f"{_LINE}\n\n{reply}"
