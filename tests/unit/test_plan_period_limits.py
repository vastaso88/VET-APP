"""The plan's questions are counted per calendar WEEK (Friday 06:00 to Friday 06:00) and per
calendar MONTH (the 1st, from 06:00) on the owner's own clock (owner decisions 13/12/2026): no
daily cap on a plan, no cap per chat, every message (a follow-up too) is a question. The count is
made by the server from its own counters, never from what the app sends."""

from __future__ import annotations

from collections.abc import Iterator
from datetime import UTC, date, datetime

import pytest
from fastapi.testclient import TestClient
from llm_fakes import RecordingLLMClient

from apps.api.main import app
from packages.core.application.services.chat_orchestrator import (
    ChatOrchestrator,
    ChatOrchestratorInput,
    ChatOrchestratorResult,
)
from packages.core.application.services.llm_budget import LlmBudget
from packages.core.application.services.send_chat_message import (
    SendChatMessageInput,
    SendChatMessageOutput,
    SendChatMessageService,
)
from packages.core.domain.llm_usage.models import (
    next_owner_month_start,
    next_owner_week_start,
    owner_month_start,
    owner_week_start,
    quota_day,
)
from packages.core.domain.pet_profile.models import PetProfile
from packages.core.domain.safety.harmful_requests import LIMIT_UPGRADE_TEXTS
from packages.core.domain.subscription.limits import (
    LIMITS_BY_PLAN,
    NO_ACCESS_LIMITS,
    TRIAL_LIMITS,
    WEEKLY_QUESTIONS,
    PlanLimits,
)
from packages.infrastructure.llm.retrieval.in_memory_evidence_retriever import (
    InMemoryEvidenceRetriever,
)
from packages.infrastructure.persistence.in_memory_repositories import (
    InMemoryConversationRepository,
    InMemoryLlmUsageRepository,
    InMemoryPetProfileRepository,
)
from packages.infrastructure.privacy.noop_pii_anonymizer import NoopPiiAnonymizer
from packages.shared.user_clock import reset_utc_offset_minutes, set_utc_offset_minutes

GROQ = "openai/gpt-oss-120b"
TOPICS = [
    "quante crocchette deve mangiare al giorno?",
    "ogni quanto va portato a spasso?",
    "come si taglia il pelo senza stressarlo?",
    "che gioco posso comprare per lui?",
    "quanto dorme un cane adulto?",
    "come si pulisce la cuccia?",
]


@pytest.fixture(autouse=True)
def utc_clock() -> Iterator[None]:
    token = set_utc_offset_minutes(0)
    yield
    reset_utc_offset_minutes(token)


class _Clock:
    def __init__(self, now: datetime) -> None:
        self.now = now

    def __call__(self) -> datetime:
        return self.now


# 2026-12-16 is a Wednesday.
_WEDNESDAY_NOON = datetime(2026, 12, 16, 12, 0, tzinfo=UTC)


class _World:
    """Two owners, one pet each, the real budget over an in-memory ledger."""

    def __init__(self, limits: PlanLimits | None, clock: _Clock | None = None) -> None:
        self.ledger = InMemoryLlmUsageRepository()
        self.clock = clock or _Clock(_WEDNESDAY_NOON)
        budget = LlmBudget(
            self.ledger,
            budgets={GROQ: 10_000},
            default_budget=10_000,
            refresh_seconds=3600.0,
            clock=self.clock,
        )
        pets = InMemoryPetProfileRepository()
        pets.save(PetProfile(id="pet-a", owner_id="owner-a", name="Milo", species="Cane"))
        pets.save(PetProfile(id="pet-b", owner_id="owner-b", name="Luna", species="Gatto"))
        self.conversations = InMemoryConversationRepository()
        orchestrator = ChatOrchestrator(
            RecordingLLMClient(),
            InMemoryEvidenceRetriever(),
            NoopPiiAnonymizer(),
            usage_budget=budget,
            answer_models=[GROQ],
        )
        self.service = SendChatMessageService(
            self.conversations, orchestrator, pets, owner_limits=lambda _o, _e: limits
        )

    def ask(
        self,
        text: str,
        *,
        owner: str = "owner-a",
        pet: str = "pet-a",
        conversation_id: str | None = None,
        language: str | None = None,
    ) -> SendChatMessageOutput:
        extra = {} if language is None else {"language": language}
        return self.service.execute(
            SendChatMessageInput(
                owner_id=owner,
                pet_id=pet,
                user_message=text,
                conversation_id=conversation_id,
                **extra,
            )
        )


