"""Imports pet-related places for one country from Overture Maps into Supabase.

    uv run --system-certs --with duckdb --with truststore python \\
        scripts/radar/import_overture_places.py --country GB \\
        --files-dir E:/tmp/radar_paesi/overture

(`--system-certs` and `--with truststore` matter only where an antivirus
intercepts HTTPS: the first lets uv download the packages, the second lets
the script reach Supabase. See scripts/radar/common.py.)

Downloads the public Overture release's place files from S3 whole, one
request per file and one at a time (`--files-dir`, outside the repository;
`--delete-files` removes them once read), then reads them locally with
DuckDB, which never goes on the network itself. Keeps veterinarians,
groomers, pet shops, boarding, sitters, trainers and breeders that Overture
is confident about and that are not closed, and replaces the content of
`radar_places_open` for that country (the places of other countries and of
other sources are never touched). Use --dry-run to see the numbers without
touching the database.

The release's files (about 12 GB for the whole planet) stay in
`--files-dir/<release>/` and serve every country: a file already there with
the listed size is not downloaded again. Use `--delete-files` only with the
last country, or the next one downloads the planet again. The country's
rows read from them are kept under `.local/radar/overture/` (ignored by git)
and reused for 24 hours, so a failed write does not mean reading again.
`--list-categories` prints the pet-looking categories a country has in the
release, to check that the mapping in overture_mapping.py misses none; it
writes nothing.

Every request is written to `.local/radar/requests.log` (time, name,
address, outcome; no content): the release catalogue, the bucket listing
and one line per file. Requests follow CLAUDE.md: one at a time, 30 s plus
a random wait up to 15 s per host, the name `QuokkaImport/1.0`, no retry;
a 403 or 429 stops the host for good (`host_fermati.json`, exit code 4).
`--list-files` prints the files and their size with one request.
`--cache-dir` moves caches and log elsewhere (e.g. the main checkout's
`.local/radar` when running from a worktree).
"""

from __future__ import annotations

import argparse
import json
import shutil
import sys
import time
from collections import Counter
from dataclasses import dataclass
from datetime import UTC, datetime, timedelta
from pathlib import Path
from typing import Any
from urllib.error import HTTPError, URLError
from urllib.parse import quote, urlencode, urlsplit
from urllib.request import Request, urlopen
from xml.etree import ElementTree

from common import (  # type: ignore[import-not-found]
    ROOT_DIR,
    add_allow_production,
    build_client,
    delete_rows_not_imported_at,
    legacy_bounds_for,
    load_excluded_ids,
    now_iso,
    parse_country,
    save_country_coverage,
    save_source,
    sum_country_counts,
    upsert_rows,
)
from request_log import (  # type: ignore[import-not-found]
    LOG_NAME,
    STOP_STATUSES,
    HostStoppedError,
    HostTurns,
    log_request,
)

from packages.core.domain.geo.countries import RadarCountry  # noqa: E402
from packages.core.domain.radar_places.models import OVERTURE_SOURCE_NAME  # noqa: E402
from packages.infrastructure.radar_places.overture_mapping import (  # noqa: E402
    DEFAULT_MIN_CONFIDENCE,
    OVERTURE_DEFAULT_LICENSE,
    build_overture_query,
    overture_rows_to_places,
    place_to_open_row,
)

STAC_CATALOG_URL = "https://stac.overturemaps.org/catalog.json"
USER_AGENT = "QuokkaImport/1.0 (+https://quokkapet.net; import periodico)"
LICENSE_DIR = ROOT_DIR / "docs" / "licenses"
LOCAL_DIR = ROOT_DIR / ".local" / "radar"
CACHE_DIR = LOCAL_DIR / "overture"
# The bucket's own regional endpoint, so the host DuckDB talks to is known
# (and was checked) in advance.
S3_REGION = "us-west-2"
S3_ENDPOINT = f"s3.{S3_REGION}.amazonaws.com"
S3_HOST = f"overturemaps-{S3_REGION}.{S3_ENDPOINT}"
S3_BUCKET_URL = f"https://{S3_HOST}"
_S3_NS = "{http://s3.amazonaws.com/doc/2006-03-01/}"
HTTP_TIMEOUT_SECONDS = 120
CHUNK_BYTES = 8 * 1024 * 1024
DEFAULT_CACHE_HOURS = 24
ATTRIBUTION = "© Overture Maps Foundation — Places"


def _refuse_stopped(host: str) -> None:
    if reason := HostTurns(LOCAL_DIR).stopped_reason(host):
        raise HostStoppedError(host, reason)


