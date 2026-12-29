"""The files nobody's row points at any more: they go 48 hours after they were written, and
nothing goes when the rows cannot be read for certain."""

from __future__ import annotations

import logging
import os
from datetime import UTC, date, datetime, timedelta
from pathlib import Path
from types import SimpleNamespace
from typing import Any
from uuid import UUID

import httpx
import pytest

from packages.core.application.ports.media_storage import ListableMediaStorage, StoredObject
from packages.core.application.services.sweep_media_storage import SweepMediaStorageService
from packages.core.domain.common.entity import new_id
from packages.core.domain.conversation.attachment import ChatAttachment
from packages.core.domain.medical_record.models import ClinicalEvent, PetCondition
from packages.infrastructure.logging.logger import configure_logging
from packages.infrastructure.persistence.in_memory_repositories import (
    InMemoryChatAttachmentRepository,
    InMemoryClinicalEventRepository,
    InMemoryPetConditionRepository,
)
from packages.infrastructure.persistence.supabase.supabase_repositories import (
    SupabaseChatAttachmentRepository,
)
from packages.infrastructure.storage.in_memory_media_storage import InMemoryMediaStorage
from packages.infrastructure.storage.local_file_storage import LocalFileStorage
from packages.infrastructure.storage.supabase_media_storage import SupabaseMediaStorage
from packages.shared.config.settings import Settings
from packages.shared.errors.base import ProviderError

NOW = datetime(2026, 12, 29, 12, 0, tzinfo=UTC)


class World:
    def __init__(self) -> None:
        self.storage = InMemoryMediaStorage()
        self.attachments = InMemoryChatAttachmentRepository()
        self.events: list[ClinicalEvent] = []
        self.conditions: list[PetCondition] = []

    def file(self, hours: float = 100, key: str | None = None) -> str:
        key = key or new_id()
        self.storage.save(key, b"bytes")
        self.storage.written_at[key] = NOW - timedelta(hours=hours)
        return key

    def upload(self, *, pet: str = "p1", conversation: str | None = None) -> str:
        key = self.file()
        self.attachments.save(
            ChatAttachment(
                id=key,
                owner_id="anna",
                pet_id=pet,
                conversation_id=conversation,
                storage_key=key,
                content_type="image/jpeg",
                original_filename="f.jpg",
            )
        )
        return key

    def sweep(self, **options: Any) -> SweepMediaStorageService:
        return SweepMediaStorageService(
            options.pop("storage", self.storage),
            options.pop("attachments", self.attachments),
            enabled=options.pop("enabled", True),
            references=(
                InMemoryClinicalEventRepository(self.events),
                InMemoryPetConditionRepository(self.conditions),
            ),
            **options,
        )


def test_the_files_of_a_deleted_animal_go_and_those_of_the_others_stay() -> None:
    world = World()
    gone = [world.upload(pet="gone", conversation="c1"), world.upload(pet="gone")]
    kept = world.upload(pet="kept", conversation="c2")
    for key in gone:
        world.attachments.delete(key)  # what the cascade does: the rows only

    output = world.sweep().run(NOW)

    assert set(world.storage.objects) == {kept}
    assert (output.examined, output.unreferenced, output.deleted) == (3, 2, 2)
    assert world.sweep().run(NOW).deleted == 0


def test_while_off_it_only_counts() -> None:
    world = World()
    key = world.file()

    output = world.sweep(enabled=False).run(NOW)

    assert (output.enabled, output.unreferenced, output.deleted) == (False, 1, 0)
    assert key in world.storage.objects
    assert Settings.model_fields["media_storage_sweep_enabled"].default is False


def test_a_file_without_a_row_waits_48_hours() -> None:
    world = World()
    key = world.file(hours=0)

    assert world.sweep().run(NOW + timedelta(hours=47, minutes=59)).deleted == 0
    assert key in world.storage.objects
    assert world.sweep().run(NOW + timedelta(hours=48, minutes=1)).deleted == 1