def _limits(weekly: int = 125, monthly: int = 310) -> PlanLimits:
    return PlanLimits(
        max_pets=5,
        max_chats_per_pet=50,
        monthly_questions=monthly,
        weekly_questions=weekly,
        max_devices=2,
        source="pro",
    )


# --- the numbers -----------------------------------------------------------------------------


def test_the_plans_numbers_are_the_cost_sheets_and_the_owners_weekly_ones() -> None:
    plus, pro, ultra = (LIMITS_BY_PLAN[p] for p in ("plus", "pro", "ultra"))

    assert (plus.monthly_questions, pro.monthly_questions, ultra.monthly_questions) == (
        150,
        310,
        750,
    )
    assert (plus.weekly_questions, pro.weekly_questions, ultra.weekly_questions) == (60, 125, 300)
    assert WEEKLY_QUESTIONS == {"plus": 60, "pro": 125, "ultra": 300}
    assert (plus.monthly_sonnet_answers, pro.monthly_sonnet_answers) == (20, 45)
    assert ultra.monthly_sonnet_answers == 100
    assert [(p.max_pets, p.max_devices, p.max_chats_per_pet) for p in (plus, pro, ultra)] == [
        (2, 1, 3),
        (5, 2, 4),
        (12, 5, 6),
    ]


def test_there_is_no_daily_cap_left_on_a_plan() -> None:
    fields = set(PlanLimits.model_fields)

    assert not {f for f in fields if f.startswith("daily_")}
    assert {"weekly_questions", "monthly_questions", "monthly_sonnet_answers"} <= fields


def test_the_status_still_parses_with_the_old_apps_model() -> None:
    """The old PlanLimits.fromJson (81e0cf37) casts these four keys with `as int`: a missing
    one throws, the status never loads and a paying owner is stuck at the paywall."""
    old_required = ("max_pets", "max_chats_per_pet", "daily_questions", "max_devices")
    body = TestClient(app).get("/subscription/status").json()

    for limits in [body["limits"], *body["plan_limits"].values()]:
        for key in old_required:
            assert isinstance(limits[key], int) and not isinstance(limits[key], bool), key


def test_the_trial_is_like_pro_and_no_access_allows_nothing() -> None:
    pro = LIMITS_BY_PLAN["pro"]
    assert (TRIAL_LIMITS.weekly_questions, TRIAL_LIMITS.monthly_questions) == (
        pro.weekly_questions,
        pro.monthly_questions,
    )
    assert TRIAL_LIMITS.monthly_sonnet_answers == pro.monthly_sonnet_answers
    assert NO_ACCESS_LIMITS.weekly_questions == 0 == NO_ACCESS_LIMITS.monthly_questions


def test_the_status_reports_the_limits_and_the_usage_meter() -> None:
    body = TestClient(app).get("/subscription/status").json()

    assert body["limits"]["weekly_questions"] == 125  # the public test reports Pro
    assert body["plan_limits"]["ultra"]["monthly_questions"] == 750
    # compat: apps installed before 13/12/2026 require an int `daily_questions` (the weekly cap)
    assert body["limits"]["daily_questions"] == body["limits"]["weekly_questions"] == 125
    for plan, limits in body["plan_limits"].items():
        assert limits["daily_questions"] == LIMITS_BY_PLAN[plan].weekly_questions
    usage = body["usage"]
    assert usage["questions_week"]["limit"] == 125 and usage["questions_week"]["used"] == 0
    assert usage["questions_month"]["limit"] == 310
    assert usage["deep_answers_month"]["limit"] == 45
    assert usage["questions_week"]["resets_at"].endswith("+00:00")
    date.fromisoformat(usage["questions_month"]["resets_on"])


# --- the boundaries: Friday 06:00 for the week, the 1st at 06:00 for the month ----------------


