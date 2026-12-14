from unittest.mock import Mock

import pytest
from fastapi.testclient import TestClient

from apps.api.main import app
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
