"""Imports the places of the zones set in the admin portal from OpenStreetMap extracts.

    uv run --extra radar-import python scripts/radar/import_osm_places.py --pbf-dir /tmp/pbf

The portal («Ingestion jobs») is the only list: each enabled geographic schedule is a zone, with
its centre, its radius, how often it is refreshed and the file it is read from (`place_sources`,
«Fonti luoghi»). Never a whole country (owner, 30/12/2026): a file is read to its end, but only
the places inside the zones are written.

- Only the zones that are due are read, one download per file however many zones use it. A zone
  where no owner lives is skipped and its file is not downloaded for it.
- What is deleted is only what is inside the zone and gone from the file. Outside the zones
  nothing is touched: the countries imported before stay as they are. A file of one region never
  deletes what other files brought.
- robots.txt first, then one logged request per file (request_log.py). A 403 or 429, or a
  robots.txt that forbids, switches the source off in the portal and ends with code 4: a person
  decides.
- `--dry-run` reads and counts, writes nothing and does not book the zones. `--check-file URL`
  only tries one file, without any database.
"""

from __future__ import annotations

import argparse
import sys
import time
from collections import Counter
from datetime import UTC, datetime, timedelta
from pathlib import Path
from typing import Any
from uuid import uuid4

from common import (  # type: ignore[import-not-found]
    ROOT_DIR,
    add_allow_production,
    build_client,
    load_excluded_ids,
    now_iso,
    save_source,
)
from osm_pbf import (  # type: ignore[import-not-found]
    USER_AGENT,
    PeakMemory,
    download,
    map_elements,
    outside_repository,
    pbf_path,
    read_elements,
)
from request_log import HostStoppedError  # type: ignore[import-not-found]
from robots_gate import RobotsGate, RobotsRefusedError  # type: ignore[import-not-found]

from packages.core.domain.geo.models import Coordinates, haversine_distance_km  # noqa: E402
from packages.core.domain.radar_places.models import OSM_SOURCE_NAME, RadarPlace  # noqa: E402
from packages.core.domain.radar_places.zones import PlaceSource, PlaceZone  # noqa: E402
from packages.infrastructure.radar_places.osm_rows import (  # noqa: E402
    TABLE,
    place_to_osm_row,
    write_circle,
)

LOCAL_DIR = ROOT_DIR / ".local" / "radar"
EXIT_STOPPED = 4
# Zones booked in one run: what is left is taken by the next one.
MAX_ZONES = 100


def read_file(
    url: str, country: str, *, pbf_dir: Path, local_dir: Path, gate: RobotsGate, delete: bool
) -> dict[str, RadarPlace]:
    """Every place of the file; [delete] it afterwards where the disk is small."""
    path = pbf_path(pbf_dir, url)
    if not path.exists():
        gate.check(url)
    path = download(url, pbf_dir, local_dir=local_dir)
    try:
        started = time.monotonic()
        with PeakMemory() as memory:
            elements, _ = read_elements(path)
        print(
            f"{path.name}: letto in {time.monotonic() - started:.0f} s, "
            f"memoria massima {memory.peak_bytes / 1e6:.0f} MB"
        )
    finally:
        if delete:
            path.unlink(missing_ok=True)
    places = map_elements(elements, country)
    if not places:
        # A changed or broken file must not empty the zones.
        raise ValueError("nessun luogo nel file")
    return places


def due_zones(client: Any, *, dry_run: bool) -> list[dict[str, Any]]:
    if not dry_run:
        return list(
            client.rpc(
                "admin_claim_due_schedules", {"limit_count": MAX_ZONES, "p_engine": "geographic"}
            )
            .execute()
            .data
            or []
        )
    return list(
        client.table("admin_ingestion_schedules")
        .select("*")
        .eq("engine", "geographic")
        .eq("enabled", True)
        .lte("next_run_at", now_iso())
        .limit(MAX_ZONES)
        .execute()
        .data
        or []
    )


def next_run(schedule: dict[str, Any], now: datetime) -> str:
    """From the expected time, not from this run: a late job does not shift the calendar."""
    due = datetime.fromisoformat(schedule["next_run_at"])
    while due <= now:
        due += timedelta(hours=int(schedule["interval_hours"]))
    return due.isoformat()


