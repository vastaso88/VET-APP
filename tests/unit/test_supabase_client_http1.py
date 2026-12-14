"""The Supabase clients use one HTTP/1.1 pool: a shared HTTP/2 connection broke under two
requests at the same instant (collaudo giro 18, a 500 on GET /subscription/status)."""

from __future__ import annotations

from packages.infrastructure.persistence.supabase.client import _create

_URL = "https://example.supabase.co"
_KEY = "eyJhbGciOiJIUzI1NiJ9.eyJyb2xlIjoiYW5vbiJ9.c2lnbmF0dXJl"


def test_every_library_shares_one_http1_client() -> None:
    client = _create(_URL, _KEY)
    session = client.postgrest.session
    assert session._transport._pool._http2 is False  # type: ignore[attr-defined]
    assert client.storage.session is session
    assert client.auth._http_client is session


def test_requests_keep_absolute_urls() -> None:
    client = _create(_URL, _KEY)
    request = client.postgrest.session.build_request(
        "GET", str(client.postgrest.base_url.joinpath("pets"))
    )
    assert str(request.url) == f"{_URL}/rest/v1/pets"
