"""What one call to a language model cost, and the day's total per model.

Every call is recorded with its purpose, and the daily totals, shared by all
the server instances, drive the budget (llm_budget.py). Nothing here carries
the owner's words: counts only.
"""

from __future__ import annotations

from datetime import UTC, date, datetime, timedelta
from uuid import uuid4

from pydantic import BaseModel, Field

from packages.core.domain.common.entity import utc_now

# The local stand-in (LLM_PROVIDER=echo) under its own name in the ledger.
DEMO_MODEL = "demo-model"


def usage_day(moment: datetime) -> date:
    """The UTC calendar day a call is counted under, the same for every
    serverless instance."""
    return owner_day(moment, 0)


def next_day_start(moment: datetime) -> datetime:
    """Midnight UTC after [moment]: when the day counters start over."""
    return next_owner_day_start(moment, 0)


def owner_day(moment: datetime, offset_minutes: int) -> date:
    """The calendar day of [moment] on a clock [offset_minutes] ahead of UTC:
    the day the owner's own counters belong to."""
    return (moment.astimezone(UTC) + timedelta(minutes=offset_minutes)).date()


def next_owner_day_start(moment: datetime, offset_minutes: int) -> datetime:
    """The instant (UTC) of the next midnight on that clock: when the owner's
    daily counters start over. With a summer-time change before that midnight
    it is off by the hour the phone will correct on its next request."""
    local = moment.astimezone(UTC) + timedelta(minutes=offset_minutes)
    next_midnight = datetime(local.year, local.month, local.day, tzinfo=UTC) + timedelta(days=1)
    return next_midnight - timedelta(minutes=offset_minutes)


# The plan's allowances (questions per week and per month, deep answers per month) are counted
# on a "quota day" that starts at 06:00 on the owner's clock, not at midnight: the week then runs
# from Friday 06:00 to the next Friday 06:00 (owner decision 2026-12-13: the fresh allowance
# arrives before the weekend) and the month from the 1st at 06:00. One counter serves both, so
# every boundary is exact. The same clock logic as the owner's day: the phone's offset.
QUOTA_DAY_START_HOUR = 6
WEEK_START_WEEKDAY = 4  # Friday (Monday is 0)


def quota_day(moment: datetime, offset_minutes: int) -> date:
    """The quota day [moment] belongs to: the owner's calendar day, shifted so that it starts
    at 06:00 (at 05:59 it is still yesterday's)."""
    return owner_day(moment - timedelta(hours=QUOTA_DAY_START_HOUR), offset_minutes)


def _quota_day_start_utc(day: date, offset_minutes: int) -> datetime:
    return datetime(day.year, day.month, day.day, QUOTA_DAY_START_HOUR, tzinfo=UTC) - timedelta(
        minutes=offset_minutes
    )


def owner_week_start(moment: datetime, offset_minutes: int) -> date:
    """The Friday on which the owner's current week (Friday 06:00 to the next Friday 06:00)
    started: the first quota day of the week."""
    today = quota_day(moment, offset_minutes)
    return today - timedelta(days=(today.weekday() - WEEK_START_WEEKDAY) % 7)


def next_owner_week_start(moment: datetime, offset_minutes: int) -> datetime:
    """The instant (UTC) of the owner's next Friday 06:00: when the weekly counters start over."""
    friday = owner_week_start(moment, offset_minutes) + timedelta(days=7)
    return _quota_day_start_utc(friday, offset_minutes)


def owner_month_start(moment: datetime, offset_minutes: int) -> date:
    """The first quota day of the owner's current month (the 1st, from 06:00)."""
    return quota_day(moment, offset_minutes).replace(day=1)


def next_owner_month_start(moment: datetime, offset_minutes: int) -> datetime:
    """The instant (UTC) of the owner's next 1st at 06:00: when the monthly counters start
    over. Same summer-time caveat as `next_owner_day_start`."""
    first = owner_month_start(moment, offset_minutes)
    following = date(first.year + (first.month == 12), first.month % 12 + 1, 1)
    return _quota_day_start_utc(following, offset_minutes)


def estimate_tokens(text: str) -> int:
    """A provider-free estimate: about one token every 3.5 characters, which
    is close for Italian prose on the o200k tokenizer family (measured with
    tiktoken on the evaluation prompts, 2026-10-14). Used only where the
    provider reports no usage (the stand-in model, failures)."""
    return max(0, round(len(text) / 3.5))


class LlmUsageEvent(BaseModel):
    id: str = Field(default_factory=lambda: uuid4().hex)
    occurred_at: datetime = Field(default_factory=utc_now)
    model: str
    model_class: str = "main"
    purpose: str
    prompt_tokens: int = 0
    completion_tokens: int = 0
    cached_prompt_tokens: int = 0
    # Part of prompt_tokens that was written to the provider's prompt cache
    # (a premium over plain input). Kept in the daily totals only, see
    # scripts/setup/llm_usage_cache_writes.sql; the per-call row has no column.
    cache_write_tokens: int = 0
    total_tokens: int = 0
    duration_ms: int = 0
    # "ok", "length" (the reply hit max_tokens), "rate_limited", "error".
    outcome: str = "ok"

    @property
    def day(self) -> date:
        return usage_day(self.occurred_at)


class ModelDailyUsage(BaseModel):
    day: date
    model: str
    calls: int = 0
    prompt_tokens: int = 0
    completion_tokens: int = 0
    cached_prompt_tokens: int = 0
    # A database without llm_usage_cache_writes.sql has no such column: 0, and
    # the writes are then counted at the plain input price (a small undercount).
    cache_write_tokens: int = 0
    total_tokens: int = 0
    # Until when the model is left alone although its budget is not spent. Nothing
    # sets it any more (the provider with daily limits was removed on 2026-11-25);
    # the column is still read, so a row that has it keeps its meaning.
    exhausted_until: datetime | None = None
