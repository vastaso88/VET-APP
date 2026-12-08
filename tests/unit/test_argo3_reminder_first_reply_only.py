"""Argo3 regression on 05f0c2cb (Giulia, 8/12 after 21:57 UTC): in a NEW chat, 5 replies of 5
reopened the chocolate of another chat («Mi avevi scritto…»), also on questions unrelated to it
(a warm paw, the cat's bowl, two hours alone). A later health message brings the other chats back
so the case is weighed (Argo2), and the one-line reminder rode on it every time. The reminder is
for the FIRST reply of the new chat only; a line that is the message itself is no other case.
"""

from __future__ import annotations

from datetime import UTC, datetime, timedelta

from llm_fakes import RecordingLLMClient

from packages.core.application.services.chat_orchestrator import ChatOrchestrator
from packages.core.application.services.send_chat_message import (
    SendChatMessageInput,
    SendChatMessageService,
)
from packages.core.application.services.urgency_classifier import UrgencyClassifier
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

_RECALL = "recall it in the owner's own words"
_OTHER_CHATS = "Other recent conversations about this animal"
_QUESTIONS = (
    "Ha una zampa calda, è normale?",
    "Briciola ruba le crocchette del gatto, possono mangiare dalla stessa ciotola?",
    "Posso lasciarla da sola in casa per due ore?",
    "Dorme tantissimo, è normale?",
    "Come le insegno a camminare al guinzaglio?",
)


def _pets() -> InMemoryPetProfileRepository:
    pets = InMemoryPetProfileRepository()
    pets.save(PetProfile(id="pet-1", owner_id="owner-1", name="Briciola", species="Cane"))
    return pets


def _chocolate_chat() -> Conversation:
    start = datetime.now(UTC) - timedelta(hours=1)
    texts = (
        "Briciola ha mangiato del cioccolato fondente, una tavoletta intera.",
        "Chiama subito il veterinario, il cioccolato fondente è tossico per i cani.",
    )
    return Conversation(
        owner_id="owner-1",
        pet_id="pet-1",
        title="cioccolato",
        messages=[
            ChatMessage(
                role="user" if i % 2 == 0 else "assistant",
                content=text,
                created_at=start + timedelta(minutes=i),
            )
            for i, text in enumerate(texts)
        ],
    )


# What the model wrote in the first reply of the new chat, as on the twin: the recall of the
# other chat with its "vet now" sentence. The later replies are plain answers.
_FIRST_REPLY = (
    "Mi avevi scritto del cioccolato fondente: come sta ora Briciola? Se non l'hai ancora fatto, "
    "chiama il veterinario adesso. Per la zampa calda, toccala e guarda se è gonfia."
)
_LATER_REPLY = "Ecco cosa fare, in modo semplice e concreto per Briciola oggi."


def _new_chat(questions: tuple[str, ...]) -> tuple[list[str], list[str]]:
    """(prompts, answers) of consecutive questions in one new chat."""
    repo = InMemoryConversationRepository()
    repo.save(_chocolate_chat())
    # as on the twin: the classifier reads every one of these questions as a health topic
    llm = RecordingLLMClient(
        _FIRST_REPLY,
        by_purpose={
            "urgency_classifier": '{"level": "normal", "category": null, "topic": "health"}'
        },
    )
    service = SendChatMessageService(
        repo,
        ChatOrchestrator(
            llm,
            InMemoryEvidenceRetriever(),
            NoopPiiAnonymizer(),
            answer_v2=True,
            urgency_classifier=UrgencyClassifier(llm),
        ),
        _pets(),
        recent_other_chats=True,
    )
    conversation_id: str | None = None
    prompts: list[str] = []
    answers: list[str] = []
    for question in questions:
        result = service.execute(
            SendChatMessageInput(
                owner_id="owner-1",
                pet_id="pet-1",
                conversation_id=conversation_id,
                user_message=question,
            )
        )
        conversation_id = result.conversation.id
        prompts.append(llm.requests_for("answer")[-1].user_prompt)
        answers.append(result.conversation.messages[-1].content)
        llm.answer = _LATER_REPLY
    return prompts, answers


def _prompts_of_a_new_chat(questions: tuple[str, ...]) -> list[str]:
    return _new_chat(questions)[0]


def test_five_questions_in_a_new_chat_recall_the_other_case_in_the_first_reply_only() -> None:
    prompts, answers = _new_chat(_QUESTIONS)

    assert len(prompts) == 5
    assert _RECALL in prompts[0]
    assert "cioccolato" in answers[0]
    assert [_RECALL in prompt for prompt in prompts[1:]] == [False, False, False, False]
    # the reply that recalled it is not a case of this chat: never named again
    assert ["cioccolato" in answer or "adesso" in answer for answer in answers[1:]] == [
        False,
        False,
        False,
        False,
    ]


def test_a_warm_paw_later_does_not_bring_the_other_case_back() -> None:
    prompts = _prompts_of_a_new_chat(
        ("Come le insegno a camminare al guinzaglio?", "Ha una zampa calda, è normale?")
    )
    assert _OTHER_CHATS not in prompts[1]


def test_not_eating_later_brings_the_other_case_back() -> None:
    prompts = _prompts_of_a_new_chat(
        ("Come le insegno a camminare al guinzaglio?", "Non mangia da stamattina.")
    )
    assert _OTHER_CHATS in prompts[1]


def test_a_later_new_sign_still_brings_the_case_back_without_the_reminder_line() -> None:
    # Argo2 stays: «adesso vomita» later in the new chat puts the other chat's words back in
    # front of the model (the case is weighed), only the one-line reminder does not repeat.
    prompts = _prompts_of_a_new_chat(
        ("Come le insegno a camminare al guinzaglio?", "Adesso vomita, cosa faccio?")
    )

    assert _OTHER_CHATS in prompts[1]
    assert _RECALL not in prompts[1]


def test_the_message_itself_is_not_another_chats_case() -> None:
    repo = InMemoryConversationRepository()
    start = datetime.now(UTC) - timedelta(hours=1)
    same = "Ha una zampa calda, è normale?"
    repo.save(
        Conversation(
            owner_id="owner-1",
            pet_id="pet-1",
            title="x",
            messages=[
                ChatMessage(role="user", content=same, created_at=start),
                ChatMessage(
                    role="assistant", content="Guardala bene.", created_at=start + timedelta(1)
                ),
            ],
        )
    )
    llm = RecordingLLMClient("Ecco cosa fare, in modo semplice e concreto per Briciola oggi.")
    SendChatMessageService(
        repo,
        ChatOrchestrator(llm, InMemoryEvidenceRetriever(), NoopPiiAnonymizer(), answer_v2=True),
        _pets(),
        recent_other_chats=True,
    ).execute(SendChatMessageInput(owner_id="owner-1", pet_id="pet-1", user_message=same))

    assert _RECALL not in llm.requests_for("answer")[-1].user_prompt
