from datetime import datetime
from typing import Protocol

from packages.core.domain.conversation.attachment import ChatAttachment


class ChatAttachmentRepository(Protocol):
    def save(self, attachment: ChatAttachment) -> ChatAttachment: ...

    def get(self, attachment_id: str) -> ChatAttachment | None: ...

    def list_by_conversation(self, conversation_id: str) -> list[ChatAttachment]: ...

    def list_orphans_before(
        self, cutoff: datetime, *, limit: int = 200, offset: int = 0
    ) -> list[ChatAttachment]:
        """Attachments never tied to a conversation, uploaded before [cutoff], oldest first
        ([offset] skips that many, so a caller can page past the ones it keeps)."""
        ...

    def delete(self, attachment_id: str) -> None: ...


class AttachmentReferences(Protocol):
    """A table that points at uploaded files (the medical record, the ongoing illnesses):
    those files have no conversation and must never be taken for unsent uploads."""

    def attachment_ids_in_use(self, attachment_ids: list[str]) -> set[str]: ...
