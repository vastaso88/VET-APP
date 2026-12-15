"""Administrative inbox and scheduled operational checks."""

import re
from datetime import UTC, datetime, timedelta
from typing import Annotated, Any, cast

from fastapi import APIRouter, Header, HTTPException
from pydantic import BaseModel, Field

from apps.api.dependencies.container import get_container
from apps.api.routes.admin import (
    _admin_client,
    _configured_admin_emails,
    _require_admin,
    _require_scheduler_token,
)
from packages.core.application.ports.email_sender import EmailMessage, EmailSender
from packages.core.application.services.admin_early_warning import ai_samples, utc_bucket
from packages.infrastructure.monitoring.vercel_usage import billed_usage_percent

router = APIRouter(prefix="/admin/notifications", tags=["admin"])

UNCERTAIN = "uncertain"
PORTAL = "/notifications"
ANTHROPIC = "https://platform.claude.com/cost"
METRICS = {
    "registrations_24h": ("Registrazioni nelle ultime 24 ore", "Supabase Auth", PORTAL, "utenti"),
    "registrations_7d": ("Registrazioni negli ultimi 7 giorni", "Supabase Auth", PORTAL, "utenti"),
    "active_30d": ("Accessi negli ultimi 30 giorni", "Supabase Auth", PORTAL, "utenti"),
    "active_trials": ("Trial attivi", "Abbonamenti QUOKKA", PORTAL, "utenti"),
    "ai_daily_percent": ("Budget giornaliero IA", "Ledger QUOKKA", ANTHROPIC, "%"),
    "ai_month_percent": ("Riferimento mensile IA", "Ledger QUOKKA", ANTHROPIC, "%"),
    "ai_daily_hours_left": (
        "Tempo stimato al tetto giornaliero",
        "Ledger QUOKKA",
        ANTHROPIC,
        "ore",
    ),
    "ai_month_hours_left": (
        "Tempo stimato al riferimento mensile",
        "Ledger QUOKKA",
        ANTHROPIC,
        "ore",
    ),
    "ai_failed_calls_utc": ("Chiamate IA fallite oggi", "Ledger QUOKKA", ANTHROPIC, "chiamate"),
    "anthropic_rate_limits": (
        "Rate limit Anthropic nell'ultima ora",
        "Ledger QUOKKA",
        ANTHROPIC,
        "chiamate",
    ),
    "anthropic_billing_errors": (
        "Errori di credito Anthropic nell'ultima ora",
        "Ledger QUOKKA",
        ANTHROPIC,
        "chiamate",
    ),
    "supabase_capacity_percent": (
        "Dimensione database Supabase",
        "Supabase",
        "https://supabase.com/dashboard",
        "%",
    ),
    "supabase_storage_percent": (
        "Spazio oggetti Supabase",
        "Supabase",
        "https://supabase.com/dashboard",
        "%",
    ),
    "supabase_connections_percent": (
        "Connessioni Postgres",
        "Supabase",
        "https://supabase.com/dashboard",
        "%",
    ),
    "vercel_capacity_percent": (
        "Spesa Vercel fatturabile negli ultimi 30 giorni",
        "Vercel",
        "https://vercel.com/dashboard",
        "%",
    ),
}
ACTIONS = {
    "Supabase Auth": "Verificare il ritmo delle registrazioni e le quote in Supabase.",
    "Abbonamenti QUOKKA": "Verificare i trial nella sezione abbonamenti.",
    "Ledger QUOKKA": "Verificare il ledger, il tetto QUOKKA e i limiti nella console Anthropic.",
}
Threshold = Annotated[float, Field(ge=0, le=1_000_000_000, allow_inf_nan=False)]


class RuleUpdate(BaseModel):
    warning: Threshold
    critical: Threshold
    emergency: Threshold | None = None
    enabled: bool
    cooldown_minutes: Annotated[int, Field(ge=15, le=10080)]


class ReadInbox(BaseModel):
    through: Annotated[int, Field(gt=0, le=9_007_199_254_740_991)]


class EmailRecipients(BaseModel):
    recipients: Annotated[
        list[Annotated[str, Field(max_length=254)]], Field(min_length=1, max_length=20)
    ]


def _recipients(client: Any) -> list[str]:
    rows = (
        client.table("admin_notification_email_settings")
        .select("recipients")
        .eq("singleton", True)
        .execute()
        .data
    )
    if rows:
        return cast(list[str], rows[0]["recipients"])
    settings = get_container().settings
    configured = settings.admin_notification_emails or _configured_admin_emails()
    return sorted({address.strip().lower() for address in configured if address.strip()})


def _email_ready(recipients: list[str]) -> bool:
    settings = get_container().settings
    return bool(
        settings.admin_notification_delivery_enabled
        and settings.smtp_host
        and settings.email_from
        and (not settings.smtp_username or settings.smtp_password)
        and recipients
    )


