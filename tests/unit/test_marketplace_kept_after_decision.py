"""A conversation kept after an account deletion goes 6 months after the team's
decision: the date the portal shows must be the day the deletion job really takes
it (scripts/setup/marketplace_messages.sql, decision B of 2026-11-23)."""

import re
from datetime import UTC, datetime
from pathlib import Path

import pytest

from packages.core.application.services.marketplace_messaging import (
    MarketplaceMessagingModerationService,
)
from packages.core.domain.marketplace.messaging import (
    KEPT_AFTER_DECISION_MONTHS,
    MarketplaceConversation,
    MarketplaceConversationReport,
    kept_after_decision_until,
)

SQL = Path(__file__).resolve().parents[2] / "scripts" / "setup" / "marketplace_messages.sql"


def test_the_code_counts_the_same_months_as_the_deletion_job() -> None:
    found = re.findall(r"review_months constant integer := (\d+);", SQL.read_text("utf-8"))

    assert found == [str(KEPT_AFTER_DECISION_MONTHS)]
    assert KEPT_AFTER_DECISION_MONTHS == 6


@pytest.mark.parametrize(
    ("resolved", "goes"),
    [
        (datetime(2026, 3, 15, 10, 30, tzinfo=UTC), datetime(2026, 9, 15, 10, 30, tzinfo=UTC)),
        (datetime(2026, 11, 30, 8, 0, tzinfo=UTC), datetime(2027, 5, 30, 8, 0, tzinfo=UTC)),
        # Like Postgres: a day the month does not have becomes its last day.
        (datetime(2026, 8, 31, tzinfo=UTC), datetime(2027, 2, 28, tzinfo=UTC)),
        (datetime(2027, 8, 31, tzinfo=UTC), datetime(2028, 2, 29, tzinfo=UTC)),
    ],
)
def test_six_calendar_months_after_the_decision(resolved: datetime, goes: datetime) -> None:
    assert kept_after_decision_until(resolved) == goes


def _conversation(erased: bool) -> MarketplaceConversation:
    return MarketplaceConversation(
        listing_id=None,
        listing_title="Cuccia",
        buyer_id="buyer",
        seller_id="seller",
        erased_participant_at=datetime(2026, 12, 1, tzinfo=UTC) if erased else None,
    )


def _report(status: str, resolved_at: datetime | None) -> MarketplaceConversationReport:
    return MarketplaceConversationReport.model_validate(
        {
            "conversation_id": "c1",
            "reporter_id": "buyer",
            "reason": "scam",
            "status": status,
            "resolved_at": resolved_at,
        }
    )


def test_the_portal_shows_the_day_the_kept_conversation_goes() -> None:
    decided = datetime(2026, 12, 10, 9, 0, tzinfo=UTC)
    kept_until = MarketplaceMessagingModerationService._kept_until

    assert kept_until(_report("resolved", decided), _conversation(erased=True)) == (
        datetime(2027, 6, 10, 9, 0, tzinfo=UTC).isoformat()
    )
    # Open: it stays until the decision. Nobody deleted an account: normal times.
    assert kept_until(_report("open", None), _conversation(erased=True)) is None
    assert kept_until(_report("resolved", decided), _conversation(erased=False)) is None
