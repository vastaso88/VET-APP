"""Stored attachments that no row points at any more. The app deletes an animal straight in
the database: its chat_attachments rows go by cascade, and nobody would know which files were
theirs. Meant for the hourly job (POST /admin/lifecycle/sweep-media-storage). Idempotent,
counts only, never a key in the log.

Everything `MediaStorage` writes is an attachment (upload_chat_attachment.py: chat, medical
record, ongoing illness) under a `new_id()` key with a chat_attachments row. Whatever else is
in the bucket (a folder, another kind of name) is not ours to judge and stays."""

from __future__ import annotations

import logging
from collections.abc import Sequence
from datetime import UTC, datetime, timedelta
from uuid import UUID

from pydantic import BaseModel

from packages.core.application.ports.chat_attachment_repository import (
    AttachmentReferences,
    ChatAttachmentRepository,
    attachment_ids_in_use_by,
)
from packages.core.application.ports.media_storage import ListableMediaStorage
from packages.shared.errors.base import ProviderError

logger = logging.getLogger("vetgpt.retention")

# An upload writes the bytes before the row: a young file may still get one.
UNREFERENCED_FILE_MIN_AGE = timedelta(hours=48)
MAX_DELETIONS_PER_RUN = 200
# About 200 questions to the database, well inside the time of one call.
MAX_EXAMINED_PER_RUN = 20_000
_PAGE = 1000
# The keys of one question to the database travel in its address.
_KEYS_PER_LOOKUP = 100


class SweepMediaStorageOutput(BaseModel):
    ran_at: datetime
    # False: the run only counted.
    enabled: bool
    # Entries looked at: all of them, unless the run stopped at one of its limits.
    examined: int = 0
    complete: bool = True
    # Entries that always stay: a folder, an unknown age, a name that is not ours.
    not_judged: int = 0
    # Files to delete found in this run, and those really removed.
    unreferenced: int = 0
    deleted: int = 0


class SweepMediaStorageService:
    """First everything is read, then something is deleted: when a page of the storage or
    the rows cannot be read, the run stops with a ProviderError and no file is touched.
    With [enabled] False it only counts: the files have no backup."""

    def __init__(
        self,
        media_storage: ListableMediaStorage,
        attachments: ChatAttachmentRepository,
        *,
        enabled: bool,
        references: Sequence[AttachmentReferences],
        max_deletions: int = MAX_DELETIONS_PER_RUN,
        max_examined: int = MAX_EXAMINED_PER_RUN,
        page_size: int = _PAGE,
    ) -> None:
        self._enabled = enabled
        self._media_storage = media_storage
        self._attachments = attachments
        self._references = tuple(references)
        self._max_deletions = max(1, max_deletions)
        self._max_examined = max(1, max_examined)
        self._page_size = max(1, page_size)

    def run(self, now: datetime | None = None) -> SweepMediaStorageOutput:
        output = SweepMediaStorageOutput(ran_at=now or datetime.now(UTC), enabled=self._enabled)
        try:
            keys = self._unreferenced(output.ran_at - UNREFERENCED_FILE_MIN_AGE, output)
        except Exception as exc:  # noqa: BLE001 - any failure means "cannot tell"
            # Only the type: the text of the error can carry the keys.
            raise ProviderError(
                f"media storage sweep: unreadable ({type(exc).__name__}), nothing deleted"
            ) from None
        output.unreferenced = len(keys)
        if not self._enabled:
            return output
        try:
            for start in range(0, len(keys), _KEYS_PER_LOOKUP):
                output.deleted += self._media_storage.delete_many(
                    keys[start : start + _KEYS_PER_LOOKUP]
                )
        except Exception as exc:  # noqa: BLE001 - the next run takes the rest
            raise ProviderError(
                f"media storage sweep: stopped ({type(exc).__name__}) after "
                f"{output.deleted} files deleted"
            ) from None
        if keys:
            logger.info(
                "media storage sweep: %s files without a row, %s deleted",
                output.unreferenced,
                output.deleted,
            )
        return output

    def _unreferenced(self, cutoff: datetime, output: SweepMediaStorageOutput) -> list[str]:
        """The walk goes on past the files in use, so they never hide the ones behind them
        (up to [max_examined] entries: beyond it, the log says so)."""
        found: list[str] = []
        seen: set[str] = set()
        offset = 0
        while page := self._media_storage.list_page(limit=self._page_size, offset=offset):
            # An upload during the walk moves an entry to the next page, also past the end;
            # a page with nothing new ends the walk (the next run sees what was left).
            new = [item for item in page if item.key not in seen]
            if not new:
                break
            seen.update(item.key for item in new)
            offset += len(page)
            output.examined += len(new)
            ours = [item for item in new if item.written_at is not None and _is_our_key(item.key)]
            output.not_judged += len(new) - len(ours)
            old = [item.key for item in ours if item.written_at and item.written_at < cutoff]
            for start in range(0, len(old), _KEYS_PER_LOOKUP):
                found.extend(self._without_a_row(old[start : start + _KEYS_PER_LOOKUP]))
                if len(found) >= self._max_deletions:
                    output.complete = False
                    return found[: self._max_deletions]
            if output.examined >= self._max_examined:
                output.complete = False
                logger.warning(
                    "media storage sweep: stopped after %s entries, the others not looked at",
                    output.examined,
                )
                break
        return found

    def _without_a_row(self, keys: list[str]) -> list[str]:
        in_use = self._attachments.storage_keys_in_use(keys)
        loose = [key for key in keys if key not in in_use]
        # The key of a file is the id of its attachment: one the medical record or an
        # illness still names stays, whatever happened to its row.
        named = attachment_ids_in_use_by(self._references, loose)
        if named is None:
            raise ProviderError("file references unreadable")
        return [key for key in loose if key not in named]


def _is_our_key(key: str) -> bool:
    try:
        return str(UUID(key)) == key
    except ValueError:
        return False
