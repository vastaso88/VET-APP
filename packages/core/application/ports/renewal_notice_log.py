from datetime import datetime
from typing import Protocol

from packages.core.domain.subscription.store import BillingPeriod, StoreEntitlement

# The register is read in pages: one answer never holds more than this many subscriptions.
PAGE_SIZE = 1000


class RenewalNoticeLog(Protocol):
    """Which renewals are coming and which reminders are already booked. The register is the
    one of the store events (one row per event, inserted once, erased with the account): the
    booking itself is `StoreEntitlementRepository.record_event`."""

    def renewing_page(
        self, period: BillingPeriod, start: datetime, end: datetime, offset: int, limit: int
    ) -> list[StoreEntitlement]:
        """Subscriptions of [period], active and renewing, that expire in [start, end): one
        page, in a stable order. A page shorter than [limit] is the last one."""
        ...

    def booked_among(
        self, event_type: str, subscriptions: list[tuple[str, str]], since: datetime
    ) -> set[tuple[str, str]]:
        """Of these (store, store_subscription_id), those with a reminder of [event_type]
        booked at or after [since]. One question for many subscriptions."""
        ...

    def booked_since(
        self, store: str, store_subscription_id: str, since: datetime, event_type: str
    ) -> bool:
        """Whether a reminder of [event_type] about this subscription was booked after [since]."""
        ...

    def release(self, store: str, event_id: str, owner_id: str, event_type: str) -> None:
        """Gives back a booking whose message certainly did not go."""
        ...
