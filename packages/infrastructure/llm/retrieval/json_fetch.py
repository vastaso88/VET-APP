"""The one way the scientific retrievers (Crossref, Europe PMC, OpenAlex, PubMed) read a
JSON answer: a GET with our own User-Agent (CLAUDE.md, "Richieste a siti esterni")."""

from collections.abc import Callable
from urllib import request

from packages.shared.http_identity import USER_AGENT

FetchFn = Callable[[str], bytes]


def fetch_json_bytes(url: str, *, timeout_seconds: int) -> bytes:
    http_request = request.Request(
        url, headers={"Accept": "application/json", "User-Agent": USER_AGENT}
    )
    with request.urlopen(http_request, timeout=timeout_seconds) as response:
        body: bytes = response.read()
        return body
