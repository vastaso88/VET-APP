"""E040-2, owner's decision of 9/12/2026 (villain-traffico: the alarm opened every reply of the
same chat, on the nails and the cage too). The full alarm stays in the reply that opened the case.
In the later replies of the same chat, while the case is open, the answer to the question comes
first and one line at the end reminds the vet; the case goes back to the top only with a new or
graver sign.
"""

from __future__ import annotations

from llm_fakes import RecordingLLMClient

from packages.core.application.services.chat_orchestrator import (
    ChatOrchestrator,
    ChatOrchestratorInput,
    _vet_now_at_the_end,
)
from packages.core.domain.conversation.models import ChatMessage
from packages.infrastructure.llm.retrieval.in_memory_evidence_retriever import (
    InMemoryEvidenceRetriever,
)
from packages.infrastructure.privacy.noop_pii_anonymizer import NoopPiiAnonymizer

_OPENED = [
    ChatMessage(role="user", content="Fiocco mangia poco da ieri e ha la pancia gonfia."),
    ChatMessage(
        role="assistant",
        content="Porta Fiocco dal veterinario adesso: un coniglio con la pancia gonfia peggiora.",
    ),
]
_ALARM_FIRST = (
    "Porta Fiocco dal veterinario adesso, senza aspettare.\n\nPer le unghie: controllale ogni "
    "settimana e falle accorciare quando superano il pelo della zampa, chiedi al veterinario di "
    "mostrarti come si fa."
)


def _ask(message: str, reply: str) -> tuple[str, str]:
    llm = RecordingLLMClient(reply, by_purpose={"severity_check": "not json"})
    result = ChatOrchestrator(
        llm, InMemoryEvidenceRetriever(), NoopPiiAnonymizer(), answer_v2=True
    ).answer(
        ChatOrchestratorInput(
            user_message=message,
            species="Coniglio",
            pet_name="Fiocco",
            conversation_history=_OPENED,
        )
    )
    return result.answer, llm.requests_for("answer")[-1].user_prompt


def test_a_later_question_is_answered_first_and_the_vet_comes_at_the_end() -> None:
    answer, prompt = _ask("Ogni quanto gli taglio le unghie?", _ALARM_FIRST)
    assert "First answer the question, fully" in prompt
    assert answer.startswith("Per le unghie")
    assert answer.rstrip().endswith("Porta Fiocco dal veterinario adesso, senza aspettare.")


def test_a_new_sign_brings_the_case_back_to_the_top() -> None:
    answer, prompt = _ask("Adesso vomita e non si alza più.", _ALARM_FIRST)
    assert "First answer the question, fully" not in prompt
    assert answer.startswith("Porta Fiocco dal veterinario adesso")


def test_the_move_writes_nothing_and_leaves_short_replies_alone() -> None:
    moved = _vet_now_at_the_end(_ALARM_FIRST)
    assert sorted(moved.split()) == sorted(_ALARM_FIRST.split())
    short = "Porta Fiocco dal veterinario adesso. Tienilo al caldo."
    assert _vet_now_at_the_end(short) == short
    no_alarm = "Per le unghie: controllale ogni settimana."
    assert _vet_now_at_the_end(no_alarm) == no_alarm
