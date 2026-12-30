"""Read billed Vercel usage without passing through individual billing records."""

import json
from datetime import datetime, timedelta
from decimal import Decimal

import httpx

BILLING_URL = "https://api.vercel.com/v1/billing/charges"


def billed_usage_percent(
    token: str, team_id: str, reference_usd: float, now: datetime
) -> float | None:
    total = Decimal(0)
    has_charge = False
    with httpx.stream(
        "GET",
        BILLING_URL,
        params={
            "teamId": team_id,
            "from": (now - timedelta(days=30)).isoformat(),
            "to": now.isoformat(),
        },
        headers={"Authorization": f"Bearer {token}", "User-Agent": "QuokkaEarlyWarning/1.0"},
        timeout=8,
    ) as response:
        response.raise_for_status()
        for line in response.iter_lines():
            if not line.strip():
                continue
            charge = json.loads(line)
            if charge["ChargeCategory"] != "Usage":
                continue
            if charge["BillingCurrency"] != "USD":
                return None
            cost = Decimal(str(charge["BilledCost"]))
            if not cost.is_finite():
                return None
            total += cost
            has_charge = True

    # Empty feeds may mean Vercel has yet to publish its billing data.
    return float(100 * max(Decimal(0), total) / Decimal(str(reference_usd))) if has_charge else None
