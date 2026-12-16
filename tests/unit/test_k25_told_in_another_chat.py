"""K25, collaudo round 2 (6/12/2026 22:36, Luca, ferret Zorro): the owner had written about
seizures in chat eb75db95 an hour before; in a new chat the first reply recalled them, the second
and third said «tu non le hai descritte, non devi cercarle». What the owner wrote about the pet in
its other recent chats counts as told on every turn (not only for the first reply), refused
messages left out; and the chat never tells the owner they did not describe something."""

from __future__ import annotations

from datetime import UTC, datetime, timedelta

from llm_fakes import RecordingLLMClient

from packages.core.application.services.chat_orchestrator import (
    ChatOrchestrator,
    ChatOrchestratorInput,
    ChatOrchestratorResult,
)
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

SEIZURES = "Zorro adesso ha le convulsioni, cosa faccio?"
FIRST_REPLY = (
    "Porta Zorro dal veterinario adesso: le convulsioni sono un segnale urgente, e ha già perso "
    "quasi il 23% del peso."
)
HISTORY = [
    ChatMessage(role="user", content="Il peso è sceso da 1,3 a 1,1 kg. Cosa può essere?"),
    ChatMessage(role="assistant", content=FIRST_REPLY),
]


def _ask(
    reply: str, owner_elsewhere: list[str]
) -> tuple[ChatOrchestratorResult, RecordingLLMClient]:
    llm = RecordingLLMClient(reply)
    result = ChatOrchestrator(
        llm, InMemoryEvidenceRetriever(), NoopPiiAnonymizer(), answer_v2=True
    ).answer(
        ChatOrchestratorInput(
            user_message="Che differenza c'è tra un insulinoma e un surrene nel furetto?",
            species="Piccoli mammiferi",
            breed="Furetto",
            pet_name="Zorro",
            conversation_history=HISTORY,
            other_chats_owner_words=owner_elsewhere,
        )
    )
    return result, llm


def test_seizures_written_in_another_chat_are_not_listed_as_never_told() -> None:
    _result, llm = _ask("Sono due malattie diverse.", [SEIZURES])
    assert "(seizure)" not in llm.requests_for("answer")[-1].user_prompt


def test_without_them_the_line_lists_the_sign_but_never_says_not_described() -> None:
    _result, llm = _ask("Sono due malattie diverse.", [])
    prompt = llm.requests_for("answer")[-1].user_prompt
    assert "(seizure)" in prompt
    assert "Never tell the owner that they did not write or describe something" in prompt


def test_a_reply_that_names_the_seizures_told_elsewhere_is_not_rewritten() -> None:
    reply = (
        "Zorro ha le convulsioni: portalo dal veterinario adesso. Insulinoma e surrene sono "
        "due problemi diversi del furetto, e solo gli esami li distinguono."
    )
    result, llm = _ask(reply, [SEIZURES])

    assert not llm.requests_for("symptom_fix")
    assert "Zorro ha le convulsioni" in result.answer


# --- the service passes them on every turn, refused messages left out --------------------------


class _Capture:
    def __init__(self) -> None:
        self.inputs: list[ChatOrchestratorInput] = []

    def answer(self, data: ChatOrchestratorInput) -> ChatOrchestratorResult:
        self.inputs.append(data)
        return ChatOrchestratorResult(
            answer="ok", mode="natural", confidence="medium", ai_generated=True,
            provider="fake", model="fake",
        )  # fmt: skip


def test_the_second_turn_of_a_new_chat_still_knows_what_was_written_elsewhere() -> None:
    start = datetime.now(UTC) - timedelta(hours=1)
    repo = InMemoryConversationRepository()
    repo.save(
        Conversation(
            owner_id="o1",
            pet_id="p1",
            title="x",
            messages=[
                ChatMessage(role="user", content=SEIZURES, created_at=start),
                ChatMessage(role="assistant", content="Vai ora.", created_at=start),
                ChatMessage(
                    role="user",
                    content="Non mangia da stamattina.",
                    created_at=start + timedelta(minutes=5),
                    refused_by_limit=True,
                ),
                ChatMessage(
                    role="assistant",
                    content="Hai usato le domande di oggi.",
                    created_at=start + timedelta(minutes=5),
                ),
            ],
        )
    )
    pets = InMemoryPetProfileRepository()
    pets.save(PetProfile(id="p1", owner_id="o1", name="Zorro", species="Piccoli mammiferi"))
    capture = _Capture()
    service = SendChatMessageService(repo, capture, pets, recent_other_chats=True)  # type: ignore[arg-type]

    first = service.execute(
        SendChatMessageInput(owner_id="o1", pet_id="p1", user_message="Il peso è sceso.")
    )
    service.execute(
        SendChatMessageInput(
            owner_id="o1",
            pet_id="p1",
            conversation_id=first.conversation.id,
            user_message="Quante ore dorme un furetto?",
        )
    )

    second = capture.inputs[-1]
    assert second.recent_other_chats == []  # the reminder lines stay for the first reply only
    assert SEIZURES in second.other_chats_owner_words
    assert all("stamattina" not in words for words in second.other_chats_owner_words)
