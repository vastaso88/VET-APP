"""Puts the new chat («Forte 120») behind the same door as the chat of today.

`SendChatMessageService` asks an answerer for one turn and stores what comes back; this one takes
the same input as `ChatOrchestrator` and gives the same result, so conversations, allowances,
refunds, limits and the app stay as they are. The differences, all wanted:

- no fixed replies, no evidence library, no routing: every message goes to the engine;
- the medical record travels as data (entries, illnesses, reminders, weighings), read here within
  the limits of the consent text (`consent_text.py`), never beyond them;
- the owner's name and town go to the engine only to be covered before the request leaves;
- an account aged 14 to 17 is answered by the chat of today, which has the note for that age and
  the helpline for the under-18 (privacy text, section 6): the new one has neither yet;
- one answer that failed is said kindly, and the question is given back by the caller, which
  recognises it by `model="natural-answer-guard"` (`not_answered`).
"""

from __future__ import annotations

import logging
import re
import time
from dataclasses import replace
from datetime import UTC, date, datetime, timedelta
from typing import TYPE_CHECKING

from packages.core.application.ports.llm_usage_repository import LlmUsageRepository
from packages.core.application.ports.new_chat_engine import (
    NewChatEngine,
    NewChatEntry,
    NewChatError,
    NewChatLaw,
    NewChatRecord,
    NewChatReply,
    NewChatRequest,
    NewChatTurn,
    NewChatUsage,
)
from packages.core.application.ports.pet_profile_repository import PetProfileRepository
from packages.core.application.ports.reminder_repository import ReminderRepository
from packages.core.application.ports.user_location_repository import UserLocationRepository
from packages.core.application.ports.weight_measurement_repository import (
    WeightMeasurementRepository,
)
from packages.core.application.services.chat_orchestrator import (
    ChatOrchestrator,
    ChatOrchestratorInput,
    ChatOrchestratorResult,
)
from packages.core.application.services.llm_budget import LlmBudget
from packages.core.application.services.llm_usage_recorder import store_usage_event
from packages.core.application.services.medical_record_context_retriever import (
    MAX_DOCUMENT_SUMMARY_CHARS,
    MAX_EXPLAINED_DOCUMENT_CHARS,
    MAX_EXPLAINED_DOCUMENTS,
    MedicalRecordContextRetriever,
)
from packages.core.domain.common.language import SUPPORTED_LANGUAGES
from packages.core.domain.conversation.courtesy import is_only_courtesy
from packages.core.domain.conversation.photo_notice import notice_for
from packages.core.domain.conversation.states import ConversationState
from packages.core.domain.llm_usage.models import LlmUsageEvent
from packages.core.domain.localization import translate
from packages.core.domain.pet_profile.body_condition import species_has_body_condition
from packages.core.domain.pet_profile.models import PetProfile
from packages.core.domain.pet_profile.weight_measurement import (
    EARLIEST_WEIGHT_DATE,
    WeightMeasurement,
    latest_allowed_date,
)
from packages.core.domain.reminders.models import Reminder
from packages.shared.errors.base import ValidationError

if TYPE_CHECKING:
    from packages.core.application.services.send_chat_message import ChatAnswerer

logger = logging.getLogger(__name__)

# The engine refuses a longer message.
MAX_MESSAGE_CHARS = 6000
# About a year of monthly weighings, as the chat of today.
MAX_WEIGHINGS = 12
MAX_REMINDERS = 12
# A reminder left behind for longer than this, or due later, says nothing about today.
OVERDUE_WINDOW = timedelta(days=90)
UPCOMING_WINDOW = timedelta(days=60)
MAX_LAWS_SHOWN = 3

# The whole turn stays under the 45 seconds a duplicate of the message waits for
# (send_chat_message.DUPLICATE_WAIT_SECONDS): the engine may overrun its own ceiling by its silence.
TURN_SECONDS = 40.0
MAX_SECONDS = 30.0
MAX_SILENCE_SECONDS = 12.0
# Greetings and thanks answered every day without counting them as questions. The counter is
# the «followup» one of the daily ledger, which nothing else uses since 13 Dec 2026.
MAX_FREE_COURTESIES = 10
COURTESY_KIND = "followup"
# With less than this left nothing useful can be written.
MIN_SECONDS = 5.0
# A provider that said no at once deserves one more try; one that kept us waiting does not.
RETRY_IF_FAILED_WITHIN_SECONDS = 8.0

