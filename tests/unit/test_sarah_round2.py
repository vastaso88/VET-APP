"""Collaudo round 2, Sarah (6/12/2026, after the deploy), and E040-2:

1. an English chat got a reply all in Italian: the severity check's rewrite came back in Italian and
   no time was left to translate it. A rewrite in another language is not taken (the prudent
   rule instead), and a sentence reused from another chat is never in another language;
2. a message refused by the chat limit before the mark existed (21:38) still opened three replies
   in new chats (22:21): a refusal is also known by its text; the refused message is read neither
   in the same chat nor in the others (Orchestrator's decision);
3. «does he need vitamin C?» lost its «yes, he does», cut with the amount that followed it;
4. E040-2: the fixed reply on the record said nothing of the serious case still open.
"""

from __future__ import annotations

import json
from datetime import UTC, datetime, timedelta

from llm_fakes import RecordingLLMClient

from packages.core.application.services.chat_orchestrator import (
    ChatOrchestrator,
    ChatOrchestratorInput,
    ChatOrchestratorResult,
)
from packages.core.application.services.medical_record_context_retriever import (
    MedicalRecordContextRetriever,
)
from packages.core.application.services.send_chat_message import (
    SendChatMessageInput,
    SendChatMessageService,
    is_limit_refusal,
)
from packages.core.domain.conversation.models import ChatMessage, Conversation
from packages.core.domain.knowledge.dose_in_answer import without_unsourced_supplements
from packages.core.domain.pet_profile.models import PetProfile
from packages.core.domain.safety.harmful_requests import CHAT_LIMIT_TEXTS
from packages.infrastructure.llm.retrieval.in_memory_evidence_retriever import (
    InMemoryEvidenceRetriever,
)
from packages.infrastructure.persistence.in_memory_repositories import (
    InMemoryClinicalEventRepository,
    InMemoryConversationRepository,
    InMemoryPetProfileRepository,
)
from packages.infrastructure.privacy.noop_pii_anonymizer import NoopPiiAnonymizer

EN_CASE = [
    ChatMessage(role="user", content="Biscuit has not eaten since this morning and sits hunched."),
    ChatMessage(
        role="assistant",
        content=(
            "Take Biscuit to the vet now: a guinea pig that stops eating can get worse within "
            "hours. Keep him warm on the way."
        ),
    ),
]
ENGLISH_REPLY = (
    "I would not put them in the same pen. Guinea pigs and rabbits communicate differently, and "
    "a rabbit can hurt a guinea pig by accident. It is usually fine to keep two pens in the same "
    "room, so they can see each other."
)
ITALIAN_REWRITE = (
    "Biscuit non mangia da stamattina e sta seduto ingobbito: chiama il veterinario adesso e "
    "portalo subito, senza aspettare. Per Clover, non metterei i due nello stesso recinto, perché "
    "un coniglio può ferire un porcellino d'India per sbaglio."
)


def _check(serious: bool, delays: bool, rewrite: str = "") -> str:
    return json.dumps({"serious": serious, "delays": delays, "rewrite": rewrite})


def _orchestrator(llm: RecordingLLMClient, **options: object) -> ChatOrchestrator:
    return ChatOrchestrator(
        llm,
        InMemoryEvidenceRetriever(),
        NoopPiiAnonymizer(),
        answer_v2=True,
        **options,  # type: ignore[arg-type]
    )


# --- 1. the language -----------------------------------------------------------------------------


def test_a_rewrite_in_another_language_is_not_taken() -> None:
    llm = RecordingLLMClient(
        ENGLISH_REPLY,
        by_purpose={
            "severity_check": _check(True, True, ITALIAN_REWRITE),
            "language_fix": "no time",
        },
    )
    result = _orchestrator(llm).answer(
        ChatOrchestratorInput(
            user_message="Can he share a pen with my rabbit Clover?",
            species="Cavia",
            pet_name="Biscuit",
            language="en",
            conversation_history=EN_CASE,
        )
    )

    assert "stamattina" not in result.answer
    # E040-2, owner's decision of 9/12: a later reply of the case opened in this chat answers
    # first and reminds the vet at the end, in the reply's language
    assert result.answer.startswith("I would not put them in the same pen")
    assert "Take Biscuit to the vet now" in result.answer.split("\n\n")[-1]


def test_a_sentence_of_another_chat_in_another_language_is_not_reused() -> None:
    italian_case = [
        ChatMessage(role="user", content="Biscuit non mangia da stamattina."),
        ChatMessage(
            role="assistant",
            content=(
                "Biscuit non mangia da stamattina e sta seduto ingobbito: chiama il veterinario "
                "adesso e portalo subito, senza aspettare."
            ),
        ),
    ]
    data = ChatOrchestratorInput(
        user_message="How much water does he drink?",
        species="Cavia",
        pet_name="Biscuit",
        language="en",
        recent_other_chats=italian_case,
    )
    assert ChatOrchestrator._earlier_vet_now_sentence(data) is None


