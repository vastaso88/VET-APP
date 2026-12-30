from collections.abc import Sequence
from dataclasses import dataclass
from datetime import datetime
from typing import Protocol


class MediaStorage(Protocol):
    def save(self, key: str, content: bytes) -> None: ...

    def read(self, key: str) -> bytes | None: ...

    def delete(self, key: str) -> None:
        """Removes the object; a missing key is not an error."""
        ...


@dataclass(frozen=True)
class StoredObject:
    key: str
    # When its bytes were last written; None = unknown, and then nobody may delete it for age.
    written_at: datetime | None


class ListableMediaStorage(MediaStorage, Protocol):
    """The same storage, for the clean-up that has to know what is in it. Unlike `delete`,
    a failure here goes up: the caller must not take it for an empty storage."""

    def list_page(self, *, limit: int, offset: int = 0) -> list[StoredObject]:
        """The top-level entries by name; empty = past the end (a page may be shorter than
        [limit]). A folder comes as an entry of unknown age."""
        ...

    def delete_many(self, keys: Sequence[str]) -> int:
        """Removes the objects and says how many were really removed."""
        ...