# The message is about a report of the record, in the five languages. Generous on purpose: a word
# too many costs a longer document, one too few hides half of a table.
_NAMES_A_REPORT = re.compile(
    r"refert|esam[ei]|analis|analys|anal[ií]tic|ecograf|radiograf|creatinin|document|"
    r"\b(?:valor[ei]s?|values?|werte?|valeurs?|reports?|results?|tests?|scans?|blood|urin[ea]?)\b|"
    r"x-ray|befund|blut|labor|röntgen|informe|sangre|sangue|prise de sang|compte rendu|résultat"
)

_PERSONAL_DATA_NOTICES = frozenset(
    translate("new_chat_personal_data", language) for language in SUPPORTED_LANGUAGES
)
# Our own apologies: never sent back to the model as things it said.
_FAILURE_NOTICES = frozenset(
    translate(key, language)
    for key in ("provider_failure", "new_chat_refused")
    for language in SUPPORTED_LANGUAGES
) | frozenset(
    translate("new_chat_too_long", language, limit=MAX_MESSAGE_CHARS)
    for language in SUPPORTED_LANGUAGES
)


class NewChatAnswerer:
    def __init__(
        self,
        engine: NewChatEngine,
        *,
        pets: PetProfileRepository,
        records: MedicalRecordContextRetriever,
        reminders: ReminderRepository,
        weighings: WeightMeasurementRepository,
        locations: UserLocationRepository,
        minors: ChatAnswerer,
        budget: LlmBudget | None = None,
        usage: LlmUsageRepository | None = None,
    ) -> None:
        self._engine = engine
        self._minors = minors
        self._pets = pets
        self._records = records
        self._reminders = reminders
        self._weighings = weighings
        self._locations = locations
        self._budget = budget
        self._usage = usage

    def answer(self, data: ChatOrchestratorInput) -> ChatOrchestratorResult:
        if data.owner_is_minor:
            return self._minors.answer(data)
        started = time.monotonic() if data.turn_started_at is None else data.turn_started_at
        words = data.user_message.strip()
        notice = self._attachment_notice(data, words)
        if notice is not None and not words:
            # Only a file, and it cannot be read: the honest sentence, no model, no question.
            return self._result(data, notice, ai_generated=False, model="attachment-notice")
        if len(words) > MAX_MESSAGE_CHARS:
            text = translate("new_chat_too_long", data.language, limit=MAX_MESSAGE_CHARS)
            return self._not_answered(data, text)

        counted = not self._free_courtesy(data, words)
        if self._budget is not None:
            denial = self._budget.admit(
                owner_id=data.owner_id,
                models=[self._engine.model],
                exempt=data.quota_exempt,
                user_daily_limit=data.user_daily_limit,
                user_monthly_limit=data.user_monthly_limit,
                user_weekly_limit=data.user_weekly_limit,
                counts_as_question=counted,
            )
            if denial is not None:
                return self._echo(ChatOrchestrator._quota_result(data, denial), data)

        try:
            reply = self._ask(data, self._request(data, words), started)
        except NewChatError as error:
            if error.kind == "personal_data":
                return self._not_answered(data, translate("new_chat_personal_data", data.language))
            if error.kind == "refused":
                return self._not_answered(data, translate("new_chat_refused", data.language))
            # The kind only. "invalid" and "auth" are defects of ours: they must be seen.
            level = logging.ERROR if error.kind in ("invalid", "auth", "billing") else logging.WARN
            logger.log(level, "new chat: no answer (%s)", error.kind)
            return self._not_answered(data, translate("provider_failure", data.language))

        text = reply.text.strip() + self._laws_shown(reply, data.language)
        if notice is not None:
            text = f"{notice}\n\n{text}"
        return self._result(
            data, text, ai_generated=True, model=self._engine.model, question_counted=counted
        )

    def _free_courtesy(self, data: ChatOrchestratorInput, words: str) -> bool:
        """A message that only greets or thanks is answered and not counted (owner,
        30 Dec 2026), up to [MAX_FREE_COURTESIES] a day: each one still has its cost."""
        if self._budget is None or data.quota_exempt or data.photo_context is not None:
            return False
        if 0 in (data.user_monthly_limit, data.user_weekly_limit, data.user_daily_limit):
            return False  # no questions at all in this plan: nothing is free either
        return is_only_courtesy(words) and (
            self._budget.admit_feature(
                owner_id=data.owner_id, kind=COURTESY_KIND, limit=MAX_FREE_COURTESIES
            )
            is None
        )

    def keep_warm(self) -> bool:
        """Every 48 minutes (vercel.json), whoever is writing or not: True when the instructions
        were still there, False when this call had to pay them again."""
        began = time.perf_counter()
        usage = self._engine.keep_warm()
        self._note(usage, began, "ok", purpose="new_chat_warm")
        return usage.cache_read_tokens > 0

    # --- the call ---------------------------------------------------------------------------

    def _ask(
        self, data: ChatOrchestratorInput, request: NewChatRequest, started: float
    ) -> NewChatReply:
        try:
            return self._call(request, started)
        except NewChatError as error:
            failed_after = time.monotonic() - started
            if error.kind == "personal_data" and request.history:
                # An earlier message may hold what could not be covered: without the history
                # this chat would stay blocked for ever. Nothing had left, nothing was paid.
                return self._call(replace(request, history=()), started)
            if error.kind == "busy" and failed_after < RETRY_IF_FAILED_WITHIN_SECONDS:
                return self._call(request, started)
            raise

    def _call(self, request: NewChatRequest, started: float) -> NewChatReply:
        left = TURN_SECONDS - MAX_SILENCE_SECONDS - (time.monotonic() - started)
        if left < MIN_SECONDS:
            raise NewChatError("timeout")
        began = time.perf_counter()
        try:
            reply = self._engine.answer(replace(request, max_seconds=min(MAX_SECONDS, left)))
        except NewChatError as error:
            self._note(error.usage, began, _OUTCOMES.get(error.kind, "error"))
            raise
        self._note(reply.usage, began, "ok" if reply.complete else "length")
        return reply

    def _note(
        self,
        usage: NewChatUsage | None,
        began: float,
        outcome: str,
        purpose: str = "new_chat",
    ) -> None:
        """What the provider was paid, also for a call that gave nothing."""
        spent = usage or NewChatUsage(model=self._engine.model)
        if spent.total_tokens and self._budget is not None:
            self._budget.note_usage(
                spent.model,
                spent.total_tokens,
                prompt_tokens=spent.prompt_tokens,
                completion_tokens=spent.output_tokens,
                cached_prompt_tokens=spent.cache_read_tokens,
                cache_write_tokens=spent.cache_write_tokens,
            )
        store_usage_event(
            self._usage,
            LlmUsageEvent(
                model=spent.model,
                purpose=purpose,
                prompt_tokens=spent.prompt_tokens,
                completion_tokens=spent.output_tokens,
                cached_prompt_tokens=spent.cache_read_tokens,
                cache_write_tokens=spent.cache_write_tokens,
                total_tokens=spent.total_tokens,
                duration_ms=int((time.perf_counter() - began) * 1000),
                outcome=outcome,
            ),
        )

    # --- what the engine receives -----------------------------------------------------------

    def _request(self, data: ChatOrchestratorInput, words: str) -> NewChatRequest:
        today = data.today or datetime.now(UTC).date()
        country, town = self._residence(data.owner_id)
        pet_name = data.pet_name.strip().lower()
        known = [*data.owner_names, *([town] if town else [])]
        return NewChatRequest(
            text=self._with_document(words, data),
            record=self._record(data, words, today),
            history=_history(data),
            country=country or data.country,
            language=data.language,
            known_personal_data=tuple(k for k in known if k.strip().lower() != pet_name),
            today=today,
            max_silence_seconds=MAX_SILENCE_SECONDS,
        )

    @staticmethod
    def _with_document(words: str, data: ChatOrchestratorInput) -> str:
        document = (data.photo_context or "").strip()
        if not document:
            return words
        heading = translate("new_chat_document_text", data.language)
        room = MAX_MESSAGE_CHARS - len(words) - len(heading) - 4
        if room < 200:
            return words
        if len(document) > room:
            document = document[: room - 1].rstrip() + "…"
        return f"{words}\n\n{heading}\n{document}".strip()

    def _residence(self, owner_id: str) -> tuple[str | None, str | None]:
        """The country (which laws) and the town (only to cover it) of the residence."""
        if not owner_id:
            return None, None
        try:
            location = self._locations.get(owner_id)
        except Exception:  # noqa: BLE001 - the chat answers with the language's country
            logger.warning("new chat: the residence could not be read")
            return None, None
        if location is None:
            return None, None
        return location.home_country_code, location.home_city

    def _record(self, data: ChatOrchestratorInput, words: str, today: date) -> NewChatRecord:
        pet = self._pets.get(data.pet_id)
        if pet is None or pet.owner_id != data.owner_id:
            # Already checked by the caller; the record is never read on trust.
            raise ValidationError("pet_profile not found")
        allowed = data.medical_record_consent is True
        condition = (
            data.body_condition if species_has_body_condition(pet.species, pet.breed) else None
        )
        # Never sent, whatever the engine does with the rest.
        pet = pet.model_copy(
            update={
                "microchip_number": None,
                "medical_record_consent": None,
                "notes": pet.notes if allowed else None,
            }
        )
        weighings = self._weighings_of(pet, today, MAX_WEIGHINGS if allowed else 1)
        if not allowed:
            return NewChatRecord(pet=pet, body_condition=condition, weighings=weighings)
        return NewChatRecord(
            pet=pet,
            record_allowed=True,
            body_condition=condition,
            weighings=weighings,
            entries=self._entries(pet.id, data, words),
            conditions=tuple(self._records.ongoing_conditions_for_pet(pet.id)),
            reminders=self._active_reminders(pet, today),
        )

    def _weighings_of(
        self, pet: PetProfile, today: date, limit: int
    ) -> tuple[WeightMeasurement, ...]:
        # One more than asked: a row with an impossible date is skipped, not shown.
        rows = self._weighings.recent_for_pet(pet.owner_id, pet.id, limit + 1)
        latest = latest_allowed_date(datetime(today.year, today.month, today.day, tzinfo=UTC))
        good = [r for r in rows if EARLIEST_WEIGHT_DATE <= r.measured_at <= latest]
        return tuple(good[-limit:])

    def _entries(
        self, pet_id: str, data: ChatOrchestratorInput, words: str
    ) -> tuple[NewChatEntry, ...]:
        found = self._records.entries_for_pet(pet_id, read_pending=data.owner_names)
        # A report to explain needs its whole table; otherwise the beginning is enough.
        explaining = bool(_NAMES_A_REPORT.search(words.lower()))
        entries: list[NewChatEntry] = []
        whole = MAX_EXPLAINED_DOCUMENTS if explaining else 0
        for event, text in found:
            if text:
                limit = MAX_EXPLAINED_DOCUMENT_CHARS if whole > 0 else MAX_DOCUMENT_SUMMARY_CHARS
                whole -= 1
                text = text if len(text) <= limit else text[:limit].rstrip() + "…"
            # The consent text does not mention the notes on an entry: they stay here.
            entries.append(NewChatEntry(event.model_copy(update={"notes": None}), text))
        return tuple(entries)

    def _active_reminders(self, pet: PetProfile, today: date) -> tuple[Reminder, ...]:
        active = [
            reminder
            for reminder in self._reminders.list_by_owner(pet.owner_id)
            if reminder.pet_id == pet.id and not reminder.is_done and _is_active(reminder, today)
        ]
        # The nearest to today first, so the ceiling drops the farthest.
        active.sort(key=lambda reminder: abs((reminder.due_date - today).days))
        return tuple(sorted(active[:MAX_REMINDERS], key=lambda reminder: reminder.due_date))

    # --- what the owner reads ---------------------------------------------------------------

    @staticmethod
    def _attachment_notice(data: ChatOrchestratorInput, words: str) -> str | None:
        if data.photo_reading_off:
            return notice_for(words, translate("photo_reading_off", data.language))
        if data.attachment_unreadable:
            return translate("file_unreadable", data.language)
        return None

    @staticmethod
    def _laws_shown(reply: NewChatReply, language: str) -> str:
        """The official pages of the laws the answer speaks of, when it does not already carry
        them (the app has no list of sources)."""
        lines = [_law_line(law) for law in reply.laws if not _already_linked(law, reply.text)]
        if not lines:
            return ""
        heading = translate("new_chat_official_text", language)
        return f"\n\n**{heading}**\n" + "\n".join(lines[:MAX_LAWS_SHOWN])

    def _not_answered(self, data: ChatOrchestratorInput, text: str) -> ChatOrchestratorResult:
        return self._result(
            data,
            text,
            ai_generated=False,
            model="natural-answer-guard",
            confidence="low",
            state=ConversationState.RETRIEVAL_FAILURE,
        )

    def _result(
        self,
        data: ChatOrchestratorInput,
        text: str,
        *,
        ai_generated: bool,
        model: str,
        confidence: str = "medium",
        state: ConversationState = ConversationState.ADEQUATE_EVIDENCE_FOUND,
        question_counted: bool = False,
    ) -> ChatOrchestratorResult:
        return self._echo(
            ChatOrchestratorResult(
                answer=text,
                mode="natural",
                confidence=confidence,
                ai_generated=ai_generated,
                provider="anthropic" if ai_generated else "rule-based",
                model=model,
                state=state,
                question_counted=question_counted,
            ),
            data,
        )

    @staticmethod
    def _echo(
        result: ChatOrchestratorResult, data: ChatOrchestratorInput
    ) -> ChatOrchestratorResult:
        """The caller writes these back on the conversation: the new chat does not use them, and
        must not lose them (the chat of today may answer the next message). A question of the
        old chat left open (consent, safety) is closed: nobody here will read its answer."""
        return result.model_copy(
            update={
                "situation_model": data.situation_model,
                "interview_turns_used": data.interview_turns_used,
                "medical_record_consent": data.medical_record_consent,
                "awaiting_medical_record_consent": False,
                "awaiting_safety_clarification": False,
                "safety_clarification_category": None,
            }
        )


