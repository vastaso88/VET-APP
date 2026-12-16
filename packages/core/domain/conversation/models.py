from datetime import datetime
from typing import Any

from pydantic import BaseModel, Field

from packages.core.domain.common.entity import new_id, utc_now
from packages.core.domain.conversation.states import ConversationState
from packages.core.domain.situation.models import SituationModel


class ConversationSnapshot(BaseModel):
    """The conversation's working state right after one assistant reply.

    Stored on that reply so that editing an earlier message (which drops
    everything after it) can put the state back exactly as it was at that
    point — the safety question being answered, the anamnesis so far, a
    consent being asked — instead of guessing it from the text."""

    situation_model: SituationModel | None = None
    coverage_score: float | None = None
    state: ConversationState = ConversationState.NEED_MORE_INFORMATION
    interview_turns_used: int = 0
    medical_record_consent: bool | None = None
    awaiting_medical_record_consent: bool = False
    awaiting_safety_clarification: bool = False
    safety_clarification_category: str | None = None
    awaiting_anamnesis: bool = False


class ChatMessage(BaseModel):
    id: str = Field(default_factory=new_id)
    role: str
    content: str
    created_at: datetime = Field(default_factory=utc_now)
    # Set when the owner attached a photo to this turn (see
    # packages/core/domain/conversation/attachment.py) — lets the client
    # render the photo inline without a separate lookup call.
    attachment_id: str | None = None
    # The app's own id for a message the owner sent: a retry of the same
    # message carries it again, so the server can hand back the reply it
    # already produced instead of answering (and storing) it twice.
    client_message_id: str | None = None
    # On assistant messages: whether the text was written by the AI model
    # (drives the AI-disclosure badge) — kept so a replayed reply carries it.
    ai_generated: bool | None = None
    # On assistant messages (plan "fratello maggiore"): a non-urgent health
    # answer written by the model (the app shows "Non mi ha aiutato" under
    # it), and whether the owner pressed it.
    health_answer: bool | None = None
    not_helpful: bool | None = None
    # On assistant messages: written while the record, the profile's notes and
    # the reminders could be read (consent granted). After a revocation such a
    # reply, and the owner's message before it, are never sent to a provider
    # again (Orchestrator decision 2026-11-16; history_without_record).
    record_shared: bool | None = None
    # On assistant messages: the conversation's state after this reply.
    state_after: ConversationSnapshot | None = None
    # On the owner's messages, set by the server only: this message was admitted as a QUESTION of
    # the plan (it opened a topic, and was answered). The chat's own count of the day (Pro: 15 per
    # chat) is made from these, so it never depends on anything the app sends. A message from
    # before the mark existed has None and is not counted.
    counted_as_question: bool | None = None
    # On the owner's messages, set by the server only: the message was refused by a limit (the
    # plan's daily questions, the chat's, the provider's quota) and got no answer. It never
    # enters the memory of the pet's other chats (collaudo round 2, K15: a new chat raised a
    # symptom written only in a refused message).
    refused_by_limit: bool | None = None
    # On assistant messages, set by the server only: the reply reminded a serious case told in
    # ANOTHER conversation of the pet, while the owner wrote here about something else (collaudo
    # round 2: five neutral questions in a new chat all opened on that case). The reminder is
    # said once: later replies of this chat do not raise it again unless the owner writes about
    # health. A case told in this conversation is never marked (round 4d keeps it named).
    other_chat_reminder: bool | None = None
    # On assistant messages, set by the server only, and sent to the app: what the message is when
    # it is not an answer. LIMIT_NOTICE_KIND = the notice of a daily limit (the plan's questions or
    # this chat's): the app shows it as a notice and closes the field for the day, also after a
    # restart, when it reads the history (collaudo phone round, 10/12/2026). None = an answer.
    kind: str | None = None
    # With kind == LIMIT_NOTICE_KIND of a weekly or monthly allowance: the moment (UTC) the count
    # starts over. The app keeps the chat's field closed until then (13/12/2026); None = a daily
    # (legacy) refusal, closed for the rest of the day.
    resets_at: datetime | None = None


