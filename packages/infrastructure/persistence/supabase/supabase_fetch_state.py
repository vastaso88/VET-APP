from __future__ import annotations

from collections.abc import Iterator
from contextlib import contextmanager
from datetime import datetime
from typing import TYPE_CHECKING, Any, cast

from packages.infrastructure.persistence.supabase.missing_table import (
    is_missing_function,
    is_missing_table,
)
from packages.infrastructure.web.fetch_state import (
    FetchStateStore,
    FetchStateUnavailableError,
    StateRow,
)

if TYPE_CHECKING:
    from supabase import Client


@contextmanager
def _applied_sql() -> Iterator[None]:
    """«Not there» (SQL not run yet) becomes one error; anything else stays itself."""
    try:
        yield
    except Exception as exc:
        absent = is_missing_table(exc) or is_missing_function(exc)
        if absent or str(getattr(exc, "code", "")) == "404":
            raise FetchStateUnavailableError from exc
        raise


class SupabaseFetchStateStore(FetchStateStore):
    """`external_fetch_state` and `external_request_log`: internal tables of the backend
    (service role only), no user data."""

    def __init__(self, client: Client) -> None:
        self._client = client
        self._register_checked = False

    def load(self) -> dict[str, StateRow]:
        with _applied_sql():
            if not self._register_checked:  # no register, no request
                self._client.table("external_request_log").select("id").limit(1).execute()
                self._register_checked = True
            table = self._client.table("external_fetch_state")
            response = table.select("key,next_at,data").execute()
        rows = cast("list[dict[str, Any]]", response.data or [])
        return {
            row["key"]: StateRow(
                row["data"] or {},
                datetime.fromisoformat(row["next_at"]) if row["next_at"] else None,
            )
            for row in rows
        }

    def claim(
        self, host: str, token: str, *, lease_seconds: float, host_gap_seconds: float
    ) -> bool:
        with _applied_sql():
            response = self._client.rpc(
                "external_fetch_claim",
                {
                    "p_host": host,
                    "p_token": token,
                    "p_lease_seconds": lease_seconds,
                    "p_host_gap_seconds": host_gap_seconds,
                },
            ).execute()
        return response.data is True

    def release(
        self, host: str, token: str, *, host_gap_seconds: float, global_gap_seconds: float
    ) -> None:
        self._client.rpc(
            "external_fetch_release",
            {
                "p_host": host,
                "p_token": token,
                "p_host_gap_seconds": host_gap_seconds,
                "p_global_gap_seconds": global_gap_seconds,
            },
        ).execute()

    def save(self, key: str, data: dict[str, Any]) -> None:
        # only these two columns: the pauses belong to claim and release
        self._client.table("external_fetch_state").upsert({"key": key, "data": data}).execute()

    def log(self, *, host: str, path: str, outcome: str, agent: str) -> None:
        self._client.table("external_request_log").insert(
            {"host": host, "path": path, "outcome": outcome, "agent": agent}
        ).execute()

    def claim_prune(self) -> bool:
        with _applied_sql():
            response = self._client.rpc("external_request_log_prune_claim", {}).execute()
        return response.data is True

    def prune_log(self, max_rows: int) -> int:
        with _applied_sql():
            response = self._client.rpc(
                "external_request_log_prune", {"p_max_rows": max_rows}
            ).execute()
        return response.data if isinstance(response.data, int) else 0
