"""Retention of the chat (security audit, 2026-10-26): conversations and
their files go after the retention period, uploads never sent go sooner,
and the job is idempotent."""

from __future__ import annotations

from datetime import UTC, date, datetime, timedelta
from typing import Any

from packages.core.application.services.maintain_chat_usage import (
    ChatRetentionService,
    ChatUsageMaintenanceService,
)
from packages.core.domain.conversation.attachment import ChatAttachment
from packages.core.domain.conversation.models import ChatMessage, Conversation
from packages.core.domain.medical_record.models import ClinicalEvent, PetCondition
from packages.infrastructure.persistence.in_memory_repositories import (
    InMemoryAnswerCacheRepository,
    InMemoryChatAttachmentRepository,
    InMemoryClinicalEventRepository,
    InMemoryConversationRepository,
    InMemoryLlmUsageRepository,
    InMemoryPetConditionRepository,
)
from packages.infrastructure.persistence.supabase.supabase_repositories import (
    SupabaseChatAttachmentRepository,
    SupabaseClinicalEventRepository,
)

NOW = datetime(2026, 10, 26, 12, 0, tzinfo=UTC)


class _Storage:
    def __init__(self) -> None:
        self.files: dict[str, bytes] = {}

    def save(self, key: str, content: bytes) -> None:
        self.files[key] = content

    def read(self, key: str) -> bytes | None:
        return self.files.get(key)

    def delete(self, key: str) -> None:
        self.files.pop(key, None)


def _conversation(conversation_id: str, days_ago: int) -> Conversation:
    when = NOW - timedelta(days=days_ago)
    return Conversation(
        id=conversation_id,
        owner_id="anna",
        pet_id="p1",
        title="t",
        messages=[
            ChatMessage(role="user", content="ciao", created_at=when - timedelta(minutes=1)),
            ChatMessage(role="assistant", content="Ciao!", created_at=when),
        ],
    )


def _attachment(
    storage: _Storage, attachment_id: str, conversation_id: str | None, days_ago: int
) -> ChatAttachment:
    storage.save(attachment_id, b"bytes")
    return ChatAttachment(
        id=attachment_id,
        owner_id="anna",
        pet_id="p1",
        conversation_id=conversation_id,
        storage_key=attachment_id,
        content_type="image/jpeg",
        original_filename="f.jpg",
        created_at=NOW - timedelta(days=days_ago),
    )


def test_old_conversations_go_with_their_files_and_recent_ones_stay() -> None:
    conversations = InMemoryConversationRepository()
    attachments = InMemoryChatAttachmentRepository()
    storage = _Storage()
    conversations.save(_conversation("old", days_ago=800))
    conversations.save(_conversation("recent", days_ago=30))
    attachments.save(_attachment(storage, "a-old", "old", days_ago=800))
    attachments.save(_attachment(storage, "a-recent", "recent", days_ago=30))
    service = ChatRetentionService(
        conversations, attachments, storage, references=(), retention_months=24, orphan_days=7
    )

    deleted = service.run(NOW)

    assert deleted == {"conversations": 1, "chat_attachments": 1}
    assert conversations.get("old") is None and conversations.get("recent") is not None
    assert attachments.get("a-old") is None and attachments.get("a-recent") is not None
    assert "a-old" not in storage.files and "a-recent" in storage.files
    # Idempotent.
    assert service.run(NOW) == {"conversations": 0, "chat_attachments": 0}


def test_uploads_never_sent_in_a_message_go_after_a_week() -> None:
    conversations = InMemoryConversationRepository()
    attachments = InMemoryChatAttachmentRepository()
    storage = _Storage()
    attachments.save(_attachment(storage, "orphan-old", None, days_ago=8))
    attachments.save(_attachment(storage, "orphan-new", None, days_ago=2))

    deleted = ChatRetentionService(
        conversations, attachments, storage, references=(), orphan_days=7
    ).run(NOW)

    assert deleted == {"conversations": 0, "chat_attachments": 1}
    assert attachments.get("orphan-old") is None and "orphan-old" not in storage.files
    assert attachments.get("orphan-new") is not None


