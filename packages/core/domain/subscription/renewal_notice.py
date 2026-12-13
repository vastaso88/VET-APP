"""The reminders before a plan renews: when each is due and what it says.

Two decisions. 25 November 2026: a service e-mail seven days before a yearly plan renews by
itself. 13 December 2026 (art. 65-bis of the Consumer Code): a second one thirty days before, the
yearly plan too, and the monthly plan at every renewal (one notice per month, for the next one).
Never for the trial, a team grant, a subscription that was cancelled or whose payment is failing.
Nothing is sold in them. An amount the store does not state is simply left out of the text: the
notice about the date goes anyway.

Days are counted in UTC, like the other e-mails of the server (`exit_notices/timing.py`). The
seven-day notice goes only on the day that is exactly seven days before: its subject says so.
The thirty-day ones target the day exactly thirty days before, but go at the first run that finds
them: a window of a few days exists only to recover a run that was missed, and what goes late is
counted (`NoticeKind.late_before_day`).
"""

from __future__ import annotations

import hashlib
from dataclasses import dataclass
from datetime import UTC, datetime, timedelta
from decimal import Decimal

from packages.core.domain.exit_notices import layout
from packages.core.domain.exit_notices.texts import first_word, format_date
from packages.core.domain.localization import SupportedLocale
from packages.core.domain.subscription.renewal_texts import (
    AMOUNT_CLAUSES,
    BODIES,
    BODY_30,
    PERIOD_WORDS_30,
    SUBJECT_30,
    SUBJECTS,
)
from packages.core.domain.subscription.store import (
    BillingPeriod,
    Store,
    StoreEntitlement,
    StorePrice,
    StoreState,
)

DAYS_BEFORE = 7

# How a booked reminder is written in the register of the store events (`store_events`). Each
# kind has its own, so that one never blocks the other.
EVENT_TYPE = "QUOKKA_RENEWAL_NOTICE"
EVENT_TYPE_30 = "QUOKKA_RENEWAL_NOTICE_30"

# The stores an owner really pays. The team's test grants have nothing to renew.
STORE_NAMES: dict[Store, str] = {Store.APPLE: "Apple", Store.GOOGLE: "Google"}


@dataclass(frozen=True)
class NoticeKind:
    name: str
    period: BillingPeriod
    event_type: str
    event_prefix: str
    # A booking of the same kind younger than this is about the same renewal, even if the store
    # moved its date by a few days. Monthly: a month is at least 28 days, so 27 and not 60.
    same_period: timedelta
    # The renewal is told when it expires in [first_day, last_day) days from today's UTC midnight.
    first_day: int
    last_day: int
    # A notice that goes when the renewal is less than this many days away is late (counted).
    # None: the kind has no promise of its own to be late for.
    late_before_day: int | None
    thirty_day_text: bool


YEARLY_7 = NoticeKind(
    "yearly_7",
    BillingPeriod.YEARLY,
    EVENT_TYPE,
    "renewal-notice",
    timedelta(days=60),
    DAYS_BEFORE,
    DAYS_BEFORE + 1,
    None,
    False,
)
# Yearly, 30 days: the day itself, or up to 8 days late (a missed run).
YEARLY_30 = NoticeKind(
    "yearly_30",
    BillingPeriod.YEARLY,
    EVENT_TYPE_30,
    "renewal-notice-30",
    timedelta(days=60),
    22,
    31,
    30,
    True,
)
# Monthly: one notice at every renewal, for the next. Its period is 28 to 31 days, so it goes on
# the first run after the store has renewed (from 27 days: the shortest month, plus slack).
MONTHLY = NoticeKind(
    "monthly",
    BillingPeriod.MONTHLY,
    EVENT_TYPE_30,
    "renewal-notice-30",
    timedelta(days=27),
    27,
    31,
    30,
    True,
)
KINDS: tuple[NoticeKind, ...] = (YEARLY_30, YEARLY_7, MONTHLY)

# Kept for the seven-day notice (and the tests written for it).
SAME_PERIOD = YEARLY_7.same_period


def _midnight(now: datetime) -> datetime:
    return now.astimezone(UTC).replace(hour=0, minute=0, second=0, microsecond=0)


def renewal_window(now: datetime, kind: NoticeKind) -> tuple[datetime, datetime]:
    """[start, end) of the expiry times that [kind] tells today."""
    midnight = _midnight(now)
    return midnight + timedelta(days=kind.first_day), midnight + timedelta(days=kind.last_day)


def is_late(expires_at: datetime, now: datetime, kind: NoticeKind) -> bool:
    """Whether a notice sent now gives less than the 30 days the law asks."""
    if kind.late_before_day is None:
        return False
    return expires_at < _midnight(now) + timedelta(days=kind.late_before_day)


