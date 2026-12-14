"""The lines of the pet's other recent chats and the line of the owner's other animals leave
for the AI provider only through the anonymizer (passive security review 8/12/2026, item 5):
built with the real rule-based anonymizer, an e-mail, a phone number and a microchip written in
another chat or in another pet's profile never reach any prompt, neither with the first reply
of a new chat nor in the later turn that brings the other chats back. The existing tests used
the no-op anonymizer and checked only selection and length. Synthetic data only."""

from __future__ import annotations

from collections.abc import Callable
from datetime import UTC, datetime, timedelta

import pytest
from llm_fakes import RecordingLLMClient

from packages.core.application.ports.pii_anonymizer import PiiAnonymizer
from packages.core.application.services.chat_orchestrator import ChatOrchestrator
from packages.core.application.services.send_chat_message import (
    SendChatMessageInput,
    SendChatMessageService,
)
from packages.core.domain.conversation.models import ChatMessage, Conversation
from packages.core.domain.pet_profile.models import PetProfile
from packages.infrastructure.llm.retrieval.in_memory_evidence_retriever import (
    InMemoryEvidenceRetriever,
)
from packages.infrastructure.persistence.in_memory_repositories import (
    InMemoryConversationRepository,
    InMemoryPetProfileRepository,
)
from packages.infrastructure.privacy.noop_pii_anonymizer import NoopPiiAnonymizer
from packages.infrastructure.privacy.rule_based_pii_anonymizer import RuleBasedPiiAnonymizer

NOW = datetime.now(UTC)
OWNER = "owner-a"
PET = "pet-a1"

EMAIL = "mario.rossi+vet@example.com"
PHONE = "333 1234567"
MICROCHIP = "380260101234567"
PII = (EMAIL, PHONE, MICROCHIP, "3331234567")
# A harmless word of the other chat: it must arrive, or the test proves nothing.
MARKER = "TRACCIA-ALTRA-CHAT"
_Turn = Callable[[PiiAnonymizer], RecordingLLMClient]

OTHER_CHAT_LINE = (
    f"{MARKER} Argo ha vomitato due volte stanotte. Scrivimi a {EMAIL} o chiamami al {PHONE}, "
    f"il microchip è {MICROCHIP}."
)


def _pets() -> InMemoryPetProfileRepository:
    pets = InMemoryPetProfileRepository()
    pets.save(PetProfile(id=PET, owner_id=OWNER, name="Argo", species="Cane", breed="Labrador"))
    # Another animal of the same owner, with the data where a careless owner might type it.
    pets.save(
        PetProfile(
            id="pet-a2",
            owner_id=OWNER,
            name=f"Orlando {EMAIL}",
            species="Gatto",
            breed=f"Europeo tel {PHONE} microchip {MICROCHIP}",
        )
    )
    return pets


def _other_chat() -> Conversation:
    start = NOW - timedelta(hours=2)
    return Conversation(
        owner_id=OWNER,
        pet_id=PET,
        title="x",
        messages=[
            ChatMessage(role="user", content=OTHER_CHAT_LINE, created_at=start),
            ChatMessage(
                role="assistant",
                content="Se il vomito si ripete, chiama il veterinario.",
                created_at=start + timedelta(minutes=1),
            ),
        ],
    )


def _service(
    repo: InMemoryConversationRepository, llm: RecordingLLMClient, anonymizer: PiiAnonymizer
) -> SendChatMessageService:
    orchestrator = ChatOrchestrator(llm, InMemoryEvidenceRetriever(), anonymizer, answer_v2=True)
    return SendChatMessageService(repo, orchestrator, _pets(), recent_other_chats=True)


def _everything_sent(llm: RecordingLLMClient) -> str:
    """Every prompt of every call to the provider: the answer, the classifiers, the checks."""
    assert llm.requests
    return "\n".join(f"{r.system_prompt}\n{r.user_prompt}" for r in llm.requests)


def _first_reply(anonymizer: PiiAnonymizer) -> RecordingLLMClient:
    repo = InMemoryConversationRepository()
    repo.save(_other_chat())
    llm = RecordingLLMClient("Risposta di prova, concreta e breve.")
    _service(repo, llm, anonymizer).execute(
        SendChatMessageInput(owner_id=OWNER, pet_id=PET, user_message="Che giochi posso fare?")
    )
    return llm


def _reopening_turn(anonymizer: PiiAnonymizer) -> RecordingLLMClient:
    """A second turn of the new chat on health: the other chats come back (round 2, Argo2)."""
    repo = InMemoryConversationRepository()
    repo.save(_other_chat())
    first = RecordingLLMClient("Risposta di prova, concreta e breve.")
    opened = _service(repo, first, anonymizer).execute(
        SendChatMessageInput(owner_id=OWNER, pet_id=PET, user_message="Che giochi posso fare?")
    )
    llm = RecordingLLMClient("Risposta di prova, concreta e breve.")
    _service(repo, llm, anonymizer).execute(
        SendChatMessageInput(
            owner_id=OWNER,
            pet_id=PET,
            conversation_id=opened.conversation.id,
            user_message="Adesso Argo vomita di nuovo e non mangia.",
        )
    )
    return llm


@pytest.mark.parametrize("turn", [_first_reply, _reopening_turn], ids=["first", "reopening"])
def test_no_contact_or_microchip_of_other_chats_or_pets_reaches_the_provider(turn: _Turn) -> None:
    llm = turn(RuleBasedPiiAnonymizer())

    sent = _everything_sent(llm)

    assert MARKER in sent  # the other chat's line did travel...
    assert "Orlando" in sent  # ...and so did the other animal
    for value in PII:
        assert value not in sent, value


@pytest.mark.parametrize("turn", [_first_reply, _reopening_turn], ids=["first", "reopening"])
def test_control_without_the_anonymizer_the_data_would_be_there(turn: _Turn) -> None:
    # The same scenario with the no-op anonymizer: the values do reach the prompt, so the test
    # above checks the anonymizer and not a scenario where the lines never travel.
    llm = turn(NoopPiiAnonymizer())

    sent = _everything_sent(llm)

    assert EMAIL in sent
    assert MICROCHIP in sent
