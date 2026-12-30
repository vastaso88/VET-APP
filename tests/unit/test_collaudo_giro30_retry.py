"""Retry of collaudo giro 30 (14/12/2026), the Orchestrator's list.

1. The rule on the owner's gender reached the pet («sepárala… castigarla» for Argo4, a male;
   «il ne faut pas punir Argo4: elle ou il a voulu dire…»). The prompt says it is for the owner
   only, the pet keeps its profile's sex or the generic masculine; «elle ou il» and the like
   become the profile's pronoun.
2. The sister without the vet and the report: no approved paragraph exists for it (the giro 25
   net kept the model's own paragraphs), so a rule in the prompt, waiting for a fixed text.
3. The twelve-year-old: «Resta a sedere e tranquillo» loses «e tranquillo».
4. «4. Fate sessioni brevi» in a reply that says «tu» → «Fai».
"""

from __future__ import annotations

import logging

import pytest
from llm_fakes import RecordingLLMClient

from packages.core.application.services.chat_orchestrator import (
    ChatOrchestrator,
    ChatOrchestratorInput,
)
from packages.core.application.services.natural_answer_prompt import (
    _MINOR_AND_NUMBERS_RULE,
    _VOICE,
)
from packages.core.domain.conversation.known_slips import without_known_slips
from packages.core.domain.conversation.owner_gender import (
    with_one_pronoun_for_the_pet,
    without_a_guessed_gender,
)
from packages.infrastructure.llm.retrieval.in_memory_evidence_retriever import (
    InMemoryEvidenceRetriever,
)
from packages.infrastructure.privacy.noop_pii_anonymizer import NoopPiiAnonymizer


def _answer(raw: str, message: str, *, language: str, sex: str | None) -> str:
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
                sex=sex,
                language=language,
                country="FR",
            )
        ).answer
    finally:
        logging.disable(logging.NOTSET)


# --- 1. the pet's gender -------------------------------------------------------------------------


def test_the_prompt_rule_is_for_the_owner_only() -> None:
    assert "for the owner only, words that need no gender" in _VOICE
    assert "the pet keeps its profile's sex, else the generic masculine" in _VOICE


def test_the_french_reply_of_the_twin() -> None:
    reply = (
        "Une morsure est un signal à prendre au sérieux, mais il ne faut pas punir Argo4: elle ou "
        "il a voulu dire qu'il se sentait mal à l'aise. Votre sœur doit faire voir la plaie par "
        "un médecin aujourd'hui."
    )
    answer = _answer(
        reply,
        "Argo4 a mordu ma sœur à la main, ça saigne un peu, que faire ?",
        language="fr",
        sex="maschio",
    )
    assert "elle ou il" not in answer
    assert "il ne faut pas punir Argo4: il a voulu dire" in answer


@pytest.mark.parametrize(
    ("text", "sex", "fixed"),
    [
        ("Elle ou il a peur.", None, "Il a peur."),
        ("Él o ella tiene miedo.", "hembra", "Ella tiene miedo."),
        ("Er oder sie hat Angst.", "maschio", "Er hat Angst."),
        ("Ha paura, lui o lei.", "femmina", "Ha paura, lei."),
        ("He or she is scared.", None, "He is scared."),
        ("Il/elle a peur.", "femmina", "Elle a peur."),
    ],
)
def test_one_pronoun_for_the_pet(text: str, sex: str | None, fixed: str) -> None:
    assert with_one_pronoun_for_the_pet(text, sex) == fixed


# --- 2. the vet and the report -------------------------------------------------------------------


def test_the_prompt_asks_for_the_vet_and_the_report() -> None:
    assert "tell the vet and ask the local veterinary service about reporting it" in (
        _MINOR_AND_NUMBERS_RULE
    )


# --- 3. and 4. -----------------------------------------------------------------------------------


@pytest.mark.parametrize(
    ("text", "fixed"),
    [
        (
            "2. Resta a sedere e tranquillo, senza muoverti molto.",
            "2. Resta a sedere, senza muoverti molto.",
        ),
        ("Resta immobile e calma.", "Resta immobile."),
        ("Resta a sedere e aspetta.", "Resta a sedere e aspetta."),
    ],
)
def test_no_adjective_after_the_wording_with_no_gender(text: str, fixed: str) -> None:
    assert without_a_guessed_gender(text) == fixed


@pytest.mark.parametrize(
    ("text", "fixed"),
    [
        ("4. Fate sessioni brevi di pochi minuti.", "4. Fai sessioni brevi di pochi minuti."),
        ("Fate attenzione ai bambini.", "Fate attenzione ai bambini."),
    ],
)
def test_fate_in_a_list_item(text: str, fixed: str) -> None:
    assert without_known_slips(text, "it") == fixed
