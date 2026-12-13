"""The daily budget of the models, shared through the usage ledger.

Two kinds of budget, by what a model costs (pricing.py):

* a PAID model (Claude Haiku) is capped in EUROS, for all the paid models
  together: the day's spend is each token type times its price (an output
  token is 5 times an input token, a cache read a tenth of one), converted
  at LLM_USD_PER_EUR. `daily_cap_eur()` is the one place where the cap is
  decided (today a fixed LLM_DAILY_BUDGET_EUR, minimum 1 EUR a day);
* a model with no price (the local stand-in) has a tokens-per-day limit.

The same rules apply to both. The chat must not discover a limit by failing:

* under 80% of a model's budget (configurable) it is used normally;
* from 80% the rest is kept as a margin: of several models the ones under
  their share go first, and Sonnet leaves the answers to Haiku;
* at 100% the model is left alone until the counter resets; when no model
  is left (Claude has no reserve) the chat says so kindly, with the time to
  wait, instead of "servizio non disponibile";
* each owner has a daily number of messages (configurable), so one account
  cannot spend the quota of everyone else. The owner's day is their own:
  the counters start over at midnight on the clock of their phone (the
  offset the app sends, packages/shared/user_clock.py), while the models'
  token budgets above stay on the provider's day, UTC. Emergencies never
  reach this check: the fixed triage replies use no model.

The counters live in the ledger (Supabase in production, so every
serverless instance sees the same totals) and are re-read at most every
`refresh_seconds`; between reads this process adds its own calls locally.
"""

from __future__ import annotations

import asyncio
import logging
import time
from collections.abc import Callable, Iterator
from contextlib import contextmanager
from datetime import UTC, date, datetime, timedelta

from pydantic import BaseModel

from packages.core.application.ports.llm_usage_repository import LlmUsageRepository
from packages.core.domain.llm_usage.models import (
    ModelDailyUsage,
    next_day_start,
    next_owner_day_start,
    next_owner_month_start,
    next_owner_week_start,
    owner_day,
    owner_month_start,
    owner_week_start,
    quota_day,
)
from packages.core.domain.llm_usage.pricing import (
    DEFAULT_INFERENCE_GEO,
    DEFAULT_USD_PER_EUR,
    price_for,
    spend_usd,
)
from packages.core.domain.localization import translate
from packages.core.domain.subscription.limits import PlanLimits
from packages.shared.auth_context import get_identity_memo
from packages.shared.errors.base import ProviderError, QuotaExceededError, VetAppError
from packages.shared.user_clock import current_utc_offset_minutes

logger = logging.getLogger("vetgpt.budget")

DEFAULT_RESERVE_SHARE = 0.8

# The kinds in the owner's daily counters (chat_user_daily_usage_add_kind).
MESSAGES_KIND = "messages"
SONNET_KIND = "sonnet"


class QuotaExhausted(ProviderError):
    """Every model that could answer has used its day's tokens."""

    def __init__(self, retry_after_seconds: int) -> None:
        super().__init__(
            f"Daily model quota exhausted; retry in about {retry_after_seconds} seconds"
        )
        self.retry_after_seconds = max(60, int(retry_after_seconds))


class QuotaDenial(BaseModel):
    # "user_limit": this owner's messages for today are used up;
    # "models_exhausted": no model of the answer chain can answer today.
    reason: str
    retry_after_seconds: int
    # The number of the limit that was reached (a day's or a month's, see [period]).
    daily_limit: int = 0
    # "day": the counters start over at the owner's midnight (only the deployment default);
    # "week": on Friday at 06:00; "month": on the first of the next month (the plan's allowances,
    # since 2026-12-13).
    period: str = "day"
    # With period "week" or "month": the day the count starts over on the owner's clock,
    # so the message can name the date instead of a wait of days or weeks.
    resets_on: date | None = None
    # With period "week" or "month": the exact moment (UTC) the count starts over, so the app
    # keeps the chat's field closed until then.
    resets_at: datetime | None = None


