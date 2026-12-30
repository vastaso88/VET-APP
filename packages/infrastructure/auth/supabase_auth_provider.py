from __future__ import annotations

import base64
import json
from datetime import UTC, datetime
from typing import TYPE_CHECKING, Any

import httpx

from packages.core.application.ports.auth_provider import (
    AuthenticatedUser,
    AuthProvider,
    AuthSession,
)
from packages.core.domain.localization import SupportedLocale, normalize_locale
from packages.shared.auth_context import get_access_token, get_identity_memo
from packages.shared.errors.base import AuthenticationError, ProviderError

if TYPE_CHECKING:
    from supabase import Client as SupabaseClient
else:
    SupabaseClient = Any

_SUPABASE_IMPORT_ERROR: ModuleNotFoundError | None
try:
    from supabase_auth.errors import AuthApiError, AuthRetryableError

    from supabase import Client as _SupabaseClient  # noqa: F401
except ModuleNotFoundError as exc:  # pragma: no cover - exercised by local runtime environments
    _SUPABASE_IMPORT_ERROR = exc

    class AuthApiError(Exception):  # type: ignore[no-redef]
        """Placeholder so get_current_user's except clause still resolves
        when the optional 'supabase' dependency isn't installed — that
        codepath already raises before reaching this class."""

    class AuthRetryableError(Exception):  # type: ignore[no-redef]
        """As above."""
else:
    _SUPABASE_IMPORT_ERROR = None


def sign_in_time_from_token(token: str) -> datetime | None:
    """When the session behind a Supabase access token last authenticated.

    GoTrue puts an `amr` list in the token ([{"method": "password",
    "timestamp": <unix>}]); its newest timestamp is the real sign-in and does
    not move when the token is refreshed, so a stolen session that was
    refreshed for days still reads as old. Tokens without `amr` fall back to
    `iat` (refresh time): weaker, but the app signs in again right before the
    sensitive call, so a legitimate caller is always fresh either way.

    The signature is not checked here: the token was already validated by
    Supabase in [SupabaseAuthProvider.get_current_user] on the same request.
    """
    try:
        payload_part = token.split(".")[1]
        payload = json.loads(
            base64.urlsafe_b64decode(payload_part + "=" * (-len(payload_part) % 4))
        )
    except (IndexError, ValueError):
        return None
    if not isinstance(payload, dict):
        return None

    stamps: list[float] = []
    amr = payload.get("amr")
    if isinstance(amr, list):
        for entry in amr:
            stamp = entry.get("timestamp") if isinstance(entry, dict) else None
            if isinstance(stamp, int | float):
                stamps.append(float(stamp))
    if not stamps:
        issued_at = payload.get("iat")
        if isinstance(issued_at, int | float):
            stamps.append(float(issued_at))
    return datetime.fromtimestamp(max(stamps), UTC) if stamps else None


class SupabaseAuthProvider(AuthProvider):
    def __init__(
        self,
        public_client: SupabaseClient,
        admin_client: SupabaseClient,
        identity_client: SupabaseClient | None = None,
    ) -> None:
        """[identity_client] asks who the caller is, with a short wait of its own; without it
        the admin one does."""
        if _SUPABASE_IMPORT_ERROR is not None:
            raise AuthenticationError(
                "Supabase auth provider requires the optional 'supabase' dependency"
            ) from _SUPABASE_IMPORT_ERROR
        self._public_client = public_client
        self._admin_client = admin_client
        self._identity_client = identity_client or admin_client

    def get_current_user(self) -> AuthenticatedUser:
        access_token = get_access_token()
        if not access_token:
            raise AuthenticationError("Missing access token")

        # One verification per request: the first call asks Supabase, the later ones of
        # the same request (dependencies, then the handler) reuse the answer. The memo is
        # tied to this request and to this exact token (see RequestIdentityMemo).
        memo = get_identity_memo()
        if memo is not None:
            remembered = memo.get(access_token)
            if isinstance(remembered, AuthenticatedUser):
                # A copy, so a caller that edits its user cannot alter the next one's.
                return remembered.model_copy()

        try:
            response = self._ask_who(access_token)
        except AuthApiError as exc:
            # Expired/malformed/revoked token — a routine client-side
            # condition (the mobile app should refresh and retry), not a
            # server error. Without this, gotrue's own exception propagates
            # unhandled and turns every expired session into a 500.
            raise AuthenticationError(str(exc)) from exc

        user = getattr(response, "user", None)
        if user is None:
            raise AuthenticationError("Invalid access token")

        metadata = getattr(user, "user_metadata", None) or {}
        if not isinstance(metadata, dict):
            metadata = {}
        display_name = metadata.get("display_name") if isinstance(metadata, dict) else None
        verified = AuthenticatedUser(
            id=user.id,
            email=user.email or "",
            display_name=display_name if isinstance(display_name, str) else None,
            preferred_locale=normalize_locale(metadata.get("preferred_locale")),
            email_verified=bool(getattr(user, "email_confirmed_at", None)),
        )
        if memo is None:
            return verified
        memo.put(access_token, verified)
        return verified.model_copy()

    def _ask_who(self, access_token: str) -> Any:
        """Asked twice at most. On 30 Dec 2026 the database stopped answering for some
        minutes: every request waited 60 seconds here, the waits piled up on the server and
        each ended as an unexplained 500. Now the owner is told to try again."""
        for last in (False, True):
            try:
                return self._identity_client.auth.get_user(access_token)
            except (AuthRetryableError, httpx.TransportError) as exc:
                if last:
                    raise ProviderError("identity check: no answer") from exc
        raise AssertionError("unreachable")

    def last_sign_in_at(self) -> datetime | None:
        token = get_access_token()
        return sign_in_time_from_token(token) if token else None

    def update_preferred_locale(self, locale: SupportedLocale) -> AuthenticatedUser:
        # Authenticate first; callers never supply the target user's identity.
        current = self.get_current_user()
        response = self._admin_client.auth.admin.get_user_by_id(current.id)
        user = getattr(response, "user", None)
        if user is None:
            raise AuthenticationError("Invalid account")
        metadata = dict(getattr(user, "user_metadata", None) or {})
        metadata["preferred_locale"] = locale
        # A stale regional variant must not override the new generic preference.
        metadata.pop("preferred_locale_variant", None)
        self._admin_client.auth.admin.update_user_by_id(current.id, {"user_metadata": metadata})
        # What was remembered for this request still says the old language.
        memo = get_identity_memo()
        if memo is not None:
            memo.clear()
        return current.model_copy(update={"preferred_locale": locale})

    def sign_in_with_password(self, email: str, password: str) -> AuthSession:
        response = self._public_client.auth.sign_in_with_password(
            {"email": email, "password": password}
        )
        return self._map_auth_session(response)

    def sign_up(self, email: str, password: str) -> AuthSession | None:
        response = self._public_client.auth.sign_up({"email": email, "password": password})
        session = self._extract_session(response)
        if session is None:
            return None
        return self._map_auth_session(response)

    def _map_auth_session(self, response: Any) -> AuthSession:
        session = self._extract_session(response)
        user = getattr(response, "user", None)
        if session is None or user is None:
            raise AuthenticationError("Supabase did not return a valid session")

        return AuthSession(
            access_token=session.access_token,
            refresh_token=getattr(session, "refresh_token", None),
            user=AuthenticatedUser(id=user.id, email=user.email or ""),
        )

    @staticmethod
    def _extract_session(response: Any) -> Any | None:
        return getattr(response, "session", None)
