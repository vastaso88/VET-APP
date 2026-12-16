from packages.core.application.ports.media_storage import MediaStorage


class InMemoryMediaStorage(MediaStorage):
    """The storage of one process, for tests: `objects` shows what is left after a delete."""

    def __init__(self) -> None:
        self.objects: dict[str, bytes] = {}

    def save(self, key: str, content: bytes) -> None:
        self.objects[key] = content

    def read(self, key: str) -> bytes | None:
        return self.objects.get(key)

    def delete(self, key: str) -> None:
        self.objects.pop(key, None)