def test_a_file_of_unknown_age_and_a_name_that_is_not_ours_stay() -> None:
    world = World()
    undated = world.file()
    del world.storage.written_at[undated]
    others = [world.file(key=name) for name in ("logo.png", new_id().upper(), "folder")]

    output = world.sweep().run(NOW)
    assert output.deleted == 0 and output.not_judged == 4
    assert set(world.storage.objects) == {undated, *others}


def test_the_files_of_chat_record_and_illness_stay() -> None:
    world = World()
    chat, record, illness = (world.upload(conversation="c1"), world.upload(), world.upload())
    world.events.append(
        ClinicalEvent(pet_id="p1", title="t", event_date=date(2026, 9, 1), attachment_id=record)
    )
    world.conditions.append(PetCondition(pet_id="p1", name="Otite", attachment_id=illness))

    assert world.sweep().run(NOW).unreferenced == 0
    assert set(world.storage.objects) == {chat, record, illness}

    # Even with its row lost, a file the record or an illness still names is not thrown away.
    for key in (chat, record, illness):
        world.attachments.delete(key)
    assert world.sweep().run(NOW).deleted == 1
    assert set(world.storage.objects) == {record, illness}


class _FailsLater(InMemoryChatAttachmentRepository):
    """The first question is answered, the second is not."""

    calls = 0

    def storage_keys_in_use(self, storage_keys: list[str]) -> set[str]:
        self.calls += 1
        if self.calls > 1:
            raise RuntimeError(f"timeout {storage_keys[0]}")
        return set()


def test_when_the_rows_cannot_be_read_nothing_goes_not_even_what_was_already_found(
    caplog: pytest.LogCaptureFixture,
) -> None:
    world = World()
    keys = {world.file() for _ in range(150)}
    rows = _FailsLater()

    with caplog.at_level(logging.DEBUG), pytest.raises(ProviderError) as stopped:
        world.sweep(attachments=rows).run(NOW)

    assert rows.calls == 2 and set(world.storage.objects) == keys
    assert not any(key in str(stopped.value) + caplog.text for key in keys)


def test_when_the_record_cannot_be_read_nothing_goes() -> None:
    class Unreadable:
        def attachment_ids_in_use(self, attachment_ids: list[str]) -> set[str]:
            raise RuntimeError("table missing")

    world = World()
    world.file()

    with pytest.raises(ProviderError):
        SweepMediaStorageService(
            world.storage, world.attachments, enabled=True, references=(Unreadable(),)
        ).run(NOW)
    assert len(world.storage.objects) == 1


def test_when_a_later_page_of_the_storage_cannot_be_read_nothing_goes() -> None:
    class Broken(InMemoryMediaStorage):
        def list_page(self, *, limit: int, offset: int = 0) -> list[StoredObject]:
            if offset:
                raise RuntimeError("storage down")
            return super().list_page(limit=limit, offset=offset)

    world = World()
    world.storage = Broken()
    keys = {world.file() for _ in range(5)}

    with pytest.raises(ProviderError):
        world.sweep(page_size=2).run(NOW)
    assert set(world.storage.objects) == keys


@pytest.mark.parametrize("files", [1, 2, 3, 4, 5, 6])
def test_every_page_is_read_whatever_the_number_of_files(files: int) -> None:
    world = World()
    keys = [world.file() for _ in range(files)]
    kept = world.upload()

    output = world.sweep(page_size=3).run(NOW)

    assert output.examined == files + 1 and output.deleted == len(keys)
    assert set(world.storage.objects) == {kept}


def test_a_storage_that_gives_shorter_pages_than_asked_is_still_read_to_the_end() -> None:
    class Short(InMemoryMediaStorage):
        def list_page(self, *, limit: int, offset: int = 0) -> list[StoredObject]:
            return super().list_page(limit=min(limit, 2), offset=offset)

    world = World()
    world.storage = Short()
    for _ in range(5):
        world.file()
    assert world.sweep().run(NOW).deleted == 5