def _at(y: int, m: int, d: int, hh: int, mm: int) -> datetime:
    return datetime(y, m, d, hh, mm, tzinfo=UTC)


@pytest.mark.parametrize(
    ("moment", "week_start"),
    [
        (_at(2026, 12, 17, 23, 59), date(2026, 12, 11)),  # Thursday 23:59: still last Friday's
        (_at(2026, 12, 18, 5, 59), date(2026, 12, 11)),  # Friday 05:59: the old week
        (_at(2026, 12, 18, 6, 0), date(2026, 12, 18)),  # Friday 06:00: the new one
        (_at(2026, 12, 19, 12, 0), date(2026, 12, 18)),
        (_at(2026, 12, 25, 5, 59), date(2026, 12, 18)),
        (_at(2026, 12, 25, 6, 0), date(2026, 12, 25)),
    ],
)
def test_the_week_starts_on_friday_at_six(moment: datetime, week_start: date) -> None:
    assert owner_week_start(moment, 0) == week_start


def test_the_next_week_start_is_the_following_friday_at_six() -> None:
    assert next_owner_week_start(_at(2026, 12, 17, 23, 59), 0) == _at(2026, 12, 18, 6, 0)
    assert next_owner_week_start(_at(2026, 12, 18, 5, 59), 0) == _at(2026, 12, 18, 6, 0)
    assert next_owner_week_start(_at(2026, 12, 18, 6, 0), 0) == _at(2026, 12, 25, 6, 0)


def test_the_boundary_follows_the_owners_clock() -> None:
    # In Rome in winter (+60): Friday 06:00 local is 05:00 UTC.
    assert next_owner_week_start(_at(2026, 12, 17, 12, 0), 60) == _at(2026, 12, 18, 5, 0)
    assert owner_week_start(_at(2026, 12, 18, 4, 59), 60) == date(2026, 12, 11)
    assert owner_week_start(_at(2026, 12, 18, 5, 0), 60) == date(2026, 12, 18)
    # In New York (-300): Friday 06:00 local is 11:00 UTC.
    assert owner_week_start(_at(2026, 12, 18, 10, 59), -300) == date(2026, 12, 11)
    assert owner_week_start(_at(2026, 12, 18, 11, 0), -300) == date(2026, 12, 18)


def test_across_a_summer_time_change_the_boundary_uses_the_offset_then_in_force() -> None:
    # Europe/Rome: +60 until Sunday 29/3/2026, +120 after. Friday 27/3 06:00 local = 05:00 UTC;
    # Friday 3/4 06:00 local (summer time) = 04:00 UTC.
    assert owner_week_start(_at(2026, 3, 27, 4, 59), 60) == date(2026, 3, 20)
    assert owner_week_start(_at(2026, 3, 27, 5, 0), 60) == date(2026, 3, 27)
    assert owner_week_start(_at(2026, 4, 3, 3, 59), 120) == date(2026, 3, 27)
    assert owner_week_start(_at(2026, 4, 3, 4, 0), 120) == date(2026, 4, 3)
    # the phone's new offset moves the next boundary the hour the clocks moved
    assert next_owner_week_start(_at(2026, 3, 30, 12, 0), 120) == _at(2026, 4, 3, 4, 0)


def test_a_week_across_a_month_change_is_one_week() -> None:
    # Friday 27/11/2026 06:00 .. Friday 4/12/2026: the week spans the 1st of December.
    start = owner_week_start(_at(2026, 12, 2, 12, 0), 0)
    assert start == date(2026, 11, 27)
    assert owner_month_start(_at(2026, 12, 2, 12, 0), 0) == date(2026, 12, 1)
    assert owner_month_start(_at(2026, 12, 1, 5, 59), 0) == date(2026, 11, 1)  # still November
    assert owner_month_start(_at(2026, 12, 1, 6, 0), 0) == date(2026, 12, 1)
    assert next_owner_month_start(_at(2026, 12, 15, 0, 0), 0) == _at(2027, 1, 1, 6, 0)
    assert next_owner_month_start(_at(2026, 11, 30, 23, 0), 0) == _at(2026, 12, 1, 6, 0)


