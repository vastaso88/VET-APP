from typing import Literal
from urllib.parse import quote

from fastapi import APIRouter, Depends, File, Form, Header, HTTPException, UploadFile
from fastapi.responses import Response

from apps.api.dependencies.container import get_container
from apps.api.dependencies.subscription import allowlist_email, require_active_subscription
from packages.core.application.services.upload_chat_attachment import (
    DEFAULT_MAX_ATTACHMENT_BYTES,
    UploadChatAttachmentInput,
)
from packages.core.domain.common.language import resolve_language
from packages.infrastructure.auth.age_guarded_auth_provider import require_chat_notice

router = APIRouter(prefix="/chat-attachments", tags=["chat-attachments"])


@router.post("", dependencies=[Depends(require_active_subscription)])
async def upload_attachment(
    pet_id: str = Form(..., max_length=100),
    file: UploadFile = File(...),
    accept_language: str | None = Header(default=None),
    # "medical_record" from the record's upload page, "pet_condition" from an illness
    # (2/12/2026); absent = chat, as before.
    purpose: Literal["chat", "medical_record", "pet_condition"] = Form("chat"),
) -> dict[str, object]:
    container = get_container()
    with require_chat_notice():
        user = container.auth_provider.get_current_user()
    # At most one byte past the limit (passive security review 8/12/2026): enough for the
    # service to refuse an oversized file with its usual `attachment_too_large`, without loading
    # the whole upload into memory first.
    file_bytes = await file.read(DEFAULT_MAX_ATTACHMENT_BYTES + 1)
    result = container.upload_chat_attachment_service().execute(
        UploadChatAttachmentInput(
            owner_id=user.id,
            pet_id=pet_id,
            file_bytes=file_bytes,
            filename=file.filename or "photo",
            content_type=file.content_type or "application/octet-stream",
            owner_display_name=user.display_name,
            quota_exempt=allowlist_email(user) in container.developer_emails,
            language=resolve_language(None, accept_language),
            purpose=purpose,
        )
    )
    body: dict[str, object] = result.model_dump()
    # False while photos are saved but never read (docs/compliance/19): the
    # app then says so instead of "automatic reading failed".
    body["photo_reading"] = container.photo_reading_enabled
    return body


@router.get("/{attachment_id}/file")
def get_attachment_file(attachment_id: str) -> Response:
    container = get_container()
    user = container.auth_provider.get_current_user()
    attachment = container.chat_attachment_repository.get(attachment_id)
    if attachment is None or attachment.owner_id != user.id:
        # Same response for "not found" and "not yours" — never confirm
        # to a caller that a given id exists but belongs to someone else.
        raise HTTPException(status_code=404, detail="attachment not found")
    content = container.media_storage.read(attachment.storage_key)
    if content is None:
        raise HTTPException(status_code=404, detail="attachment file not found")
    # RFC 5987 form, so a filename with accents or spaces survives intact.
    filename = quote(attachment.original_filename or "allegato", safe="")
    return Response(
        content=content,
        media_type=attachment.content_type,
        headers={
            "Content-Disposition": f"inline; filename*=UTF-8''{filename}",
            # The stored type comes from the file's own signature; never
            # let a browser second-guess it.
            "X-Content-Type-Options": "nosniff",
        },
    )
