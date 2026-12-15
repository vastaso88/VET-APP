"""Threshold inputs from the existing usage ledger."""

from datetime import datetime, timedelta

from packages.core.application.services.llm_usage_report import LlmUsageReport


def _hours_to_limit(spent: float, limit: float | None, elapsed: float) -> float | None:
    if limit is None or spent <= 0 or elapsed <= 0:
        return None
    return round(max(0.0, limit - spent) * elapsed / spent, 3)


def ai_samples(report: LlmUsageReport) -> dict[str, float | None]:
    now = report.generated_at
    since_midnight = now - now.replace(hour=0, minute=0, second=0, microsecond=0)
    daily_hours = since_midnight.total_seconds() / 3600
    month_hours = (now.day - 1) * 24 + daily_hours
    share = report.today.share_of_cap
    # Compare unrounded percentages so displayed rounding cannot trigger a threshold early.
    return {
        "ai_daily_percent": None if share is None else share * 100,
        "ai_month_percent": report.month.share_of_credits * 100,
        "ai_daily_hours_left": _hours_to_limit(
            report.today.spent_eur, report.today.cap_eur, daily_hours
        ),
        "ai_month_hours_left": _hours_to_limit(
            report.month.spent_usd, report.month.credits_usd, month_hours
        ),
        "ai_failed_calls_utc": report.failed_calls_today,
    }


def utc_bucket(now: datetime) -> str:
    """Ledger error counts are aggregate rows over a rolling hour."""
    return (now - timedelta(hours=1)).isoformat()
