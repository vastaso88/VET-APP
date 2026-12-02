"""Ending every session of an account (2026-11-27).

When an owner asks to delete the account it is deactivated at once; its sessions are ended
too, on every device, so the app cannot keep writing with an old token. An access token
already issued stays valid until it expires (about an hour): the database refuses its direct
writes for that time (scripts/setup/account_closing_writes.sql).
"""

from typing import Protocol


class SessionRevoker(Protocol):
    def revoke_all(self, access_token: str) -> None:
        """Ends every session of the owner of [access_token]. Raises when it cannot."""
        ...
