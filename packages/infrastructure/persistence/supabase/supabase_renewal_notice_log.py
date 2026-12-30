"""The reminders of the renewals, on the tables of the store subscriptions
(scripts/setup/store_billing.sql): no table and no column of its own."""

from __future__ import annotations

from datetime import datetime
from typing import TYPE_CHECKING, Any, cast

from packages.core.application.ports.renewal_notice_log import RenewalNoticeLog
from packages.core.domain.subscription.store import BillingPeriod, StoreEntitlement
from packages.infrastructure.persistence.supabase.supabase_store_billing import _FIELDS

if TYPE_CHECKING:
    from supabase import Client


# Subscription ids per question: the address of one request has a length limit.
_CHUNK = 100


class SupabaseRenewalNoticeLog(RenewalNoticeLog):
    def __init__(self, client: Client) -> None:
        self._client = client

    def renewing_page(
        self, period: BillingPeriod, start: datetime, end: datetime, offset: int, limit: int
    ) -> list[StoreEntitlement]:
        response = (
            self._client.table("store_subscriptions")
            .select(_FIELDS)
            .eq("period", str(period))
            .eq("state", "active")
            .eq("auto_renew", True)
            .gte("expires_at", start.isoformat())
            .lt("expires_at", end.isoformat())
            .order("expires_at")
            .order("store")
            .order("store_subscription_id")
            .range(offset, offset + limit - 1)
            .execute()
        )
        return [StoreEntitlement.model_validate(row) for row in (response.data or [])]

    def booked_among(
        self, event_type: str, subscriptions: list[tuple[str, str]], since: datetime
    ) -> set[tuple[str, str]]:
        found: set[tuple[str, str]] = set()
        by_store: dict[str, list[str]] = {}
        for store, subscription_id in subscriptions:
            by_store.setdefault(str(store), []).append(subscription_id)
        for store, ids in by_store.items():
            for i in range(0, len(ids), _CHUNK):
                response = (
                    self._client.table("store_events")
                    .select("store_subscription_id")
                    .eq("store", store)
                    .eq("notification_type", event_type)
                    .in_("store_subscription_id", ids[i : i + _CHUNK])
                    .gte("signed_at", since.isoformat())
                    .limit(_CHUNK * 4)
                    .execute()
                )
                rows = cast("list[dict[str, Any]]", response.data or [])
                found.update((store, str(row["store_subscription_id"])) for row in rows)
        return found

    def booked_since(
        self, store: str, store_subscription_id: str, since: datetime, event_type: str
    ) -> bool:
        response = (
            self._client.table("store_events")
            .select("event_id")
            .eq("store", str(store))
            .eq("notification_type", event_type)
            .eq("store_subscription_id", store_subscription_id)
            .gte("signed_at", since.isoformat())
            .limit(1)
            .execute()
        )
        return bool(response.data)

    def release(self, store: str, event_id: str, owner_id: str, event_type: str) -> None:
        (
            self._client.table("store_events")
            .delete()
            .eq("store", str(store))
            .eq("event_id", event_id)
            .eq("owner_id", owner_id)
            .eq("notification_type", event_type)
            .execute()
        )
