"""The hourly scheduler applies the retention of the chat and deletes the files without a row:
two routes with the scheduler's secret, two steps of the workflow, and neither one stops the
other jobs."""

from __future__ import annotations

import re
from datetime import timedelta
from pathlib import Path

import pytest
from fastapi.testclient import TestClient

from apps.api.main import app
from packages.bootstrap.container import get_container
from packages.core.domain.common.entity import new_id, utc_now
from packages.core.domain.conversation.attachment import ChatAttachment
from packages.infrastructure.storage.in_memory_media_storage import InMemoryMediaStorage

SECRET = "test-scheduler-secret"
HEADERS = {"X-VetApp-Scheduler": SECRET}
MAINTENANCE = "/admin/lifecycle/chat-maintenance"
SWEEP = "/admin/lifecycle/sweep-media-storage"


@pytest.fixture
def client(monkeypatch: pytest.MonkeyPatch, tmp_path: Path) -> TestClient:
    monkeypatch.setenv("ADMIN_SCHEDULER_SECRET", SECRET)
    # Never the attachments of whoever runs the tests.
    monkeypatch.setenv("MEDIA_STORAGE_DIR", str(tmp_path))
    return TestClient(app, raise_server_exceptions=False)


@pytest.fixture
def storage(client: TestClient, monkeypatch: pytest.MonkeyPatch) -> InMemoryMediaStorage:
    memory = InMemoryMediaStorage()
    monkeypatch.setattr(get_container(), "media_storage", memory)
    return memory


def _file(storage: InMemoryMediaStorage, *, days: int, row: bool) -> str:
    key, written = new_id(), utc_now() - timedelta(days=days)
    storage.save(key, b"bytes")
    storage.written_at[key] = written
    if row:
        get_container().chat_attachment_repository.save(
            ChatAttachment(
                id=key, owner_id="demo-user", pet_id="p1", storage_key=key,
                content_type="image/jpeg", original_filename="f.jpg", created_at=written,
            )
        )  # fmt: skip
    return key


@pytest.mark.parametrize("route", [MAINTENANCE, SWEEP])
def test_only_the_scheduler_may_call_them(client: TestClient, route: str) -> None:
    assert client.post(route).status_code == 403
    assert client.post(route, headers={"X-VetApp-Scheduler": "wrong"}).status_code == 403


def test_the_scheduler_deletes_unused_uploads_and_files_without_a_row(
    client: TestClient, storage: InMemoryMediaStorage, monkeypatch: pytest.MonkeyPatch
) -> None:
    monkeypatch.setattr(get_container().settings, "media_storage_sweep_enabled", True)
    unused = _file(storage, days=30, row=True)  # e.g. of a deleted medical record
    waiting = _file(storage, days=3, row=True)
    orphan = _file(storage, days=30, row=False)
    young = _file(storage, days=1, row=False)

    maintenance = client.post(MAINTENANCE, headers=HEADERS)
    assert maintenance.status_code == 200
    assert maintenance.json()["deleted"]["chat_attachments"] == 1
    assert set(storage.objects) == {waiting, orphan, young}

    sweep = client.post(SWEEP, headers=HEADERS)
    assert sweep.status_code == 200
    assert sweep.json()["deleted"] == 1
    assert set(storage.objects) == {waiting, young}
    assert not any(key in maintenance.text + sweep.text for key in (unused, orphan))


def test_when_one_fails_the_other_still_does_its_part(
    client: TestClient, storage: InMemoryMediaStorage, monkeypatch: pytest.MonkeyPatch
) -> None:
    def down(*_args: object, **_kwargs: object) -> None:
        raise RuntimeError("SEGRETO")

    monkeypatch.setattr(get_container().settings, "media_storage_sweep_enabled", True)
    orphan = _file(storage, days=30, row=False)
    repository = get_container().chat_attachment_repository
    with monkeypatch.context() as patch:
        patch.setattr(repository, "storage_keys_in_use", down)
        failed = client.post(SWEEP, headers=HEADERS)
        assert failed.status_code == 502 and "SEGRETO" not in failed.text
        assert orphan in storage.objects
        assert client.post(MAINTENANCE, headers=HEADERS).status_code == 200
    with monkeypatch.context() as patch:
        patch.setattr(repository, "list_orphans_before", down)
        failed = client.post(MAINTENANCE, headers=HEADERS)
        assert failed.status_code == 500 and "SEGRETO" not in failed.text
        assert client.post(SWEEP, headers=HEADERS).json()["deleted"] == 1


def test_the_hourly_workflow_calls_both_whatever_happened_to_the_other_steps() -> None:
    text = Path(".github/workflows/admin-scheduler.yml").read_text(encoding="utf-8")
    steps = re.split(r"(?m)^      - name: ", text)[1:]
    for route in (MAINTENANCE, SWEEP):
        (step,) = [step for step in steps if route in step]
        assert "\n        if: ${{ !cancelled() }}\n" in step
        assert "--request POST" in step and "X-VetApp-Scheduler: $TOKEN" in step
    # A failed step stops no other one: all but the first two run whatever happened before.
    assert all("if: ${{ !cancelled() }}" in step for step in steps[2:])