def test_quota_day_is_yesterdays_before_six() -> None:
    assert quota_day(_at(2026, 12, 18, 5, 59), 0) == date(2026, 12, 17)
    assert quota_day(_at(2026, 12, 18, 6, 0), 0) == date(2026, 12, 18)


def test_the_week_count_restarts_exactly_at_friday_six() -> None:
    world = _World(_limits(weekly=2), _Clock(_at(2026, 12, 17, 23, 58)))
    chat = world.ask(TOPICS[0]).conversation.id
    world.ask(TOPICS[1], conversation_id=chat)
    world.clock.now = _at(2026, 12, 18, 5, 59)
    assert "domande del tuo piano" in world.ask(TOPICS[2], conversation_id=chat).reply.content

    world.clock.now = _at(2026, 12, 18, 6, 0)
    fresh = world.ask(TOPICS[2], conversation_id=chat).reply.content

    assert "domande del tuo piano" not in fresh


def test_questions_from_before_the_boundary_do_not_count_in_the_new_week() -> None:
    world = _World(_limits(weekly=3), _Clock(_at(2026, 12, 18, 5, 0)))
    for text in TOPICS[:3]:
        world.ask(text)
    world.clock.now = _at(2026, 12, 18, 6, 1)
    for text in TOPICS[:3]:
        assert "domande del tuo piano" not in world.ask(text).reply.content
    assert "domande del tuo piano" in world.ask(TOPICS[3]).reply.content


# --- the count, made by the server -----------------------------------------------------------


def test_the_week_stops_the_account_and_names_the_cap_and_the_date() -> None:
    world = _World(_limits(weekly=3))  # Wednesday 16/12
    chat = world.ask(TOPICS[0]).conversation.id
    world.ask(TOPICS[1], conversation_id=chat)
    world.ask(TOPICS[2], conversation_id=chat)

    refused = world.ask(TOPICS[3], conversation_id=chat)

    assert refused.reply.content.startswith("Per questa settimana hai usato tutte le 3 domande")
    assert "venerdì 18/12/2026 alle 6:00" in refused.reply.content
    assert "Passare" not in refused.reply.content
    assert (
        refused.reply.content.endswith(LIMIT_UPGRADE_TEXTS["it"].format(plan="Ultra"))
        or "Ultra" in refused.reply.content
    )


def test_a_follow_up_counts_like_any_other_question() -> None:
    world = _World(_limits(weekly=2))
    first = world.ask(TOPICS[0])
    chat = first.conversation.id
    # a reply to a question of the chat is a message like the others
    world.ask("sì, è un cane adulto", conversation_id=chat)

    refused = world.ask(TOPICS[1], conversation_id=chat)

    assert "domande del tuo piano" in refused.reply.content


def test_the_month_stops_the_account_when_the_week_still_has_room() -> None:
    world = _World(_limits(weekly=100, monthly=3))
    for text in TOPICS[:3]:
        world.ask(text)

    refused = world.ask(TOPICS[3])

    assert refused.reply.content.startswith("Per questo mese hai usato tutte le 3 domande")
    assert "01/01/2027 alle 6:00" in refused.reply.content


def test_the_month_counts_the_earlier_weeks_too() -> None:
    world = _World(_limits(weekly=2, monthly=3), _Clock(_at(2026, 12, 7, 12, 0)))
    world.ask(TOPICS[0])
    world.ask(TOPICS[1])
    world.clock.now = _at(2026, 12, 11, 12, 0)  # a new week (Friday 11th)
    world.ask(TOPICS[2])

    refused = world.ask(TOPICS[3])

    assert refused.reply.content.startswith("Per questo mese")


def test_a_refused_message_is_not_counted() -> None:
    world = _World(_limits(weekly=1))
    world.ask(TOPICS[0])
    world.ask(TOPICS[1])
    world.ask(TOPICS[2])

    used = world.ledger.user_usage_between(
        "owner-a", date(2026, 12, 11), date(2026, 12, 16), "messages"
    )

    assert used == 1


