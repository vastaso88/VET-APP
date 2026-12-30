from __future__ import annotations

import logging
from typing import TYPE_CHECKING

from pydantic import ValidationError

from packages.core.application.ports.pet_news import PetNewsCacheRepository
from packages.core.domain.pet_news.models import PetNewsSnapshot

if TYPE_CHECKING:
    from supabase import Client

logger = logging.getLogger(__name__)


class SupabasePetNewsCacheRepository(PetNewsCacheRepository):
    """One row per country in `pet_news_snapshots`, written only by the
    backend (service role): the app never reads the table directly."""

    def __init__(self, client: Client) -> None:
        self._client = client
        self._table = "pet_news_snapshots"

    def get(self, key: str) -> PetNewsSnapshot | None:
        response = self._client.table(self._table).select("*").eq("key", key).limit(1).execute()
        if not response.data:
            return None
        try:
            return PetNewsSnapshot.model_validate(response.data[0])
        except ValidationError:
            # A row of another shape stays so: no copy, and the next write replaces it. The
            # errors of the database itself are raised instead, because they pass.
            logger.warning("pet_news snapshot of another shape: ignored")
            return None

    def put(self, snapshot: PetNewsSnapshot) -> None:
        self._client.table(self._table).upsert(snapshot.model_dump(mode="json")).execute()
