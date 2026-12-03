"""No live service calls: a query double with independent synthetic accounts."""

from datetime import UTC, datetime, timedelta
from types import SimpleNamespace
from typing import Any
from unittest.mock import Mock

import pytest
from fastapi import HTTPException
from fastapi.testclient import TestClient

from apps.api.main import app
from packages.bootstrap.container import get_container
from packages.core.application.ports.auth_provider import AuthenticatedUser
from packages.core.domain.marketplace.messaging import MarketplaceRestriction
from packages.infrastructure.admin.user_reports import moderation


def account(user_id: str) -> SimpleNamespace:
    return SimpleNamespace(
        id=user_id, email=f"{user_id}@example.com", created_at=datetime(2026, 1, 1, tzinfo=UTC)
    )


class Query:
    def __init__(self, rows: list[dict[str, Any]]) -> None:
        self.rows = rows.copy()
        self.start, self.end = 0, len(rows)
        self.columns = "*"

    def select(self, columns: str) -> "Query":
        self.columns = columns
        return self

    def eq(self, key: str, value: Any) -> "Query":
        self.rows = [row for row in self.rows if row.get(key) == value]
        return self

    def in_(self, key: str, values: list[str]) -> "Query":
        self.rows = [row for row in self.rows if row.get(key) in values]
        return self

    def gte(self, key: str, value: Any) -> "Query":
        self.rows = [row for row in self.rows if str(row.get(key, "")) >= str(value)]
        return self

    def order(self, key: str, desc: bool = False) -> "Query":
        self.rows.sort(key=lambda row: str(row.get(key) or ""), reverse=desc)
        return self

    def range(self, start: int, end: int) -> "Query":
        self.start, self.end = start, end + 1
        return self

    def limit(self, count: int) -> "Query":
        self.end = count
        return self

    def execute(self) -> SimpleNamespace:
        rows = self.rows[self.start : self.end]
        if self.columns != "*":
            rows = [
                {key: row[key] for key in self.columns.split(",") if key in row} for row in rows
            ]
        return SimpleNamespace(data=rows)


class Database:
    def __init__(self) -> None:
        self.users = [account("a"), account("b"), account("c")]
        self.auth = SimpleNamespace(
            admin=SimpleNamespace(
                list_users=lambda **_: self.users,
                get_user_by_id=lambda owner: SimpleNamespace(
                    user=next((u for u in self.users if u.id == owner), None)
                ),
            )
        )
        self.data: dict[str, list[dict[str, Any]]] = {
            "user_locations": [
                {"owner_id": "a", "home_country_code": "IT", "home_city": "Example city"},
                {"owner_id": "b", "home_country_code": "FR"},
            ],
        }
        self.rpc = Mock(
            side_effect=lambda *_: SimpleNamespace(
                execute=lambda: SimpleNamespace(data={"status": "applied", "changed": True})
            )
        )

    def table(self, table: str) -> Any:
        if table == "admin_access_log":
            # The portal's access register: written, never read back here.
            register = self.data.setdefault(table, [])
            return SimpleNamespace(
                insert=lambda rows: SimpleNamespace(execute=lambda: register.extend(rows))
            )
        return Query(self.data.get(table, []))


@pytest.fixture
def portal(monkeypatch: pytest.MonkeyPatch) -> tuple[TestClient, Database]:
    monkeypatch.setattr(
        "apps.api.routes.admin_user_actions._configured_admin_emails",
        lambda: frozenset({"admin@example.com"}),
    )
    monkeypatch.setattr(
        "apps.api.routes.admin_common._configured_admin_emails",
        lambda: frozenset({"admin@example.com"}),
    )
    monkeypatch.setattr(
        get_container().auth_provider,
        "get_current_user",
        lambda: AuthenticatedUser(
            id="admin",
            email="admin@example.com",
            email_verified=True,
        ),
    )
    database = Database()
    monkeypatch.setattr("apps.api.routes.admin_users._admin_client", lambda: database)
    monkeypatch.setattr("apps.api.routes.admin_user_actions._admin_client", lambda: database)
    return TestClient(app), database


