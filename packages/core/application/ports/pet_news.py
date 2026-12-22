from typing import Protocol

from packages.core.domain.pet_news.models import PetNewsSnapshot, RawNewsEntry


class PetNewsCacheRepository(Protocol):
    """Where the latest snapshot of the headlines is kept between requests.
    On a serverless host an instance can vanish at any time, so the shared
    copy lives in the database."""

    def get(self, key: str) -> PetNewsSnapshot | None: ...

    def put(self, snapshot: PetNewsSnapshot) -> None: ...


class PetNewsFeedReader(Protocol):
    """Reads the feeds of a country (ISO 3166-1 alpha-2) one external request at a time."""

    def has_feeds(self, country: str) -> bool:
        """Whether there is a feed for that country at all (a disabled one counts)."""
        ...

    def read_next(self, country: str) -> list[RawNewsEntry]:
        """At most one external request, if one is due and allowed now. The entries of
        the feed it read, or nothing."""
        ...
