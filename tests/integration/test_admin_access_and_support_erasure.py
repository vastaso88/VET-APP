"""The portal writes down who looked at which account (admin_access_log), and erases an
account on the owner's request by e-mail only with the reference typed again, the box of the
checked sender and the register written first. Synthetic accounts only; the database client
is a stub."""

from datetime import UTC, date, datetime, timedelta
from types import SimpleNamespace
from typing import Any
from unittest.mock import Mock

import pytest
from fastapi.routing import APIRoute
from fastapi.testclient import TestClient

from apps.api.main import app
from apps.api.routes.admin_support_erasure import router as support_erasure_router
from packages.bootstrap.container import get_container
from packages.core.application.ports.account_eraser import ErasureReport
from packages.core.application.ports.auth_provider import AuthenticatedUser
from packages.core.domain.account_deletion.log import DeletionReason, owner_fingerprint
from packages.core.domain.account_deletion.models import AccountDeletionRequest

ADMIN = "admin-id"
OWNER = "11111111-1111-4111-8111-111111111111"
TEAM = "33333333-3333-4333-8333-333333333333"
EMAILS = {OWNER: "owner@example.com", TEAM: "admin@example.com"}


class _MissingTable(Exception):
    code = "PGRST205"


class _Eraser:
    def __init__(self) -> None:
        self.erased: list[str] = []
        self.identities: list[str] = []

    def erase_data(self, owner_id: str) -> ErasureReport:
        self.erased.append(owner_id)
        return ErasureReport(rows_deleted={"pet_profiles": 2, "reminders": 1}, files_removed=3)

    def delete_identity(self, owner_id: str) -> None:
        self.identities.append(owner_id)