def body(**kwargs: Any) -> dict[str, Any]:
    return {
        "action": "restrict_marketplace",
        "reason": "spam",
        "note": "Verified repeated spam",
        "owner_ids": ["a"],
        **kwargs,
    }


def test_country_filter_goes_to_the_database_not_to_a_page_of_results(
    portal: tuple[TestClient, Database],
) -> None:
    """QK-07: the filter, the total and the per-country counts are computed by
    admin_users_directory (checked in tests/integration/test_admin_directories.py and
    tests/sql/admin_directories.mjs); here the API must pass them through unchanged."""
    browser, database = portal
    row = {"id": "b", "email": "b@example.com", "created_at": "2026-01-01T00:00:00+00:00"}
    database.rpc = Mock(
        return_value=SimpleNamespace(
            execute=lambda: SimpleNamespace(
                data={
                    "total": 1,
                    "page": 1,
                    "page_size": 1,
                    "countries": {"FR": 1, "IT": 1, "unknown": 1},
                    "rows": [{**row, "home_country_code": "FR"}],
                }
            )
        )
    )
    result = browser.get("/admin/users", params={"country": "FR", "page_size": 1}).json()
    database.rpc.assert_called_once_with(
        "admin_users_directory", {"p_q": "", "p_country": "FR", "p_page": 1, "p_page_size": 1}
    )
    assert result["total"] == 1 and result["users"][0]["id"] == "b"
    assert result["countries"] == {"FR": 1, "IT": 1, "unknown": 1}


@pytest.mark.parametrize(
    "path", ["/admin/users/a", "/admin/user-actions/preview", "/admin/user-actions/execute"]
)
def test_normal_user_cannot_read_or_mutate_other_accounts(
    portal: tuple[TestClient, Database],
    monkeypatch: pytest.MonkeyPatch,
    path: str,
) -> None:
    monkeypatch.setattr(
        get_container().auth_provider,
        "get_current_user",
        lambda: AuthenticatedUser(
            id="b",
            email="b@example.com",
            email_verified=True,
        ),
    )
    browser, database = portal
    response = (
        browser.get(path)
        if path.endswith("/a")
        else browser.post(
            path,
            json=body()
            if path.endswith("preview")
            else {"token": "invalid-token", "confirmed": True},
        )
    )
    assert response.status_code == 403
    database.rpc.assert_not_called()


def test_detail_is_scoped_and_failure_is_visible(portal: tuple[TestClient, Database]) -> None:
    browser, database = portal
    database.data["user_devices"] = [
        {"owner_id": "a", "device_id": "a-device"},
        {"owner_id": "b", "device_id": "b-device"},
    ]
    database.rpc.side_effect = RuntimeError("secret person@example.com")
    response = browser.get("/admin/users/a")
    assert response.status_code == 200
    data = response.json()
    assert data["usage"] is None and "usage" in data["unavailable"]
    assert "b-device" not in response.text and "secret" not in response.text
    assert browser.get("/admin/users/missing").status_code == 404


def test_preview_is_read_only_and_deduplicates_accounts(
    portal: tuple[TestClient, Database],
) -> None:
    browser, database = portal
    response = browser.post("/admin/user-actions/preview", json=body(owner_ids=["a", "a", "b"]))
    assert response.status_code == 200
    assert len(response.json()["users"]) == 2
    database.rpc.assert_not_called()


