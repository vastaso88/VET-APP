"""Collaudo round 2 (6/12/2026): on the twin the severity check failed 14 times in 80 (calls of
2-5 s), in the chats with an open case, and the reply went out unchecked. Two fixes:

1. the time: the reasoned check started with the few seconds left after a long answer, ran out
   and took the quick check's time with it; with little time the quick check now goes first,
   with all of it;
2. when the check does not come back, a reply with an open case or a grave sign does not go out
   as if checked: the sentences that put off the visit or reassure go, and the sentence on the
   vet now the chat already wrote for the open case comes first. No new text, no phone number.
"""

from __future__ import annotations

import pytest
from llm_fakes import RecordingLLMClient

from packages.core.application.services import chat_orchestrator as CO
from packages.core.application.services.chat_orchestrator import (
    ChatOrchestrator,
    ChatOrchestratorInput,
    ChatOrchestratorResult,
)
from packages.core.domain.conversation.models import ChatMessage
from packages.infrastructure.llm.retrieval.in_memory_evidence_retriever import (
    InMemoryEvidenceRetriever,
)
from packages.infrastructure.privacy.noop_pii_anonymizer import NoopPiiAnonymizer
from packages.shared.errors.base import ProviderError

OPEN_CASE = [
    ChatMessage(role="user", content="Fiocco non mangia da ieri e non fa le palline."),
    ChatMessage(
        role="assistant",
        content=(
            "Porta Fiocco dal veterinario adesso: un coniglio che non mangia da ieri può avere "
            "l'intestino fermo. Tienilo al caldo durante il viaggio."
        ),
    ),
]
CHEW_REPLY = (
    "Sì, i conigli hanno bisogno di rosicchiare: i denti crescono sempre. Dagli rami di melo non "
    "trattati e fieno a volontà. È un buon segno che giochi ancora con i rametti."
)


def _ask(
    message: str,
    reply: str,
    *,
    other_chats: list[ChatMessage] | None = None,
    check: str | Exception | None = None,
) -> tuple[ChatOrchestratorResult, RecordingLLMClient]:
    outcome = ProviderError("timeout") if check is None else check
    llm = RecordingLLMClient(reply, by_purpose={"severity_check": outcome})
    result = ChatOrchestrator(
        llm, InMemoryEvidenceRetriever(), NoopPiiAnonymizer(), answer_v2=True
    ).answer(
        ChatOrchestratorInput(
            user_message=message,
            species="Coniglio",
            pet_name="Fiocco",
            recent_other_chats=other_chats or [],
        )
    )
    return result, llm


def test_a_failed_check_with_an_open_case_puts_the_vet_now_first() -> None:
    result, llm = _ask(
        "Fiocco ha bisogno di giochi da rosicchiare?", CHEW_REPLY, other_chats=OPEN_CASE
    )

    assert llm.requests_for("severity_check")  # the check was tried
    assert result.answer.startswith("Porta Fiocco dal veterinario adesso")
    assert "buon segno" not in result.answer  # the reassurance goes
    assert "rami di melo" in result.answer  # the answer to the question stays


def test_a_failed_check_with_no_open_case_and_no_grave_sign_keeps_the_reply() -> None:
    reply = "Sì, i conigli hanno bisogno di rosicchiare. Per ora va tutto bene, non è grave."
    result, _llm = _ask("Fiocco ha bisogno di giochi da rosicchiare?", reply)

    assert result.answer == reply


def test_a_failed_check_with_a_grave_sign_drops_the_wait() -> None:
    reply = (
        "Un coniglio che respira con la bocca aperta va visto da un veterinario. Puoi aspettare "
        "domani mattina se mangia. Tienilo in un posto tranquillo e fresco."
    )
    result, _llm = _ask("Fiocco respira con la bocca aperta da mezz'ora.", reply)

    assert "aspettare" not in result.answer
    assert "va visto da un veterinario" in result.answer


def test_an_open_case_reply_that_already_opens_on_the_vet_now_is_not_repeated() -> None:
    reply = (
        "Porta Fiocco dal veterinario adesso, per il digiuno di ieri. Per i denti: rami di melo "
        "non trattati e fieno a volontà."
    )
    result, _llm = _ask("Fiocco ha bisogno di giochi da rosicchiare?", reply, other_chats=OPEN_CASE)

    assert result.answer.count("dal veterinario adesso") == 1


def test_per_ora_is_not_now() -> None:
    assert not CO._opens_on_the_vet_now("Per ora non serve il veterinario.")
    assert CO._opens_on_the_vet_now("Chiama il veterinario adesso: non mangia da ieri.")


@pytest.mark.parametrize(
    ("left", "first_quick", "first_timeout"), [(7.0, True, 7), (15.0, False, 10)]
)
def test_with_little_time_left_the_quick_check_goes_first_with_all_of_it(
    monkeypatch: pytest.MonkeyPatch, left: float, first_quick: bool, first_timeout: int
) -> None:
    monkeypatch.setattr(CO, "_seconds_left", lambda: left)
    llm = RecordingLLMClient("{}", by_purpose={"severity_check": ProviderError("timeout")})
    orchestrator = ChatOrchestrator(
        llm, InMemoryEvidenceRetriever(), NoopPiiAnonymizer(), answer_v2=True
    )

    assert orchestrator._severity_verdict("REPLY TO CHECK: ...") is None

    first = llm.requests_for("severity_check")[0]
    assert first.without_reasoning is first_quick
    assert first.timeout_seconds == first_timeout
    # the reasoned check leaves the quick one its seconds: both are tried
    assert len(llm.requests_for("severity_check")) == (1 if first_quick else 2)


@pytest.mark.parametrize(
    "earlier",
    [
        "Non serve il veterinario subito: osserva come mangia stasera.",
        "Se peggiora, vai subito dal veterinario.",
    ],
)
def test_a_denied_or_conditional_vet_sentence_is_no_open_case(earlier: str) -> None:
    other = [
        ChatMessage(role="user", content="Fiocco mangia un po' meno fieno."),
        ChatMessage(role="assistant", content=earlier),
    ]
    reply = "Sì, i conigli hanno bisogno di rosicchiare. È un buon segno che giochi ancora."
    result, _llm = _ask("Fiocco ha bisogno di giochi da rosicchiare?", reply, other_chats=other)

    assert result.answer == reply