def _client(register_error: Exception | None = None) -> Mock:
    client = Mock()

    def user_by_id(owner_id: str) -> SimpleNamespace:
        return SimpleNamespace(
            user=SimpleNamespace(
                id=owner_id,
                email=EMAILS.get(owner_id, f"{owner_id}@example.com"),
                created_at=datetime(2026, 10, 1, tzinfo=UTC),
            )
        )

    client.auth.admin.get_user_by_id.side_effect = user_by_id
    # The directory function: the search asks it, then keeps the exact address only. Like the
    # real one (20261122100000_admin_directories.sql): a part of the address matches, newest
    # first, at most 100 a page, and a page past the end answers the last page again.
    client.directory_rows = [
        {"id": "other", "email": "owner@example.com.example", "created_at": "2026-10-02"},
        {"id": OWNER, "email": "owner@example.com", "created_at": "2026-10-01T00:00:00Z"},
        {"id": TEAM, "email": "admin@example.com", "created_at": "2026-01-01"},
    ]
    client.directory_calls = 0

    def directory(params: dict[str, Any]) -> dict[str, Any]:
        client.directory_calls += 1
        needle = params["p_q"].strip().lower()
        matching = [r for r in client.directory_rows if needle in str(r["email"]).lower()]
        size = min(max(params["p_page_size"], 1), 100)
        last = max(1, -(-len(matching) // size))
        page = min(max(params["p_page"], 1), last)
        return {
            "total": len(matching),
            "page": page,
            "page_size": size,
            "countries": {},
            "rows": matching[(page - 1) * size : page * size],
        }

    # The TOTP step-up: the attempt limit says yes, the code is used up the first time only.
    used: set[str] = set()

    def claim(params: dict[str, Any]) -> bool:
        fresh = params["p_code_digest"] not in used
        used.add(params["p_code_digest"])
        return fresh

    replies = {
        "admin_users_directory": directory,
        "admin_plan_totp_register_attempt": lambda _: client.attempts_allowed,
        "admin_totp_claim": claim,
    }
    client.attempts_allowed = True
    client.rpc.side_effect = lambda name, params: SimpleNamespace(
        execute=lambda: SimpleNamespace(data=replies[name](params))
    )
    rows: list[dict[str, Any]] = []
    client.rows = rows

    def table(name: str) -> Mock:
        query = Mock()
        if name == "admin_access_log":

            def insert(new: list[dict[str, Any]]) -> Mock:
                done = Mock()
                if register_error is not None:
                    done.execute.side_effect = register_error
                else:
                    done.execute.side_effect = lambda: rows.extend(new)
                return done

            query.insert.side_effect = insert
            return query
        query.select.return_value.eq.return_value.limit.return_value.execute.return_value = (
            SimpleNamespace(data=[])
        )
        return query

    client.table.side_effect = table
    return client


@pytest.fixture
def portal(monkeypatch: pytest.MonkeyPatch) -> dict[str, Any]:
    monkeypatch.setattr(
        "apps.api.routes.admin_common._configured_admin_emails",
        lambda: frozenset({"admin@example.com"}),
    )
    current = {"user": AuthenticatedUser(id=ADMIN, email="admin@example.com")}
    monkeypatch.setattr(get_container().auth_provider, "get_current_user", lambda: current["user"])
    state: dict[str, Any] = {"client": _client(), "eraser": _Eraser(), "current": current}
    for module in ("admin_support_erasure", "admin_users"):
        monkeypatch.setattr(f"apps.api.routes.{module}._admin_client", lambda: state["client"])
    monkeypatch.setattr(get_container(), "_build_account_eraser", lambda: state["eraser"])
    # Supabase Auth's verification of the TOTP code: a digest per code, as the real one.
    monkeypatch.setattr(
        "apps.api.routes.admin_support_erasure._verify_plan_totp",
        lambda admin_id, code: (code * 11)[:64].ljust(64, "0").replace("1", "a"),
    )
    return state


def _ref(owner_id: str = OWNER) -> str:
    from apps.api.routes.admin_support_erasure import _ref_of

    return _ref_of(owner_id)


def _erase_body(**changes: Any) -> dict[str, Any]:
    return {
        "owner_id": OWNER,
        "confirm_ref": _ref(),
        "request_received_on": (date.today() - timedelta(days=3)).isoformat(),
        "channel": "email",
        "sender_verified": True,
        "totp_code": "123456",
        **changes,
    }


def _logged() -> list[str]:
    return [
        entry.reason
        for entry in get_container().deletion_log_service._repository.list_all()  # noqa: SLF001
        if entry.owner_hash == owner_fingerprint(OWNER)
    ]


# --- who may do it ------------------------------------------------------------------------


def test_someone_who_is_not_an_admin_can_neither_search_nor_erase(portal: dict[str, Any]) -> None:
    portal["current"]["user"] = AuthenticatedUser(id="b", email="b@example.com")
    browser = TestClient(app)

    search = browser.post("/admin/support-erasures/search", json={"email": "owner@example.com"})
    assert search.status_code == 403
    assert browser.post("/admin/support-erasures", json=_erase_body()).status_code == 403
    assert portal["eraser"].erased == []
    assert portal["client"].rows == []


def test_a_team_account_is_never_found_nor_erased(portal: dict[str, Any]) -> None:
    browser = TestClient(app)

    found = browser.post("/admin/support-erasures/search", json={"email": "admin@example.com"})
    body = _erase_body(owner_id=TEAM, confirm_ref=_ref(TEAM))

    assert found.json()["accounts"] == []
    assert browser.post("/admin/support-erasures", json=body).status_code == 422
    assert portal["eraser"].erased == []


# --- the search ---------------------------------------------------------------------------


def test_the_search_shows_id_email_day_and_reference_only(portal: dict[str, Any]) -> None:
    answer = TestClient(app).post(
        "/admin/support-erasures/search", json={"email": " Owner@Example.com "}
    )

    assert answer.status_code == 200
    assert answer.json()["accounts"] == [
        {
            "id": OWNER,
            "email": "owner@example.com",
            "created_at": "2026-10-01T00:00:00Z",
            "ref": _ref(),
        }
    ]
    assert portal["client"].rows == [
        {
            "admin_id": ADMIN,
            "action": "support_erase_search",
            "owner_hash": owner_fingerprint(OWNER),
            "request_received_on": None,
        }
    ]


def test_the_address_travels_in_the_body_never_in_the_url(portal: dict[str, Any]) -> None:
    # Passive security review 8/12/2026: an address in the query string stays in the request
    # logs of the hosting and in the browser history.
    browser = TestClient(app)

    old = browser.get("/admin/support-erasures/search", params={"email": "owner@example.com"})

    assert old.status_code == 405
    assert portal["client"].rows == []
    routes = [route for route in support_erasure_router.routes if isinstance(route, APIRoute)]
    assert routes
    for route in routes:
        assert "email" not in [param.name for param in route.dependant.query_params], route.path


def test_the_search_is_not_limited_to_one_page_of_look_alikes(portal: dict[str, Any]) -> None:
    # 150 newer accounts contain the address; the real one, made first, is on the second page.
    client = portal["client"]
    look_alikes = [
        {"id": f"look-{n}", "email": f"x{n}.owner@example.com", "created_at": "2026-11-01"}
        for n in range(150)
    ]
    client.directory_rows = [*look_alikes, *client.directory_rows]

    answer = TestClient(app).post(
        "/admin/support-erasures/search", json={"email": "owner@example.com"}
    )

    assert answer.status_code == 200
    assert [account["id"] for account in answer.json()["accounts"]] == [OWNER]
    assert client.directory_calls == 2


def test_too_many_look_alikes_is_an_error_never_no_account(
    portal: dict[str, Any], monkeypatch: pytest.MonkeyPatch
) -> None:
    monkeypatch.setattr("apps.api.routes.admin_support_erasure._SEARCH_MAX_PAGES", 1)
    client = portal["client"]
    client.directory_rows = [
        *(
            {"id": f"look-{n}", "email": f"x{n}.owner@example.com", "created_at": "2026-11-01"}
            for n in range(150)
        ),
        *client.directory_rows,
    ]

    answer = TestClient(app).post(
        "/admin/support-erasures/search", json={"email": "owner@example.com"}
    )

    assert answer.status_code == 503
    assert "owner@example.com" not in answer.text
    assert portal["client"].rows == []


def test_an_overlong_address_is_refused(portal: dict[str, Any]) -> None:
    long_address = "a" * 320 + "@example.com"

    answer = TestClient(app).post("/admin/support-erasures/search", json={"email": long_address})

    assert answer.status_code == 422
    assert portal["client"].directory_calls == 0


# --- the erasure --------------------------------------------------------------------------


def test_the_erasure_needs_the_reference_typed_again(portal: dict[str, Any]) -> None:
    answer = TestClient(app).post(
        "/admin/support-erasures", json=_erase_body(confirm_ref=_ref("someone-else"))
    )

    assert answer.status_code == 422
    assert portal["eraser"].erased == []
    assert portal["client"].rows == []


def test_the_erasure_needs_the_box_of_the_checked_sender(portal: dict[str, Any]) -> None:
    browser = TestClient(app)
    for value in (False, None):
        body = _erase_body(sender_verified=value)
        assert browser.post("/admin/support-erasures", json=body).status_code == 422
    assert portal["eraser"].erased == []


def test_the_erasure_is_written_down_then_done_with_the_reason_of_a_request(
    portal: dict[str, Any], caplog: pytest.LogCaptureFixture
) -> None:
    deletions = get_container().account_deletion_repository
    now = datetime.now(UTC)
    deletions.create(
        AccountDeletionRequest(owner_id=OWNER, requested_at=now, purge_after=now + timedelta(30))
    )
    received = date.today() - timedelta(days=3)

    with caplog.at_level("INFO"):
        answer = TestClient(app).post("/admin/support-erasures", json=_erase_body())

    assert answer.status_code == 200
    assert answer.json() == {
        "erased": True,
        "rows_deleted": 3,
        "files_removed": 3,
        "channel": "email",
        # Sending is off in tests: the team confirms by answering the message.
        "confirmation_email": "sending_off",
    }
    assert portal["eraser"].erased == [OWNER] and portal["eraser"].identities == [OWNER]
    assert _logged() == [DeletionReason.SUPPORT_REQUEST]
    assert deletions.get(OWNER) is None
    assert portal["client"].rows == [
        {
            "admin_id": ADMIN,
            "action": "support_erase",
            "owner_hash": owner_fingerprint(OWNER),
            "request_received_on": received.isoformat(),
        }
    ]
    assert "account erased on request: rows=3 files=3" in caplog.text
    assert "owner@example.com" not in caplog.text
    assert "owner@example.com" not in str(portal["client"].rows)


def test_no_register_no_erasure(portal: dict[str, Any]) -> None:
    portal["client"] = _client(register_error=RuntimeError("database down"))

    answer = TestClient(app).post("/admin/support-erasures", json=_erase_body())

    assert answer.status_code == 503
    assert portal["eraser"].erased == []


def test_before_the_script_has_run_the_erasure_still_works(portal: dict[str, Any]) -> None:
    portal["client"] = _client(register_error=_MissingTable())

    assert TestClient(app).post("/admin/support-erasures", json=_erase_body()).status_code == 200
    assert portal["eraser"].erased == [OWNER]


def test_a_request_from_the_future_is_refused(portal: dict[str, Any]) -> None:
    tomorrow = (date.today() + timedelta(days=2)).isoformat()

    answer = TestClient(app).post(
        "/admin/support-erasures", json=_erase_body(request_received_on=tomorrow)
    )

    assert answer.status_code == 422
    assert portal["eraser"].erased == []


# --- the TOTP code -----------------------------------------------------------------------


def test_without_a_valid_totp_code_nothing_is_erased(portal: dict[str, Any]) -> None:
    browser = TestClient(app)
    for code in ("", "12345", "abcdef", None):
        body = _erase_body(totp_code=code)
        assert browser.post("/admin/support-erasures", json=body).status_code == 422
    assert portal["eraser"].erased == []


def test_a_code_refused_by_supabase_erases_nothing(
    portal: dict[str, Any], monkeypatch: pytest.MonkeyPatch
) -> None:
    from fastapi import HTTPException

    def refuse(admin_id: str, code: str) -> str:
        raise HTTPException(status_code=400, detail="Invalid TOTP code")

    monkeypatch.setattr("apps.api.routes.admin_support_erasure._verify_plan_totp", refuse)

    assert TestClient(app).post("/admin/support-erasures", json=_erase_body()).status_code == 400
    assert portal["eraser"].erased == []
    assert portal["client"].rows == []


def test_too_many_attempts_erase_nothing(portal: dict[str, Any]) -> None:
    portal["client"].attempts_allowed = False

    assert TestClient(app).post("/admin/support-erasures", json=_erase_body()).status_code == 429
    assert portal["eraser"].erased == []


def test_one_code_erases_one_account_only(portal: dict[str, Any]) -> None:
    browser = TestClient(app)

    assert browser.post("/admin/support-erasures", json=_erase_body()).status_code == 200
    again = browser.post("/admin/support-erasures", json=_erase_body())

    assert again.status_code == 409
    assert portal["eraser"].erased == [OWNER]


# --- the views of the portal are written down ---------------------------------------------


def test_looking_at_an_account_writes_who_and_when_but_no_address(portal: dict[str, Any]) -> None:
    # The stub answers only the register: the rest of the page does not matter here.
    TestClient(app, raise_server_exceptions=False).get(f"/admin/users/{OWNER}")

    assert portal["client"].rows[0]["action"] == "user_detail"
    assert portal["client"].rows[0]["owner_hash"] == owner_fingerprint(OWNER)
    assert portal["client"].rows[0]["admin_id"] == ADMIN
    assert "owner@example.com" not in str(portal["client"].rows)


def test_without_the_register_the_account_is_not_shown(portal: dict[str, Any]) -> None:
    portal["client"] = _client(register_error=RuntimeError("database down"))

    answer = TestClient(app).get(f"/admin/users/{OWNER}")

    assert answer.status_code == 503
    assert "owner@example.com" not in answer.text
