"""Ending every session of an account, see ports/session_revoker.py."""

from __future__ import annotations

from typing import TYPE_CHECKING, Any

from packages.core.application.ports.session_revoker import SessionRevoker

if TYPE_CHECKING:
    from supabase import Client
else:
    Client = Any


class SupabaseSessionRevoker(SessionRevoker):
    """Supabase Auth: `POST /logout?scope=global` with the owner's own token revokes every
    refresh token of that account (all devices). Needs no other identity than the token."""

    def __init__(self, admin_client: Client) -> None:
        self._client = admin_client

    def revoke_all(self, access_token: str) -> None:
        self._client.auth.admin.sign_out(access_token, "global")


class NoSessionRevoker(SessionRevoker):
    """Local and test runs: there is no real session to end."""

    def __init__(self) -> None:
        self.revoked = 0

    def revoke_all(self, access_token: str) -> None:
        _ = access_token
        self.revoked += 1
