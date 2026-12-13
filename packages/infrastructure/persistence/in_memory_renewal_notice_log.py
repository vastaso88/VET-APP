from datetime import datetime

from packages.core.application.ports.renewal_notice_log import RenewalNoticeLog
from packages.core.domain.subscription.store import BillingPeriod, StoreEntitlement, StoreState
from packages.infrastructure.persistence.in_memory_store_billing import (
    InMemoryStoreEntitlementRepository,
)


class InMemoryRenewalNoticeLog(RenewalNoticeLog):
    """Local/test double over the same in-memory rows as the store subscriptions."""

    def __init__(self, entitlements: InMemoryStoreEntitlementRepository) -> None:
        self._entitlements = entitlements

    def renewing_page(
        self, period: BillingPeriod, start: datetime, end: datetime, offset: int, limit: int
    ) -> list[StoreEntitlement]:
        rows = sorted(
            (
                e
                for e in self._entitlements.list_all()
                if e.period == period
                and e.state == StoreState.ACTIVE
                and e.auto_renew
                and e.expires_at is not None
                and start <= e.expires_at < end
            ),
            key=lambda e: (e.expires_at, str(e.store), e.store_subscription_id),  # type: ignore[type-var,return-value]
        )
        return rows[offset : offset + limit]

    def booked_among(
        self, event_type: str, subscriptions: list[tuple[str, str]], since: datetime
    ) -> set[tuple[str, str]]:
        wanted = set(subscriptions)
        found: set[tuple[str, str]] = set()
        for key, event in self._entitlements.events.items():
            pair = (key.split(":", 1)[0], str(event["store_subscription_id"]))
            if (
                pair in wanted
                and event["type"] == event_type
                and isinstance(event["signed_at"], datetime)
                and event["signed_at"] >= since
            ):
                found.add(pair)
        return found

    def booked_since(
        self, store: str, store_subscription_id: str, since: datetime, event_type: str
    ) -> bool:
        return bool(self.booked_among(event_type, [(str(store), store_subscription_id)], since))

    def release(self, store: str, event_id: str, owner_id: str, event_type: str) -> None:
        key = f"{store}:{event_id}"
        event = self._entitlements.events.get(key)
        if event is not None and event["owner_id"] == owner_id and event["type"] == event_type:
            del self._entitlements.events[key]
