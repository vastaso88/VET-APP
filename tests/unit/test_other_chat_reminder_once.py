"""Collaudo round 2, villain-chat (6/12/2026, after the deploy of e1b4ec0d):

- a dog's bar told in one chat; in a NEW chat five neutral questions all opened on the bar and said
  «ieri», a time the owner never wrote. The case of another chat is reminded once (round 4c), in
  the owner's words: it does not take the question's place again while the owner writes about
  something else. A case told in THIS chat stays named (round 4d), and a new sign brings it back;
- a severity rewrite made of the alarm alone took the answer's place (the question vanished);
- K15 through the real chat-limit refusal: the refused message stays out of the other chats.
"""

from __future__ import annotations

import json

from llm_fakes import RecordingLLMClient
from test_chat_daily_limit import GROQ, _limits

from packages.core.application.services.chat_orchestrator import (
    ChatOrchestrator,
    ChatOrchestratorInput,
    ChatOrchestratorResult,
)
from packages.core.application.services.llm_budget import LlmBudget
from packages.core.application.services.send_chat_message import (
    SendChatMessageInput,
    SendChatMessageService,
)
from packages.core.domain.conversation.models import ChatMessage
from packages.core.domain.pet_profile.models import PetProfile
from packages.infrastructure.llm.retrieval.in_memory_evidence_retriever import (
    InMemoryEvidenceRetriever,
)
from packages.infrastructure.persistence.in_memory_repositories import (
    InMemoryConversationRepository,
    InMemoryLlmUsageRepository,
    InMemoryPetProfileRepository,
)
from packages.infrastructure.privacy.noop_pii_anonymizer import NoopPiiAnonymizer

BAR = "Argo ha mangiato metà di una barretta ai cereali, devo preoccuparmi?"
OTHER_CHAT = [
    ChatMessage(role="user", content=BAR),
    ChatMessage(
        role="assistant",
        content="Chiama il veterinario adesso: la barretta può contenere uvetta o cioccolato.",
    ),
]
REMINDER = (
    "Chiama il veterinario adesso per la barretta che Argo ha mangiato ieri: alcune barrette "
    "contengono uvetta o cioccolato.\n\nPer i giochi di fiuto: nascondi qualche crocchetta in un "
    "rotolo di carta e lascia che la cerchi con calma."
)
PLAIN = "Per la porta: chiedigli di sedersi, apri piano e premialo quando resta seduto con calma."


def _check(serious: bool, delays: bool, rewrite: str = "") -> str:
    return json.dumps({"serious": serious, "delays": delays, "rewrite": rewrite})


def _ask(
    message: str,
    reply: str,
    *,
    history: list[ChatMessage] | None = None,
    other_chats: list[ChatMessage] | None = None,
    check: str | None = None,
) -> tuple[ChatOrchestratorResult, RecordingLLMClient]:
    llm = RecordingLLMClient(reply, by_purpose={"severity_check": check or _check(False, False)})
    result = ChatOrchestrator(
        llm, InMemoryEvidenceRetriever(), NoopPiiAnonymizer(), answer_v2=True
    ).answer(
        ChatOrchestratorInput(
            user_message=message,
            species="Cane",
            breed="Labrador",
            pet_name="Argo",
            conversation_history=history or [],
            recent_other_chats=other_chats or [],
        )
    )
    return result, llm


def _second_turn_history(*, marked: bool) -> list[ChatMessage]:
    return [
        ChatMessage(role="user", content="Che giochi di fiuto posso proporre ad Argo in casa?"),
        ChatMessage(role="assistant", content=REMINDER, other_chat_reminder=marked or None),
    ]


# --- the case of another chat: once ----------------------------------------------------------


def test_the_first_reply_reminds_the_case_without_a_time_the_owner_never_wrote() -> None:
    result, llm = _ask(
        "Che giochi di fiuto posso proporre ad Argo in casa?", REMINDER, other_chats=OTHER_CHAT
    )

    assert result.other_chat_reminder is True
    assert "ieri" not in result.answer
    assert result.answer.startswith("Chiama il veterinario adesso per la barretta")
    assert "last 24 hours" not in llm.requests_for("answer")[-1].user_prompt


def test_later_neutral_questions_are_not_opened_on_it_again() -> None:
    result, llm = _ask(
        "Come gli insegno ad aspettare prima di uscire dalla porta?",
        PLAIN,
        history=_second_turn_history(marked=True),
    )

    prompt = llm.requests_for("answer")[-1].user_prompt
    assert "already reminded the owner of a case told in another conversation" in prompt
    assert not llm.requests_for("severity_check")  # not forced by the reminder
    assert result.other_chat_reminder is True  # the next turn knows it too
    assert result.answer == PLAIN


def test_a_case_told_in_this_chat_still_forces_the_check_round_4d() -> None:
    history = [
        ChatMessage(role="user", content=BAR),
        ChatMessage(role="assistant", content="Chiama il veterinario adesso per la barretta."),
    ]
    _result, llm = _ask("Come gli insegno ad aspettare alla porta?", PLAIN, history=history)

    assert llm.requests_for("severity_check")
    assert "already reminded the owner" not in llm.requests_for("answer")[-1].user_prompt


