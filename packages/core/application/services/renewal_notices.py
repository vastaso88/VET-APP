"""The e-mails before a plan renews (owner decisions of 25 November and 13 December 2026).

A service message, with the same machinery, the same switch (EMAIL_SENDING_ENABLED, off by
default) and the same rules as the exit e-mails (`notice_mailer`). Three kinds, see
`renewal_notice.KINDS`: yearly 30 days before (art. 65-bis of the Consumer Code), yearly 7 days
before, monthly at every renewal. For each renewal that is due:

  1. not booked yet for this renewal, for this kind (register of the store events, inserted
     once). The already-notified are dropped in bulk, page by page, before any store is asked;
  2. the owner may have a paid plan: an adult, or a minor with a parent's confirmation;
  3. the STORE is asked again, right then: still the same period, active, renewing, in the
     window. Whoever cancelled a minute ago gets nothing;
  4. the amount is the one the store states in that answer. If it does not state it (always for
     Apple) the notice goes without it: the date is what the law asks. No amount is ever
     computed or taken from the app;
  5. only then the notice is booked and written, in the language of the account.

Numbers only in the answer and in the logs: no address, no text, no id, no amount.
"""

from __future__ import annotations

import logging
from collections.abc import Callable
from datetime import datetime
from functools import partial

from packages.core.application.ports.renewal_notice_log import PAGE_SIZE, RenewalNoticeLog
from packages.core.application.ports.store_billing import (
    StoreEntitlementRepository,
    StoreRejectedError,
    StoreTemporaryError,
)
from packages.core.application.services.notice_mailer import (
    FAILED,
    SKIPPED,
    NoticeCounts,
    NoticeMailer,
    NoticeOutcome,
    Recipient,
    SendBudget,
    send_booked,
)
from packages.core.application.services.store_billing import (
    StoreBillingService,
    UnknownProductError,
)
from packages.core.domain.common.entity import utc_now
from packages.core.domain.exit_notices import layout
from packages.core.domain.localization import SUPPORTED_LOCALES
from packages.core.domain.subscription import renewal_notice
from packages.core.domain.subscription.renewal_notice import NoticeKind
from packages.core.domain.subscription.store import StoreEntitlement, StorePrice

logger = logging.getLogger(__name__)


