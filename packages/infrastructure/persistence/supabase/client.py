from __future__ import annotations

from functools import lru_cache
from typing import TYPE_CHECKING

from packages.shared.config.settings import Settings

if TYPE_CHECKING:
    import httpx

    from supabase import Client

# One HTTP/1.1 connection pool per client instead of the libraries' default HTTP/2 connection.
# The service client is shared by every request of the process, and FastAPI runs the sync
# routes in a thread pool: two requests at the same instant on one HTTP/2 connection broke it
# with `httpcore.LocalProtocolError: Invalid input StreamInputs.SEND_HEADERS in state 5`, a
# 500 (collaudo giro 18, GET /subscription/status and /devices/register together at app
# start). An HTTP/1.1 pool hands each thread its own connection. Every Supabase library
# (postgrest, storage, auth) builds absolute URLs and sends its own headers per request, so one
# plain client serves them all.
_TIMEOUT_SECONDS = 60.0
_CONNECT_TIMEOUT_SECONDS = 10.0
# Who the caller is: asked at every request, answered in well under a second. A longer wait
# only keeps the server busy while the database does not answer.
_IDENTITY_TIMEOUT_SECONDS = 8.0


def _http_client(timeout_seconds: float = _TIMEOUT_SECONDS) -> httpx.Client:
    import httpx

    from packages.shared.http_identity import USER_AGENT

    return httpx.Client(
        headers={"User-Agent": USER_AGENT},  # our own name, also towards our own database
        http2=False,
        follow_redirects=True,
        timeout=httpx.Timeout(
            timeout_seconds, connect=min(timeout_seconds, _CONNECT_TIMEOUT_SECONDS)
        ),
    )


def _create(url: str, key: str, timeout_seconds: float = _TIMEOUT_SECONDS) -> Client:
    from supabase.lib.client_options import SyncClientOptions

    from supabase import create_client

    return create_client(
        url, key, options=SyncClientOptions(httpx_client=_http_client(timeout_seconds))
    )


def build_supabase_client(settings: Settings) -> Client:
    """The service-role client, one per process. Every repository used to
    create its own: on a cold serverless instance each of them then paid
    its own TLS handshake with the database the first time it was used.
    Sharing is safe because nothing signs a user in on this client (the
    auth provider does that on the public one), so its credentials never
    change."""
    return _service_client(settings.supabase_url, settings.supabase_service_role_key)


@lru_cache(maxsize=4)
def _service_client(url: str, key: str) -> Client:
    return _create(url, key)


def build_supabase_public_client(settings: Settings) -> Client:
    return _create(settings.supabase_url, settings.supabase_anon_key)


def build_supabase_identity_client(settings: Settings) -> Client:
    """Only for `auth.get_user`: the service client with a short wait."""
    return _create(
        settings.supabase_url, settings.supabase_service_role_key, _IDENTITY_TIMEOUT_SECONDS
    )