@router.put("/recipients")
def save_recipients(body: EmailRecipients) -> dict[str, list[str]]:
    admin = _require_admin()
    recipients = list(dict.fromkeys(address.strip().lower() for address in body.recipients))
    if any(
        not re.fullmatch(r"[^\s@<>,;]+@[^\s@<>,;.]+(?:\.[^\s@<>,;.]+)+", address)
        for address in recipients
    ):
        raise HTTPException(status_code=422, detail="Invalid notification recipient")
    _admin_client().table("admin_notification_email_settings").upsert(
        {
            "singleton": True,
            "recipients": recipients,
            "updated_by": admin.id,
            "updated_at": datetime.now(UTC).isoformat(),
        }
    ).execute()
    return {"recipients": recipients}


def _mail_status(results: list[str]) -> str:
    if not results:
        return "skipped"
    if all(result == "sent" for result in results):
        return "sent"
    if UNCERTAIN in results:
        return "uncertain"
    if "sent" in results:
        return "partial"
    return "failed"


def _send(sender: EmailSender, recipients: list[str], row: dict[str, Any]) -> str:
    payload = row["payload"]
    title = row["title"]
    severity = row["severity"]
    message = (
        f"{title}\nServizio: {payload.get('source', 'QUOKKA')}\n"
        f"Valore: {payload.get('value', '—')} {payload.get('unit', '')}\n"
        f"Soglia: {payload.get('threshold', '—')}\n"
        f"Valore precedente: {payload.get('previous_value', '—')}\n"
        f"Data UTC: {payload.get('sampled_at', row['created_at'])}\n"
        f"Intervento: {payload.get('action', 'Verificare la consegna di prova.')}\n"
        f"{payload.get('link', '')}"
    )
    results: list[str] = []
    for address in recipients:
        try:
            result = sender.send(
                EmailMessage(to=address, subject=f"[QUOKKA][{severity}] {title}", text=message)
            )
        except Exception:
            # Delivery may already have happened. Never include addresses or SMTP errors.
            results.append(UNCERTAIN)
        else:
            if result.sent:
                results.append("sent")
            elif result.reason == "failed":
                # The current SMTP sender cannot tell whether delivery was accepted.
                results.append(UNCERTAIN)
            else:
                results.append(result.reason or "failed")
    return _mail_status(results)


def _dispatch(client: Any) -> int:
    container = get_container()
    if not container.settings.admin_notification_delivery_enabled:
        return 0
    recipients = _recipients(client)
    if not _email_ready(recipients):
        return 0
    attempted = 0
    for _ in range(5):
        rows = client.rpc("admin_notification_claim", {}).execute().data
        if not rows:
            break
        row = rows[0]
        status = _send(container.admin_notification_email_sender, recipients, row)
        client.table("admin_notifications").update({"email_status": status}).eq(
            "id", row["id"]
        ).execute()
        attempted += 1
    return attempted


@router.get("")
def inbox() -> dict[str, Any]:
    admin = _require_admin()
    client = _admin_client()
    read_rows = (
        client.table("admin_notification_inbox")
        .select("read_through")
        .eq("admin_id", admin.id)
        .execute()
        .data
    )
    read_through = read_rows[0]["read_through"] if read_rows else 0
    notifications = (
        client.table("admin_notifications")
        .select("*")
        .order("id", desc=True)
        .limit(100)
        .execute()
        .data
    )
    rules = client.table("admin_notification_rules").select("*").order("metric").execute().data
    now = datetime.now(UTC)
    for rule in rules:
        label, source, link, unit = METRICS[rule["metric"]]
        rule.update(label=label, source=source, link=link, unit=unit)
        stamp = rule["sampled_at"]
        if stamp is None or now - datetime.fromisoformat(stamp) > timedelta(hours=3):
            rule["value"] = None
    recipients = _recipients(client)
    return {
        "rules": rules,
        "notifications": notifications,
        "read_through": read_through,
        "email_configured": _email_ready(recipients),
        "email_recipients": recipients,
    }


@router.post("/read")
def read_inbox(body: ReadInbox) -> dict[str, bool]:
    admin = _require_admin()
    _admin_client().rpc(
        "admin_notifications_mark_read", {"p_admin": admin.id, "p_through": body.through}
    ).execute()
    return {"ok": True}