def parse_budgets(value: str) -> dict[str, int]:
    """ "a=200000, b=500000" -> {"a": 200000, "b": 500000} (an env setting)."""
    budgets: dict[str, int] = {}
    for item in value.split(","):
        model, separator, amount = item.strip().partition("=")
        if separator and model.strip():
            try:
                budgets[model.strip()] = int(amount.strip().replace("_", ""))
            except ValueError:
                continue
    return budgets


_WAIT_WORDS: dict[str, tuple[str, str, str, str, str]] = {
    # a few minutes, minutes, hour, hours, and
    "it": ("pochi minuti", "minuti", "ora", "ore", "e"),
    "en": ("a few minutes", "minutes", "hour", "hours", "and"),
    "es": ("pocos minutos", "minutos", "hora", "horas", "y"),
    "de": ("wenigen Minuten", "Minuten", "Stunde", "Stunden", "und"),
    "fr": ("quelques minutes", "minutes", "heure", "heures", "et"),
}


def format_wait(seconds: int, locale: str = "it") -> str:
    """ "pochi minuti", "20 minuti", "2 ore", "2 ore e 20 minuti" (and the
    same in the chat's other languages)."""
    few, minutes_word, hour_word, hours_word, conjunction = _WAIT_WORDS.get(
        (locale or "it").split("-")[0].lower(), _WAIT_WORDS["it"]
    )
    minutes = max(1, round(seconds / 60))
    if minutes < 3:
        return few
    if minutes < 60:
        return f"{minutes} {minutes_word}"
    hours, rest = divmod(minutes, 60)
    unit = hour_word if hours == 1 else hours_word
    if rest < 5:
        return f"{hours} {unit}"
    return f"{hours} {unit} {conjunction} {rest} {minutes_word}"


_DATE_PATTERNS: dict[str, str] = {
    "it": "{d}/{m}/{y}",
    "es": "{d}/{m}/{y}",
    "fr": "{d}/{m}/{y}",
    "de": "{d}.{m}.{y}",
    "en": "{y}-{m}-{d}",
}


def format_reset_date(day: date | None, locale: str = "it") -> str:
    """The day a monthly count starts over, as digits in the chat's language ("01/01/2027",
    "1.1.2027", "2027-01-01"): no month names to translate, no ambiguity with a wait."""
    if day is None:
        return ""
    pattern = _DATE_PATTERNS.get((locale or "it").split("-")[0].lower(), _DATE_PATTERNS["it"])
    return pattern.format(d=f"{day.day:02d}", m=f"{day.month:02d}", y=day.year)


def format_wait_it(seconds: int) -> str:
    return format_wait(seconds, "it")


# Errors that say "the owner's request cannot be served as asked" (an id that is not theirs, a
# limit, a missing consent...): the owner's doing or state, never a reason to give a use back.
# Everything else (the provider, a bug, a database outage, a timeout) is ours.
_OWNERS_OWN_ERRORS: tuple[type[BaseException], ...] = (VetAppError,)


def is_our_failure(exc: BaseException) -> bool:
    """True when [exc] is a failure of ours or of a provider: the service could not do its
    work through no fault of the owner. A cancellation is the client leaving, not a failure:
    whoever hangs up keeps what was counted."""
    if isinstance(exc, asyncio.CancelledError | GeneratorExit | KeyboardInterrupt | SystemExit):
        return False
    if isinstance(exc, ProviderError):
        return True
    return not isinstance(exc, _OWNERS_OWN_ERRORS)


@contextmanager
def refund_if_our_failure(budget: LlmBudget | None) -> Iterator[None]:
    """For the body of a service that counted an allowance: when it fails through our fault
    the service itself gives the use back, however the request ends (the client may have left
    already, and then nobody else would). An error that is the owner's own (refused file, a
    limit) keeps the use; the same for anything after `commit_request_quota_uses`, which
    leaves nothing to give back."""
    try:
        yield
    except BaseException as exc:
        if budget is not None and is_our_failure(exc):
            budget.refund_request_quota_uses()
        raise