def test_a_retention_of_zero_keeps_every_conversation() -> None:
    conversations = InMemoryConversationRepository()
    conversations.save(_conversation("old", days_ago=3000))

    deleted = ChatRetentionService(
        conversations,
        InMemoryChatAttachmentRepository(),
        _Storage(),
        references=(),
        retention_months=0,
    ).run(NOW)

    assert deleted["conversations"] == 0
    assert conversations.get("old") is not None


def test_the_maintenance_job_reports_the_retention_counts_too() -> None:
    conversations = InMemoryConversationRepository()
    conversations.save(_conversation("old", days_ago=800))
    retention = ChatRetentionService(
        conversations,
        InMemoryChatAttachmentRepository(),
        _Storage(),
        references=(),
        retention_months=24,
    )

    output = ChatUsageMaintenanceService(
        InMemoryLlmUsageRepository(), InMemoryAnswerCacheRepository(), retention=retention
    ).run(NOW)

    assert output.deleted["conversations"] == 1
    assert set(output.deleted) >= {
        "llm_usage",
        "chat_user_daily_usage",
        "chat_answer_cache",
        "conversations",
        "chat_attachments",
    }


# --- 2/12/2026: files of the medical record have no conversation, and are not orphans ---------


def _event(attachment_id: str) -> ClinicalEvent:
    return ClinicalEvent(
        pet_id="p1", title="Esami", event_date=date(2026, 9, 1), attachment_id=attachment_id
    )


def _condition(attachment_id: str) -> PetCondition:
    return PetCondition(pet_id="p1", name="Otite", attachment_id=attachment_id)


def test_record_and_illness_files_are_never_taken_for_unsent_uploads() -> None:
    attachments = InMemoryChatAttachmentRepository()
    storage = _Storage()
    for attachment_id in ("referto", "terapia", "mai-inviata"):
        attachments.save(_attachment(storage, attachment_id, None, days_ago=30))
    events = InMemoryClinicalEventRepository([_event("referto")])
    conditions = InMemoryPetConditionRepository([_condition("terapia")])

    deleted = ChatRetentionService(
        InMemoryConversationRepository(),
        attachments,
        storage,
        references=(events, conditions),
        orphan_days=7,
    ).run(NOW)

    assert deleted["chat_attachments"] == 1
    assert attachments.get("referto") is not None and "referto" in storage.files
    assert attachments.get("terapia") is not None and "terapia" in storage.files
    assert attachments.get("mai-inviata") is None


def test_kept_record_files_never_hide_the_real_orphans_behind_them() -> None:
    attachments = InMemoryChatAttachmentRepository()
    storage = _Storage()
    kept = [f"referto-{i:03d}" for i in range(250)]
    for attachment_id in kept:
        attachments.save(_attachment(storage, attachment_id, None, days_ago=40))
    attachments.save(_attachment(storage, "mai-inviata", None, days_ago=10))
    events = InMemoryClinicalEventRepository([_event(i) for i in kept])

    ChatRetentionService(
        InMemoryConversationRepository(), attachments, storage, references=(events,)
    ).run(NOW)

    assert attachments.get("mai-inviata") is None
    assert all(attachments.get(i) is not None for i in kept)


class _Unreadable:
    def attachment_ids_in_use(self, attachment_ids: list[str]) -> set[str]:
        raise RuntimeError("table missing")


def test_when_the_record_cannot_be_read_nothing_is_deleted() -> None:
    conversations = InMemoryConversationRepository()
    attachments = InMemoryChatAttachmentRepository()
    storage = _Storage()
    conversations.save(_conversation("old", days_ago=800))
    attachments.save(_attachment(storage, "a-old", "old", days_ago=800))
    attachments.save(_attachment(storage, "orphan", None, days_ago=30))

    deleted = ChatRetentionService(
        conversations, attachments, storage, references=(_Unreadable(),), retention_months=24
    ).run(NOW)

    assert deleted == {"conversations": 0, "chat_attachments": 0}
    assert attachments.get("orphan") is not None and attachments.get("a-old") is not None


