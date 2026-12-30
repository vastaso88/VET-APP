"""Ending every session of an account: Supabase is asked with the owner's own token only."""

from unittest.mock import Mock

from packages.infrastructure.auth.session_revoker import NoSessionRevoker, SupabaseSessionRevoker


def test_supabase_is_asked_to_end_every_session_of_the_token_owner() -> None:
    client = Mock()

    SupabaseSessionRevoker(client).revoke_all("token-of-a")

    client.auth.admin.sign_out.assert_called_once_with("token-of-a", "global")


def test_a_local_run_has_nothing_to_end() -> None:
    revoker = NoSessionRevoker()

    revoker.revoke_all("token-of-a")

    assert revoker.revoked == 1