def renewal_day(now: datetime) -> tuple[datetime, datetime]:
    """The day (UTC, from midnight to midnight) whose renewals are told seven days before."""
    return renewal_window(now, YEARLY_7)


def is_due(entitlement: StoreEntitlement, now: datetime, kind: NoticeKind = YEARLY_7) -> bool:
    """A subscription of a real store of the kind's period, active, renewing by itself, that
    expires in the kind's window."""
    if entitlement.expires_at is None:
        return False
    start, end = renewal_window(now, kind)
    return (
        entitlement.store in STORE_NAMES
        and entitlement.period == kind.period
        and entitlement.state == StoreState.ACTIVE
        and entitlement.auto_renew
        and start <= entitlement.expires_at < end
    )


def event_id(entitlement: StoreEntitlement, kind: NoticeKind = YEARLY_7) -> str:
    """The same for every run of the same renewal, so it can be booked only once. A digest: the
    store's identifier is not written twice."""
    day = entitlement.expires_at.date().isoformat() if entitlement.expires_at else ""
    key = f"{entitlement.store}:{entitlement.store_subscription_id}:{day}"
    return f"{kind.event_prefix}:" + hashlib.sha256(key.encode()).hexdigest()[:40]


# --------------------------------------------------------------------------- the words

_NBSP = " "
# (thousands, decimals) of each language.
_SEPARATORS: dict[SupportedLocale, tuple[str, str]] = {
    "it": (".", ","),
    "en": (",", "."),
    "es": (".", ","),
    "de": (".", ","),
    "fr": (_NBSP, ","),
}
_SYMBOLS = {"EUR": "€", "GBP": "£"}
# The dollars are told apart only in English; elsewhere the three-letter code says which one.
_ENGLISH_SYMBOLS = {**_SYMBOLS, "USD": "$", "AUD": "A$"}
_NO_DECIMALS = frozenset({"CLP", "ISK", "JPY", "KRW", "PYG", "UGX", "VND", "XAF", "XOF", "XPF"})


def format_price(price: StorePrice, language: SupportedLocale) -> str:
    """The store's amount, whole: «85,99 €», “€85.99”, “CHF 85.99”. It is written, never
    rounded and never converted."""
    amount = Decimal(price.micros) / 1_000_000
    digits = -int(amount.normalize().as_tuple().exponent)
    if price.currency not in _NO_DECIMALS:
        digits = max(digits, 2)
    thousands, decimals = _SEPARATORS[language]
    number = f"{amount:,.{max(digits, 0)}f}"
    number = number.replace(",", "\x00").replace(".", decimals).replace("\x00", thousands)
    if language == "en":
        symbol = _ENGLISH_SYMBOLS.get(price.currency)
        return f"{symbol}{number}" if symbol else f"{price.currency}{_NBSP}{number}"
    return f"{number}{_NBSP}{_SYMBOLS.get(price.currency, price.currency)}"


_CLOSING = " {titolare}, {contatto}."


def compose(
    language: SupportedLocale,
    *,
    first_name: str | None,
    renews_on: datetime,
    price: StorePrice | None,
    store: Store,
    kind: NoticeKind = YEARLY_7,
) -> tuple[str, list[str]]:
    """(subject, paragraphs). The closing «{titolare}, {contatto}.» is not in the body, as in the
    exit e-mails: the team signs, and the small line says the company and the contact once they
    are configured. With no name the greeting is «Ciao,». The text is cut into paragraphs before
    it is filled in, because a German date holds a full stop. With no amount ([price] None) the
    sentence about the charge is left out and the rest stays."""
    if kind.thirty_day_text and language not in BODY_30:
        language = "it"  # TESTO DA APPROVARE: until the translations are reviewed
    values = {
        "nome": first_word(first_name),
        "data_rinnovo": format_date(renews_on, language),
        "store": STORE_NAMES[store],
        "prezzo": format_price(price, language) if price is not None else "",
    }
    if kind.thirty_day_text:
        clause = AMOUNT_CLAUSES[language] if price is not None else ""
        values["addebito"] = clause.format(**values)
        values["periodo"] = PERIOD_WORDS_30[kind.period.value]
        values["giorno_prima"] = format_date(renews_on - timedelta(days=1), language)
        subject = SUBJECT_30[language].format(**values)
        body = BODY_30[language]
    else:
        subject = SUBJECTS[language]
        body = BODIES[language]
        if price is None:
            body = body.replace(AMOUNT_CLAUSES[language], "")
    body = body.removesuffix(_CLOSING)
    if not values["nome"]:
        body = body.replace(" {nome},", ",")
    return subject, [p.format(**values) for p in layout.split_paragraphs(body)]
