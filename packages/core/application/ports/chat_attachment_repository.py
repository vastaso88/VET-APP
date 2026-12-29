from collections.abc import Sequence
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

    def storage_keys_in_use(self, storage_keys: list[str]) -> set[str]:
        """The keys among [storage_keys] that a row points at. Raises when the answer fails
        or is not whole: a missing key means "no row", never "not told"."""
        ...


class AttachmentReferences(Protocol):
    """A table that points at uploaded files (the medical record, the ongoing illnesses):
    those files have no conversation and must never be taken for unsent uploads."""

    def attachment_ids_in_use(self, attachment_ids: list[str]) -> set[str]: ...


def attachment_ids_in_use_by(
    references: Sequence[AttachmentReferences], attachment_ids: list[str]
) -> set[str] | None:
    """The ids one of [references] points at; None when a table cannot be read (the caller
    then deletes no file: deleting nothing is the safe answer)."""
    in_use: set[str] = set()
    if not attachment_ids:
        return in_use
    try:
        for table in references:
            in_use |= table.attachment_ids_in_use(attachment_ids)
    except Exception:  # noqa: BLE001 - any failure means "cannot tell"
        return None
    return in_use
