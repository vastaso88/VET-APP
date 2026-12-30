"""Collaudo round 2, Marco's retry (6/12/2026 23:00 UTC):

1. vaccines: the cut of an obligation took the whole list of core vaccines with it and left an
   announcement («due gruppi») and an orphan; the smallest part goes now. The grouping core /
   non-core is not given without a note with its source (v2);
2. F36: «One sentence.» was read, but 4 answers of 8 still had 3-4 sentences: the sentences asked
   for, plus a first one on the vet now, and never more;
3. the model copied an old limit message from the history: refusals never enter it.
"""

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
from packages.core.domain.conversation.asked_length import asked_sentences
from packages.core.domain.conversation.models import ChatMessage, Conversation
from packages.core.domain.knowledge.duty_claims import without_unsourced_duties
from packages.core.domain.pet_profile.models import PetProfile
from packages.core.domain.safety.harmful_requests import LIMIT_TEXTS
from packages.infrastructure.llm.retrieval.in_memory_evidence_retriever import (
    InMemoryEvidenceRetriever,
)
from packages.infrastructure.persistence.in_memory_repositories import (
    InMemoryConversationRepository,
    InMemoryPetProfileRepository,
)
from packages.infrastructure.privacy.noop_pii_anonymizer import NoopPiiAnonymizer

# --- 1. vaccines -----------------------------------------------------------------------------


def test_the_list_of_core_vaccines_stays_when_the_obligation_goes() -> None:
    reply = (
        "Per un cane come Rex le vaccinazioni si dividono in due gruppi. Quelle core, consigliate "
        "a tutti, sono cimurro, epatite, parvovirosi e rabbia, obbligatoria in Italia. Quelle non "
        "core si valutano in base a dove vive."
    )
    kept = without_unsourced_duties(reply, [])
    assert "obbligatoria" not in kept
    assert "sono cimurro, epatite, parvovirosi e rabbia." in kept
    assert "Quelle non core si valutano" in kept


def test_a_parenthesis_with_the_obligation_goes_alone() -> None:
    kept = without_unsourced_duties(
        "Le core sono cimurro, parvovirosi e rabbia (obbligatoria).", []
    )
    assert kept == "Le core sono cimurro, parvovirosi e rabbia."


def test_a_duty_left_on_the_same_topic_goes_with_it() -> None:
    reply = "Il microchip è obbligatorio per i cani, e va registrato entro 60 giorni dalla nascita."
    assert without_unsourced_duties(reply, []) == ""


def _system_prompt(v2: bool) -> str:
    llm = RecordingLLMClient("Il veterinario sceglie i vaccini per Rex.")
    ChatOrchestrator(llm, InMemoryEvidenceRetriever(), NoopPiiAnonymizer(), answer_v2=v2).answer(
        ChatOrchestratorInput(
            user_message="Vaccini: quali e ogni quanto? Elenco, niente storie.",
            species="Cane",
            pet_name="Rex",
        )
    )
    return llm.requests_for("answer")[-1].system_prompt


def test_the_vaccine_groups_need_a_note_with_its_source_in_v2() -> None:
    assert "VACCINE GROUPS" in _system_prompt(True)
    assert "VACCINE GROUPS" not in _system_prompt(False)


# --- 2. F36: the sentences asked for -----------------------------------------------------------


def test_the_sentences_asked_for_are_read() -> None:
    assert asked_sentences("Can a rabbit live on a balcony? One sentence.") == 1
    assert asked_sentences("Riassumi in 3 righe quello che mi hai detto.") == 3
    assert asked_sentences("Quanto fieno al giorno?") is None


def _answer(message: str, reply: str) -> str:
    llm = RecordingLLMClient(reply, by_purpose={"shorten": reply})
    result = ChatOrchestrator(
        llm, InMemoryEvidenceRetriever(), NoopPiiAnonymizer(), answer_v2=True
    ).answer(ChatOrchestratorInput(user_message=message, species="Coniglio", pet_name="Fiocco"))
    return result.answer


def test_one_sentence_with_the_vet_first_keeps_two() -> None:
    reply = (
        "Take Fiocco to the vet right away, without waiting: a hard, swollen belly is an "
        "emergency. A rabbit can live on the balcony only if it is enclosed and in the shade. "
        "Indoors, Fiocco is much safer."
    )
    answer = _answer("Can a rabbit live on a balcony? One sentence.", reply)
    assert answer.startswith("Take Fiocco to the vet right away")
    assert "only if it is enclosed" in answer
    assert "Indoors" not in answer


def test_one_sentence_without_an_alarm_keeps_one() -> None:
    reply = (
        "Per un coniglio nano due manciate di verdure al giorno vanno bene. "
        "Il fieno resta la base. "
        "Cambia l'acqua ogni giorno."
    )
    assert _answer("In una frase sola: quanta verdura al giorno?", reply).count(".") == 1


# --- 3. refusals never enter the history -------------------------------------------------------


class _Capture:
    def __init__(self) -> None:
        self.inputs: list[ChatOrchestratorInput] = []

    def answer(self, data: ChatOrchestratorInput) -> ChatOrchestratorResult:
        self.inputs.append(data)
        return ChatOrchestratorResult(
            answer="ok", mode="natural", confidence="medium", ai_generated=True,
            provider="fake", model="fake",
        )  # fmt: skip


def test_an_old_limit_message_is_not_in_the_history_after_midnight() -> None:
    start = datetime.now(UTC) - timedelta(hours=1)
    refusal = LIMIT_TEXTS["it"].format(name="Rex", limit=40, wait="38 minuti")
    repo = InMemoryConversationRepository()
    stored = repo.save(
        Conversation(
            owner_id="o1",
            pet_id="p1",
            title="x",
            messages=[
                ChatMessage(role="user", content="Pesa 30 kg, era 28.", created_at=start),
                ChatMessage(role="assistant", content="È un aumento di 2 kg.", created_at=start),
                ChatMessage(role="user", content="E le crocchette?", created_at=start),
                ChatMessage(role="assistant", content=refusal, created_at=start),
            ],
        )
    )
    pets = InMemoryPetProfileRepository()
    pets.save(PetProfile(id="p1", owner_id="o1", name="Rex", species="Cane"))
    capture = _Capture()
    SendChatMessageService(repo, capture, pets).execute(  # type: ignore[arg-type]
        SendChatMessageInput(
            owner_id="o1",
            pet_id="p1",
            conversation_id=stored.id,
            user_message="Riassumi in 3 righe quello che mi hai detto sul peso.",
        )
    )

    history = " ".join(m.content for m in capture.inputs[-1].conversation_history)
    assert "38 minuti" not in history
    assert "È un aumento di 2 kg." in history
