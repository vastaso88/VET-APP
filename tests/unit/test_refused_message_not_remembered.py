"""Collaudo round 2, K15 (6/12/2026): a new chat raised a symptom written only in a message the
daily limit refused. A message refused by a limit is marked by the server and never enters the
memory of the pet's other chats; nor does the refusal that answered it."""

from __future__ import annotations

from datetime import UTC, datetime, timedelta

from packages.core.application.services.chat_orchestrator import (
    ChatOrchestratorInput,
    ChatOrchestratorResult,
)
from packages.core.application.services.send_chat_message import (
    SendChatMessageInput,
    SendChatMessageService,
)
from packages.core.domain.conversation.models import ChatMessage, Conversation, public_message
from packages.core.domain.pet_profile.models import PetProfile
from packages.infrastructure.persistence.in_memory_repositories import (
    InMemoryConversationRepository,
    InMemoryPetProfileRepository,
)

OWNER, PET = "owner-a", "pet-a"
LIMIT_REPLY = "Hai usato tutte le domande di oggi: puoi continuare domani."


class _Orchestrator:
    def __init__(self, mode: str = "natural", answer: str = "ok") -> None:
        self.mode, self.answer_text = mode, answer
        self.inputs: list[ChatOrchestratorInput] = []

    def answer(self, data: ChatOrchestratorInput) -> ChatOrchestratorResult:
        self.inputs.append(data)
        return ChatOrchestratorResult(
            answer=self.answer_text, mode=self.mode, confidence="medium", ai_generated=True,
            provider="fake", model="fake",
        )  # fmt: skip


def _service(
    repo: InMemoryConversationRepository, orchestrator: _Orchestrator
) -> SendChatMessageService:
    pets = InMemoryPetProfileRepository()
    pets.save(PetProfile(id=PET, owner_id=OWNER, name="Fiocco", species="Coniglio"))
    return SendChatMessageService(repo, orchestrator, pets, recent_other_chats=True)  # type: ignore[arg-type]


def _earlier_chat(*, refused: bool) -> Conversation:
    start = datetime.now(UTC) - timedelta(hours=1)
    return Conversation(
        owner_id=OWNER,
        pet_id=PET,
        title="x",
        messages=[
            ChatMessage(role="user", content="Quanto fieno al giorno?", created_at=start),
            ChatMessage(
                role="assistant",
                content="Fieno a volontà.",
                created_at=start + timedelta(minutes=1),
            ),
            ChatMessage(
                role="user",
                content="Ha la pancia gonfia e dura.",
                created_at=start + timedelta(minutes=2),
                refused_by_limit=refused or None,
            ),
            ChatMessage(
                role="assistant", content=LIMIT_REPLY, created_at=start + timedelta(minutes=3)
            ),
        ],
    )


def _other_chats_seen_by_a_new_chat(*, refused: bool) -> str:
    repo = InMemoryConversationRepository()
    repo.save(_earlier_chat(refused=refused))
    orchestrator = _Orchestrator()
    _service(repo, orchestrator).execute(
        SendChatMessageInput(owner_id=OWNER, pet_id=PET, user_message="Che giochi posso dargli?")
    )
    return " ".join(m.content for m in orchestrator.inputs[-1].recent_other_chats)


def test_a_new_chat_never_remembers_a_message_the_limit_refused() -> None:
    seen = _other_chats_seen_by_a_new_chat(refused=True)

    assert "pancia gonfia" not in seen
    assert LIMIT_REPLY not in seen
    assert "Quanto fieno" in seen  # the answered turn is still remembered


def test_an_answered_message_is_still_remembered() -> None:
    assert "pancia gonfia" in _other_chats_seen_by_a_new_chat(refused=False)


def test_the_server_marks_the_refused_message_and_never_shows_the_mark() -> None:
    repo = InMemoryConversationRepository()
    stored = repo.save(_earlier_chat(refused=False))
    service = _service(repo, _Orchestrator(mode="user_limit_reached", answer=LIMIT_REPLY))

    output = service.execute(
        SendChatMessageInput(
            owner_id=OWNER,
            pet_id=PET,
            conversation_id=stored.id,
            user_message="Respira a fatica.",
        )
    )

    owner_message = output.conversation.messages[-2]
    assert owner_message.content == "Respira a fatica."
    assert owner_message.refused_by_limit is True
    assert "refused_by_limit" not in public_message(owner_message)
