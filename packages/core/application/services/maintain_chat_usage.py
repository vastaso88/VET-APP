"""Retention for the usage ledger and the answer cache (build 33).

Call rows carry no personal data but are only useful for analysis for a
while; the per-owner message counters link an account id to a number and
go sooner; cached answers go when they expire. Idempotent: meant to run on
a schedule (pg_cron in the database, or POST /chat/maintenance from an
external scheduler — see scripts/setup/supabase_schema.sql).
"""

from __future__ import annotations

import logging
from collections.abc import Sequence
from datetime import UTC, datetime, timedelta

from pydantic import BaseModel, Field

from packages.core.application.ports.answer_cache_repository import AnswerCacheRepository
from packages.core.application.ports.chat_attachment_repository import (
    AttachmentReferences,
    ChatAttachmentRepository,
)
from packages.core.application.ports.conversation_repository import ConversationRepository
from packages.core.application.ports.llm_usage_repository import LlmUsageRepository
from packages.core.application.ports.media_storage import MediaStorage
from packages.core.domain.conversation.attachment import ChatAttachment

logger = logging.getLogger("vetgpt.retention")

USAGE_RETENTION_DAYS = 90
USER_COUNTER_RETENTION_DAYS = 30


class ChatUsageMaintenanceOutput(BaseModel):
    ran_at: datetime
    deleted: dict[str, int] = Field(default_factory=dict)


class ChatUsageMaintenanceService:
    def __init__(
        self,
        usage_repository: LlmUsageRepository,
        answer_cache: AnswerCacheRepository,
        *,
        usage_days: int = USAGE_RETENTION_DAYS,
        user_days: int = USER_COUNTER_RETENTION_DAYS,
        retention: ChatRetentionService | None = None,
    ) -> None:
        self._retention = retention
        self._usage_repository = usage_repository
        self._answer_cache = answer_cache
        self._usage_days = usage_days
        self._user_days = user_days

    def run(self, now: datetime | None = None) -> ChatUsageMaintenanceOutput:
        moment = now or datetime.now(UTC)
        deleted = dict(
            self._usage_repository.cleanup(
                moment.astimezone(UTC).date(),
                usage_days=self._usage_days,
                user_days=self._user_days,
            )
        )
        deleted["chat_answer_cache"] = max(
            deleted.get("chat_answer_cache", 0), self._answer_cache.purge_expired(moment)
        )
        if self._retention is not None:
            deleted.update(self._retention.run(moment))
        return ChatUsageMaintenanceOutput(ran_at=moment, deleted=deleted)


_ORPHAN_BATCH = 200
_MAX_ORPHAN_PAGES = 10


class ChatRetentionService:
    """Retention of the chat itself (security audit, 2026-10-26): a
    conversation and its files go [retention_months] after its last
    message (0 = never); a file uploaded but never sent in a message goes
    after [orphan_days]. Files first, then rows, so nothing is left in the
    storage bucket without a row pointing at it. Idempotent; one batch of
    at most 200 per run, the next run takes the rest.

    A file the medical record or an ongoing illness points at has no
    conversation either: [references] names those tables, and such a file is
    never deleted here (2/12/2026: the first run would have erased every
    record file older than [orphan_days]). When a table cannot be read, no
    file is deleted in that run."""

    def __init__(
        self,
        conversations: ConversationRepository,
        attachments: ChatAttachmentRepository,
        media_storage: MediaStorage,
        *,
        references: Sequence[AttachmentReferences],
        retention_months: int = 24,
        orphan_days: int = 7,
    ) -> None:
        self._conversations = conversations
        self._attachments = attachments
        self._media_storage = media_storage
        self._references = tuple(references)
        self._retention_months = max(0, retention_months)
        self._orphan_days = max(1, orphan_days)

    def run(self, now: datetime | None = None) -> dict[str, int]:
        moment = now or datetime.now(UTC)
        conversations_deleted = files_deleted = 0
        if self._retention_months > 0:
            # Calendar months approximated to 30.44 days: close enough for
            # a retention of years, and timezone-safe.
            cutoff = moment - timedelta(days=round(self._retention_months * 30.44))
            for conversation in self._conversations.list_inactive_before(cutoff):
                attachments = self._attachments.list_by_conversation(conversation.id)
                in_use = self._in_use([attachment.id for attachment in attachments])
                if in_use is None:
                    continue  # cannot tell which files the record needs: next run
                for attachment in attachments:
                    if attachment.id not in in_use:
                        self._delete_attachment(attachment.storage_key, attachment.id)
                        files_deleted += 1
                self._conversations.delete(conversation.id)
                conversations_deleted += 1
        orphan_cutoff = moment - timedelta(days=self._orphan_days)
        for attachment in self._orphans(orphan_cutoff):
            self._delete_attachment(attachment.storage_key, attachment.id)
            files_deleted += 1
        if conversations_deleted or files_deleted:
            logger.info(
                "chat retention: %s conversations and %s files deleted",
                conversations_deleted,
                files_deleted,
            )
        return {"conversations": conversations_deleted, "chat_attachments": files_deleted}

    def _in_use(self, attachment_ids: list[str]) -> set[str] | None:
        """The ids another table points at; None when a table cannot be read."""
        in_use: set[str] = set()
        if not attachment_ids:
            return in_use
        try:
            for table in self._references:
                in_use |= table.attachment_ids_in_use(attachment_ids)
        except Exception:  # noqa: BLE001 - deleting nothing is the safe answer
            logger.warning("chat retention: file references unreadable, nothing deleted")
            return None
        return in_use

    def _orphans(self, cutoff: datetime) -> list[ChatAttachment]:
        """Unsent uploads to delete, at most one batch. The listing is paged past the files
        the record keeps, so they never hide the real orphans behind them."""
        found: list[ChatAttachment] = []
        offset = 0
        for _ in range(_MAX_ORPHAN_PAGES):
            page = self._attachments.list_orphans_before(cutoff, limit=_ORPHAN_BATCH, offset=offset)
            in_use = self._in_use([attachment.id for attachment in page])
            if in_use is None:
                return []
            found.extend(attachment for attachment in page if attachment.id not in in_use)
            if len(page) < _ORPHAN_BATCH or len(found) >= _ORPHAN_BATCH:
                break
            offset += _ORPHAN_BATCH
        return found[:_ORPHAN_BATCH]

    def _delete_attachment(self, storage_key: str, attachment_id: str) -> None:
        if storage_key:
            self._media_storage.delete(storage_key)
        self._attachments.delete(attachment_id)