@router.put("/rules/{metric}")
def configure_rule(metric: str, body: RuleUpdate) -> dict[str, bool]:
    admin = _require_admin()
    if metric not in METRICS:
        raise HTTPException(404, "Metrica sconosciuta")
    lower = metric.endswith("_hours_left")
    if (lower and body.warning <= body.critical) or (not lower and body.warning >= body.critical):
        raise HTTPException(422, "Le soglie devono seguire l'ordine di severità")
    client = _admin_client()
    rules = (
        client.table("admin_notification_rules")
        .select("emergency")
        .eq("metric", metric)
        .execute()
        .data
    )
    if not rules:
        raise HTTPException(404, "Metrica sconosciuta")
    emergency = rules[0]["emergency"]
    if body.emergency is not None:
        if emergency is None or metric == "ai_daily_percent":
            raise HTTPException(422, "Questa soglia di emergenza non è modificabile")
        emergency = body.emergency
    if emergency is not None and body.critical >= emergency:
        raise HTTPException(422, "La soglia critica deve precedere quella di emergenza")
    client.rpc(
        "admin_notification_configure",
        {
            "p_admin": admin.id,
            "p_metric": metric,
            "p_warning": body.warning,
            "p_critical": body.critical,
            "p_emergency": emergency,
            "p_enabled": body.enabled,
            "p_cooldown": body.cooldown_minutes,
        },
    ).execute()
    return {"ok": True}


@router.post("/test")
def test_delivery() -> dict[str, str]:
    _require_admin()
    client = _admin_client()
    recipients = _recipients(client)
    if not _email_ready(recipients):
        raise HTTPException(status_code=409, detail="Notification email is not configured")
    row = (
        client.table("admin_notifications")
        .insert(
            {
                "category": "test",
                "title": "Notifica di prova",
                "severity": "INFO",
                "email_status": "sending",
                "email_attempted_at": datetime.now(UTC).isoformat(),
            }
        )
        .execute()
        .data[0]
    )
    status = _send(get_container().admin_notification_email_sender, recipients, row)
    client.table("admin_notifications").update({"email_status": status}).eq(
        "id", row["id"]
    ).execute()
    return {"email_status": status}


@router.post("/tick")
def tick(
    token: Annotated[str | None, Header(alias="X-VetApp-Scheduler")] = None,
) -> dict[str, Any]:
    _require_scheduler_token(token)
    return run_early_warning(_admin_client(), schedule_only=False)


def run_early_warning(client: Any, *, schedule_only: bool = True) -> dict[str, Any]:
    now = datetime.now(UTC)
    if schedule_only and not client.rpc("admin_notification_begin_tick", {}).execute().data:
        return {"status": "already_checked"}
    values: dict[str, float | None] = dict.fromkeys(METRICS)
    failed_sources: list[str] = []
    try:
        values.update(client.rpc("admin_notification_growth", {}).execute().data)
    except Exception:
        failed_sources.append("growth")
    try:
        values.update(ai_samples(get_container().llm_usage_report_service().report()))
    except Exception:
        failed_sources.append("usage_ledger")
    settings = get_container().settings
    try:
        stats = client.rpc("admin_notification_supabase", {}).execute().data
        values["supabase_connections_percent"] = stats["connections_percent"]
        for metric, field, budget in (
            (
                "supabase_capacity_percent",
                "database_bytes",
                settings.admin_notification_db_budget_bytes,
            ),
            (
                "supabase_storage_percent",
                "storage_bytes",
                settings.admin_notification_storage_budget_bytes,
            ),
        ):
            value = stats[field]
            if budget and value is not None:
                values[metric] = 100 * value / budget
    except Exception:
        failed_sources.append("supabase")
    if (
        settings.admin_notification_vercel_token
        and settings.admin_notification_vercel_team_id
        and settings.admin_notification_vercel_budget_usd
    ):
        try:
            values["vercel_capacity_percent"] = billed_usage_percent(
                settings.admin_notification_vercel_token.get_secret_value(),
                settings.admin_notification_vercel_team_id,
                settings.admin_notification_vercel_budget_usd,
                now,
            )
        except Exception:
            failed_sources.append("vercel_billing")
    if settings.llm_provider == "anthropic":
        try:
            for outcome, metric in (
                ("rate_limited", "anthropic_rate_limits"),
                ("billing_error", "anthropic_billing_errors"),
            ):
                rows = (
                    client.table("llm_usage")
                    .select("id", count="exact")
                    .eq("outcome", outcome)
                    .gte("occurred_at", utc_bucket(now))
                    .range(0, 0)
                    .execute()
                )
                values[metric] = rows.count
        except Exception:
            failed_sources.append("provider_errors")
    for metric, (title, source, link, unit) in METRICS.items():
        client.rpc(
            "admin_notification_evaluate",
            {
                "p_metric": metric,
                "p_value": values[metric],
                "p_sampled_at": now.isoformat(),
                "p_title": title,
                "p_context": {
                    "source": source,
                    "unit": unit,
                    "link": link,
                    "action": ACTIONS.get(
                        source, "Verificare le metriche nella console del servizio."
                    ),
                },
            },
        ).execute()

    # Classify old claims that might have reached SMTP before a worker stopped.
    client.table("admin_notifications").update({"email_status": "uncertain"}).eq(
        "email_status", "sending"
    ).lt("email_attempted_at", (now - timedelta(hours=1)).isoformat()).execute()
    return {"attempted": _dispatch(client), "unavailable_sources": failed_sources}
