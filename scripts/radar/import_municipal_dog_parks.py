"""Imports dog parks published as open data by Italian municipalities.

    uv run --system-certs --with truststore python scripts/radar/import_municipal_dog_parks.py

Covers only the datasets whose license was verified (CC BY 4.0) and that may be
read by program: today Torino (Bologna and Milano are out, see
packages/infrastructure/radar_places/municipal_mapping.py).
Rows go to `radar_places_open` under one source per municipality, next to
the Overture rows and apart from OpenStreetMap.

Requests follow CLAUDE.md like the other radar imports: one at a time, 30 s
plus a random wait up to 15 s per host and 5 s between any two, each one in
`.local/radar/requests.log`; a 403 or 429 stops that host for good (exit 4).
"""

from __future__ import annotations

import argparse
import csv
import io
import json
import sys
import time
from pathlib import Path
from typing import Any
from urllib.error import HTTPError, URLError
from urllib.parse import urlparse
from urllib.request import Request, urlopen

from common import (  # type: ignore[import-not-found]
    ROOT_DIR,
    add_allow_production,
    build_client,
    delete_rows_not_imported_at,
    load_excluded_ids,
    now_iso,
    save_source,
    upsert_rows,
)
from request_log import (  # type: ignore[import-not-found]  # noqa: E402
    LOG_NAME,
    STOP_STATUSES,
    HostStoppedError,
    HostTurns,
    log_request,
)
from robots_gate import (  # type: ignore[import-not-found]  # noqa: E402
    RobotsGate,
    RobotsRefusedError,
)

from packages.infrastructure.radar_places.municipal_mapping import (  # noqa: E402
    MUNICIPAL_DATASETS,
    MunicipalDataset,
    municipal_records_to_places,
)
from packages.infrastructure.radar_places.overture_mapping import (  # noqa: E402
    place_to_open_row,
)

USER_AGENT = "QuokkaImport/1.0 (+https://quokkapet.net; import periodico)"
LOCAL_DIR = ROOT_DIR / ".local" / "radar"


def download(
    dataset: MunicipalDataset, local_dir: Path = LOCAL_DIR, gate: RobotsGate | None = None
) -> list[dict[str, Any]]:
    """One logged request for the dataset's file, after the host's robots.txt
    (read once per run, see robots_gate.py) and the pauses."""
    url = dataset.download_url
    host = (urlparse(url).hostname or "").lower()
    (gate or RobotsGate(local_dir, USER_AGENT)).check(url)
    turns = HostTurns(local_dir)
    if reason := turns.stopped_reason(host):
        raise HostStoppedError(host, reason)
    time.sleep(turns.reserve(host))
    started = now_iso()
    outcome: object = "errore"
    try:
        request = Request(url, headers={"User-Agent": USER_AGENT})
        with urlopen(request, timeout=60) as response:
            outcome = response.status
            raw = response.read().decode("utf-8", errors="replace")
    except HTTPError as exc:
        outcome = exc.code
        raise
    except (URLError, TimeoutError, OSError) as exc:
        outcome = f"errore {type(exc).__name__}"
        raise
    finally:
        turns.record(host)
        log_request(
            local_dir / LOG_NAME, user_agent=USER_AGENT, url=url, outcome=outcome, started=started
        )
        if isinstance(outcome, int) and outcome in STOP_STATUSES:
            turns.stop(host, f"HTTP {outcome}")
            raise HostStoppedError(host, f"HTTP {outcome}")
    if dataset.file_format == "csv":
        return list(csv.DictReader(io.StringIO(raw)))
    parsed = json.loads(raw)
    items = parsed.get("features", []) if dataset.file_format == "geojson" else parsed
    return [item for item in items if isinstance(item, dict)]


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    add_allow_production(parser)
    parser.add_argument("--dry-run", action="store_true", help="count only, write nothing")
    parser.add_argument(
        "--cache-dir", type=Path, help="folder for the request log and pauses (.local/radar)"
    )
    args = parser.parse_args()
    try:
        return _run(args)
    except HostStoppedError as exc:
        print(
            f"Host fermato: {exc.host} ({exc.reason}). Non va richiesto di nuovo finché una "
            "persona non decide: avvisare l'Orchestratore.",
            file=sys.stderr,
        )
        return 4
    except RobotsRefusedError as exc:
        print(
            f"Lettura vietata: {exc}. L'host va tolto dai dataset letti da programma: "
            "avvisare l'Orchestratore.",
            file=sys.stderr,
        )
        return 4


def _run(args: argparse.Namespace) -> int:
    local_dir = args.cache_dir or LOCAL_DIR
    client = None if args.dry_run else build_client(allow_production=args.allow_production)
    imported_at = now_iso()
    gate = RobotsGate(local_dir, USER_AGENT)
    for dataset in MUNICIPAL_DATASETS:
        records = download(dataset, local_dir, gate)
        excluded = load_excluded_ids(client, dataset.source) if client else frozenset()
        places = [
            place
            for place in municipal_records_to_places(dataset, records, release=imported_at[:10])
            if place.source_external_id not in excluded
        ]
        print(f"{dataset.city}: {len(records)} righe, {len(places)} aree cani")
        if client is None or not places:
            continue
        rows = [place_to_open_row(place, imported_at=imported_at, country="IT") for place in places]
        upsert_rows(client, "radar_places_open", rows)
        # Parks the municipality no longer lists go away with this run.
        delete_rows_not_imported_at(
            client, "radar_places_open", imported_at, country="IT", source=dataset.source
        )
        save_source(
            client,
            {
                "source": dataset.source,
                "release": imported_at[:10],
                "license": dataset.license,
                "attribution": dataset.attribution,
                "url": dataset.dataset_url,
                "place_count": len(rows),
                "imported_at": imported_at,
            },
        )
    if client is None:
        print("Dry run: nessuna scrittura.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
