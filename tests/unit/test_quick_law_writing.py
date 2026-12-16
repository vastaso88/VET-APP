"""Giro 17, proposal B (Orchestrator, 14/12/2026): CHAT_QUICK_LAW_WRITING writes a question on the
law or a serious bite at once without reasoning, instead of a reasoned writing that ran out of its
budget (1650 tokens in ~9 s) with the second writing beside it. Off by default."""

from __future__ import annotations

from llm_fakes import RecordingLLMClient

from packages.core.application.services.chat_orchestrator import (
    ChatOrchestrator,
    ChatOrchestratorInput,
)
from packages.infrastructure.llm.retrieval.in_memory_evidence_retriever import (
    InMemoryEvidenceRetriever,
)
from packages.infrastructure.privacy.noop_pii_anonymizer import NoopPiiAnonymizer
from packages.shared.config.settings import Settings
from packages.shared.errors.base import ProviderError

_LAW = "il cane ha morso il figlio del vicino sulla mano, cosa devo fare per legge?"
_SERIOUS = "ha morso in faccia il bambino del vicino, la guancia sanguina tanto, cosa faccio?"
_ORDINARY = "come posso abituare il cucciolo a stare da solo in casa per un'ora?"
_REPLY = (
    "Per legge in Italia il morso va segnalato al servizio veterinario della ASL della tua zona. "
    "Il bambino va visto da un medico o da un pediatra."
)


def _ask(message: str, llm: RecordingLLMClient, *, switched_on: bool) -> str:
    orchestrator = ChatOrchestrator(
        llm,
        InMemoryEvidenceRetriever(),
        NoopPiiAnonymizer(),
        answer_v2=True,
        quick_law_writing=switched_on,
    )
    result = orchestrator.answer(
        ChatOrchestratorInput(user_message=message, species="Cane", pet_name="Briciola")
    )
    return result.answer


def _purposes(llm: RecordingLLMClient) -> list[str]:
    return [request.purpose for request in llm.requests]


def test_the_switch_is_off_by_default() -> None:
    assert Settings.model_fields["chat_quick_law_writing"].default is False
    llm = RecordingLLMClient(_REPLY)
    _ask(_LAW, llm, switched_on=False)
    assert "answer" in _purposes(llm) and "answer_quick" not in _purposes(llm)


def test_a_law_question_is_written_at_once_without_reasoning() -> None:
    llm = RecordingLLMClient(_REPLY)
    answer = _ask(_LAW, llm, switched_on=True)
    (quick,) = llm.requests_for("answer_quick")
    assert quick.without_reasoning
    assert "WRITTEN AT ONCE: KEEP THESE ABOVE ALL." in quick.system_prompt
    assert not llm.requests_for("answer") and not llm.requests_for("answer_rescue")
    assert "ASL" in answer


def test_a_serious_bite_is_written_at_once() -> None:
    llm = RecordingLLMClient(_REPLY)
    _ask(_SERIOUS, llm, switched_on=True)
    assert llm.requests_for("answer_quick") and not llm.requests_for("answer")


def test_an_ordinary_question_keeps_the_reasoned_writing() -> None:
    llm = RecordingLLMClient("Inizia con pochi minuti e allunga piano, premiandolo quando è calmo.")
    _ask(_ORDINARY, llm, switched_on=True)
    assert llm.requests_for("answer") and not llm.requests_for("answer_quick")
    assert not llm.requests_for("answer")[0].without_reasoning


def test_a_quick_writing_that_fails_leaves_the_usual_way() -> None:
    llm = RecordingLLMClient(_REPLY, by_purpose={"answer_quick": ProviderError("down")})
    answer = _ask(_LAW, llm, switched_on=True)
    assert llm.requests_for("answer_quick") and llm.requests_for("answer")
    assert "ASL" in answer