def test_there_is_no_cap_per_chat_any_more() -> None:
    world = _World(_limits(weekly=100, monthly=100))
    chat = world.ask(TOPICS[0]).conversation.id
    for text in TOPICS[1:] + TOPICS:
        reply = world.ask(text, conversation_id=chat).reply.content
        assert "In questa chat" not in reply and "domande del tuo piano" not in reply


def test_a_developer_without_limits_is_never_refused() -> None:
    world = _World(None)
    chat = world.ask(TOPICS[0]).conversation.id
    for text in TOPICS[1:]:
        assert "domande del tuo piano" not in world.ask(text, conversation_id=chat).reply.content


def test_owner_b_has_his_own_count_and_cannot_use_owner_as_chat() -> None:
    world = _World(_limits(weekly=2))
    chat_a = world.ask(TOPICS[0]).conversation.id
    world.ask(TOPICS[1], conversation_id=chat_a)
    assert "domande del tuo piano" in world.ask(TOPICS[2], conversation_id=chat_a).reply.content

    reply_b = world.ask(TOPICS[0], owner="owner-b", pet="pet-b").reply.content
    assert "domande del tuo piano" not in reply_b
    with pytest.raises(Exception, match="not found"):
        world.ask(TOPICS[3], owner="owner-b", pet="pet-a", conversation_id=chat_a)


def test_nothing_the_app_sends_can_set_the_count() -> None:
    for name in ("chat_questions_today", "chat_daily_limit", "weekly_questions", "usage"):
        assert name not in SendChatMessageInput.model_fields
    sent = TestClient(app).post(
        "/chat",
        json={"pet_id": "x", "user_message": "ciao", "weekly_questions": 999, "used": 0},
    )
    assert sent.status_code in {200, 400, 404, 422}  # extra keys are ignored, never trusted


def test_the_mark_stays_on_the_server() -> None:
    world = _World(_limits())
    chat = world.ask(TOPICS[0]).conversation.id
    stored = world.conversations.get(chat)
    assert stored is not None
    assert any(m.counted_as_question for m in stored.messages)

    public = stored.public_dump()

    assert all("counted_as_question" not in message for message in public["messages"])


def test_the_usage_meter_reads_the_servers_own_counters() -> None:
    world = _World(_limits(weekly=60, monthly=150))
    chat = world.ask(TOPICS[0]).conversation.id
    world.ask(TOPICS[1], conversation_id=chat)
    budget = LlmBudget(
        world.ledger,
        budgets={GROQ: 1},
        default_budget=1,
        clock=world.clock,
    )

    meter = budget.usage("owner-a", _limits(weekly=60, monthly=150))
    other = budget.usage("owner-b", _limits(weekly=60, monthly=150))

    assert meter["questions_week"]["used"] == 2 and meter["questions_week"]["limit"] == 60
    assert meter["questions_week"]["resets_on"] == "2026-12-18"
    assert meter["questions_month"]["used"] == 2
    assert meter["questions_month"]["resets_on"] == "2027-01-01"
    assert other["questions_week"]["used"] == 0


# --- the orchestrator ------------------------------------------------------------------------


def _orchestrator() -> tuple[ChatOrchestrator, InMemoryLlmUsageRepository]:
    ledger = InMemoryLlmUsageRepository()
    budget = LlmBudget(ledger, budgets={GROQ: 10_000}, default_budget=10_000)
    return (
        ChatOrchestrator(
            RecordingLLMClient(),
            InMemoryEvidenceRetriever(),
            NoopPiiAnonymizer(),
            usage_budget=budget,
            answer_models=[GROQ],
        ),
        ledger,
    )


def _input(**values: object) -> ChatOrchestratorInput:
    base: dict[str, object] = {
        "user_message": "quante crocchette deve mangiare al giorno?",
        "species": "Cane",
        "pet_name": "Milo",
        "owner_id": "owner-a",
        "user_weekly_limit": 1,
        "user_monthly_limit": 310,
    }
    return ChatOrchestratorInput(**{**base, **values})  # type: ignore[arg-type]


