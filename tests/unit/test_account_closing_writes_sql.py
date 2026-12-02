"""The database refuses the direct writes of an account waiting to be erased on exactly the
tables the app writes directly (the behaviour itself: tests/sql/account_closing_writes.mjs)."""

import re
from pathlib import Path

from packages.core.domain.subscription.direct_writes import EXEMPT_TABLES, GATED_TABLES

SCRIPT = Path("scripts/setup/account_closing_writes.sql").read_text(encoding="utf-8")
APP = Path("apps/mobile_app/lib")


def _tables_in_script() -> set[str]:
    block = SCRIPT[SCRIPT.index("foreach closing_table in array array[") : SCRIPT.index("]")]
    return set(re.findall(r"'([a-z_]+)'", block))


# Not written by the app any more, but their own-row write policies may still exist in production.
STILL_WRITABLE_IN_PRODUCTION = {"account_consents", "marketplace_listings"}


def test_the_script_covers_every_table_the_app_writes_directly() -> None:
    expected = set(GATED_TABLES) | set(EXEMPT_TABLES) | STILL_WRITABLE_IN_PRODUCTION
    assert _tables_in_script() == expected


def test_every_table_the_app_names_is_covered_or_only_read() -> None:
    named = {
        match
        for path in APP.rglob("*.dart")
        for match in re.findall(r"\.from\('([a-z_]+)'\)", path.read_text(encoding="utf-8"))
    }
    # `events`: read only (the catalogue).
    assert named - {"events"} <= _tables_in_script()


def test_every_bucket_and_every_kind_of_write_is_refused() -> None:
    for kind in ("insert", "update", "delete"):
        assert f"account_closing_{kind}" in SCRIPT
        assert f"account_closing_objects_{kind}" in SCRIPT
    assert "bucket_id" not in SCRIPT  # all the buckets, not one
    assert "security definer" in SCRIPT and "set search_path = public" in SCRIPT
    assert "revoke all on function public.caller_account_closing() from public, anon;" in SCRIPT