def require_feature_allowance(
    budget: LlmBudget | None,
    *,
    owner_id: str,
    kind: str,
    limit: int,
    exempt: bool = False,
    language: str = "it",
) -> None:
    """Raises QuotaExceededError when [owner_id] has used today's [limit] of
    [kind] ("vision", "summary"); counts the use otherwise.
    No budget, no limit or an exempt account: nothing happens."""
    if budget is None:
        return
    denial = budget.admit_feature(owner_id=owner_id, kind=kind, limit=limit, exempt=exempt)
    if denial is None:
        return
    raise QuotaExceededError(
        kind,
        limit=limit,
        retry_after_seconds=denial.retry_after_seconds,
        message=translate(
            f"quota_{kind}_exhausted",
            language,
            limit=limit,
            wait=format_wait(denial.retry_after_seconds, language),
        ),
    )


class LlmBudget:
    def __init__(
        self,
        repository: LlmUsageRepository,
        *,
        budgets: dict[str, int],
        default_budget: int,
        reserve_share: float = DEFAULT_RESERVE_SHARE,
        user_daily_limit: int = 0,
        refresh_seconds: float = 30.0,
        clock: Callable[[], datetime] | None = None,
        monotonic: Callable[[], float] = time.monotonic,
        daily_budget_eur: float | None = None,
        usd_per_eur: float = DEFAULT_USD_PER_EUR,
        inference_geo: str = DEFAULT_INFERENCE_GEO,
    ) -> None:
        self._repository = repository
        self._budgets = dict(budgets)
        # None = no euro cap: every model keeps its token budget (the old
        # behaviour, for callers that never set one).
        self._daily_budget_eur = (
            None if daily_budget_eur is None else max(0.0, float(daily_budget_eur))
        )
        self._usd_per_eur = usd_per_eur if usd_per_eur > 0 else DEFAULT_USD_PER_EUR
        # Where the paid models run (ANTHROPIC_INFERENCE_GEO): "us" costs 1.1
        # times the standard price. The same value the client sends.
        self._inference_geo = inference_geo
        self._default_budget = max(1, default_budget)
        self._reserve_share = reserve_share
        self._user_daily_limit = max(0, user_daily_limit)
        self._refresh_seconds = refresh_seconds
        self._clock = clock or (lambda: datetime.now(UTC))
        self._monotonic = monotonic
        self._known: dict[str, ModelDailyUsage] = {}
        self._known_day: date | None = None
        self._read_at: float | None = None
        for model in self._budgets:
            if self._euro_governed(model):
                logger.warning(
                    "llm budget: the token budget of %s is ignored, its spend is capped in euros",
                    model,
                )

    # --- what the budget knows -------------------------------------------------

    def daily_cap_eur(self) -> float | None:
        """The day's spending cap for the paid models, in euros (None: no euro
        cap). THE single place where the cap is decided: today the fixed
        LLM_DAILY_BUDGET_EUR (owner decision 2026-11-10: at least 1 EUR a day).
        The rule "6% of the paying customers' revenue, never under that
        minimum" (docs/marketing/04_business_plan_costi_margini.md §5) is not
        built: when it is, it replaces this body and nothing else."""
        return self._daily_budget_eur

    def euro_state(self, spent_eur: float) -> str:
        """The state of the day for a spend of [spent_eur] against the euro cap:
        "ok", "reserve" (past the reserve share) or "exhausted". The same
        thresholds the paid models are judged by, so the admin portal reports
        exactly what the chat does. "ok" when there is no euro cap."""
        cap = self.daily_cap_eur()
        if cap is None:
            return "ok"
        if spent_eur >= cap:
            return "exhausted"
        if spent_eur >= cap * self._reserve_share:
            return "reserve"
        return "ok"

    def _euro_governed(self, model: str) -> bool:
        """A paid model, while there is a euro cap: its budget is money."""
        return self._daily_budget_eur is not None and price_for(model).is_paid

    def _spend_eur(self, usage: ModelDailyUsage) -> float:
        return (
            spend_usd(
                price_for(usage.model),
                prompt_tokens=usage.prompt_tokens,
                completion_tokens=usage.completion_tokens,
                cached_prompt_tokens=usage.cached_prompt_tokens,
                cache_write_tokens=usage.cache_write_tokens,
                inference_geo=self._inference_geo,
            )
            / self._usd_per_eur
        )

    def spent_today_eur(self) -> float:
        """What the paid models have cost today, in euros (the ledger's totals
        plus this process's own calls since the last read)."""
        self._refresh()
        return sum(
            self._spend_eur(usage)
            for usage in self._known.values()
            if price_for(usage.model).is_paid
        )

    def budget_for(self, model: str) -> int:
        return self._budgets.get(model, self._default_budget)

    def used_today(self, model: str) -> int:
        self._refresh()
        usage = self._known.get(model)
        return usage.total_tokens if usage else 0

    def state(self, model: str) -> str:
        """ "ok", "reserve" (past the reserve share) or "exhausted"."""
        self._refresh()
        now = self._clock()
        usage = self._known.get(model)
        if usage is not None and usage.exhausted_until is not None and usage.exhausted_until > now:
            return "exhausted"
        if self._euro_governed(model):
            return self.euro_state(self.spent_today_eur())
        used = usage.total_tokens if usage else 0
        budget = self.budget_for(model)
        if used >= budget:
            return "exhausted"
        if used >= budget * self._reserve_share:
            return "reserve"
        return "ok"

    def retry_after_seconds(self, models: list[str]) -> int:
        """Seconds until the first of [models] can be used again."""
        now = self._clock()
        candidates = [next_day_start(now)]
        for model in models:
            usage = self._known.get(model)
            if usage is not None and usage.exhausted_until is not None:
                candidates.append(min(usage.exhausted_until, next_day_start(now)))
        earliest = min(candidates)
        return max(60, int((earliest - now).total_seconds()))

    # --- the provider's hooks ---------------------------------------------------

    def order(self, models: list[str]) -> list[str]:
        """[models] with the ones past their reserve share moved last and the
        exhausted ones dropped. Raises QuotaExhausted when none is left."""
        states = {model: self.state(model) for model in models}
        ordered = [m for m in models if states[m] == "ok"] + [
            m for m in models if states[m] == "reserve"
        ]
        if not ordered:
            raise QuotaExhausted(self.retry_after_seconds(models))
        if ordered[0] != models[0]:
            logger.warning(
                "llm budget: %s at %s of its daily budget, trying %s first",
                models[0],
                states[models[0]],
                ordered[0],
            )
        return ordered

    def note_usage(
        self,
        model: str,
        total_tokens: int,
        *,
        prompt_tokens: int | None = None,
        completion_tokens: int = 0,
        cached_prompt_tokens: int = 0,
        cache_write_tokens: int = 0,
    ) -> None:
        """Adds a call this process just made, ahead of the next refresh.

        The parts of the call are what the euro spend is made of. Told only
        the total, the call is counted as plain input: an undercount next to
        output tokens, but real calls always give their parts."""
        self._refresh()
        usage = self._known.get(model)
        if usage is None:
            usage = ModelDailyUsage(day=self._today(), model=model)
            self._known[model] = usage
        total = max(0, total_tokens)
        completion = max(0, completion_tokens)
        prompt = max(0, total - completion) if prompt_tokens is None else max(0, prompt_tokens)
        usage.total_tokens += total
        usage.prompt_tokens += prompt
        usage.completion_tokens += completion
        usage.cached_prompt_tokens += max(0, cached_prompt_tokens)
        usage.cache_write_tokens += max(0, cache_write_tokens)
        usage.calls += 1

    # --- admission of a chat turn ---------------------------------------------------

    def admit(
        self,
        *,
        owner_id: str,
        models: list[str],
        exempt: bool = False,
        user_daily_limit: int | None = None,
        user_monthly_limit: int | None = None,
        user_weekly_limit: int | None = None,
        counts_as_question: bool = True,
    ) -> QuotaDenial | None:
        """Checked once per turn, before anything that may call a model and
        after the fixed emergency replies. Counts the owner's message only
        when the turn is admitted.

        A plan limits the questions per calendar WEEK ([user_weekly_limit], Friday 06:00 to the
        next Friday 06:00) and per calendar MONTH ([user_monthly_limit]), both on the owner's
        own clock; there is
        no daily cap on a plan (owner decision 2026-12-13). Every message counts, a reply that
        continues a topic like any other. The counts are made here from the owner's daily
        counters (today's, atomic, plus the earlier days of the week and of the month), never
        from what the app sends. 0 means "none allowed" (an owner without access).

        [user_daily_limit] is only the deployment-wide default for a caller without a plan
        (CHAT_DAILY_MESSAGE_LIMIT_PER_USER); it applies when no weekly or monthly limit is given.

        [counts_as_question] is False only for a fixed emergency reply: it is never a question
        of the plan, but the models' quota still applies."""
        try:
            self.order(models)
        except QuotaExhausted as exc:
            return QuotaDenial(
                reason="models_exhausted", retry_after_seconds=exc.retry_after_seconds
            )
        planned = user_monthly_limit is not None or user_weekly_limit is not None
        limit = self._user_daily_limit if user_daily_limit is None else user_daily_limit
        unlimited = not planned and user_daily_limit is None and self._user_daily_limit <= 0
        if exempt or unlimited or not owner_id or not counts_as_question:
            return None
        now = self._clock()
        offset = current_utc_offset_minutes()
        # A plan counts on the quota day (from 06:00), the default on the plain day.
        day = quota_day(now, offset) if planned else owner_day(now, offset)
        try:
            today_count = self._repository.add_user_message(owner_id, day)
            week_count = month_count = today_count
            if user_weekly_limit is not None:
                week_count += self._used_earlier(
                    owner_id, now, offset, MESSAGES_KIND, owner_week_start(now, offset)
                )
            if user_monthly_limit is not None:
                month_count += self._used_earlier(
                    owner_id, now, offset, MESSAGES_KIND, owner_month_start(now, offset)
                )
        except Exception:  # noqa: BLE001 - fail open: a ledger outage must not block owners
            logger.exception("llm budget: could not count the owner's message")
            return None
        denial: QuotaDenial | None = None
        if user_monthly_limit is not None and month_count > user_monthly_limit:
            denial = self._period_denial("user_limit", "month", now, offset, user_monthly_limit)
        elif user_weekly_limit is not None and week_count > user_weekly_limit:
            denial = self._period_denial("user_limit", "week", now, offset, user_weekly_limit)
        elif not planned and today_count > limit:
            denial = QuotaDenial(
                reason="user_limit",
                retry_after_seconds=self._seconds_until_owner_midnight(now, offset),
                daily_limit=limit,
            )
        if denial is not None:
            # A refused message is not a use: the count it added is taken back at once.
            self._give_back(owner_id, day, MESSAGES_KIND)
            return denial
        self._reserve(owner_id, day, MESSAGES_KIND)
        return None

    def usage(self, owner_id: str, limits: PlanLimits) -> dict[str, dict[str, object]]:
        """What the owner has used of the plan's allowances, for the usage meter
        (`/subscription/status`): questions this week and this month, deep (Sonnet) answers
        this month, each with its cap and the day it starts over. Read only: nothing is
        counted. Counts come from the server's own counters."""
        now = self._clock()
        offset = current_utc_offset_minutes()
        today = quota_day(now, offset)
        week_start = owner_week_start(now, offset)
        month_start = owner_month_start(now, offset)

        def used(kind: str, first: date) -> int:
            try:
                return self._repository.user_usage_between(owner_id, first, today, kind)
            except Exception:  # noqa: BLE001 - the meter must never break the status
                logger.warning("llm budget: could not read the usage meter", exc_info=False)
                return 0

        def reset(moment: datetime) -> str:
            return (moment.astimezone(UTC) + timedelta(minutes=offset)).date().isoformat()

        return {
            "questions_week": {
                "used": used(MESSAGES_KIND, week_start),
                "limit": limits.weekly_questions,
                "resets_on": reset(next_owner_week_start(now, offset)),
                "resets_at": next_owner_week_start(now, offset).isoformat(),
            },
            "questions_month": {
                "used": used(MESSAGES_KIND, month_start),
                "limit": limits.monthly_questions,
                "resets_on": reset(next_owner_month_start(now, offset)),
            },
            "deep_answers_month": {
                "used": used(SONNET_KIND, month_start),
                "limit": limits.monthly_sonnet_answers,
                "resets_on": reset(next_owner_month_start(now, offset)),
            },
        }

    def admit_feature(
        self, *, owner_id: str, kind: str, limit: int, exempt: bool = False
    ) -> QuotaDenial | None:
        """The owner's daily allowance of one feature that calls a model
        (security audit BE-4/LLM-4): counts the use and refuses past
        [limit]. Same ledger and exemptions as the messages."""
        if exempt or limit <= 0 or not owner_id:
            return None
        now = self._clock()
        offset = current_utc_offset_minutes()
        day = owner_day(now, offset)
        try:
            count = self._repository.add_user_usage(owner_id, day, kind)
        except Exception:  # noqa: BLE001 - fail open: a ledger outage must not block owners
            logger.exception("llm budget: could not count the owner's %s use", kind)
            return None
        if count > limit:
            self._give_back(owner_id, day, kind)
            return QuotaDenial(
                reason=f"{kind}_limit",
                retry_after_seconds=self._seconds_until_owner_midnight(now, offset),
                daily_limit=limit,
            )
        self._reserve(owner_id, day, kind)
        return None

    def admit_sonnet(
        self,
        *,
        owner_id: str,
        limit: int | None,
        model: str | None = None,
        exempt: bool = False,
    ) -> QuotaDenial | None:
        """May Claude Sonnet write this answer? None: yes, and it is counted
        against the owner's allowance of this month. A denial is not an error for
        the owner: Haiku writes the answer instead and nobody is told.

        [limit] is the plan's allowance per calendar month (PlanLimits.monthly_sonnet_answers);
        None means no limit (a developer account), 0 none at all. [model] is
        the Sonnet model: while the euro cap of the day is past its reserve
        share the dearer model goes first, so Sonnet is refused and Haiku
        keeps the margin. The allowance is not spent on a refusal.

        Unlike the questions this FAILS CLOSED: if the ledger cannot be read
        or written the answer is Haiku's, since an expensive model must never
        be left unmetered by an outage (or by the SQL not being run yet,
        scripts/setup/chat_usage_sonnet_followups.sql)."""
        now = self._clock()
        offset = current_utc_offset_minutes()
        wait = self._seconds_until_owner_midnight(now, offset)
        if model is not None and self.state(model) != "ok":
            return QuotaDenial(reason="sonnet_budget", retry_after_seconds=wait)
        if exempt or limit is None:
            return None
        if limit <= 0 or not owner_id:
            return QuotaDenial(reason="sonnet_limit", retry_after_seconds=wait, daily_limit=0)
        day = quota_day(now, offset)
        try:
            count = self._repository.add_user_usage(owner_id, day, SONNET_KIND)
            count += self._used_earlier(
                owner_id, now, offset, SONNET_KIND, owner_month_start(now, offset)
            )
        except Exception:  # noqa: BLE001 - fail closed: Haiku answers
            logger.exception("llm budget: could not count the owner's Sonnet answer")
            return QuotaDenial(reason="sonnet_ledger", retry_after_seconds=wait, daily_limit=limit)
        if count > limit:
            self._give_back(owner_id, day, SONNET_KIND)
            return self._period_denial("sonnet_limit", "month", now, offset, limit)
        self._reserve(owner_id, day, SONNET_KIND)
        return None

    # --- giving a use back ----------------------------------------------------------

    @staticmethod
    def _reserve(owner_id: str, day: date, kind: str) -> None:
        """Remembers, for the request being served, that this use was counted: if the request
        fails through no fault of the owner it is given back (`refund_request_quota_uses`).
        Outside a request (a job, a test calling the service directly) nothing is remembered."""
        memo = get_identity_memo()
        if memo is not None:
            memo.note_quota_use((owner_id, day, kind))

    def _give_back(self, owner_id: str, day: date, kind: str) -> None:
        try:
            self._repository.remove_user_usage(owner_id, day, kind)
        except Exception:  # noqa: BLE001 - the ledger must never take a request down
            # Kind only: no owner, no counts. Without scripts/setup/chat_usage_refund.sql
            # the call fails here and the counter stays as it was.
            logger.warning("llm budget: could not give back a %s use", kind, exc_info=False)

    def refund_request_quota_uses(self) -> int:
        """Gives back every use counted so far in the request being served (the owner received
        nothing for them): a question, a photo reading, a summary, a Sonnet answer. The
        model spend (llm_usage) is NOT touched: money already spent stays counted.
        Each use is returned once, however many times this is called. Returns how many."""
        memo = get_identity_memo()
        if memo is None:
            return 0
        uses = memo.take_quota_uses()
        for owner_id, day, kind in uses:
            self._give_back(owner_id, day, kind)
        return len(uses)

    def commit_request_quota_uses(self) -> int:
        """The result is saved or handed over: every use counted so far in this request becomes
        final. From here nobody can give it back, not even a failure that comes after (a 500
        while building the response, the client having left): otherwise a client could send a
        question, hang up, and read the saved answer for free. Returns how many."""
        memo = get_identity_memo()
        return len(memo.take_quota_uses()) if memo is not None else 0

    # --- internals ------------------------------------------------------------------

    def _used_earlier(
        self, owner_id: str, now: datetime, offset: int, kind: str, first: date
    ) -> int:
        """The uses of [kind] counted from [first] (the start of the owner's week or month) to
        YESTERDAY: today's are the atomic counter the caller just raised. One aggregate over at
        most 30 counters."""
        today = quota_day(now, offset)
        if today <= first:
            return 0
        return self._repository.user_usage_between(owner_id, first, today - timedelta(days=1), kind)

    @staticmethod
    def _period_denial(
        reason: str, period: str, now: datetime, offset: int, limit: int
    ) -> QuotaDenial:
        """The refusal of a weekly or monthly allowance: it starts over on Friday at 06:00, or on
        the first of next month, on the owner's clock."""
        reset = (
            next_owner_week_start(now, offset)
            if period == "week"
            else next_owner_month_start(now, offset)
        )
        local = reset.astimezone(UTC) + timedelta(minutes=offset)
        return QuotaDenial(
            reason=reason,
            retry_after_seconds=max(60, int((reset - now).total_seconds())),
            daily_limit=limit,
            period=period,
            resets_on=local.date(),
            resets_at=reset.astimezone(UTC),
        )

    @staticmethod
    def _seconds_until_owner_midnight(now: datetime, offset_minutes: int) -> int:
        """When the owner's counters start over: their own midnight, from the
        offset their phone sent (0 = UTC). Never under a minute."""
        return max(60, int((next_owner_day_start(now, offset_minutes) - now).total_seconds()))

    def _today(self) -> date:
        return self._clock().astimezone(UTC).date()

    def _refresh(self) -> None:
        today = self._today()
        fresh = (
            self._read_at is not None
            and self._known_day == today
            and self._monotonic() - self._read_at < self._refresh_seconds
        )
        if fresh:
            return
        try:
            rows = self._repository.usage_for_day(today)
        except Exception:  # noqa: BLE001 - without the ledger, go on with what is known
            logger.exception("llm budget: could not read today's usage")
            rows = list(self._known.values()) if self._known_day == today else []
        self._known = {row.model: row for row in rows}
        self._known_day = today
        self._read_at = self._monotonic()