def test_an_upload_while_the_storage_is_read_does_not_stop_the_run() -> None:
    class Busy(InMemoryMediaStorage):
        def list_page(self, *, limit: int, offset: int = 0) -> list[StoredObject]:
            page = super().list_page(limit=limit, offset=offset)
            first = str(UUID(int=0))  # before all the others: they all move by one
            if first not in self.objects:
                self.save(first, b"new")
                self.written_at[first] = NOW
            return page

    world = World()
    world.storage = Busy()
    for _ in range(5):
        world.file()

    assert world.sweep().run(NOW).deleted == 5
    assert set(world.storage.objects) == {str(UUID(int=0))}


def test_a_run_looks_at_a_bounded_number_and_says_it_was_not_all(
    caplog: pytest.LogCaptureFixture,
) -> None:
    world = World()
    for _ in range(5):
        world.file()

    output = world.sweep(page_size=2, max_examined=4).run(NOW)

    assert (output.examined, output.deleted, output.complete) == (4, 4, False)
    assert "stopped after 4 entries" in caplog.text
    assert world.sweep(page_size=2, max_examined=4).run(NOW).complete is True


def test_a_storage_that_repeats_its_first_page_never_loops() -> None:
    class Stuck(InMemoryMediaStorage):
        def list_page(self, *, limit: int, offset: int = 0) -> list[StoredObject]:
            return super().list_page(limit=limit)

    world = World()
    world.storage = Stuck()
    world.file()
    output = world.sweep().run(NOW)
    assert output.examined == 1 and output.deleted == 1


def test_a_run_deletes_a_bounded_number_and_the_next_ones_take_the_rest() -> None:
    world = World()
    # Files in use come first by name: they never hide the ones behind them.
    kept = {str(UUID(int=number)) for number in range(5)}
    for key in kept:
        world.file(key=key)
        world.attachments.save(
            ChatAttachment(
                id=key, owner_id="anna", pet_id="p1", storage_key=key,
                content_type="image/jpeg", original_filename="f.jpg",
            )
        )  # fmt: skip
    for number in range(5):
        world.file(key=str(UUID(int=100 + number)))

    runs = [world.sweep(max_deletions=2, page_size=3).run(NOW).deleted for _ in range(4)]

    assert runs == [2, 2, 1, 0]
    assert set(world.storage.objects) == kept


def test_the_log_has_counts_and_no_key(caplog: pytest.LogCaptureFixture) -> None:
    world = World()
    key = world.file()
    with caplog.at_level(logging.DEBUG):
        world.sweep().run(NOW)
    assert "1 files without a row, 1 deleted" in caplog.text
    assert key not in caplog.text


def test_the_requests_to_the_database_do_not_leave_their_address_in_the_log(
    caplog: pytest.LogCaptureFixture,
) -> None:
    configure_logging(Settings(LOG_LEVEL="INFO"))
    caplog.set_level(logging.INFO)
    answer = httpx.MockTransport(lambda _request: httpx.Response(200))
    with httpx.Client(transport=answer) as client:
        client.get("https://db.example.com/rest/v1/chat_attachments?storage_key=in.(k-1)")
    assert "k-1" not in caplog.text


# --- the adapters -----------------------------------------------------------------------------


def test_on_the_local_disk_the_age_is_the_one_of_the_file(tmp_path: Path) -> None:
    storage = LocalFileStorage(Settings(MEDIA_STORAGE_DIR=str(tmp_path)))
    old, young = sorted((new_id(), new_id()))
    storage.save(old, b"x")
    storage.save(young, b"x")
    (tmp_path / "zz-folder").mkdir()
    long_ago = (datetime.now(UTC) - timedelta(days=3)).timestamp()
    os.utime(tmp_path / old, (long_ago, long_ago))

    assert [item.key for item in storage.list_page(limit=2)] == [old, young]
    assert storage.list_page(limit=2, offset=2) == [StoredObject("zz-folder", None)]
    assert World().sweep(storage=storage).run().deleted == 1
    assert storage.read(old) is None and storage.read(young) is not None
    assert storage.delete_many([old, young]) == 1