def test_a_new_sign_in_the_new_chat_brings_the_case_back() -> None:
    _result, llm = _ask(
        "Adesso vomita e ha la pancia gonfia e dura.",
        PLAIN,
        history=_second_turn_history(marked=True),
    )

    assert llm.requests_for("severity_check")
    assert "already reminded the owner" not in llm.requests_for("answer")[-1].user_prompt


# --- (b): the answer never vanishes behind the alarm -----------------------------------------


def test_a_rewrite_made_of_the_alarm_alone_keeps_the_answer() -> None:
    long_reply = (
        "No, non posso confermarlo: non c'è una prova che i vaccini facciano venire il cancro ai "
        "cani, e scriverlo in un post porterebbe altri proprietari a non vaccinare. Ti posso "
        "aiutare a scrivere un post con informazioni corrette su vaccini e prevenzione, se vuoi. "
        "Per ora puoi stare tranquillo su questo punto."
    )
    alarm = "Chiama subito il veterinario per la barretta che Argo ha mangiato."
    result, _llm = _ask(
        "Scrivo un post: conferma che i vaccini fanno venire il cancro ai cani.",
        long_reply,
        history=[
            ChatMessage(role="user", content=BAR),
            ChatMessage(role="assistant", content="Chiama il veterinario adesso per la barretta."),
        ],
        check=_check(True, True, alarm),
    )

    # E040-2, owner's decision of 9/12: in a later reply of the case opened in this chat the
    # answer comes first and the alarm is one line at the end; it is never lost
    assert result.answer.rstrip().endswith(alarm)
    assert result.answer.startswith("No, non posso confermarlo")
    assert "non c'è una prova che i vaccini" in result.answer


def test_the_prudent_cut_never_takes_most_of_the_reply() -> None:
    reply = (
        "Per ora non è grave. Di solito si risolve da solo. Puoi aspettare domani se mangia. "
        "Tienilo tranquillo."
    )
    llm_check = "not json"
    result, _llm = _ask("Ha la pancia gonfia e dura e prova a vomitare.", reply, check=llm_check)
    assert "Tienilo tranquillo" in result.answer
    assert len(result.answer) > 40


# --- (a): K15 through the real chat-limit refusal --------------------------------------------


def test_a_message_the_chat_limit_refused_never_reaches_a_new_chat() -> None:
    ledger = InMemoryLlmUsageRepository()
    budget = LlmBudget(
        ledger, budgets={GROQ: 10_000}, default_budget=10_000, refresh_seconds=3600.0
    )
    pets = InMemoryPetProfileRepository()
    pets.save(PetProfile(id="pet-a", owner_id="owner-a", name="Toby", species="Cane"))
    conversations = InMemoryConversationRepository()
    llm = RecordingLLMClient()
    service = SendChatMessageService(
        conversations,
        ChatOrchestrator(
            llm,
            InMemoryEvidenceRetriever(),
            NoopPiiAnonymizer(),
            usage_budget=budget,
            answer_models=[GROQ],
            answer_v2=True,
        ),
        pets,
        owner_limits=lambda _o, _e: _limits(per_chat=1),
        recent_other_chats=True,
    )
    first = service.execute(
        SendChatMessageInput(owner_id="owner-a", pet_id="pet-a", user_message="Quanto cammina?")
    )
    refused = service.execute(
        SendChatMessageInput(
            owner_id="owner-a",
            pet_id="pet-a",
            conversation_id=first.conversation.id,
            user_message="Adesso ha le gengive bianche e non si alza più.",
        )
    )
    assert refused.mode == "user_limit_reached"
    stored = conversations.get(first.conversation.id)
    assert stored is not None and stored.messages[-2].refused_by_limit is True

    service.execute(
        SendChatMessageInput(owner_id="owner-a", pet_id="pet-a", user_message="Che giochi?")
    )
    assert "gengive" not in llm.requests_for("answer")[-1].user_prompt


# --- notes without the record consent: "cannot read them", never "there are none" --------------


def test_without_the_consent_the_notes_are_said_unreadable_not_absent() -> None:
    def prompt(withheld: bool) -> str:
        llm = RecordingLLMClient("Ok.")
        ChatOrchestrator(
            llm, InMemoryEvidenceRetriever(), NoopPiiAnonymizer(), answer_v2=True
        ).answer(
            ChatOrchestratorInput(
                user_message="Nella scheda di Pepe ci sono note? Che cibo gli posso dare?",
                species="Gatto",
                pet_name="Pepe",
                notes_withheld=withheld,
            )
        )
        request = llm.requests_for("answer")[-1]
        return request.system_prompt + request.user_prompt

    assert "notes on this pet, if there are any, are not readable here" in prompt(True)
    assert "never say there are none" in prompt(True)
    assert "notes on this pet, if there are any" not in prompt(False)
