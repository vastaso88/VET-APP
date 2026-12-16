from datetime import UTC, datetime

import httpx
import pytest

from packages.core.application.services.admin_early_warning import ai_samples
from packages.core.application.services.llm_usage_report import (
    LlmUsageReport,
    MonthUsage,
    TodayUsage,
)
from packages.infrastructure.monitoring import vercel_usage

NOW = datetime(2026, 12, 14, 12, tzinfo=UTC)


def test_projection_and_exhaustion_use_ledger_totals() -> None:
    report = LlmUsageReport.model_construct(
        generated_at=NOW,
        today=TodayUsage.model_construct(
            spent_eur=1,
            cap_eur=1,
            share_of_cap=1,
        ),
        month=MonthUsage.model_construct(
            spent_usd=80,
            credits_usd=100,
            share_of_credits=0.8,
        ),
        failed_calls_today=5,
    )
    values = ai_samples(report)
    assert values["ai_daily_percent"] == 100
    assert values["ai_daily_hours_left"] == 0
    assert values["ai_month_hours_left"] == 81


def test_vercel_sums_billed_usage_only(monkeypatch: pytest.MonkeyPatch) -> None:
    def billing(request: httpx.Request) -> httpx.Response:
        assert request.url.params["teamId"] == "team_test"
        assert request.headers["User-Agent"] == "QuokkaEarlyWarning/1.0"
        assert request.headers["Authorization"] == "Bearer synthetic-test"
        return httpx.Response(
            200,
            text='{"ChargeCategory":"Usage","BillingCurrency":"USD","BilledCost":"12.50"}\n'
            '{"ChargeCategory":"Purchase","BillingCurrency":"USD","BilledCost":"90"}\n',
        )

    with httpx.Client(transport=httpx.MockTransport(billing)) as client:
        monkeypatch.setattr(vercel_usage.httpx, "stream", client.stream)
        assert vercel_usage.billed_usage_percent("synthetic-test", "team_test", 25, NOW) == 50