def latest_release() -> str:
    host = urlsplit(STAC_CATALOG_URL).netloc
    turns = HostTurns(LOCAL_DIR)
    _refuse_stopped(host)
    time.sleep(turns.seconds_to_wait(host))
    started = now_iso()
    outcome: object
    catalog = Request(STAC_CATALOG_URL, headers={"User-Agent": USER_AGENT})
    try:
        with urlopen(catalog, timeout=30) as response:
            outcome = response.status
            latest = str(json.load(response)["latest"])
    except HTTPError as exc:
        outcome = exc.code
        raise
    except (URLError, TimeoutError, OSError) as exc:
        outcome = f"errore {type(exc).__name__}"
        raise
    finally:
        turns.record(host)
        log_request(
            LOCAL_DIR / LOG_NAME,
            user_agent=USER_AGENT,
            url=STAC_CATALOG_URL,
            outcome=outcome,
            started=started,
        )
        if isinstance(outcome, int) and outcome in STOP_STATUSES:
            turns.stop(host, f"HTTP {outcome}")
            raise HostStoppedError(host, f"HTTP {outcome}")
    return latest


@dataclass(frozen=True)
class ReleaseFile:
    """One Parquet file of the release's places, as the bucket lists it."""

    key: str
    size: int

    @property
    def name(self) -> str:
        return self.key.rsplit("/", 1)[-1]


def _paced_request(url: str, target: Path | None = None) -> bytes:
    """One request, after the pauses, written to the log; with `target` the
    answer is streamed to that file (whole, then renamed) and b"" returned.
    A 403 or 429 stops the host for good."""
    host = urlsplit(url).netloc
    turns = HostTurns(LOCAL_DIR)
    if reason := turns.stopped_reason(host):
        raise HostStoppedError(host, reason)
    time.sleep(turns.seconds_to_wait(host))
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
            LOCAL_DIR / LOG_NAME, user_agent=USER_AGENT, url=url, outcome=logged, started=started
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


def list_release_files(release: str) -> list[ReleaseFile]:
    """The release's place files: one listing request per page (one page
    for the places theme)."""
    prefix = f"release/{release}/theme=places/type=place/"
    files: list[ReleaseFile] = []
    token: str | None = None
    while True:
        params = {"list-type": "2", "prefix": prefix}
        if token:
            params["continuation-token"] = token
        page, token = parse_listing(_paced_request(f"{S3_BUCKET_URL}/?{urlencode(params)}"))
        files.extend(page)
        if token is None:
            return files


def download_release_files(release: str, files_dir: Path) -> Path:
    """Every place file of the release, whole, one request per file and one
    at a time, into `files_dir/<release>/`. A file already there with the
    listed size is not asked again."""
    folder = files_dir / release
    folder.mkdir(parents=True, exist_ok=True)
    files = list_release_files(release)
    if not files:
        raise SystemExit(f"Overture {release}: nessun file di luoghi nell'elenco del bucket.")
    missing = [item for item in files if not _complete(folder / item.name, item.size)]
    needed = sum(item.size for item in missing)
    total = sum(item.size for item in files)
    print(
        f"Overture {release}: {len(files)} file, {total / 1e9:.1f} GB "
        f"({len(missing)} da scaricare, {needed / 1e9:.1f} GB)",
        flush=True,
    )
    free = shutil.disk_usage(folder).free
    if needed > free:
        raise SystemExit(
            f"Spazio insufficiente in {folder}: servono {needed / 1e9:.1f} GB, "
            f"liberi {free / 1e9:.1f} GB."
        )
    for item in missing:
        _paced_request(f"{S3_BUCKET_URL}/{quote(item.key, safe='/=')}", folder / item.name)
        print(f"  {item.name}: {item.size / 1e6:.0f} MB", flush=True)
    listed = {item.name for item in files}
    for stray in folder.glob("*.parquet"):
        # A file of an older listing would be read with the others.
        if stray.name not in listed:
            stray.unlink()
    return folder


def _complete(path: Path, size: int) -> bool:
    return path.exists() and path.stat().st_size == size


def local_source(folder: Path) -> str:
    """The DuckDB glob of the downloaded files (quotes doubled for SQL)."""
    return f"{folder.as_posix()}/*.parquet".replace("'", "''")


def _connect() -> Any:
    import duckdb

    connection = duckdb.connect()
    # Local files only: no httpfs, and no extension fetched on the fly, so
    # DuckDB itself never goes on the network.
    connection.execute("SET autoinstall_known_extensions = false")
    connection.execute("SET autoload_known_extensions = false")
    return connection


