"""GET /admin/travel/documentation: the countries of the portal's map. Admins only."""

from __future__ import annotations

import pytest
from fastapi.testclient import TestClient

from apps.api.main import app
from packages.bootstrap.container import get_container
from packages.core.application.ports.auth_provider import AuthenticatedUser

ADMIN = "admin-1"
PATH = "/admin/travel/documentation"


def _act_as(monkeypatch: pytest.MonkeyPatch, user_id: str) -> None:
    monkeypatch.setattr(
        get_container().auth_provider,
        "get_current_user",
        lambda: AuthenticatedUser(id=user_id, email=f"{user_id}@example.com", email_verified=True),
    )


@pytest.fixture
def portal(monkeypatch: pytest.MonkeyPatch) -> TestClient:
    monkeypatch.setattr(
        "apps.api.routes.admin_common._configured_admin_emails",
        lambda: frozenset({f"{ADMIN}@example.com"}),
    )
    return TestClient(app)


def test_a_normal_user_gets_403(portal: TestClient, monkeypatch: pytest.MonkeyPatch) -> None:
    _act_as(monkeypatch, "owner-b")

    assert portal.get(PATH).status_code == 403


def test_an_admin_sees_what_each_country_has(
    portal: TestClient, monkeypatch: pytest.MonkeyPatch
) -> None:
    _act_as(monkeypatch, ADMIN)

    response = portal.get(PATH)

    assert response.status_code == 200
    countries = {row["code"]: row for row in response.json()["countries"]}
    assert countries["FR"]["pages"][0]["checked_on"] == "2026-12-28"
    assert countries["FR"]["laws"]["files"] > 0
    # The pages nobody has opened yet are here, and only here.
    assert countries["TR"]["pages"][0]["checked_on"] is None
    # The drafts are counted: the portal shows what is still to approve.
    assert countries["EU"]["cards_draft"] + countries["EU"]["cards_approved"] == 3
