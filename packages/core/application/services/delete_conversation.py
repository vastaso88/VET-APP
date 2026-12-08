import logging
from collections.abc import Sequence

from pydantic import BaseModel

from packages.core.application.ports.chat_attachment_repository import (
    AttachmentReferences,
    ChatAttachmentRepository,
    attachment_ids_in_use_by,
)
from packages.core.application.ports.conversation_repository import ConversationRepository
from packages.core.application.ports.media_storage import MediaStorage
from packages.shared.errors.base import ValidationError

logger = logging.getLogger(__name__)


class DeleteConversationInput(BaseModel):
    owner_id: str
    conversation_id: str


class DeleteConversationService:
    """Lets an owner free up a slot under the per-pet conversation limit
    (spec v3 §36) by deleting a conversation outright — there's no archive
    concept yet, so this is a real, non-reversible delete.

    The files sent in the chat go with it, each with its reading (`analysis`, on the same
    row): collaudo round 2 (Luca) found the PDF and its reading still in the account export
    after "Elimina chat". Same order as the retention: the file, then its row, then the
    conversation. A file the medical record or an ongoing illness points at belongs to the
    record and stays; when those tables cannot be read, no file is deleted here and the
    conversation still goes (its files are then orphans, which the retention re-checks and
    deletes after its orphan days)."""

    def __init__(
        self,
        repository: ConversationRepository,
        *,
        attachments: ChatAttachmentRepository,
        media_storage: MediaStorage,
        references: Sequence[AttachmentReferences],
    ) -> None:
        self._repository = repository
        self._attachments = attachments
        self._media_storage = media_storage
        self._references = tuple(references)

    def execute(self, data: DeleteConversationInput) -> None:
        conversation = self._repository.get(data.conversation_id)
        if conversation is None or conversation.owner_id != data.owner_id:
            raise ValidationError("conversation not found")
        self._delete_files(data.conversation_id, data.owner_id)
        self._repository.delete(data.conversation_id)

    def _delete_files(self, conversation_id: str, owner_id: str) -> None:
        files = [
            attachment
            for attachment in self._attachments.list_by_conversation(conversation_id)
            if attachment.owner_id == owner_id
        ]
        in_use = attachment_ids_in_use_by(self._references, [f.id for f in files])
        if in_use is None:
            logger.warning("delete conversation: file references unreadable, files left")
            return
        for attachment in files:
            if attachment.id in in_use:
                continue
            if attachment.storage_key:
                self._media_storage.delete(attachment.storage_key)
            self._attachments.delete(attachment.id)
