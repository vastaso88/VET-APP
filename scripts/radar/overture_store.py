"""Where the rows of an Overture release wait for the day of each country.

The release is read once (13 GB, one file at a time, overture_release.py) and its pet rows are
kept by country in a private bucket of our own Supabase, so that every country can be written on
its own day without downloading the release again. Names that are only a person (veterinarians
excepted) are dropped before anything is stored. The rows
of older releases are removed once a new one is complete."""

from __future__ import annotations

import gzip
import json
from collections.abc import Mapping
from typing import Any

from packages.core.domain.radar_places.person_names import is_hidden_person
from packages.infrastructure.radar_places.overture_mapping import OVERTURE_CATEGORIES
from packages.infrastructure.radar_places.overture_snapshot import BUCKET, read_country_snapshot

_COMPLETE = "complete.json"
_PAGE = 1000


class ReleaseStore:
    def __init__(self, client: Any) -> None:
        self._client = client
        self._bucket = client.storage.from_(BUCKET)

    def _names(self, folder: str = "") -> list[str]:
        return [item["name"] for item in self._bucket.list(folder, {"limit": _PAGE})]

    def countries(self, release: str) -> frozenset[str]:
        """The countries kept for the release; none until it was read to the end."""
        if _COMPLETE not in self._names(release):
            return frozenset()
        return frozenset(json.loads(self._bucket.download(f"{release}/{_COMPLETE}")))

    def load(self, release: str, country: str) -> list[dict[str, Any]]:
        return read_country_snapshot(self._client, release, country)

    def save(self, release: str, rows: Mapping[str, list[dict[str, Any]]]) -> None:
        for country, found in rows.items():
            kept = [
                row
                for row in found
                if not is_hidden_person(
                    row.get("name"), OVERTURE_CATEGORIES.get(str(row.get("category") or ""))
                )
            ]
            self._put(
                f"{release}/{country}.json.gz",
                gzip.compress(json.dumps(kept, default=str).encode()),
                "application/gzip",
            )
        # Last: without it the release does not count.
        self._put(f"{release}/{_COMPLETE}", json.dumps(sorted(rows)).encode(), "application/json")
        for old in self._names():
            if old != release and (names := self._names(old)):
                self._bucket.remove([f"{old}/{name}" for name in names])

    def _put(self, path: str, content: bytes, kind: str) -> None:
        self._bucket.upload(path, content, {"content-type": kind, "upsert": "true"})