_OUTCOMES = {"busy": "rate_limited", "billing": "billing_error"}


def _history(data: ChatOrchestratorInput) -> tuple[NewChatTurn, ...]:
    turns: list[NewChatTurn] = []
    for message in data.conversation_history:
        text = message.content.strip()
        if message.role == "user":
            if text:
                turns.append(NewChatTurn(from_owner=True, text=text))
            continue
        if text in _PERSONAL_DATA_NOTICES:
            # The message it refused is the one with the personal data: it goes too.
            if turns and turns[-1].from_owner:
                turns.pop()
            continue
        if text and text not in _FAILURE_NOTICES:
            turns.append(NewChatTurn(from_owner=False, text=text))
    return tuple(turns)


def _is_active(reminder: Reminder, today: date) -> bool:
    if reminder.kind == "recurring" and reminder.due_date <= today:
        return True
    if reminder.kind == "course" and reminder.course_duration_days:
        end = reminder.due_date + timedelta(days=reminder.course_duration_days - 1)
        if reminder.due_date <= today <= end:
            return True
    return today - OVERDUE_WINDOW <= reminder.due_date <= today + UPCOMING_WINDOW


def _already_linked(law: NewChatLaw, text: str) -> bool:
    return not law.notice and any(link in text for link in law.links)


def _law_line(law: NewChatLaw) -> str:
    link = f": {law.links[0]}" if law.links else ""
    notice = f" ({law.notice})" if law.notice else ""
    return f"- {law.name}{link}{notice}"