def save_outcome(client: Any, schedule: dict[str, Any], status: str, **values: Any) -> None:
    now = datetime.now(UTC)
    client.table("admin_ingestion_schedules").update(
        {
            "last_run_at": now.isoformat(),
            "last_status": status,
            "last_error": None,
            "next_run_at": next_run(schedule, now),
            "locked_at": None,
            **values,
        }
    ).eq("id", schedule["id"]).execute()


def save_run(client: Any, schedule: dict[str, Any], source: PlaceSource, count: int) -> str:
    """The line of the history in «Ingestion jobs»."""
    run_id, now = str(uuid4()), now_iso()
    radius = schedule["payload"]["radius_km"]
    client.table("scrape_runs").insert(
        {
            "id": run_id,
            "job_id": run_id,
            "engine": "admin_places",
            "owner_id": f"schedule:{schedule['id']}",
            "coverage_key": f"zone:{schedule['id']}",
            "status": "completed",
            "search_radius_km": radius,
            "ingestion_radius_km": radius,
            "source_names": [source.key],
            "place_count": count,
            "requested_at": now,
            "started_at": now,
            "finished_at": now,
            "created_at": now,
            "updated_at": now,
        }
    ).execute()
    return run_id


def import_zone(
    client: Any,
    schedule: dict[str, Any],
    source: PlaceSource,
    places: dict[str, RadarPlace],
    *,
    excluded: frozenset[str],
    dry_run: bool,
) -> None:
    payload = schedule["payload"]
    centre = Coordinates(latitude=payload["latitude"], longitude=payload["longitude"])
    radius_km = float(payload["radius_km"])
    imported_at = datetime.now(UTC)
    inside = [
        place
        for place in places.values()
        if haversine_distance_km(centre, place.location) <= radius_km
        and place.source_external_id not in excluded
    ]
    counts = dict(Counter(place.place_type for place in inside).most_common())
    print(f"{schedule['name']} ({radius_km:g} km): {len(inside)} luoghi {counts}")
    if dry_run:
        return
    rows = [
        place_to_osm_row(
            place,
            imported_at=imported_at.isoformat(),
            source_key=source.key,
            country=source.country,
        )
        for place in inside
    ]
    column, value = (
        ("country", source.country) if source.whole_country else ("source_key", source.key)
    )
    gone = write_circle(
        client,
        rows,
        centre=centre,
        radius_km=radius_km,
        # The whole file, not only the zone: a place that moved out of it is not gone.
        still_there={f"{OSM_SOURCE_NAME}|{key}" for key in places if key not in excluded},
        only=lambda query: query.eq(column, value),
    )
    print(f"  {len(rows)} scritti, {gone} non esistono più")
    zone = PlaceZone(
        id=f"zone:{schedule['id']}",
        origin="zone",
        name=schedule["name"],
        latitude=centre.latitude,
        longitude=centre.longitude,
        radius_km=radius_km,
        source_key=source.key,
        place_count=len(rows),
        imported_at=imported_at,
    )
    client.table("place_zones").upsert(zone.model_dump(mode="json")).execute()
    run_id = save_run(client, schedule, source, len(rows))
    save_outcome(client, schedule, "completed", last_job_id=run_id)


def save_attribution(client: Any) -> None:
    """The date and the count behind «Fonti dati» in the app."""
    counted = client.table(TABLE).select("id", count="exact").range(0, 0).execute()
    save_source(
        client,
        {
            "source": OSM_SOURCE_NAME,
            "release": now_iso()[:10],
            "license": "ODbL-1.0",
            "attribution": "© OpenStreetMap contributors",
            "url": "https://www.openstreetmap.org/copyright",
            "place_count": int(counted.count or 0),
            "imported_at": now_iso(),
        },
    )