# The kind of the daily-limit notice (ChatMessage.kind; mode "user_limit_reached" of POST /chat).
LIMIT_NOTICE_KIND = "limit_notice"


# Fields of Conversation that never leave the backend (see public_dump).
INTERNAL_CONVERSATION_FIELDS: frozenset[str] = frozenset(
    {
        "situation_model",
        "coverage_score",
        "state",
        "interview_turns_used",
        "medical_record_consent",
        "awaiting_medical_record_consent",
        "awaiting_safety_clarification",
        "safety_clarification_category",
        "escalate_next_health",
        "awaiting_anamnesis",
    }
)


# Fields of a message that never leave the backend (the app does not read them).
_SERVER_ONLY_MESSAGE_FIELDS: frozenset[str] = frozenset(
    {
        "state_after",
        "record_shared",
        "counted_as_question",
        "refused_by_limit",
        "other_chat_reminder",
    }
)


def public_message(message: ChatMessage) -> dict[str, Any]:
    return message.model_dump(exclude=set(_SERVER_ONLY_MESSAGE_FIELDS))


def history_without_record(
    messages: list[ChatMessage], *, conversation_had_consent: bool
) -> list[ChatMessage]:
    """The turns that may still go to a provider once the record consent is
    no longer granted: every assistant reply written while the record could
    be read (record_shared), and the owner's message right before it, are
    left out. A reply from before the mark existed counts as written with
    the record when the conversation had the consent."""
    dropped: set[int] = set()
    for index, message in enumerate(messages):
        if message.role != "assistant":
            continue
        shared = message.record_shared
        if shared is True or (shared is None and conversation_had_consent):
            dropped.add(index)
            if index > 0 and messages[index - 1].role == "user":
                dropped.add(index - 1)
    return [message for index, message in enumerate(messages) if index not in dropped]


class Conversation(BaseModel):
    id: str = Field(default_factory=new_id)
    owner_id: str
    pet_id: str
    title: str
    messages: list[ChatMessage] = Field(default_factory=list)
    situation_model: SituationModel | None = None
    coverage_score: float | None = None
    state: ConversationState = ConversationState.NEED_MORE_INFORMATION
    interview_turns_used: int = 0
    medical_record_consent: bool | None = None
    awaiting_medical_record_consent: bool = False
    awaiting_safety_clarification: bool = False
    safety_clarification_category: str | None = None
    # The owner pressed "Non mi ha aiutato": the next health answer in this
    # conversation is written by the more capable model (within the plan's cap).
    escalate_next_health: bool = False
    # The last reply was an anamnesis question the pipeline produced (a vague
    # symptom, questions only): the owner's next message answers it and is
    # not a new question of the plan (stage 4). Set by the server only.
    awaiting_anamnesis: bool = False

    def public_dump(self) -> dict[str, Any]:
        """The conversation as the API hands it to the owner's app: id, pet,
        title and the messages. The assistant's working state (situation
        model, coverage score, interview counters, pending-consent flags, the
        per-message `state_after` snapshot) stays server-side: the app never
        reads it and it is the assistant's data, not the owner's."""
        return self.model_dump(
            exclude={
                **{name: True for name in INTERNAL_CONVERSATION_FIELDS},
                "messages": {"__all__": set(_SERVER_ONLY_MESSAGE_FIELDS)},
            }
        )

    def snapshot(self) -> ConversationSnapshot:
        return ConversationSnapshot.model_validate(
            self.model_dump(include=set(ConversationSnapshot.model_fields))
        )

    def restore(self, snapshot: ConversationSnapshot) -> None:
        for name in ConversationSnapshot.model_fields:
            setattr(self, name, getattr(snapshot, name))
