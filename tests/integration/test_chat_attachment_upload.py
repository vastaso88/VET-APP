"""The upload exactly as the mobile app performs it (2026-10-04): a
multipart POST whose file part is declared application/octet-stream."""

from fastapi.testclient import TestClient
from pytest import MonkeyPatch
from starlette.datastructures import UploadFile

from apps.api.main import app
from packages.bootstrap.container import get_container
from packages.core.application.services.upload_chat_attachment import (
    DEFAULT_MAX_ATTACHMENT_BYTES,
)
from packages.core.domain.conversation.media_privacy import strip_image_metadata
from packages.core.domain.conversation.media_type import PNG

PNG_BYTES = b"\x89PNG\r\n\x1a\n" + b"\x00" * 64


def _pet_id(client: TestClient) -> str:
    created = client.post("/pets", json={"name": "Rex", "species": "Cane"}).json()
    pet_id: str = created["pet_profile"]["id"]
    return pet_id


def test_the_apps_real_upload_request_is_accepted_and_the_file_is_served_back() -> None:
    client = TestClient(app)

    response = client.post(
        "/chat-attachments",
        data={"pet_id": _pet_id(client)},
        files={"file": ("zampa.png", PNG_BYTES, "application/octet-stream")},
    )

    assert response.status_code == 200
    attachment = response.json()["attachment"]
    assert attachment["content_type"] == "image/png"

    served = client.get(f"/chat-attachments/{attachment['id']}/file")

    assert served.status_code == 200
    assert served.headers["content-type"] == "image/png"
    # Served as stored: the image without its metadata chunks.
    assert served.content == strip_image_metadata(PNG_BYTES, PNG)


def test_an_unsupported_file_is_rejected_with_a_stable_error_code() -> None:
    client = TestClient(app)

    response = client.post(
        "/chat-attachments",
        data={"pet_id": _pet_id(client)},
        files={"file": ("nota.txt", b"just some text", "image/png")},
    )

    assert response.status_code == 400
    assert response.json()["detail"].startswith("unsupported_attachment_type")


def test_an_oversized_file_is_refused_without_reading_it_all(monkeypatch: MonkeyPatch) -> None:
    # Passive security review 8/12/2026: the route reads at most one byte past the limit, and
    # the refusal stays the one the apps already know.
    client = TestClient(app)
    pet_id = _pet_id(client)
    container = get_container()
    saved: list[object] = []
    monkeypatch.setattr(container.chat_attachment_repository, "save", saved.append)
    stored: list[object] = []
    monkeypatch.setattr(container.media_storage, "save", lambda *a, **k: stored.append(a))
    asked: list[int] = []
    real_read = UploadFile.read

    async def counting_read(self: UploadFile, size: int = -1) -> bytes:
        asked.append(size)
        return await real_read(self, size)

    monkeypatch.setattr(UploadFile, "read", counting_read)
    oversized = PNG_BYTES + b"\x00" * (DEFAULT_MAX_ATTACHMENT_BYTES * 2)

    response = client.post(
        "/chat-attachments",
        data={"pet_id": pet_id},
        files={"file": ("grande.png", oversized, "application/octet-stream")},
    )

    assert response.status_code == 400
    assert response.json()["detail"].startswith("attachment_too_large")
    assert asked == [DEFAULT_MAX_ATTACHMENT_BYTES + 1]
    assert saved == []
    assert stored == []