def import_due_zones(
    client: Any, *, pbf_dir: Path, local_dir: Path, gate: RobotsGate, delete: bool, dry_run: bool
) -> int:
    due = due_zones(client, dry_run=dry_run)
    if not due:
        print("Nessuna zona da importare adesso (pannello admin, «Ingestion jobs»).")
        return 0
    lived_in = {
        zone["id"]
        for zone in client.rpc("event_import_zones", {}).execute().data or []
        if zone["has_users"]
    }
    sources = {
        row["key"]: PlaceSource.model_validate(row)
        for row in client.table("place_sources").select("*").eq("kind", "file").execute().data or []
    }
    excluded = load_excluded_ids(client, OSM_SOURCE_NAME)

    def failed(schedule: dict[str, Any], status: str, reason: str) -> None:
        print(f"{schedule['name']}: {reason}", file=sys.stderr)
        if not dry_run:
            save_outcome(client, schedule, status, last_error=reason)

    by_source: dict[str, list[dict[str, Any]]] = {}
    failures = stopped = written = 0
    for schedule in due:
        key = str(schedule["payload"].get("source_key") or "")
        if str(schedule["id"]) not in lived_in:
            failed(schedule, "skipped", "nessun utente nella zona: non importata")
        elif key not in sources or not sources[key].enabled:
            failures += 1
            failed(schedule, "failed", "la fonte della zona manca o è spenta («Fonti luoghi»)")
        else:
            by_source.setdefault(key, []).append(schedule)

    for key, schedules in by_source.items():
        source = sources[key]
        outcome: dict[str, Any] = {"last_status": "completed", "last_error": None}
        reason = ""
        try:
            places = read_file(
                source.url,
                source.country or "",
                pbf_dir=pbf_dir,
                local_dir=local_dir,
                gate=gate,
                delete=delete,
            )
        except (HostStoppedError, RobotsRefusedError) as exc:
            stopped += 1
            reason = f"fonte fermata: {exc}"[:300]
            outcome = {"last_status": "stopped", "last_error": reason, "enabled": False}
        except Exception as exc:  # noqa: BLE001 - one bad file must not stop the others
            failures += 1
            reason = f"file non leggibile ({type(exc).__name__})"
            outcome = {"last_status": "failed", "last_error": reason}
            print(f"{key}: {exc}", file=sys.stderr)
        if not dry_run:
            client.table("place_sources").update({"last_run_at": now_iso(), **outcome}).eq(
                "key", key
            ).execute()
        for schedule in schedules:
            if reason:
                failed(schedule, "failed", reason)
                continue
            try:
                import_zone(client, schedule, source, places, excluded=excluded, dry_run=dry_run)
                written += 1
            except Exception as exc:  # noqa: BLE001 - nor one zone the others
                failures += 1
                print(f"{schedule['name']}: {exc}", file=sys.stderr)
                failed(schedule, "failed", f"zona non importata ({type(exc).__name__})")

    if dry_run:
        print("--dry-run: nessuna scrittura.")
    elif written:
        save_attribution(client)
    return EXIT_STOPPED if stopped else int(failures > 0)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument(
        "--pbf-dir", type=Path, required=True, help="folder for the files (outside the repository)"
    )
    parser.add_argument(
        "--cache-dir", type=Path, help="folder for the request log and pauses (.local/radar)"
    )
    parser.add_argument("--delete-pbf", action="store_true", help="delete each file once read")
    parser.add_argument("--check-file", help="only read and count this file, without a database")
    parser.add_argument("--dry-run", action="store_true", help="read and count, write nothing")
    add_allow_production(parser)
    args = parser.parse_args()
    if not outside_repository(args.pbf_dir):
        parser.error("--pbf-dir deve stare fuori dal repository")
    local_dir = args.cache_dir or LOCAL_DIR
    gate = RobotsGate(local_dir, USER_AGENT)

    if args.check_file:
        try:
            places = read_file(
                args.check_file,
                "",
                pbf_dir=args.pbf_dir,
                local_dir=local_dir,
                gate=gate,
                delete=args.delete_pbf,
            )
        except (HostStoppedError, RobotsRefusedError) as exc:
            print(f"Fermato: {exc}. Avvisare l'Orchestratore.", file=sys.stderr)
            return EXIT_STOPPED
        print(f"{len(places)} luoghi {dict(Counter(p.place_type for p in places.values()))}")
        return 0

    client = build_client(allow_production=args.allow_production)
    return import_due_zones(
        client,
        pbf_dir=args.pbf_dir,
        local_dir=local_dir,
        gate=gate,
        delete=args.delete_pbf,
        dry_run=args.dry_run,
    )


if __name__ == "__main__":
    raise SystemExit(main())
