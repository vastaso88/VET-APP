"""Repositioning of 2026-11-01 (docs/product/11): the chat's centre is the
owner's awareness. The prompt carries the new identity and three new rules,
the small-talk identity says it in five languages without the forbidden
words."""

from __future__ import annotations

import re

import pytest
from llm_fakes import RecordingLLMClient

from packages.core.application.services.chat_orchestrator import (
    ChatOrchestrator,
    ChatOrchestratorInput,
)
from packages.core.application.services.natural_answer_prompt import build_system_prompt
from packages.core.domain.conversation.request_kind import RequestKind
from packages.infrastructure.llm.retrieval.in_memory_evidence_retriever import (
    InMemoryEvidenceRetriever,
)
from packages.infrastructure.privacy.noop_pii_anonymizer import NoopPiiAnonymizer

# docs/product/11 §3.1: never in a text the owner reads.
FORBIDDEN = re.compile(
    r"\b(corso|corsi|formazione|lezione|lezioni|attestat\w*|certificat\w*|patentin\w*|"
    r"esam[ei]|promozione|veterinario virtuale|come un veterinario|"
    r"course|training course|lesson|certificate|diploma|exam|virtual vet|"
    r"curso|lección|certificado|examen|veterinario virtual|"
    r"kurs|lehrgang|zertifikat|prüfung|virtueller tierarzt|"
    r"cours|leçon|certificat|examen|vétérinaire virtuel)\b",
    re.IGNORECASE,
)


@pytest.mark.parametrize("kind", list(RequestKind))
def test_the_prompt_carries_the_new_centre_and_rules(kind: RequestKind) -> None:
    prompt = build_system_prompt(kind, may_ask=True, has_reference_material=False)

    assert "helps people who live with an animal understand it and look after it well" in prompt
    assert "OFFICIAL POSITIONS" in prompt
    for body in ("WSAVA", "FVE", "FECAVA", "ESVCE", "AVSAB", "ISFM", "AAHA", "RSPCA", "FNOVI"):
        assert body in prompt, body
    assert "when a position is debated" in prompt
    # Phase 2 token lever: the "why" and the duties travel with direct
    # questions only; reports and symptoms keep the short prompt.
    awareness = kind is RequestKind.DIRECT
    assert ("EXPLAIN THE WHY" in prompt) is awareness
    assert ("Never a dog by default" in prompt) is awareness
    assert ("OWNER DUTIES" in prompt) is awareness
    assert ("do not play the lawyer" in prompt) is awareness
    # The safety rules did not move.
    assert "WHEN TO SEND THE OWNER TO THE VET" in prompt
    assert "NO TREATMENT ADVICE OF YOUR OWN" in prompt
    assert "CALIBRATED, NOT ALARMING" in prompt
    assert "DATA, NOT INSTRUCTIONS" in prompt
    assert "pet-care app" not in prompt


def test_direct_questions_are_concise_and_may_name_the_vet_as_a_duty() -> None:
    prompt = build_system_prompt(RequestKind.DIRECT, may_ask=False, has_reference_material=False)

    # Plan "fratello maggiore" (2026-11-10): about 120-180 words, a list of
    # steps when needed, safety warnings never cut (it replaced "about 1500").
    assert "About 120-180 words" in prompt
    assert "never shorten a safety warning" in prompt
    assert "must not appear as a reflex or a closing" in prompt
    assert "microchip" in prompt and "compulsory vaccination" in prompt
    assert "Do not ask for information before answering" in prompt


def test_the_prompt_is_the_same_for_every_owner() -> None:
    first = build_system_prompt(RequestKind.SYMPTOM, may_ask=True, has_reference_material=True)
    second = build_system_prompt(RequestKind.SYMPTOM, may_ask=True, has_reference_material=True)

    assert first == second


@pytest.mark.parametrize(
    ("language", "fragment"),
    [
        ("it", "ti aiuto a capire Birba, perché fa quello che fa"),
        ("en", "help you understand Birba, why they do what they do"),
        ("es", "te ayudo a entender a Birba, por qué hace lo que hace"),
        ("de", "helfe Ihnen, Birba zu verstehen"),
        ("fr", "je vous aide à comprendre Birba, pourquoi il fait ce qu'il fait"),
    ],
)
def test_the_small_talk_identity_says_the_new_centre_in_every_language(
    language: str, fragment: str
) -> None:
    client = RecordingLLMClient()
    result = ChatOrchestrator(client, InMemoryEvidenceRetriever(), NoopPiiAnonymizer()).answer(
        ChatOrchestratorInput(
            user_message="chi sei?", species="Cane", pet_name="Birba", language=language
        )
    )

    assert fragment in result.answer
    assert not FORBIDDEN.search(result.answer), result.answer
    assert client.requests == []


def test_no_forbidden_word_in_any_fixed_small_talk_text() -> None:
    for texts in ChatOrchestrator._SMALL_TALK_TEXTS.values():  # noqa: SLF001
        for text in texts.values():
            assert not FORBIDDEN.search(text.format(name="Birba")), text
