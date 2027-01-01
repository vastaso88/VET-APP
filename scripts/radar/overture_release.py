"""The pet places of a whole Overture Maps release, by country, in one pass.

Used by import_places.py for the countries whose source is Overture. The release's place
files (about 12 GB for the planet) are downloaded from Overture's public bucket one at a time,
read locally with DuckDB, which never goes on the network itself, and deleted: the disk only
ever holds one. What is kept is small: the rows of the pet categories of the wanted countries.

Requests follow CLAUDE.md: robots.txt first, one at a time, 30 s plus a random wait up to 15 s,
the name `QuokkaImport/1.0`, each written to `requests.log`; a 403 or 429 stops the host.
"""

from __future__ import annotations

import time
from collections.abc import Collection
from dataclasses import dataclass
from pathlib import Path
from typing import Any
from urllib.error import HTTPError, URLError
from urllib.parse import quote, urlencode, urlsplit
from urllib.request import Request, urlopen
from xml.etree import ElementTree

from common import now_iso  # type: ignore[import-not-found]
from request_log import (  # type: ignore[import-not-found]
    LOG_NAME,
    STOP_STATUSES,
    HostStoppedError,
    HostTurns,
    log_request,
)
from robots_gate import RobotsGate  # type: ignore[import-not-found]

from packages.infrastructure.radar_places.overture_mapping import build_overture_query  # noqa: E402

USER_AGENT = "QuokkaImport/1.0 (+https://quokkapet.net; import periodico)"
_S3_NS = "{http://s3.amazonaws.com/doc/2006-03-01/}"
HTTP_TIMEOUT_SECONDS = 120
CHUNK_BYTES = 8 * 1024 * 1024


@dataclass(frozen=True)
class ReleaseFile:
    """One Parquet file of the release's places, as the bucket lists it."""

    key: str
    size: int

    @property
    def name(self) -> str:
        return self.key.rsplit("/", 1)[-1]


def paced_request(url: str, target: Path | None = None, *, local_dir: Path) -> bytes:
    """One request, after the pauses, written to the log; with `target` the
    answer is streamed to that file (whole, then renamed) and b"" returned.
    A 403 or 429 stops the host for good."""
    host = urlsplit(url).netloc
    turns = HostTurns(local_dir)
    if reason := turns.stopped_reason(host):
        raise HostStoppedError(host, reason)
    time.sleep(turns.reserve(host))
    started = now_iso()
    outcome: object = "errore"
    size = 0
    body = b""
    partial = target.with_name(target.name + ".part") if target is not None else None
    try:
        request = Request(url, headers={"User-Agent": USER_AGENT})
        with urlopen(request, timeout=HTTP_TIMEOUT_SECONDS) as response:
            outcome = response.status
            if target is None or partial is None:
                body = response.read()
            else:
                with partial.open("wb") as handle:
                    while chunk := response.read(CHUNK_BYTES):
                        handle.write(chunk)
                        size += len(chunk)
                partial.replace(target)
    except HTTPError as exc:
        outcome = exc.code
        raise
    except (URLError, TimeoutError, OSError) as exc:
        outcome = f"errore {type(exc).__name__}"
        raise
    finally:
        if partial is not None:
            partial.unlink(missing_ok=True)
        turns.record(host)
        logged = (
            f"{outcome} ({size / 1e6:.0f} MB)" if target is not None and outcome == 200 else outcome
        )
        log_request(
            local_dir / LOG_NAME, user_agent=USER_AGENT, url=url, outcome=logged, started=started
        )
        if isinstance(outcome, int) and outcome in STOP_STATUSES:
            turns.stop(host, f"HTTP {outcome}")
            raise HostStoppedError(host, f"HTTP {outcome}")
    return body