def test_an_old_conversation_goes_but_a_file_the_record_uses_stays() -> None:
    conversations = InMemoryConversationRepository()
    attachments = InMemoryChatAttachmentRepository()
    storage = _Storage()
    conversations.save(_conversation("old", days_ago=800))
    attachments.save(_attachment(storage, "salvata-in-cartella", "old", days_ago=800))
    attachments.save(_attachment(storage, "foto-chat", "old", days_ago=800))
    events = InMemoryClinicalEventRepository([_event("salvata-in-cartella")])

    ChatRetentionService(
        conversations, attachments, storage, references=(events,), retention_months=24
    ).run(NOW)

    assert conversations.get("old") is None
    assert attachments.get("salvata-in-cartella") is not None
    assert attachments.get("foto-chat") is None


# The same decision on the Supabase repositories, with a client that answers like PostgREST.
class _Response:
    def __init__(self, data: list[dict[str, Any]]) -> None:
        self.data = data


class _Query:
    def __init__(self, client: _Client, table: str) -> None:
        self._client = client
        self._table = table
        self._rows = [dict(row) for row in client.tables.get(table, [])]
        self._delete = False

    def select(self, _columns: str) -> _Query:
        return self

    def is_(self, column: str, _null: str) -> _Query:
        self._rows = [row for row in self._rows if row.get(column) is None]
        return self

    def lt(self, column: str, value: str) -> _Query:
        self._rows = [row for row in self._rows if str(row[column]) < value]
        return self

    def in_(self, column: str, values: list[str]) -> _Query:
        self._rows = [row for row in self._rows if row.get(column) in set(values)]
        return self

    def eq(self, column: str, value: str) -> _Query:
        self._rows = [row for row in self._rows if row.get(column) == value]
        return self

    def order(self, column: str) -> _Query:
        self._rows.sort(key=lambda row: str(row[column]))
        return self

    def range(self, start: int, end: int) -> _Query:
        self._rows = self._rows[start : end + 1]
        return self

    def delete(self) -> _Query:
        self._delete = True
        return self

    def execute(self) -> _Response:
        if self._delete:
            ids = {row["id"] for row in self._rows}
            self._client.tables[self._table] = [
                row for row in self._client.tables[self._table] if row["id"] not in ids
            ]
        return _Response(self._rows)


class _Client:
    def __init__(self, tables: dict[str, list[dict[str, Any]]]) -> None:
        self.tables = tables

    def table(self, name: str) -> _Query:
        return _Query(self, name)


def test_on_supabase_a_record_file_is_kept_and_an_unsent_upload_goes() -> None:
    old = (NOW - timedelta(days=30)).isoformat()
    client: Any = _Client(
        {
            "chat_attachments": [
                {
                    "id": i,
                    "owner_id": "anna",
                    "pet_id": "p1",
                    "conversation_id": None,
                    "storage_key": i,
                    "content_type": "application/pdf",
                    "original_filename": "f.pdf",
                    "created_at": old,
                }
                for i in ("referto", "mai-inviata")
            ],
            "clinical_events": [{"id": "e1", "pet_id": "p1", "attachment_id": "referto"}],
        }
    )
    storage = _Storage()
    storage.save("referto", b"pdf")
    storage.save("mai-inviata", b"pdf")

    ChatRetentionService(
        InMemoryConversationRepository(),
        SupabaseChatAttachmentRepository(client),
        storage,
        references=(SupabaseClinicalEventRepository(client),),
    ).run(NOW)

    assert [row["id"] for row in client.tables["chat_attachments"]] == ["referto"]
    assert "referto" in storage.files and "mai-inviata" not in storage.files
