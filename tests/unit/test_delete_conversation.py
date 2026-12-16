"""Deleting a chat: the conversation, and the files sent in it with their reading (collaudo
round 2, Luca: after "Elimina chat" the PDF and its reading were still in the account export).
"""

from collections.abc import Sequence

import pytest

from packages.core.application.ports.chat_attachment_repository import AttachmentReferences
from packages.core.application.services.delete_conversation import (
    DeleteConversationInput,
    DeleteConversationService,
)
from packages.core.domain.conversation.attachment import ChatAttachment
from packages.core.domain.conversation.models import Conversation
from packages.infrastructure.persistence.in_memory_repositories import (
    InMemoryChatAttachmentRepository,
    InMemoryConversationRepository,
)
from packages.infrastructure.storage.in_memory_media_storage import InMemoryMediaStorage
from packages.shared.errors.base import ValidationError


class _Record(AttachmentReferences):
    """The medical record: the files it points at, or a table that cannot be read."""

    def __init__(self, ids: set[str] | None = None, *, broken: bool = False) -> None:
        self._ids = ids or set()
        self._broken = broken

    def attachment_ids_in_use(self, attachment_ids: list[str]) -> set[str]:
        if self._broken:
            raise RuntimeError("table unreadable")
        return self._ids & set(attachment_ids)


class _World:
    def __init__(self, references: Sequence[AttachmentReferences] = ()) -> None:
        self.chats = InMemoryConversationRepository()
        self.files = InMemoryChatAttachmentRepository()
        self.storage = InMemoryMediaStorage()
        self.service = DeleteConversationService(
            self.chats,
            attachments=self.files,
            media_storage=self.storage,
            references=references,
        )

    def chat(self, owner: str, chat_id: str) -> Conversation:
        return self.chats.save(
            Conversation(id=chat_id, owner_id=owner, pet_id=f"pet-{owner}", title="Chat")
        )

    def file(self, owner: str, chat_id: str | None, file_id: str) -> ChatAttachment:
        key = f"chat/{owner}/{file_id}.pdf"
        self.storage.save(key, b"%PDF-1.4 finto")
        return self.files.save(
            ChatAttachment(
                id=file_id,
                owner_id=owner,
                pet_id=f"pet-{owner}",
                conversation_id=chat_id,
                storage_key=key,
                content_type="application/pdf",
                original_filename="referto.pdf",
                analysis="Lettura del documento: esami del sangue.",
            )
        )

    def delete(self, owner: str, chat_id: str) -> None:
        self.service.execute(DeleteConversationInput(owner_id=owner, conversation_id=chat_id))


def test_deletes_a_conversation_owned_by_the_requester() -> None:
    world = _World()
    world.chat("user-1", "conv-1")

    world.delete("user-1", "conv-1")

    assert world.chats.get("conv-1") is None


def test_rejects_deleting_a_conversation_owned_by_someone_else() -> None:
    world = _World()
    world.chat("user-1", "conv-1")

    with pytest.raises(ValidationError):
        world.delete("user-2", "conv-1")
    assert world.chats.get("conv-1") is not None


def test_rejects_deleting_an_unknown_conversation() -> None:
    with pytest.raises(ValidationError):
        _World().delete("user-1", "missing")


def test_nothing_of_the_chat_is_left_in_the_storage_after_elimina_chat() -> None:
    world = _World()
    world.chat("user-1", "conv-1")
    world.file("user-1", "conv-1", "file-1")
    world.file("user-1", "conv-1", "file-2")

    world.delete("user-1", "conv-1")

    assert world.storage.objects == {}
    # the row goes, and with it the reading of the document
    assert world.files.get("file-1") is None
    assert world.files.get("file-2") is None


def test_user_b_cannot_delete_the_files_of_user_a() -> None:
    world = _World()
    world.chat("user-a", "conv-a")
    world.file("user-a", "conv-a", "file-a")

    with pytest.raises(ValidationError, match="conversation not found"):
        world.delete("user-b", "conv-a")

    kept = world.files.get("file-a")
    assert kept is not None and kept.analysis is not None
    assert world.storage.read(kept.storage_key) is not None


def test_only_the_files_of_that_chat_go() -> None:
    world = _World()
    world.chat("user-1", "conv-1")
    world.chat("user-1", "conv-2")
    world.file("user-1", "conv-1", "file-1")
    other = world.file("user-1", "conv-2", "file-2")
    unsent = world.file("user-1", None, "file-3")  # uploaded, not sent yet

    world.delete("user-1", "conv-1")

    assert world.files.get("file-1") is None
    assert set(world.storage.objects) == {other.storage_key, unsent.storage_key}


def test_a_file_the_medical_record_points_at_stays_with_the_record() -> None:
    world = _World(references=[_Record({"file-record"})])
    world.chat("user-1", "conv-1")
    record = world.file("user-1", "conv-1", "file-record")
    world.file("user-1", "conv-1", "file-chat")

    world.delete("user-1", "conv-1")

    assert world.files.get("file-chat") is None
    assert world.files.get("file-record") is not None
    assert set(world.storage.objects) == {record.storage_key}


def test_unreadable_record_tables_delete_no_file_but_the_chat_still_goes() -> None:
    world = _World(references=[_Record(broken=True)])
    world.chat("user-1", "conv-1")
    world.file("user-1", "conv-1", "file-1")

    world.delete("user-1", "conv-1")

    assert world.chats.get("conv-1") is None
    assert world.files.get("file-1") is not None  # an orphan: the retention re-checks it
