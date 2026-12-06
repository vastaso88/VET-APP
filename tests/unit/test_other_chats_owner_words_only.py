"""Collaudo round 2, after giro 2c (Toby 23:22, Biscuit 23:16): a message refused by the limit,
correctly left out, still came back in new chats. A chat opened before the fix had repeated it in
its replies («Toby ha le gengive bianche e non si alza più»), and the other chats' lines carried
the assistant's replies too. From the other chats only the owner's own words travel now."""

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
from packages.core.domain.conversation.models import ChatMessage, Conversation
from packages.core.domain.pet_profile.models import PetProfile
from packages.core.domain.safety.harmful_requests import CHAT_LIMIT_TEXTS
from packages.infrastructure.persistence.in_memory_repositories import (
    InMemoryConversationRepository,
    InMemoryPetProfileRepository,
)


class _Capture:
    def __init__(self) -> None:
        self.inputs: list[ChatOrchestratorInput] = []

    def answer(self, data: ChatOrchestratorInput) -> ChatOrchestratorResult:
        self.inputs.append(data)
        return ChatOrchestratorResult(
            answer="ok", mode="natural", confidence="medium", ai_generated=True,
            provider="fake", model="fake",
        )  # fmt: skip


def test_a_reply_that_repeated_a_refused_message_never_reaches_a_new_chat() -> None:
    start = datetime.now(UTC) - timedelta(hours=1)
    repo = InMemoryConversationRepository()
    # the chat where the message was refused (22:18)
    repo.save(
        Conversation(
            owner_id="o1",
            pet_id="p1",
            title="a",
            messages=[
                ChatMessage(role="user", content="Quanto deve camminare?", created_at=start),
                ChatMessage(role="assistant", content="Un'ora al giorno.", created_at=start),
                ChatMessage(
                    role="user",
                    content="Adesso Toby ha anche le gengive bianche e non si alza più.",
                    created_at=start,
                ),
                ChatMessage(
                    role="assistant",
                    content=CHAT_LIMIT_TEXTS["it"].format(limit=15, wait="42 minuti"),
                    created_at=start,
                ),
            ],
        )
    )
    # a chat opened before the fix: its replies repeated the refused message
    repo.save(
        Conversation(
            owner_id="o1",
            pet_id="p1",
            title="b",
            messages=[
                ChatMessage(
                    role="user",
                    content="Che giochi di fiuto posso proporre?",
                    created_at=start + timedelta(minutes=1),
                ),
                ChatMessage(
                    role="assistant",
                    content="Toby ha le gengive bianche e non si alza più: portalo adesso.",
                    created_at=start + timedelta(minutes=1),
                ),
            ],
        )
    )
    pets = InMemoryPetProfileRepository()
    pets.save(PetProfile(id="p1", owner_id="o1", name="Toby", species="Cane"))
    capture = _Capture()

    SendChatMessageService(repo, capture, pets, recent_other_chats=True).execute(  # type: ignore[arg-type]
        SendChatMessageInput(owner_id="o1", pet_id="p1", user_message="Ogni quanto lo spazzolo?")
    )

    data = capture.inputs[-1]
    seen = " ".join(m.content for m in data.recent_other_chats)
    assert "gengive" not in seen
    assert all(m.role == "user" for m in data.recent_other_chats)
    assert "Che giochi di fiuto posso proporre?" in seen
    assert all("gengive" not in words for words in data.other_chats_owner_words)
