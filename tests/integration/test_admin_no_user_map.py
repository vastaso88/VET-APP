"""The admin portal shows nobody's e-mail, address or position on a map (docs/security/02,
BE-8): the Geographic page, `GET /admin/geographic` and the reads of the old profile table
were removed on 2026-11-27."""

import re
from pathlib import Path

import pytest
from fastapi.testclient import TestClient

from apps.api.main import app
from packages.bootstrap.container import get_container
from packages.core.application.ports.auth_provider import AuthenticatedUser

ROOT = Path(__file__).resolve().parents[2]


@pytest.fixture
def admin(monkeypatch: pytest.MonkeyPatch) -> TestClient:
    monkeypatch.setattr(
        "apps.api.routes.admin_common._configured_admin_emails",
        lambda: frozenset({"admin@example.com"}),
    )
    monkeypatch.setattr(
        get_container().auth_provider,
        "get_current_user",
        lambda: AuthenticatedUser(id="admin", email="admin@example.com", email_verified=True),
    )
    return TestClient(app)


def test_the_map_of_the_users_is_gone_even_for_an_admin(admin: TestClient) -> None:
    assert admin.get("/admin/geographic").status_code in (404, 405)


def test_no_admin_route_reads_the_old_profile_table() -> None:
    for path in (ROOT / "apps/api/routes").glob("admin*.py"):
        source = path.read_text(encoding="utf-8")
        assert not re.search(r"table\(\s*[\"']owner_profiles[\"']", source), path.name
        # The places of the radar have an address too; a person's position never comes back.
        for column in ("home_latitude", "home_longitude", "current_latitude", "current_longitude"):
            assert column not in source, (path.name, column)


def test_the_portal_has_no_page_and_no_call_for_it() -> None:
    portal = ROOT / "apps/admin_portal"
    assert not (portal / "app/data/geographic").exists()
    assert not (portal / "components/geographic-world-map.tsx").exists()
    for path in [*portal.rglob("*.ts"), *portal.rglob("*.tsx")]:
        if "node_modules" in path.parts:
            continue
        source = path.read_text(encoding="utf-8")
        for word in ('"/admin/geographic"', "/data/geographic", "GeographicUser", "geolocated"):
            assert word not in source, (path.relative_to(portal), word)
