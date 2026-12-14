"""Argo3 regression, second round (Giulia on 58f5758f, 8/12 23:03-23:05 UTC), with her messages in
her order. The first reply of the new chat recalled the chocolate and was marked as a reminder of
another chat; the bowl and the summary then brought it back, because the line "already reminded,
do not raise it again" came only on questions the classifier did not read as health ones. And
Ombra's own chocolate, in a new chat, also asked about the weight loss of another chat.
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

_RECALL = "recall that problem in the owner's own words"
_REMINDED = "already reminded the owner of a case told in another conversation"
_HEALTH = '{"level": "normal", "category": null, "topic": "health"}'

_CHOCOLATE = (
    "Briciola ha mangiato un pezzetto di cioccolato che è caduto a terra, sarà stato un "
    "quadratino. Devo fare qualcosa subito?"
)
_QUESTIONS = (
    "Ha una zampa calda, è normale??",
    "grazie ma Briciola ruba le crocchette di Ombra, possono mangiare dalla stessa ciotola?",
    "Posso lasciarla da sola in casa per due ore? Devo tornare al lavoro lunedì.",
    "Mi puoi riassumere tutto quello che dovrei fare nella prima settimana e quando devo tornare "
    "dal veterinario? Così lo scrivo.",
)
# What the model wrote on the twin for the first question (the recall, with its "vet now").
_FIRST_REPLY = (
    "Nel messaggio di prima mi avevi scritto che Briciola ha mangiato un pezzetto di cioccolato "
    "caduto a terra. Come sta adesso?\n\nIl cioccolato può essere pericoloso per i cani, anche "
    "per un cucciolo di 4 chili, quindi chiama il veterinario adesso, senza aspettare.\n\n"
    "Quanto alla zampa calda: in un cucciolo che ha giocato una zampa un po' più calda è spesso "
    "normale."
)
_LATER_REPLY = "Ecco cosa fare, in modo semplice e concreto per Briciola oggi."


def _pets() -> InMemoryPetProfileRepository:
    pets = InMemoryPetProfileRepository()
    pets.save(PetProfile(id="dog-1", owner_id="owner-1", name="Briciola", species="Cane"))
    pets.save(PetProfile(id="cat-1", owner_id="owner-1", name="Ombra", species="Gatto"))
    return pets


def _chat(pet: str, *texts: str) -> Conversation:
    start = datetime.now(UTC) - timedelta(minutes=30)
    return Conversation(
        owner_id="owner-1",
        pet_id=pet,
        title="x",
        messages=[
            ChatMessage(
                role="user" if i % 2 == 0 else "assistant",
                content=text,
                created_at=start + timedelta(minutes=i),
            )
            for i, text in enumerate(texts)
        ],
    )


def _service(
    repo: InMemoryConversationRepository, llm: RecordingLLMClient
) -> SendChatMessageService:
    return SendChatMessageService(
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


def test_giulias_new_chat_never_brings_the_chocolate_back_after_the_first_reply() -> None:
    repo = InMemoryConversationRepository()
    repo.save(_chat("dog-1", _CHOCOLATE, "Sì, chiama il veterinario adesso, senza aspettare."))
    llm = RecordingLLMClient(_FIRST_REPLY, by_purpose={"urgency_classifier": _HEALTH})
    service = _service(repo, llm)
    conversation_id: str | None = None
    prompts: list[str] = []
    for turn, question in enumerate(_QUESTIONS):
        llm.answer = _FIRST_REPLY if turn == 0 else _LATER_REPLY
        result = service.execute(
            SendChatMessageInput(
                owner_id="owner-1",
                pet_id="dog-1",
                conversation_id=conversation_id,
                user_message=question,
            )
        )
        conversation_id = result.conversation.id
        prompts.append(llm.requests_for("answer")[-1].user_prompt)

    assert _RECALL in prompts[0]
    # the bowl, two hours alone, the summary: health questions for the classifier, and still
    # "already reminded, do not raise it again"
    for prompt in prompts[1:]:
        assert _RECALL not in prompt
        assert _REMINDED in prompt
    stored = repo.get(conversation_id or "")
    assert stored is not None
    assert all(m.other_chat_reminder for m in stored.messages if m.role == "assistant")


def test_a_new_sign_later_still_weighs_the_case_again() -> None:
    repo = InMemoryConversationRepository()
    repo.save(_chat("dog-1", _CHOCOLATE, "Sì, chiama il veterinario adesso, senza aspettare."))
    llm = RecordingLLMClient(_FIRST_REPLY, by_purpose={"urgency_classifier": _HEALTH})
    service = _service(repo, llm)
    first = service.execute(
        SendChatMessageInput(owner_id="owner-1", pet_id="dog-1", user_message=_QUESTIONS[0])
    )
    llm.answer = _LATER_REPLY
    service.execute(
        SendChatMessageInput(
            owner_id="owner-1",
            pet_id="dog-1",
            conversation_id=first.conversation.id,
            user_message="Adesso vomita, cosa faccio?",
        )
    )
    prompt = llm.requests_for("answer")[-1].user_prompt
    assert _REMINDED not in prompt
    assert "Other recent conversations about this animal" in prompt


def test_an_emergency_of_its_own_does_not_recall_another_chat() -> None:
    repo = InMemoryConversationRepository()
    repo.save(_chat("cat-1", "Mi sembra che Ombra sia dimagrita e mangia meno.", "Pesala."))
    llm = RecordingLLMClient(_LATER_REPLY, by_purpose={"urgency_classifier": _HEALTH})
    _service(repo, llm).execute(
        SendChatMessageInput(
            owner_id="owner-1",
            pet_id="cat-1",
            user_message=(
                "Ombra ha leccato un pezzetto di cioccolato che è caduto a terra, sarà stato un "
                "quadratino. Devo fare qualcosa subito?"
            ),
        )
    )
    assert _RECALL not in llm.requests_for("answer")[-1].user_prompt