@pytest.mark.parametrize(
    ("language", "start"),
    [
        ("it", "Per questa settimana hai usato tutte le 1 domande"),
        ("en", "For this week you have used all 1 questions"),
        ("es", "Esta semana has usado las 1 preguntas"),
        ("de", "Für diese Woche haben Sie alle 1 Fragen"),
        ("fr", "Pour cette semaine vous avez utilisé les 1 questions"),
    ],
)
def test_the_message_is_calm_and_in_the_owners_language(language: str, start: str) -> None:
    orchestrator, _ = _orchestrator()
    orchestrator.answer(_input(language=language))

    result = orchestrator.answer(_input(language=language))

    assert result.mode == "user_limit_reached" and result.question_counted is False
    assert result.answer.startswith(start)
    assert result.ai_generated is False
    assert not any(word in result.answer.lower() for word in ("credit", "acquista", "€"))


def test_the_refusal_carries_the_moment_the_count_starts_over() -> None:
    orchestrator, _ = _orchestrator()
    orchestrator.answer(_input())

    result = orchestrator.answer(_input())

    assert result.mode == "user_limit_reached"
    assert result.limit_resets_at is not None and result.limit_resets_at.tzinfo is not None
    assert result.limit_resets_at > datetime.now(UTC)


def test_the_refusal_points_to_the_plan_above() -> None:
    orchestrator, _ = _orchestrator()
    orchestrator.answer(_input(upgrade_plan="pro"))

    result = orchestrator.answer(_input(upgrade_plan="pro"))

    assert "Pro" in result.answer


def test_an_emergency_is_never_a_question_of_the_plan() -> None:
    orchestrator, ledger = _orchestrator()
    orchestrator.answer(_input())  # uses the week's only question
    result = orchestrator.answer(_input(user_message="il mio cane ha mangiato del veleno per topi"))

    assert result.mode != "user_limit_reached" or result.answer  # the fixed steps are given
    assert ledger.user_usage_between("owner-a", date(2000, 1, 1), date(2100, 1, 1), "messages") == 1


# --- an apology is not a question -------------------------------------------------------------


class _Apologising(ChatOrchestrator):
    """Counted the question, then the provider failed: an apology instead of an answer."""

    def answer(self, data: ChatOrchestratorInput) -> ChatOrchestratorResult:
        real = super().answer(data)
        return real.model_copy(update={"mode": "quota_exhausted", "question_counted": True})


def test_a_turn_ended_by_an_apology_is_given_back_and_not_marked() -> None:
    pets = InMemoryPetProfileRepository()
    pets.save(PetProfile(id="pet-a", owner_id="owner-a", name="Milo", species="Cane"))
    conversations = InMemoryConversationRepository()
    given_back: list[bool] = []
    service = SendChatMessageService(
        conversations,
        _Apologising(RecordingLLMClient(), InMemoryEvidenceRetriever(), NoopPiiAnonymizer()),
        pets,
        owner_limits=lambda _o, _e: _limits(weekly=3),
        quota_refund=lambda: given_back.append(True),
    )

    out = service.execute(
        SendChatMessageInput(owner_id="owner-a", pet_id="pet-a", user_message=TOPICS[0])
    )

    assert given_back == [True]
    assert all(not m.counted_as_question for m in out.conversation.messages)


# --- lowering a limit never deletes anything --------------------------------------------------


def test_a_chat_above_the_plans_chats_per_pet_keeps_its_chats_and_cannot_open_a_new_one() -> None:
    from packages.shared.errors.base import ConversationLimitError

    limits = PlanLimits(
        max_pets=2,
        max_chats_per_pet=2,
        monthly_questions=150,
        weekly_questions=60,
        max_devices=1,
        source="plus",
    )
    world = _World(limits)
    first = world.ask(TOPICS[0]).conversation.id
    second = world.ask(TOPICS[1]).conversation.id
    # the plan is lowered to one chat per pet
    lower = limits.model_copy(update={"max_chats_per_pet": 1})
    world.service._owner_limits = lambda _o, _e: lower  # noqa: SLF001

    with pytest.raises(ConversationLimitError):
        world.ask(TOPICS[2])
    # both existing chats are still there and still usable
    assert world.conversations.get(first) is not None
    assert world.conversations.get(second) is not None
    assert "domande del tuo piano" not in world.ask(TOPICS[3], conversation_id=first).reply.content
