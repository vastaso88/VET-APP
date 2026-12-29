from collections.abc import Sequence
from datetime import datetime

from packages.core.application.ports.media_storage import ListableMediaStorage, StoredObject
from packages.core.domain.common.entity import utc_now


class InMemoryMediaStorage(ListableMediaStorage):
    """The storage of one process, for tests: `objects` shows what is left after a delete."""

    def __init__(self) -> None:
        self.objects: dict[str, bytes] = {}
        # An object not in here has an unknown age.
        self.written_at: dict[str, datetime] = {}

    def save(self, key: str, content: bytes) -> None:
        self.objects[key] = content
        self.written_at[key] = utc_now()

    def read(self, key: str) -> bytes | None:
        return self.objects.get(key)

    def delete(self, key: str) -> None:
        self.objects.pop(key, None)
        self.written_at.pop(key, None)

    def list_page(self, *, limit: int, offset: int = 0) -> list[StoredObject]:
        keys = sorted(self.objects)[offset : offset + limit]
        return [StoredObject(key, self.written_at.get(key)) for key in keys]

    def delete_many(self, keys: Sequence[str]) -> int:
        found = [key for key in keys if key in self.objects]
        for key in found:
            self.delete(key)
        return len(found)