class RenewalNoticeService:
    def __init__(
        self,
        billing: StoreBillingService,
        entitlements: StoreEntitlementRepository,
        log: RenewalNoticeLog,
        mailer: NoticeMailer,
        paid_plan_allowed: Callable[[str], bool],
    ) -> None:
        self._billing = billing
        self._entitlements = entitlements
        self._log = log
        self._mailer = mailer
        self._paid_plan_allowed = paid_plan_allowed

    def send_notices(
        self, now: datetime | None = None, budget: SendBudget | None = None
    ) -> NoticeCounts:
        """Never raises: the exit e-mails of the same run must not depend on this one. With
        sending off (or the wording not configured) it only counts: no store is asked."""
        now = now or utc_now()
        counts = NoticeCounts()
        try:
            due = self._due(now)
        except Exception:  # noqa: BLE001 - a read that failed is told as a number, never raised
            logger.warning("could not read the renewals", exc_info=False)
            counts.blocked = "read_failed"
            return counts
        counts.due = len(due)
        if not self._mailer.ready:
            counts.blocked = self._mailer.blocked_reason
            return counts
        budget = budget or SendBudget(len(due))
        for kind, entitlement in due:
            if budget.exhausted:
                counts.postponed += 1
                continue
            outcome = self._ask_the_store(kind, entitlement, now)
            if isinstance(outcome, NoticeOutcome):
                counts.add(outcome)
                continue
            renews_on, price = outcome
            sent_before = counts.sent
            keep_going = send_booked(
                self._mailer,
                entitlement.owner_id,
                now,
                partial(self._send, kind, entitlement, renews_on, price),
                book=partial(self._book, kind, entitlement, now),
                release=partial(
                    self._log.release,
                    entitlement.store,
                    renewal_notice.event_id(entitlement, kind),
                    entitlement.owner_id,
                    kind.event_type,
                ),
                counts=counts,
                budget=budget,
                languages=SUPPORTED_LOCALES,
            )
            if counts.sent > sent_before and renewal_notice.is_late(renews_on, now, kind):
                counts.late += 1
            if not keep_going:
                break
        if counts.late:
            logger.info("renewal notices sent with less than 30 days to go: %d", counts.late)
        return counts

    def _due(self, now: datetime) -> list[tuple[NoticeKind, StoreEntitlement]]:
        """What is due now, read in pages; those already booked for the period are dropped
        a page at a time with one question, not one per row."""
        due: list[tuple[NoticeKind, StoreEntitlement]] = []
        for kind in renewal_notice.KINDS:
            start, end = renewal_notice.renewal_window(now, kind)
            since = now - kind.same_period
            offset = 0
            while True:
                page = self._log.renewing_page(kind.period, start, end, offset, PAGE_SIZE)
                candidates = [e for e in page if renewal_notice.is_due(e, now, kind)]
                booked = self._log.booked_among(
                    kind.event_type,
                    [(str(e.store), e.store_subscription_id) for e in candidates],
                    since,
                )
                due.extend(
                    (kind, e)
                    for e in candidates
                    if (str(e.store), e.store_subscription_id) not in booked
                )
                if len(page) < PAGE_SIZE:
                    break
                offset += PAGE_SIZE
        return due

    def _ask_the_store(
        self, kind: NoticeKind, entitlement: StoreEntitlement, now: datetime
    ) -> tuple[datetime, StorePrice | None] | NoticeOutcome:
        """The day and the amount (None: the store does not state it) the store confirms now,
        or why nothing is sent."""
        try:
            if not self._paid_plan_allowed(entitlement.owner_id):
                return NoticeOutcome(SKIPPED, "paid_plan_not_allowed")
            purchase, product = self._billing.store_says(entitlement)
        except StoreTemporaryError:
            return NoticeOutcome(SKIPPED, "store_unavailable")
        except (StoreRejectedError, UnknownProductError):
            return NoticeOutcome(SKIPPED, "store_rejected")
        except Exception:  # noqa: BLE001 - one subscription must not stop the others
            logger.warning("could not check a renewal with its store", exc_info=False)
            return NoticeOutcome(FAILED, "exception")
        confirmed = entitlement.model_copy(
            update={
                "period": product.period,
                "state": purchase.state,
                "auto_renew": purchase.auto_renew,
                "expires_at": purchase.expires_at,
            }
        )
        if not renewal_notice.is_due(confirmed, now, kind) or confirmed.expires_at is None:
            return NoticeOutcome(SKIPPED, "not_renewing")
        return confirmed.expires_at, purchase.renewal_price

    def _book(self, kind: NoticeKind, entitlement: StoreEntitlement, now: datetime) -> bool:
        return self._entitlements.record_event(
            event_id=renewal_notice.event_id(entitlement, kind),
            store=entitlement.store,
            notification_type=kind.event_type,
            owner_id=entitlement.owner_id,
            store_subscription_id=entitlement.store_subscription_id,
            signed_at=now,
            outcome="notice_booked",
        )

    def _send(
        self,
        kind: NoticeKind,
        entitlement: StoreEntitlement,
        renews_on: datetime,
        price: StorePrice | None,
        recipient: Recipient,
    ) -> NoticeOutcome:
        def render() -> layout.RenderedEmail:
            subject, paragraphs = renewal_notice.compose(
                recipient.language,
                first_name=recipient.first_name,
                renews_on=renews_on,
                price=price,
                store=entitlement.store,
                kind=kind,
            )
            return layout.render_message(
                subject,
                paragraphs,
                language=recipient.language,
                footer_line=self._mailer.config.footer_line(recipient.language),
            )

        return self._mailer.deliver_rendered(recipient, render)