def test_all_results_is_frozen_to_filters_and_signed(portal: tuple[TestClient, Database]) -> None:
    browser, database = portal
    prepared = browser.post(
        "/admin/user-actions/preview", json=body(owner_ids=[], all_results=True, country="FR")
    ).json()
    assert [user["id"] for user in prepared["users"]] == ["b"]
    database.data["user_locations"].append({"owner_id": "c", "home_country_code": "FR"})
    result = browser.post(
        "/admin/user-actions/execute", json={"token": prepared["token"], "confirmed": True}
    )
    assert result.status_code == 200
    assert [row["id"] for row in result.json()["results"]] == ["b"]
    assert database.rpc.call_args.args[1]["p_owner_id"] == "b"
    database.rpc.reset_mock()
    assert (
        browser.post(
            "/admin/user-actions/execute",
            json={"token": prepared["token"] + "tampered", "confirmed": True},
        ).status_code
        == 409
    )
    database.rpc.assert_not_called()


def test_expired_preview_or_different_admin_is_rejected(
    portal: tuple[TestClient, Database],
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    browser, _ = portal
    token = browser.post("/admin/user-actions/preview", json=body()).json()["token"]
    monkeypatch.setattr("apps.api.routes.admin_user_actions.time.time", lambda: 9_999_999_999)
    assert (
        browser.post(
            "/admin/user-actions/execute", json={"token": token, "confirmed": True}
        ).status_code
        == 409
    )


def test_bulk_returns_each_failure_without_leaking_provider_details(
    portal: tuple[TestClient, Database],
) -> None:
    browser, database = portal
    token = browser.post("/admin/user-actions/preview", json=body(owner_ids=["a", "b"])).json()[
        "token"
    ]
    database.rpc.side_effect = [
        RuntimeError("private token"),
        SimpleNamespace(
            execute=lambda: SimpleNamespace(data={"status": "applied", "changed": True})
        ),
    ]
    response = browser.post("/admin/user-actions/execute", json={"token": token, "confirmed": True})
    assert [result["status"] for result in response.json()["results"]] == ["failed", "applied"]
    assert "private token" not in response.text


def test_protected_accounts_rechecked_after_preview(portal: tuple[TestClient, Database]) -> None:
    browser, database = portal
    database.users.append(account("admin"))
    assert (
        browser.post("/admin/user-actions/preview", json=body(owner_ids=["admin"])).status_code
        == 422
    )
    token = browser.post("/admin/user-actions/preview", json=body()).json()["token"]
    database.users[0].email = "admin@example.com"
    result = browser.post(
        "/admin/user-actions/execute", json={"token": token, "confirmed": True}
    ).json()
    assert result["results"][0]["status"] == "protected"
    database.rpc.assert_not_called()


def test_case_link_must_concern_target_and_not_reporter(
    portal: tuple[TestClient, Database],
) -> None:
    browser, database = portal
    database.data["marketplace_conversations"] = [
        {"id": "thread", "buyer_id": "a", "seller_id": "b"}
    ]
    database.data["marketplace_conversation_reports"] = [
        {"id": "report", "conversation_id": "thread", "reporter_id": "a"}
    ]
    assert (
        browser.post(
            "/admin/user-actions/preview",
            json=body(
                owner_ids=[],
                cases=[{"owner_id": "a", "queue": "marketplace_messages", "id": "report"}],
            ),
        ).status_code
        == 422
    )
    prepared = browser.post(
        "/admin/user-actions/preview",
        json=body(
            owner_ids=[], cases=[{"owner_id": "b", "queue": "marketplace_messages", "id": "report"}]
        ),
    )
    assert prepared.status_code == 200
    browser.post(
        "/admin/user-actions/execute", json={"token": prepared.json()["token"], "confirmed": True}
    )
    assert database.rpc.call_args.args[1]["p_case_id"] == "report"


def test_moderation_separates_received_filed_and_excludes_other_users(
    portal: tuple[TestClient, Database],
) -> None:
    _, database = portal
    database.data["marketplace_listings"] = [
        {"id": "ad-a", "owner_id": "a"},
        {"id": "ad-b", "owner_id": "b"},
    ]
    database.data["marketplace_listing_reports"] = [
        {"id": "received", "listing_id": "ad-a", "reporter_owner_id": "b"},
        {"id": "filed", "listing_id": "ad-b", "reporter_owner_id": "a"},
        {"id": "unrelated", "listing_id": "ad-b", "reporter_owner_id": "c"},
    ]
    result = moderation(database, "a")
    assert result["received"] == result["filed"] == 1
    assert "unrelated" not in str(result)
    # Real PostgREST applies the explicit SELECT list; check the route's projection too.
    assert {event["direction"] for event in result["events"]} == {"filed", "received"}
    assert "reporter_owner_id" not in str(result)


@pytest.mark.parametrize(
    "changes", [{"note": "  "}, {"duration_days": 91}, {"all_results": True}, {"owner_ids": []}]
)
def test_invalid_actions_rejected(
    portal: tuple[TestClient, Database], changes: dict[str, Any]
) -> None:
    browser, database = portal
    assert browser.post("/admin/user-actions/preview", json=body(**changes)).status_code == 422
    database.rpc.assert_not_called()


def test_expired_restriction_does_not_block_marketplace() -> None:
    restriction = MarketplaceRestriction(
        owner_id="a", reason="spam", expires_at=datetime.now(UTC) - timedelta(seconds=1)
    )
    assert not restriction.active


def test_action_tokens_are_signed_with_the_secret_value_not_its_accessor() -> None:
    """The key is the configured secret string; a bound method's repr would
    change whenever any setting changes and is not the intended key."""
    import hashlib
    import hmac

    from apps.api.routes.admin_user_actions import _signature

    secret = get_container().settings.reporter_pseudonym_secret()
    expected = hmac.new(
        f"admin-user-actions:{secret}".encode(), b"payload", hashlib.sha256
    ).hexdigest()
    assert _signature("payload") == expected


# --- plan changes require fresh Supabase TOTP proof, not merely an admin JWT ---


@pytest.mark.parametrize(
    "caller",
    [
        AuthenticatedUser(id="b", email="b@example.com", email_verified=True),
        AuthenticatedUser(id="x", email="admin@example.com", email_verified=False),
    ],
)
def test_only_confirmed_admin_can_change_plan(
    portal: tuple[TestClient, Database],
    monkeypatch: pytest.MonkeyPatch,
    caller: AuthenticatedUser,
) -> None:
    monkeypatch.setattr(get_container().auth_provider, "get_current_user", lambda: caller)
    browser, database = portal
    response = browser.post("/admin/users/a/plan", json={"plan": "ultra", "totp_code": "123456"})
    assert response.status_code == 403
    database.rpc.assert_not_called()


def test_team_accounts_are_protected_even_with_valid_totp(
    portal: tuple[TestClient, Database],
) -> None:
    browser, database = portal
    database.users.append(account("admin"))
    database.users[-1].email = "admin@example.com"
    response = browser.post("/admin/users/admin/plan", json={"plan": None, "totp_code": "123456"})
    assert response.status_code == 403
    database.rpc.assert_not_called()


@pytest.mark.parametrize(
    "payload",
    [
        {"plan": "pro"},
        {"plan": "gold", "totp_code": "123456"},
        {"plan": "pro", "totp_code": "12"},
        {"plan": "pro", "totp_code": "abcdef"},
    ],
)
def test_plan_change_requires_six_digit_totp(
    portal: tuple[TestClient, Database], payload: dict[str, Any]
) -> None:
    browser, database = portal
    assert browser.post("/admin/users/a/plan", json=payload).status_code == 422
    database.rpc.assert_not_called()


def test_plan_change_calls_atomic_audited_rpc_only_after_totp(
    portal: tuple[TestClient, Database],
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    browser, database = portal
    proof = "a" * 64
    monkeypatch.setattr("apps.api.routes.admin_users._verify_plan_totp", lambda *_: proof)
    database.rpc.side_effect = lambda method, _: SimpleNamespace(
        execute=lambda: SimpleNamespace(
            data=True if method == "admin_plan_totp_register_attempt" else None
        )
    )
    response = browser.post("/admin/users/a/plan", json={"plan": "pro", "totp_code": "123456"})
    assert response.status_code == 200
    assert response.json() == {"owner_id": "a", "plan": "pro"}
    assert [call.args[0] for call in database.rpc.call_args_list] == [
        "admin_plan_totp_register_attempt",
        "admin_change_user_plan_totp",
    ]
    assert database.rpc.call_args.args[1] == {
        "p_owner_id": "a",
        "p_admin_id": "admin",
        "p_plan": "pro",
        "p_code_digest": proof,
    }


def test_the_owner_id_reaches_the_plan_rpc_as_a_string_not_a_uuid_object(
    portal: tuple[TestClient, Database],
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    """QK-07c: admin_change_user_plan takes p_owner_id as text, so the API sends the id
    exactly as the text it got in the URL, also when it has the shape of a uuid."""
    browser, database = portal
    owner = "33333333-3333-4333-8333-333333333333"
    database.users.append(account(owner))
    monkeypatch.setattr("apps.api.routes.admin_users._verify_plan_totp", lambda *_: "b" * 64)
    database.rpc.side_effect = lambda method, _: SimpleNamespace(
        execute=lambda: SimpleNamespace(
            data=True if method == "admin_plan_totp_register_attempt" else None
        )
    )
    response = browser.post(
        f"/admin/users/{owner}/plan", json={"plan": "ultra", "totp_code": "123456"}
    )
    assert response.status_code == 200
    sent = database.rpc.call_args.args[1]
    assert database.rpc.call_args.args[0] == "admin_change_user_plan_totp"
    assert sent["p_owner_id"] == owner and type(sent["p_owner_id"]) is str


def test_rate_limit_fails_closed_before_totp_verification(
    portal: tuple[TestClient, Database],
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    browser, database = portal
    database.rpc.side_effect = lambda *_: SimpleNamespace(
        execute=lambda: SimpleNamespace(data=False)
    )

    def must_not_run(*_: Any) -> str:
        raise AssertionError("TOTP should not be checked after rate limit")

    monkeypatch.setattr("apps.api.routes.admin_users._verify_plan_totp", must_not_run)
    response = browser.post("/admin/users/a/plan", json={"plan": "plus", "totp_code": "123456"})
    assert response.status_code == 429
    assert database.rpc.call_count == 1


def test_missing_or_invalid_totp_cannot_reach_plan_rpc(
    portal: tuple[TestClient, Database],
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    browser, database = portal
    database.rpc.side_effect = lambda *_: SimpleNamespace(
        execute=lambda: SimpleNamespace(data=True)
    )

    def invalid_factor(*_: Any) -> str:
        raise HTTPException(status_code=428, detail="TOTP required")

    monkeypatch.setattr("apps.api.routes.admin_users._verify_plan_totp", invalid_factor)
    response = browser.post("/admin/users/a/plan", json={"plan": "plus", "totp_code": "123456"})
    assert response.status_code == 428
    assert [call.args[0] for call in database.rpc.call_args_list] == [
        "admin_plan_totp_register_attempt"
    ]


def test_plan_rpc_failure_never_leaks_internal_error(
    portal: tuple[TestClient, Database],
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    browser, database = portal
    monkeypatch.setattr("apps.api.routes.admin_users._verify_plan_totp", lambda *_: "b" * 64)

    def execute_rpc(method: str, _: dict[str, Any]) -> Any:
        if method == "admin_plan_totp_register_attempt":
            return SimpleNamespace(execute=lambda: SimpleNamespace(data=True))
        raise RuntimeError("internal secret from Postgres")

    database.rpc.side_effect = execute_rpc
    response = browser.post("/admin/users/a/plan", json={"plan": "plus", "totp_code": "123456"})
    assert response.status_code == 409
    assert "secret" not in response.text