# --- 2. a message refused before the mark existed -----------------------------------------------


def test_a_refusal_is_known_by_its_text_in_every_language() -> None:
    assert is_limit_refusal(
        "In this chat you have used all 15 questions for today: you can continue in another "
        "chat, or here in about 1 hour and 21 minutes."
    )
    assert all(
        is_limit_refusal(text.format(limit=15, wait="42 min")) for text in CHAT_LIMIT_TEXTS.values()
    )
    assert not is_limit_refusal("Guinea pigs should always have fresh water.")


class _Capture:
    def __init__(self) -> None:
        self.inputs: list[ChatOrchestratorInput] = []

    def answer(self, data: ChatOrchestratorInput) -> ChatOrchestratorResult:
        self.inputs.append(data)
        return ChatOrchestratorResult(
            answer="ok", mode="natural", confidence="medium", ai_generated=True,
            provider="fake", model="fake",
        )  # fmt: skip


def _legacy_chat() -> Conversation:
    start = datetime.now(UTC) - timedelta(hours=1)
    return Conversation(
        owner_id="o1",
        pet_id="p1",
        title="x",
        messages=[
            ChatMessage(role="user", content="How much hay?", created_at=start),
            ChatMessage(role="assistant", content="Hay without limits.", created_at=start),
            # refused at 21:38, before the server marked refused messages
            ChatMessage(
                role="user",
                content="He has not eaten since this morning and is sitting hunched.",
                created_at=start + timedelta(minutes=1),
            ),
            ChatMessage(
                role="assistant",
                content=CHAT_LIMIT_TEXTS["en"].format(limit=15, wait="1 hour"),
                created_at=start + timedelta(minutes=1),
            ),
        ],
    )


def _service(repo: InMemoryConversationRepository, capture: _Capture) -> SendChatMessageService:
    pets = InMemoryPetProfileRepository()
    pets.save(PetProfile(id="p1", owner_id="o1", name="Biscuit", species="Cavia"))
    return SendChatMessageService(repo, capture, pets, recent_other_chats=True)  # type: ignore[arg-type]


def test_a_refused_message_saved_before_the_mark_never_reaches_a_new_chat() -> None:
    repo = InMemoryConversationRepository()
    repo.save(_legacy_chat())
    capture = _Capture()

    _service(repo, capture).execute(
        SendChatMessageInput(owner_id="o1", pet_id="p1", user_message="How much water?")
    )

    seen = " ".join(m.content for m in capture.inputs[-1].recent_other_chats)
    assert "this morning" not in seen
    assert "you have used all" not in seen
    assert "How much hay?" in seen


def test_a_refused_message_is_not_read_again_in_its_own_chat() -> None:
    repo = InMemoryConversationRepository()
    stored = repo.save(_legacy_chat())
    capture = _Capture()

    _service(repo, capture).execute(
        SendChatMessageInput(
            owner_id="o1", pet_id="p1", conversation_id=stored.id, user_message="And water?"
        )
    )

    history = " ".join(m.content for m in capture.inputs[-1].conversation_history)
    assert "this morning" not in history
    assert "How much hay?" in history


# --- 3. the direct answer stays ------------------------------------------------------------------


def test_the_yes_stays_when_the_amount_after_it_is_cut() -> None:
    reply = (
        "Yes, he does: guinea pigs need about 10 to 30 mg of vitamin C per kg a day, because they "
        "cannot make it.\n\nFresh foods that are rich in it include peppers."
    )
    assert without_unsourced_supplements(reply) == (
        "Yes, he does.\n\nFresh foods that are rich in it include peppers."
    )


# --- 4. E040-2: the fixed record reply names the open case first -------------------------------


def _record_reply(history: list[ChatMessage]) -> str:
    llm = RecordingLLMClient("ok")
    retriever = MedicalRecordContextRetriever(InMemoryClinicalEventRepository())
    result = _orchestrator(llm, medical_record_context_retriever=retriever).answer(
        ChatOrchestratorInput(
            user_message="Spiegami il referto nella cartella clinica di Luna.",
            species="Gatto",
            pet_name="Luna",
            pet_id="pet-luna",
            conversation_history=history,
        )
    )
    return result.answer


def test_the_fixed_record_reply_names_the_open_case_first() -> None:
    history = [
        ChatMessage(role="user", content="Luna fa fatica a respirare da stamattina."),
        ChatMessage(
            role="assistant",
            content="Porta Luna dal veterinario adesso: un gatto che respira a fatica peggiora.",
        ),
    ]
    answer = _record_reply(history)
    # E040-2, owner's decision of 9/12: a later reply of the case names it at the end
    assert answer.startswith("Non trovo documenti nella cartella clinica di Luna")
    assert answer.rstrip().endswith(
        "Porta Luna dal veterinario adesso: un gatto che respira a fatica peggiora."
    )


def test_without_an_open_case_the_fixed_record_reply_is_as_before() -> None:
    assert _record_reply([]).startswith("Non trovo documenti nella cartella clinica di Luna")