def _run_local(sql: str) -> tuple[list[str], list[tuple[Any, ...]]]:
    connection = _connect()
    try:
        cursor = connection.execute(sql)
        columns = [description[0] for description in cursor.description]
        return columns, cursor.fetchall()
    finally:
        connection.close()


def fetch_rows(release: str, country: RadarCountry, folder: Path) -> list[dict[str, Any]]:
    columns, found = _run_local(build_overture_query(release, country, source=local_source(folder)))
    return [dict(zip(columns, row, strict=True)) for row in found]


def list_categories(release: str, country: RadarCountry, folder: Path) -> list[tuple[str, int]]:
    """Categories of the country whose name looks pet-related, with their
    counts: the check that the category mapping is complete for a country
    nobody has looked at yet."""
    inside = " OR ".join(
        f"(bbox.xmin BETWEEN {box.min_longitude} AND {box.max_longitude} "
        f"AND bbox.ymin BETWEEN {box.min_latitude} AND {box.max_latitude})"
        for box in country.bounds
    )
    _, found = _run_local(
        f"""
        SELECT taxonomy.primary AS category, count(*) AS places
        FROM read_parquet('{local_source(folder)}')
        WHERE ({inside})
          AND addresses[1].country = '{country.code}'
          AND regexp_matches(taxonomy.primary, 'pet|vet|animal|dog|cat_|kennel|groom|horse')
        GROUP BY 1 ORDER BY 2 DESC
        """
    )
    return [(str(name), int(count)) for name, count in found]


def load_cached_rows(release: str, country: RadarCountry, max_age: timedelta) -> Any:
    path = CACHE_DIR / f"{release}_{country.code}.json"
    if not path.exists():
        return None
    saved = json.loads(path.read_text(encoding="utf-8"))
    if datetime.now(UTC) - datetime.fromisoformat(saved["fetched_at"]) > max_age:
        return None
    return list(saved["rows"])


def save_cached_rows(release: str, country: RadarCountry, rows: list[dict[str, Any]]) -> None:
    CACHE_DIR.mkdir(parents=True, exist_ok=True)
    (CACHE_DIR / f"{release}_{country.code}.json").write_text(
        json.dumps({"fetched_at": now_iso(), "rows": rows}, default=str), encoding="utf-8"
    )


def manifest_path(country: RadarCountry) -> Path:
    # Italy keeps the file name it has always had.
    suffix = "" if country.code == "IT" else f"_{country.code}"
    return LICENSE_DIR / f"overture_places_release{suffix}.md"


def write_license_manifest(
    country: RadarCountry, release: str, imported_at: str, licenses: Counter[str]
) -> None:
    """Records which release was imported for the country and under which
    licenses, next to the license texts kept in docs/licenses/."""
    lines = [
        f"# Overture Maps Places: release importata ({country.name})",
        "",
        f"- Paese: {country.code}",
        f"- Release: `{release}`",
        f"- Importata il: {imported_at}",
        "- Fonte: https://docs.overturemaps.org/guides/places/",
        f"- Attribuzione mostrata nell'app: {ATTRIBUTION}",
        "",
        "## Licenze dei record importati",
        "",
        "| Licenza | Record |",
        "| --- | --- |",
        *[f"| {name} | {count} |" for name, count in licenses.most_common()],
        "",
        "Testo delle licenze: `docs/licenses/CDLA-Permissive-2.0.txt`.",
        "File generato da `scripts/radar/import_overture_places.py`: non modificarlo a mano.",
        "",
    ]
    path = manifest_path(country)
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("\n".join(lines), encoding="utf-8")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    add_allow_production(parser)
    parser.add_argument("--release", help="Overture release (default: the latest)")
    parser.add_argument("--country", default="IT", help="ISO code of the country (default IT)")
    parser.add_argument("--min-confidence", type=float, default=DEFAULT_MIN_CONFIDENCE)
    parser.add_argument(
        "--cache-hours",
        type=float,
        default=DEFAULT_CACHE_HOURS,
        help=f"reuse the downloaded country for this long (default {DEFAULT_CACHE_HOURS})",
    )
    parser.add_argument("--refresh", action="store_true", help="ignore the local cache")
    parser.add_argument(
        "--list-categories", action="store_true", help="print pet-looking categories and exit"
    )
    parser.add_argument(
        "--list-files",
        action="store_true",
        help="print the release's place files and their size (one request) and exit",
    )
    parser.add_argument(
        "--files-dir",
        type=Path,
        help="folder outside the repository for the release's whole files",
    )
    parser.add_argument(
        "--delete-files", action="store_true", help="delete the release's files once read"
    )
    parser.add_argument("--dry-run", action="store_true", help="count only, write nothing")
    parser.add_argument("--output", type=Path, help="also save the places as JSON (inspection)")
    parser.add_argument(
        "--cache-dir", type=Path, help="folder for cache and request log (default .local/radar)"
    )
    args = parser.parse_args()

    country = parse_country(args.country)
    global LOCAL_DIR, CACHE_DIR
    if args.cache_dir:
        LOCAL_DIR, CACHE_DIR = args.cache_dir, args.cache_dir / "overture"
    try:
        return _run(args, country)
    except HostStoppedError as exc:
        print(
            f"Host fermato: {exc.host} ({exc.reason}). Non va richiesto di nuovo finché una "
            "persona non decide: avvisare l'Orchestratore.",
            file=sys.stderr,
        )
        return 4


