from unittest.mock import Mock

import pytest
from fastapi.testclient import TestClient

from apps.api.main import app
from apps.api.routes import admin_notifications
from apps.api.routes.admin_notifications import _send
from packages.bootstrap.container import get_container
from packages.core.application.ports.auth_provider import AuthenticatedUser
from packages.core.application.ports.email_sender import SendResult

PATH = "/admin/notifications"


@pytest.mark.parametrize(
    ("method", "suffix", "data"),
    [
        ("GET", "", None),
        ("POST", "/test", None),
        ("PUT", "/recipients", {"recipients": ["test@example.com"]}),
        ("POST", "/read", {"through": 5}),
        (
            "PUT",
            "/rules/ai_daily_percent",
            {
                "warning": 50,
                "critical": 75,
                "enabled": True,
                "cooldown_minutes": 60,
            },
        ),
    ],
)
def test_regular_user_cannot_access_notifications(
    monkeypatch: pytest.MonkeyPatch, method: str, suffix: str, data: dict[str, object] | None
) -> None:
    monkeypatch.setattr(
        "apps.api.routes.admin_common._configured_admin_emails",
        lambda: frozenset({"admin@example.com"}),
    )
    monkeypatch.setattr(
        get_container().auth_provider,
        "get_current_user",
        lambda: AuthenticatedUser(id="owner-b", email="owner-b@example.com", email_verified=True),
    )
    assert TestClient(app).request(method, PATH + suffix, json=data).status_code == 403


def test_scheduler_secret_is_required(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setattr(get_container().settings, "admin_scheduler_secret", "scheduler-test")
    assert TestClient(app).post(PATH + "/tick").status_code == 403


def test_smtp_failure_does_not_stop_delivery_to_other_recipients() -> None:
    sender = Mock()
    sender.send.side_effect = [OSError(), SendResult(sent=True)]
    row = {
        "title": "Budget giornaliero",
        "severity": "CRITICAL",
        "payload": {"value": 80, "threshold": 75},
        "created_at": "2026-12-14T12:00Z",
    }
    assert _send(sender, ["a@example.com", "b@example.com"], row) == "uncertain"
    assert sender.send.call_count == 2
    assert sender.send.call_args.args[0].subject == "[QUOKKA][CRITICAL] Budget giornaliero"


def test_delivery_sends_only_to_saved_recipients(monkeypatch: pytest.MonkeyPatch) -> None:
    client = Mock()
    settings_table = Mock()
    notifications_table = Mock()
    recipients = ["ops@example.com", "qa@example.com"]
    settings_table.select.return_value.eq.return_value.execute.return_value.data = [
        {"recipients": recipients}
    ]
    notifications_table.insert.return_value.execute.return_value.data = [
        {
            "id": 8,
            "payload": {},
            "title": "Notifica di prova",
            "severity": "INFO",
            "created_at": "2026-12-15T12:00Z",
        }
    ]
    client.table.side_effect = {
        "admin_notification_email_settings": settings_table,
        "admin_notifications": notifications_table,
    }.__getitem__
    container = get_container()
    monkeypatch.setattr(container.settings, "admin_notification_email_enabled", True)
    monkeypatch.setattr(container.settings, "smtp_host", "smtp.example.com")
    monkeypatch.setattr(container.settings, "email_from", "sender@example.com")
    sender = Mock()
    sender.send.return_value = SendResult(sent=True)
    monkeypatch.setattr(container, "admin_notification_email_sender", sender)
    monkeypatch.setattr(admin_notifications, "_require_admin", lambda: None)
    monkeypatch.setattr(admin_notifications, "_admin_client", lambda: client)

    assert admin_notifications.test_delivery() == {"email_status": "sent"}
    assert [call.args[0].to for call in sender.send.call_args_list] == recipients
    notifications_table.update.assert_called_once_with({"email_status": "sent"})
