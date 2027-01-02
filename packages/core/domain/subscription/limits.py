from datetime import datetime

from pydantic import BaseModel, ConfigDict, computed_field

from packages.core.domain.subscription.models import Subscription, SubscriptionPlan


class PlanLimits(BaseModel):
    """What one plan allows. The single source of the numbers: the app reads
    them from `/subscription/status`, it never keeps its own copy."""

    model_config = ConfigDict(frozen=True)

    max_pets: int
    max_chats_per_pet: int
    # Questions per CALENDAR MONTH for the whole account (the owner's own month, from the
    # phone's offset; the server counts them from its daily counters). Default approved
    # on 2026-12-30, editable in the admin portal. There is no daily cap on questions.
    monthly_questions: int
    # Questions per calendar WEEK for the whole account: Friday 06:00 to the next Friday 06:00
    # on the owner's clock (WEEKLY_QUESTIONS below). So nobody spends a whole month in a week.
    weekly_questions: int
    max_devices: int
    # Answers per calendar MONTH written by Claude Sonnet, the "older brother" that takes
    # over from Haiku when the owner is not satisfied with its answer (owner
    # decision 2026-11-10, plan "fratello maggiore"; monthly since 2026-12-13). Beyond it
    # Haiku answers. 0 = none. Counted on the owner's own month, like the questions.
    monthly_sonnet_answers: int = 0
    # Where these limits come from: "plus", "pro", "ultra", "trial" (the free
    # trial, with Pro's allowances) or "none" (no access). Lets the chat tell
    # an owner at the limit which plan goes beyond it.
    source: str = "none"

    # solo per le app installate prima del 13/12/2026; togliere quando la versione minima le
    # supera. Quelle app leggono `daily_questions` come numero intero obbligatorio (se manca,
    # il caricamento dello stato fallisce e il proprietario resta fuori dal paywall). Il valore
    # è il tetto SETTIMANALE: una vecchia app non mostra mai un numero più piccolo di quanto
    # consentono le regole nuove. Le altre chiavi vecchie (`daily_questions_per_chat`) le
    # leggevano con tolleranza e non servono.
    @computed_field  # type: ignore[prop-decorator]
    @property
    def daily_questions(self) -> int:
        return self.weekly_questions

    @property
    def upgrade_to(self) -> str | None:
        """The plan one step above, for an owner who has reached a limit; None
        for Ultra, and for the trial, which is not a plan to move up from."""
        return UPGRADE_PATH.get(self.source)


# The plan an owner at the limit is pointed to. The trial and Ultra have none.
UPGRADE_PATH: dict[str, str] = {
    SubscriptionPlan.PLUS: SubscriptionPlan.PRO,
    SubscriptionPlan.PRO: SubscriptionPlan.ULTRA,
}

# Questions per week (Friday 06:00 to Friday 06:00), the owner's numbers (27/12/2026, confirmed
# on 01/01/2027) with the monthly caps below, which a full use reaches in less than four weeks.
# These are the DEFAULTS:
# the admin portal (Pricing) overrides the weekly and the monthly number of each plan.
WEEKLY_QUESTIONS: dict[str, int] = {
    SubscriptionPlan.PLUS: 34,
    SubscriptionPlan.PRO: 63,
    SubscriptionPlan.ULTRA: 107,
}

LIMITS_BY_PLAN: dict[str, PlanLimits] = {
    SubscriptionPlan.PLUS: PlanLimits(
        max_pets=2,
        max_chats_per_pet=3,
        monthly_questions=125,
        weekly_questions=WEEKLY_QUESTIONS[SubscriptionPlan.PLUS],
        max_devices=1,
        monthly_sonnet_answers=20,
        source=SubscriptionPlan.PLUS,
    ),
    SubscriptionPlan.PRO: PlanLimits(
        max_pets=5,
        max_chats_per_pet=4,
        monthly_questions=225,
        weekly_questions=WEEKLY_QUESTIONS[SubscriptionPlan.PRO],
        max_devices=2,
        monthly_sonnet_answers=45,
        source=SubscriptionPlan.PRO,
    ),
    SubscriptionPlan.ULTRA: PlanLimits(
        max_pets=12,
        max_chats_per_pet=6,
        monthly_questions=375,
        weekly_questions=WEEKLY_QUESTIONS[SubscriptionPlan.ULTRA],
        max_devices=5,
        monthly_sonnet_answers=100,
        source=SubscriptionPlan.ULTRA,
    ),
}

# The trial shows the product at its best: same allowances as Pro (and so is
# the public test, which reports everyone on Pro).
TRIAL_LIMITS = LIMITS_BY_PLAN[SubscriptionPlan.PRO].model_copy(update={"source": "trial"})

# Trial over and no plan: nothing can be created or asked, even by a route
# that forgot the access check.
NO_ACCESS_LIMITS = PlanLimits(
    max_pets=0,
    max_chats_per_pet=0,
    monthly_questions=0,
    weekly_questions=0,
    max_devices=1,
    source="none",
)

# How many pets one owner may keep in Ricordi (owner decision 2026-11-16: pets in
# Ricordi do not count towards the plan's pets, so this is what bounds what an
# account can pile up there). The same for every plan, so not in PlanLimits. This
# is only the DEFAULT: the deployment sets the real number with MEMORIAL_PETS_MAX
# (packages/shared/config/settings.py); the backend writes it into the database
# for the rule on the app's direct writes (plan_access_config.max_memorial_pets)
# and reports it on /subscription/status, so the app keeps no copy of its own.
DEFAULT_MAX_MEMORIAL_PETS = 30

# Anti-spam on the Mercatino, the same for every plan (so not in PlanLimits): the
# conversations one buyer may open in 24 hours. Replies never count.
MAX_NEW_MARKETPLACE_CONVERSATIONS_PER_DAY = 10


def effective_limits(
    subscription: Subscription,
    *,
    is_developer: bool,
    now: datetime | None = None,
    plan_limits: dict[str, PlanLimits] | None = None,
) -> PlanLimits | None:
    """The limits that apply to [subscription] right now; `None` means no
    limits (developer allowlist)."""
    if is_developer:
        return None
    resolved = plan_limits if plan_limits is not None else LIMITS_BY_PLAN
    if subscription.plan is not None:
        return resolved[subscription.plan]
    if subscription.is_trial_active(now=now):
        return resolved[SubscriptionPlan.PRO].model_copy(update={"source": "trial"})
    return NO_ACCESS_LIMITS