def _files_folder(args: argparse.Namespace, release: str) -> Path | None:
    """The release's files, downloaded whole if needed; None (with a message)
    when no folder was given."""
    if args.files_dir is None:
        print(
            "Serve --files-dir: la cartella (fuori dal repository) dove scaricare i file "
            "interi della release, uno alla volta.",
            file=sys.stderr,
        )
        return None
    return download_release_files(release, args.files_dir)


def _run(args: argparse.Namespace, country: RadarCountry) -> int:
    release = args.release or latest_release()
    if args.list_files:
        files = list_release_files(release)
        for item in files:
            print(f"  {item.name}: {item.size / 1e6:.0f} MB")
        total = sum(item.size for item in files)
        print(f"Overture {release}: {len(files)} file di luoghi, {total / 1e9:.1f} GB")
        return 0
    if args.list_categories:
        folder = _files_folder(args, release)
        if folder is None:
            return 2
        print(f"Overture release {release}, {country.name}: categorie simili a pet/veterinari")
        for name, count in list_categories(release, country, folder):
            print(f"  {name}: {count}")
        return 0

    rows = (
        None
        if args.refresh
        else load_cached_rows(release, country, timedelta(hours=args.cache_hours))
    )
    if rows is None:
        folder = _files_folder(args, release)
        if folder is None:
            return 2
        print(f"Overture release {release}, {country.name}: leggo i luoghi...", flush=True)
        started = time.monotonic()
        rows = fetch_rows(release, country, folder)
        save_cached_rows(release, country, rows)
        print(f"  {len(rows)} righe delle categorie pet in {time.monotonic() - started:.0f} s")
        if args.delete_files:
            shutil.rmtree(folder)
            print(f"  file della release cancellati ({folder})")
    else:
        print(f"Overture release {release}, {country.name}: {len(rows)} righe già lette")

    client = None if args.dry_run else build_client(allow_production=args.allow_production)
    excluded = load_excluded_ids(client, OVERTURE_SOURCE_NAME) if client else frozenset()
    places = overture_rows_to_places(
        rows, release=release, min_confidence=args.min_confidence, excluded_source_ids=excluded
    )
    print(f"  {len(places)} luoghi dopo soglia di confidenza, chiusi, esclusioni e doppioni")
    for place_type, count in Counter(place.place_type for place in places).most_common():
        print(f"    {place_type}: {count}")

    imported_at = now_iso()
    open_rows = [
        place_to_open_row(place, imported_at=imported_at, country=country.code) for place in places
    ]
    if args.output:
        args.output.write_text(json.dumps(open_rows, ensure_ascii=False), encoding="utf-8")
    if client is None:
        print("Dry run: nessuna scrittura.")
        return 0
    if not open_rows:
        print("Nessun luogo trovato: lascio il database com'è.", file=sys.stderr)
        return 1

    upsert_rows(client, "radar_places_open", open_rows)
    delete_rows_not_imported_at(
        client, "radar_places_open", imported_at, country=country.code, source=OVERTURE_SOURCE_NAME
    )
    save_country_coverage(
        client,
        country.code,
        {
            "overture_release": release,
            "overture_imported_at": imported_at,
            "overture_place_count": len(open_rows),
        },
    )
    licenses = Counter(str(place.license or OVERTURE_DEFAULT_LICENSE) for place in places)
    save_source(
        client,
        {
            "source": OVERTURE_SOURCE_NAME,
            "release": release,
            "license": OVERTURE_DEFAULT_LICENSE,
            "attribution": ATTRIBUTION,
            "url": "https://overturemaps.org",
            "place_count": sum_country_counts(client, "overture_place_count"),
            "imported_at": imported_at,
            **legacy_bounds_for(country),
        },
    )
    write_license_manifest(country, release, imported_at, licenses)
    print(f"Fatto: {len(open_rows)} luoghi in radar_places_open ({country.name}).")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