def parse_listing(xml_bytes: bytes) -> tuple[list[ReleaseFile], str | None]:
    """The Parquet files of one page of an S3 listing, and the token of the
    next page (None on the last one)."""
    root = ElementTree.fromstring(xml_bytes)
    files = [
        ReleaseFile(
            key=entry.findtext(f"{_S3_NS}Key") or "",
            size=int(entry.findtext(f"{_S3_NS}Size") or 0),
        )
        for entry in root.iter(f"{_S3_NS}Contents")
    ]
    truncated = root.findtext(f"{_S3_NS}IsTruncated") == "true"
    token = root.findtext(f"{_S3_NS}NextContinuationToken") if truncated else None
    return [item for item in files if item.key.endswith(".parquet")], token or None


def latest_release(bucket: str, *, local_dir: Path, gate: RobotsGate) -> str:
    """The newest release in the bucket: its name starts with the date."""
    url = f"{bucket}/?{urlencode({'list-type': '2', 'prefix': 'release/', 'delimiter': '/'})}"
    gate.check(url)
    root = ElementTree.fromstring(paced_request(url, local_dir=local_dir))
    names = [
        (item.text or "").removeprefix("release/").strip("/")
        for item in root.iter(f"{_S3_NS}Prefix")
    ]
    releases = sorted(name for name in names if name)
    if not releases:
        raise ValueError("nessuna versione nell'elenco del bucket")
    return releases[-1]


def list_release_files(bucket: str, release: str, *, local_dir: Path) -> list[ReleaseFile]:
    """The release's place files: one listing request per page."""
    prefix = f"release/{release}/theme=places/type=place/"
    files: list[ReleaseFile] = []
    token: str | None = None
    while True:
        params = {"list-type": "2", "prefix": prefix}
        if token:
            params["continuation-token"] = token
        page, token = parse_listing(
            paced_request(f"{bucket}/?{urlencode(params)}", local_dir=local_dir)
        )
        files.extend(page)
        if token is None:
            break
    if not files:
        raise ValueError(f"nessun file di luoghi nella versione {release}")
    return files


def _connect() -> Any:
    import duckdb

    connection = duckdb.connect()
    # Local files only: no httpfs, and no extension fetched on the fly, so
    # DuckDB itself never goes on the network.
    connection.execute("SET autoinstall_known_extensions = false")
    connection.execute("SET autoload_known_extensions = false")
    return connection


def read_rows(path: Path, countries: Collection[str]) -> list[dict[str, Any]]:
    """The rows of the pet categories of [countries] in one downloaded file."""
    connection = _connect()
    try:
        source = path.as_posix().replace("'", "''")
        cursor = connection.execute(build_overture_query(countries, source=source))
        columns = [description[0] for description in cursor.description]
        return [dict(zip(columns, row, strict=True)) for row in cursor.fetchall()]
    finally:
        connection.close()


def read_release(
    bucket: str,
    release: str,
    countries: Collection[str],
    *,
    files_dir: Path,
    local_dir: Path,
) -> dict[str, list[dict[str, Any]]]:
    """Rows by country, for every one of [countries] (empty where Overture has none). Raises if
    any file cannot be read whole: a partial release never counts."""
    files_dir.mkdir(parents=True, exist_ok=True)
    files = list_release_files(bucket, release, local_dir=local_dir)
    print(
        f"Overture {release}: {len(files)} file, {sum(f.size for f in files) / 1e9:.1f} GB",
        flush=True,
    )
    found: dict[str, list[dict[str, Any]]] = {code: [] for code in countries}
    for item in files:
        path = files_dir / item.name
        paced_request(f"{bucket}/{quote(item.key, safe='/=')}", path, local_dir=local_dir)
        try:
            if path.stat().st_size != item.size:
                raise ValueError(f"{item.name}: dimensione diversa da quella dell'elenco")
            started = time.monotonic()
            rows = read_rows(path, countries)
        finally:
            path.unlink(missing_ok=True)
        for row in rows:
            found[row.pop("country")].append(row)
        print(
            f"  {item.name}: {item.size / 1e6:.0f} MB, {len(rows)} righe "
            f"in {time.monotonic() - started:.0f} s",
            flush=True,
        )
    return found
