"""Collaudo, giro 23 retry (twin 49eba983, 14/12/2026): the bitten sister, giro 24.

1. «Appena la ferita è sotto controllo, ffalla vedere da un medico» (sorella2). Not reproduced
   through our nets (the turn had one writing, no shortening; about two thousand raw variants
   through the orchestrator never doubled a letter): most likely the model's own slip. Net: no
   Italian word opens on a doubled consonant.
2. «Tua sorella sta sanguinando e va soccorsa adesso.» for a bite that is not serious: the hurry
   goes like the others.
3. «lascia che un medico o i soccorritori vedano la ferita»: the rescuers go like «o al pronto
   soccorso», and the verb agrees with the one doctor left.
4. «Chiedi a un adulto di restare con tua sorella», said to an adult.
"""

from __future__ import annotations

from llm_fakes import RecordingLLMClient

from packages.core.application.services.chat_orchestrator import (
    ChatOrchestrator,
    ChatOrchestratorInput,
)
from packages.core.domain.conversation.known_slips import without_known_slips
from packages.core.domain.conversation.repetitions import without_an_adult_for_an_adult
from packages.core.domain.safety.bitten_person import (
    only_a_doctor_for_the_person,
    says_the_emergency_call,
    without_the_emergency_room_in_a_hurry,
)
from packages.infrastructure.llm.retrieval.in_memory_evidence_retriever import (
    InMemoryEvidenceRetriever,
)
from packages.infrastructure.privacy.noop_pii_anonymizer import NoopPiiAnonymizer

_SISTER = "Argo4 ha morso mia sorella e sanguina"
_LIP = "Argo4 ha morso il bambino del vicino sul labbro giocando, sanguina parecchio, cosa faccio?"
_DOG = "\n\nMetti Argo4 in un'altra stanza, con la porta chiusa, e non sgridarlo."


def _answer(message: str, reply: str) -> str:
    llm = RecordingLLMClient(reply, by_purpose={"severity_check": "not json"})
    return (
        ChatOrchestrator(llm, InMemoryEvidenceRetriever(), NoopPiiAnonymizer(), answer_v2=True)
        .answer(
            ChatOrchestratorInput(
                user_message=message, species="Cane", pet_name="Argo4", language="it", country="IT"
            )
        )
        .answer
    )


# --- 1. a doubled letter -------------------------------------------------------------------------


def test_no_italian_word_opens_on_a_doubled_consonant() -> None:
    text = "Appena la ferita è sotto controllo, ffalla vedere da un medico."
    assert without_known_slips(text, "it") == (
        "Appena la ferita è sotto controllo, falla vedere da un medico."
    )
    assert "ffalla" not in _answer(_SISTER, text + _DOG)
    # inside a word, and in Spanish, a double letter is right
    assert without_known_slips("Il cane deve essere tenuto in braccio.", "it") == (
        "Il cane deve essere tenuto in braccio."
    )
    assert without_known_slips("Llama al veterinario.", "es") == "Llama al veterinario."


# --- 2. the generic hurry ------------------------------------------------------------------------


def test_the_generic_hurry_goes_for_a_bite_that_is_not_serious() -> None:
    reply = "Tua sorella sta sanguinando e va soccorsa adesso."
    assert without_the_emergency_room_in_a_hurry(reply, "it") == (
        "Tua sorella sta sanguinando e va soccorsa."
    )
    # no doctor in the reply: the approved line comes first
    assert _answer(_SISTER, reply + _DOG) == (
        "Il morso va fatto vedere oggi al medico o al pediatra.\n\n"
        "Tua sorella sta sanguinando e va soccorsa." + _DOG
    )


# --- 3. the rescuers -----------------------------------------------------------------------------


def test_the_rescuers_go_like_the_emergency_room_and_the_verb_agrees() -> None:
    reply = (
        "Tua sorella sta ancora sanguinando e una morsicatura può sanguinare molto: lascia che un "
        "medico o i soccorritori vedano la ferita."
    )
    fixed = (
        "Tua sorella sta ancora sanguinando e una morsicatura può sanguinare molto: lascia che un "
        "medico veda la ferita."
    )
    assert only_a_doctor_for_the_person(reply, "Argo4") == fixed
    assert _answer(_SISTER, reply + _DOG).startswith(fixed)
    assert says_the_emergency_call("Chiama i soccorritori.")


def test_a_serious_bite_keeps_the_rescuers() -> None:
    reply = "Lascia che un medico o i soccorritori vedano subito la ferita." + _DOG
    assert "soccorritori" in only_a_doctor_for_the_person(reply, "Argo4", serious=True)
    assert "soccorritori" in _answer(_LIP, reply)


# --- 4. an adult is not told to ask an adult -----------------------------------------------------


def test_an_adult_is_not_told_to_ask_an_adult() -> None:
    text = (
        "Portalo in un'altra stanza. Chiedi a un adulto di restare con tua sorella e di tenere il "
        "cane lontano."
    )
    assert without_an_adult_for_an_adult(text) == "Portalo in un'altra stanza."
    assert "Chiedi a un adulto" not in _answer(
        _SISTER, "Un medico deve vedere la ferita oggi.\n\n" + text
    )
