"""A failed ingestion run never hands the raw exception text to the client (passive security
review 8/12/2026, item 12): neither in the error of the route, nor in the job tables the portal
lists, nor in the scheduler's outcomes. The client gets a fixed code, the exception's type and a
reference; the log line has the same, never the text. Nothing leaves the process: the place
source is a stub that fails, the database client a mock."""

from __future__ import annotations

import logging
from types import SimpleNamespace
from typing import Any
from unittest.mock import Mock

import pytest
from fastapi.testclient import TestClient

from apps.api.main import app
from packages.bootstrap.container import get_container
from packages.core.application.ports.auth_provider import AuthenticatedUser

SECRET = "SEGRETO-INTERNO host=db.internal password=hunter2"
PLACE = {"latitude": 45.0, "longitude": 9.0, "radius_km": 1}


class _FailingCatalog:
    def list_osm_places(self, _box: Any) -> Any:
        raise RuntimeError(SECRET)


class _NoEvidence:
    def retrieve(self, _request: Any) -> list[Any]:
        return []


def _client() -> Mock:
    client = Mock()
    client.written = []

    def table(name: str) -> Mock:
        query = Mock()

        def record(values: dict[str, Any]) -> Mock:
            client.written.append((name, values))
            return query

        query.insert.side_effect = record
        query.update.side_effect = record
        query.eq.return_value = query
        query.execute.return_value = SimpleNamespace(data=[])
        return query

    client.table.side_effect = table
    schedule = {
        "id": "sched-1",
        "engine": "scientific",
        "interval_hours": 24,
        "payload": {"query": "dog"},
        "next_run_at": None,
    }

    def rpc(name: str, _parameters: Any) -> Mock:
        if name == "admin_ingest_scientific_documents":
            raise RuntimeError(SECRET)
        call = Mock()
        call.execute.return_value = SimpleNamespace(data=[schedule])
        return call

    client.rpc.side_effect = rpc
    return client


@pytest.fixture
def admin(monkeypatch: pytest.MonkeyPatch) -> Mock:
    monkeypatch.setattr(
        "apps.api.routes.admin_common._configured_admin_emails",
        lambda: frozenset({"admin@example.com"}),
    )
    monkeypatch.setattr(
        get_container().auth_provider,
        "get_current_user",
        lambda: AuthenticatedUser(id="admin-id", email="admin@example.com"),
    )
    monkeypatch.setattr(get_container(), "radar_catalog_repository", _FailingCatalog())
    monkeypatch.setattr(get_container(), "evidence_retriever", _NoEvidence())
    client = _client()
    monkeypatch.setattr("apps.api.routes.admin_ingestion._admin_client", lambda: client)
    monkeypatch.setattr("apps.api.routes.admin_ingestion._require_scheduler_token", lambda _: None)
    return client


def _no_secret(*texts: object) -> None:
    for text in texts:
        assert "SEGRETO" not in str(text)
        assert "hunter2" not in str(text)


def test_a_failed_preview_says_a_code_not_the_exception(
    admin: Mock, caplog: pytest.LogCaptureFixture
) -> None:
    with caplog.at_level(logging.WARNING):
        answer = TestClient(app).post("/admin/geographic/preview", json=PLACE)

    assert answer.status_code == 502
    assert "geographic_preview_failed (RuntimeError), ref " in answer.json()["detail"]
    _no_secret(answer.text, caplog.text)
    assert "geographic_preview_failed" in caplog.text


def test_a_failed_run_keeps_the_text_out_of_the_answer_and_of_the_job_row(
    admin: Mock, caplog: pytest.LogCaptureFixture
) -> None:
    with caplog.at_level(logging.WARNING):
        answer = TestClient(app).post("/admin/scientific/ingest", json={"query": "dog"})

    assert answer.status_code == 502
    assert "scientific_ingestion_failed (RuntimeError), ref " in answer.json()["detail"]
    failed = [values for name, values in admin.written if values.get("status") == "failed"]
    assert failed and failed[0]["error_message"].startswith("scientific_ingestion_failed")
    _no_secret(answer.text, admin.written, caplog.text)


def test_the_scheduler_outcome_carries_a_code_not_the_exception(
    admin: Mock, caplog: pytest.LogCaptureFixture
) -> None:
    with caplog.at_level(logging.WARNING):
        answer = TestClient(app).post("/admin/scheduler/tick", headers={"X-VetApp-Scheduler": "t"})

    assert answer.status_code == 200
    (outcome,) = answer.json()["outcomes"]
    assert outcome["status"] == "failed"
    assert "scientific_ingestion_failed" in outcome["error"]
    schedule_rows = [values for name, values in admin.written if "last_error" in values]
    assert schedule_rows and "scientific_ingestion_failed" in schedule_rows[0]["last_error"]
    _no_secret(answer.text, admin.written, caplog.text)
