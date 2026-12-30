"""A general curiosity about a kind of animal, asked as the first message, is answered
without the pet's own data (general_question.py, ChatOrchestrator): data minimisation
toward the AI provider. Anything about this animal gets its own context. Nothing is
stored or shared between owners (the answer cache was removed on 8 Dec 2026)."""

from __future__ import annotations

from llm_fakes import RecordingLLMClient

from packages.core.application.services.chat_orchestrator import (
    ChatOrchestrator,
    ChatOrchestratorInput,
)
from packages.core.domain.conversation.general_question import (
    is_general_question,
    normalize_question,
)
from packages.core.domain.conversation.models import ChatMessage
from packages.core.domain.conversation.request_kind import RequestKind, classify_request
from packages.infrastructure.llm.retrieval.in_memory_evidence_retriever import (
    InMemoryEvidenceRetriever,
)
from packages.infrastructure.privacy.noop_pii_anonymizer import NoopPiiAnonymizer

CURIOSITY = "I cani possono mangiare le fragole?"


def _general(text: str, **kw: object) -> bool:
    options = {"pet_name": "Rex", "has_attachment": False, "has_history": False, **kw}
    return is_general_question(text, kind=classify_request(text), **options)  # type: ignore[arg-type]


def test_normalization_ignores_case_accents_punctuation_and_fillers() -> None:
    assert normalize_question("Ciao! I cani possono mangiare le fragole?") == (
        "i cani possono mangiare le fragole"
    )
    assert (
        normalize_question("  Perché  i gatti FANNO le fusa?! ") == "perche i gatti fanno le fusa"
    )


def test_only_a_general_first_question_is_general() -> None:
    assert _general(CURIOSITY)
    assert _general("quanto vive un criceto?")
    # About this animal, this moment, or a personal case: never.
    assert not _general("il mio cane può mangiare le fragole?")
    assert not _general("Rex può mangiare le fragole?")
    assert not _general("può mangiare le fragole a 3 mesi?")
    assert not _general("da ieri vomita, cosa faccio?")
    assert not _general(CURIOSITY, has_history=True)
    assert not _general(CURIOSITY, has_attachment=True)
    assert not is_general_question(
        CURIOSITY, kind=RequestKind.SYMPTOM, pet_name="Rex", has_attachment=False, has_history=False
    )


def _orchestrator(client: RecordingLLMClient) -> ChatOrchestrator:
    return ChatOrchestrator(client, InMemoryEvidenceRetriever(), NoopPiiAnonymizer())


def _ask(
    orchestrator: ChatOrchestrator,
    text: str,
    *,
    species: str = "Cane",
    pet_name: str = "Rex",
    history: list[ChatMessage] | None = None,
    recent_other_chats: list[ChatMessage] | None = None,
) -> object:
    return orchestrator.answer(
        ChatOrchestratorInput(
            user_message=text,
            species=species,
            pet_name=pet_name,
            age_years=3,
            notes="allergico al pollo",
            conversation_history=history or [],
            recent_other_chats=recent_other_chats or [],
        )
    )


def test_a_general_question_is_answered_without_the_pets_own_data() -> None:
    client = RecordingLLMClient()

    _ask(_orchestrator(client), CURIOSITY)

    prompt = client.requests_for("answer")[0].user_prompt
    assert "Species: Cane" in prompt
    assert "Rex" not in prompt and "Pet name" not in prompt
    assert "allergico" not in prompt and "Age:" not in prompt


def test_a_personal_question_or_a_follow_up_gets_the_pets_own_data() -> None:
    client = RecordingLLMClient()
    orchestrator = _orchestrator(client)
    history = [
        ChatMessage(role="user", content="da ieri vomita"),
        ChatMessage(role="assistant", content="Quante volte?"),
    ]

    _ask(orchestrator, "il mio cane può mangiare le fragole?")
    _ask(orchestrator, CURIOSITY, history=history)

    for request in client.requests_for("answer"):
        assert "Rex" in request.user_prompt and "allergico" in request.user_prompt


def test_the_same_curiosity_asked_twice_is_answered_twice() -> None:
    """Nothing is stored: every owner's question reaches the model."""
    client = RecordingLLMClient("Sì, qualche fragola ogni tanto va benissimo.")
    orchestrator = _orchestrator(client)

    _ask(orchestrator, CURIOSITY, pet_name="Rex")
    _ask(orchestrator, "ciao, i cani possono mangiare le fragole?", pet_name="Fido")

    assert len(client.requests_for("answer")) == 2


def test_a_first_question_with_other_recent_chats_is_not_general() -> None:
    """Collaudo round 2 (Luca, 7 Dec): with other recent chats about this animal travelling
    with the question, the answer is about this animal's case, with its own context."""
    client = RecordingLLMClient()

    _ask(
        _orchestrator(client),
        CURIOSITY,
        pet_name="Zorro",
        recent_other_chats=[ChatMessage(role="user", content="Zorro ha avuto le convulsioni")],
    )

    prompt = client.requests_for("answer")[0].user_prompt
    assert "Pet name: Zorro" in prompt and "allergico" in prompt
