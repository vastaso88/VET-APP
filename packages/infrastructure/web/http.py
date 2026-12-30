"""One GET, under our name, bounded in time. No redirect is followed: a redirect is a second
request and gets its own robots.txt check and pause."""

from __future__ import annotations

import http.client
import threading
import time
import urllib.error
import urllib.request
from collections.abc import Callable
from dataclasses import dataclass, field


@dataclass(frozen=True)
class Response:
    status: int
    body: bytes = b""
    headers: dict[str, str] = field(default_factory=dict)  # lower-case names


class _NoRedirect(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, *args: object, **kwargs: object) -> None:  # type: ignore[override]
        return None


# (url, user agent, accept) -> Response; raises OSError (TimeoutError) when nothing usable came
Transport = Callable[[str, str, str], Response]


def get_within(
    url: str,
    agent: str,
    accept: str,
    *,
    seconds: float,
    max_bytes: int,
    transport: Transport | None,
) -> Response:
    """`seconds` is the whole of it: name resolution, connection and reading. The socket
    timeout alone is per operation, so the request runs in a thread we stop waiting for."""
    outcome: list[Response | BaseException] = []

    def run() -> None:
        try:
            if transport is not None:
                outcome.append(transport(url, agent, accept))
            else:
                outcome.append(_urllib_get(url, agent, accept, seconds, max_bytes))
        except BaseException as exc:  # noqa: BLE001 - handed to the caller below
            outcome.append(exc)

    worker = threading.Thread(target=run, daemon=True)
    worker.start()
    worker.join(seconds)
    if not outcome:
        raise TimeoutError("request deadline passed")
    result = outcome[0]
    if isinstance(result, Response):
        return result
    if isinstance(result, urllib.error.URLError) and isinstance(result.reason, TimeoutError):
        raise TimeoutError("request deadline passed") from result
    if isinstance(result, (http.client.HTTPException, ValueError)):
        raise OSError(type(result).__name__) from result
    raise result


def _urllib_get(url: str, agent: str, accept: str, seconds: float, max_bytes: int) -> Response:
    deadline = time.monotonic() + seconds
    request = urllib.request.Request(url, headers={"User-Agent": agent, "Accept": accept})  # noqa: S310
    opener = urllib.request.build_opener(_NoRedirect)
    try:
        response = opener.open(request, timeout=seconds)  # noqa: S310 - fixed https addresses
    except urllib.error.HTTPError as error:
        response = error
    with response:
        body = bytearray()
        # A server that trickles bytes must not keep the connection past the deadline.
        while len(body) <= max_bytes:
            if time.monotonic() > deadline:
                raise TimeoutError("request deadline passed")
            chunk = response.read1(65536)
            if not chunk:
                break
            body += chunk
        headers = {k.lower(): v for k, v in (response.headers or {}).items()}
        return Response(response.getcode() or 0, bytes(body), headers)