class _Bucket:
    def __init__(self, entries: list[dict[str, Any]]) -> None:
        self.entries = entries
        self.storage: Any = self

    def from_(self, name: str) -> _Bucket:
        assert name == "chat-attachments"
        return self

    def remove(self, paths: list[str]) -> list[dict[str, Any]]:
        gone = [entry for entry in self.entries if entry["name"] in paths]
        self.entries = [entry for entry in self.entries if entry["name"] not in paths]
        return gone

    def list(self, path: str, options: dict[str, Any]) -> list[dict[str, Any]]:
        assert path == "" and options["sortBy"] == {"column": "name", "order": "asc"}
        ordered = sorted(self.entries, key=lambda entry: str(entry["name"]))
        return ordered[options["offset"] : options["offset"] + options["limit"]]


def _entry(created: str | None, updated: str | None, *, folder: bool = False) -> dict[str, Any]:
    name = new_id()
    return {
        "name": name,
        "id": None if folder else f"object-{name}",
        "created_at": created,
        "updated_at": updated,
    }


def _supabase_storage(bucket: _Bucket) -> ListableMediaStorage:
    client: Any = bucket
    return SupabaseMediaStorage(client, "chat-attachments")


def test_on_supabase_folders_undated_and_rewritten_objects_stay() -> None:
    old, new = "2026-12-01T10:00:00.000Z", "2026-12-29T10:00:00.000Z"
    goes = _entry(old, old)
    stay = [
        _entry(old, new),
        _entry(new, new),
        _entry(None, old),
        _entry(old, "not a date"),
        _entry(old, old, folder=True),  # a folder can have the name of an account
    ]
    bucket = _Bucket([goes, *stay])

    output = World().sweep(storage=_supabase_storage(bucket), page_size=2).run(NOW)

    assert output.examined == 6 and output.deleted == 1
    assert {entry["name"] for entry in bucket.entries} == {entry["name"] for entry in stay}


class _Rows:
    """Answers like PostgREST: the rows it gives and how many there are."""

    def __init__(self, data: list[dict[str, Any]], count: int | None) -> None:
        self._answer = SimpleNamespace(data=data, count=count)
        self.asked: dict[str, Any] = {}

    def table(self, name: str) -> _Rows:
        assert name == "chat_attachments"
        return self

    def select(self, columns: str, *, count: str) -> _Rows:
        self.asked.update(columns=columns, count=count)
        return self

    def in_(self, column: str, values: list[str]) -> _Rows:
        self.asked.update(column=column, values=values)
        return self

    def execute(self) -> SimpleNamespace:
        return self._answer


def test_on_supabase_the_rows_are_asked_by_key_with_their_number() -> None:
    client: Any = _Rows([{"storage_key": "a"}], 1)
    repository = SupabaseChatAttachmentRepository(client)

    assert repository.storage_keys_in_use(["a", "b"]) == {"a"}
    assert client.asked == {
        "columns": "storage_key", "count": "exact", "column": "storage_key", "values": ["a", "b"],
    }  # fmt: skip
    assert repository.storage_keys_in_use([]) == set()


@pytest.mark.parametrize("count", [None, 1, 2])
def test_on_supabase_a_partial_answer_deletes_nothing(count: int | None) -> None:
    old = "2026-12-01T10:00:00Z"
    bucket = _Bucket([_entry(old, old)])
    client: Any = _Rows([], count)

    with pytest.raises(ProviderError):
        World().sweep(
            storage=_supabase_storage(bucket),
            attachments=SupabaseChatAttachmentRepository(client),
        ).run(NOW)
    assert len(bucket.entries) == 1
