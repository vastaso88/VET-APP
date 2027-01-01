"""Imports the places of the countries and zones set in the admin portal, from Overture
Maps and from OpenStreetMap files.

    uv run --extra radar-import python scripts/radar/import_places.py --files-dir /tmp/files

The portal («Ingestion jobs») is the only list. Each enabled geographic schedule has its own day,
hour and frequency, and is either a whole file (a country, or a region with its own file) or a
zone with its centre and radius. The files are in «Fonti luoghi» (`place_sources`).

- Overture publishes one release for the whole planet: it is read once, for every country of the
  library, and kept by country (overture_store.py). Each country is then written on its own day;
  when its release has not changed there is nothing to write.
- One schedule at a time, the oldest first, one download per file in a run. A run that is cut
  short loses only the one it was at: the others are taken by the next run.
- A zone where no owner lives is skipped; a country is refreshed anyway.
- What is deleted is only what this file had and has no more (inside the zone, for a zone).
- robots.txt first, then one logged request per file (request_log.py). A 403 or 429, or a
  robots.txt that forbids, switches the source off in the portal and ends with code 4: a person
  decides.
- `--dry-run` reads and counts, writes nothing and books nothing. `--check-file URL`
  only tries one OpenStreetMap file, without any database.
"""

from __future__ import annotations

import argparse
import sys
import time
from collections import Counter
from collections.abc import Iterable, Iterator
from datetime import UTC, datetime, timedelta
from pathlib import Path
from typing import Any
from urllib.parse import urlsplit
from uuid import uuid4

from common import (  # type: ignore[import-not-found]
    ROOT_DIR,
    add_allow_production,
    build_client,
    delete_rows_not_imported_at,
    load_excluded_ids,
    now_iso,
    save_country_coverage,
    save_source,
    sum_country_counts,
    upsert_rows,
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
from overture_release import latest_release, read_release  # type: ignore[import-not-found]
from overture_store import ReleaseStore  # type: ignore[import-not-found]
from request_log import HostStoppedError  # type: ignore[import-not-found]
from robots_gate import RobotsGate, RobotsRefusedError  # type: ignore[import-not-found]

from packages.core.domain.geo.models import Coordinates, haversine_distance_km  # noqa: E402
from packages.core.domain.radar_places.models import (  # noqa: E402
    OSM_SOURCE_NAME,
    OVERTURE_SOURCE_NAME,
    RadarPlace,
)
from packages.core.domain.radar_places.zones import (  # noqa: E402
    PlaceImportSettings,
    PlaceSource,
    PlaceZone,
)
from packages.infrastructure.radar_places.osm_rows import (  # noqa: E402
    TABLE,
    known_to,
    place_to_osm_row,
    write_circle,
    write_file,
)
from packages.infrastructure.radar_places.overture_mapping import (  # noqa: E402
    OVERTURE_DEFAULT_LICENSE,
    overture_rows_to_places,
    place_to_open_row,
)

LOCAL_DIR = ROOT_DIR / ".local" / "radar"
EXIT_STOPPED = 4
# Schedules a trial looks at.
MAX_TRIAL = 100


def read_file(
    url: str, country: str, *, files_dir: Path, local_dir: Path, gate: RobotsGate, delete: bool
) -> dict[str, RadarPlace]:
    """Every place of the file; [delete] it afterwards where the disk is small."""
    path = pbf_path(files_dir, url)
    if not path.exists():
        gate.check(url)
    path = download(url, files_dir, local_dir=local_dir)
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


def due_schedules(client: Any, *, dry_run: bool) -> Iterator[dict[str, Any]]:
    """What is due: booked one at a time, or only looked at in a trial."""
    if dry_run:
        rows = (
            client.table("admin_ingestion_schedules")
            .select("*")
            .eq("engine", "geographic")
            .eq("enabled", True)
            .lte("next_run_at", now_iso())
            .order("next_run_at")
            .limit(MAX_TRIAL)
            .execute()
            .data
        )
        yield from (row for row in rows or [] if row["payload"].get("source_key"))
        return
    while True:
        booked = client.rpc(
            "admin_claim_due_schedules", {"limit_count": 1, "p_engine": "geographic"}
        ).execute()
        if not booked.data:
            return
        yield booked.data[0]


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


def save_run(client: Any, schedule: dict[str, Any], source: PlaceSource, count: int) -> str | None:
    """The line of the history in «Ingestion jobs». No script of the repository creates its table
    (production has it, a new project does not): the places are already in, so it is not needed."""
    run_id, now = str(uuid4()), now_iso()
    radius = schedule["payload"].get("radius_km")
    try:
        client.table("scrape_runs").insert(
            {
                "id": run_id,
                "job_id": run_id,
                "engine": "admin_places",
                "owner_id": f"schedule:{schedule['id']}",
                "coverage_key": f"{'zone' if radius else 'file'}:{schedule['id']}",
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
    except Exception as exc:  # noqa: BLE001
        print(f"storico non scritto ({type(exc).__name__})", file=sys.stderr)
        return None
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
    gone = write_circle(
        client,
        rows,
        centre=centre,
        radius_km=radius_km,
        # The whole file, not only the zone: a place that moved out of it is not gone.
        still_there={f"{OSM_SOURCE_NAME}|{key}" for key in places if key not in excluded},
        only=known_to(source),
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


def import_file(
    client: Any,
    schedule: dict[str, Any],
    source: PlaceSource,
    places: dict[str, RadarPlace],
    *,
    excluded: frozenset[str],
    dry_run: bool,
) -> None:
    kept = [place for key, place in places.items() if key not in excluded]
    counts = dict(Counter(place.place_type for place in kept).most_common())
    print(f"{schedule['name']}: {len(kept)} luoghi {counts}")
    if dry_run:
        return
    imported_at = now_iso()
    rows = [
        place_to_osm_row(
            place, imported_at=imported_at, source_key=source.key, country=source.country
        )
        for place in kept
    ]
    write_file(client, rows, imported_at=imported_at, source=source)
    if source.whole_country and source.country:
        after = datetime.fromisoformat(next_run(schedule, datetime.now(UTC)))
        save_country_coverage(
            client,
            source.country,
            {
                "osm_complete_at": imported_at,
                "osm_release": imported_at[:10],
                "osm_place_count": len(rows),
                # One missed round is forgiven: the runner of GitHub is often late.
                "osm_fresh_until": (
                    after + timedelta(hours=int(schedule["interval_hours"]))
                ).isoformat(),
            },
        )
    run_id = save_run(client, schedule, source, len(rows))
    save_outcome(client, schedule, "completed", last_job_id=run_id)


class OvertureImport:
    """The countries whose source is Overture, in one run."""

    def __init__(
        self,
        client: Any,
        sources: Iterable[PlaceSource],
        *,
        files_dir: Path,
        local_dir: Path,
        gate: RobotsGate,
        dry_run: bool,
    ) -> None:
        self._client = client
        self._sources = [source for source in sources if source.kind == "overture"]
        self._files_dir, self._local_dir, self._gate = files_dir, local_dir, gate
        self._dry_run = dry_run
        self._store = ReleaseStore(client)
        self._releases: dict[str, str] = {}
        self._read: dict[str, dict[str, list[dict[str, Any]]]] = {}
        self._excluded = load_excluded_ids(client, OVERTURE_SOURCE_NAME)
        rows = client.table("place_import_settings").select("*").limit(1).execute().data or [{}]
        self._min_confidence = PlaceImportSettings.model_validate(rows[0]).min_confidence

    def latest(self, source: PlaceSource) -> str:
        if source.url not in self._releases:
            self._releases[source.url] = latest_release(
                source.url, local_dir=self._local_dir, gate=self._gate
            )
        return self._releases[source.url]

    def _rows(self, source: PlaceSource, release: str) -> list[dict[str, Any]]:
        country = source.country or ""
        if country in self._store.countries(release):
            return self._store.load(release, country)
        if release not in self._read:
            # Every country of the library, also the ones switched off: read once for all.
            wanted = {
                item.country for item in self._sources if item.url == source.url and item.country
            }
            self._read[release] = read_release(
                source.url, release, wanted, files_dir=self._files_dir, local_dir=self._local_dir
            )
            if not self._dry_run:
                self._store.save(release, self._read[release])
        return self._read[release][country]

    def run(self, schedule: dict[str, Any], source: PlaceSource) -> None:
        client, country = self._client, source.country or ""
        if self._min_confidence is None:
            raise ValueError("manca l'affidabilità minima («Fonti luoghi»)")
        release = self.latest(source)
        now = datetime.now(UTC)
        fresh = datetime.fromisoformat(next_run(schedule, now)) + timedelta(
            # One missed round is forgiven: the runner of GitHub is often late.
            hours=int(schedule["interval_hours"])
        )
        saved = (
            client.table("radar_country_coverage").select("*").eq("country", country).execute().data
        )
        rule = {"release": release, "min_confidence": self._min_confidence}
        if saved and (saved[0].get("overture_rule") or {}) == rule:
            print(f"{schedule['name']}: già alla versione {release}")
            if not self._dry_run:
                save_country_coverage(client, country, {"overture_fresh_until": fresh.isoformat()})
                save_outcome(client, schedule, "completed")
            return
        places = overture_rows_to_places(
            self._rows(source, release),
            release=release,
            min_confidence=self._min_confidence,
            excluded_source_ids=self._excluded,
        )
        counts = dict(Counter(place.place_type for place in places).most_common())
        print(f"{schedule['name']} ({release}): {len(places)} luoghi {counts}")
        if not places:
            raise ValueError("nessun luogo nella versione")
        if self._dry_run:
            return
        imported_at = now.isoformat()
        upsert_rows(
            client,
            "radar_places_open",
            [
                place_to_open_row(place, imported_at=imported_at, country=country)
                for place in places
            ],
        )
        delete_rows_not_imported_at(
            client, "radar_places_open", imported_at, country=country, source=OVERTURE_SOURCE_NAME
        )
        licenses = Counter(str(place.license or OVERTURE_DEFAULT_LICENSE) for place in places)
        save_country_coverage(
            client,
            country,
            {
                "overture_release": release,
                "overture_imported_at": imported_at,
                "overture_place_count": len(places),
                "overture_fresh_until": fresh.isoformat(),
                "overture_licenses": dict(licenses),
                "overture_rule": rule,
            },
        )
        save_source(
            client,
            {
                "source": OVERTURE_SOURCE_NAME,
                "release": release,
                "license": OVERTURE_DEFAULT_LICENSE,
                "attribution": "© Overture Maps Foundation — Places",
                "url": "https://overturemaps.org",
                "place_count": sum_country_counts(client, "overture_place_count"),
                "imported_at": imported_at,
            },
        )
        save_outcome(
            client,
            schedule,
            "completed",
            last_job_id=save_run(client, schedule, source, len(places)),
        )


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


def import_due(
    client: Any, *, files_dir: Path, local_dir: Path, gate: RobotsGate, delete: bool, dry_run: bool
) -> int:
    lived_in = {
        zone["id"]
        for zone in client.rpc("event_import_zones", {}).execute().data or []
        if zone["has_users"]
    }
    sources = {
        row["key"]: PlaceSource.model_validate(row)
        for row in client.table("place_sources")
        .select("*")
        .in_("kind", ["file", "overture"])
        .execute()
        .data
        or []
    }
    excluded = load_excluded_ids(client, OSM_SOURCE_NAME)
    failures = stopped = done = 0
    # A file read in this run, or why it could not be: never asked twice.
    files: dict[str, dict[str, RadarPlace] | str] = {}

    def refuse(schedule: dict[str, Any], status: str, reason: str) -> None:
        print(f"{schedule['name']}: {reason}", file=sys.stderr)
        if not dry_run:
            save_outcome(client, schedule, status, last_error=reason)

    overture = (
        OvertureImport(
            client,
            sources.values(),
            files_dir=files_dir,
            local_dir=local_dir,
            gate=gate,
            dry_run=dry_run,
        )
        if any(source.kind == "overture" for source in sources.values())
        else None
    )

    def switch_off(url: str, reason: str) -> None:
        """Every source of the site that said no."""
        host = urlsplit(url).hostname
        for source in sources.values():
            if urlsplit(source.url).hostname == host and source.enabled:
                source.enabled = False
                if not dry_run:
                    client.table("place_sources").update(
                        {
                            "last_run_at": now_iso(),
                            "last_status": "stopped",
                            "last_error": reason,
                            "enabled": False,
                        }
                    ).eq("key", source.key).execute()

    def places_of(source: PlaceSource) -> dict[str, RadarPlace] | str:
        nonlocal stopped
        answer: dict[str, RadarPlace] | str
        outcome: dict[str, Any] = {"last_status": "completed", "last_error": None}
        try:
            answer = read_file(
                source.url,
                source.country or "",
                files_dir=files_dir,
                local_dir=local_dir,
                gate=gate,
                delete=delete,
            )
        except (HostStoppedError, RobotsRefusedError) as exc:
            stopped += 1
            answer = f"fonte fermata: {exc}"[:300]
            switch_off(source.url, answer)
            return answer
        except Exception as exc:  # noqa: BLE001 - one bad file must not stop the others
            answer = f"file non leggibile ({type(exc).__name__})"
            outcome = {"last_status": "failed", "last_error": answer}
            print(f"{source.key}: {exc}", file=sys.stderr)
        if not dry_run:
            client.table("place_sources").update({"last_run_at": now_iso(), **outcome}).eq(
                "key", source.key
            ).execute()
        return answer

    for schedule in due_schedules(client, dry_run=dry_run):
        source = sources.get(str(schedule["payload"]["source_key"]))
        whole = bool(schedule["payload"].get("whole"))
        if not whole and str(schedule["id"]) not in lived_in:
            refuse(schedule, "skipped", "nessun utente nella zona: non importata")
            continue
        if source is None or not source.enabled:
            failures += 1
            refuse(schedule, "failed", "la fonte manca o è spenta («Fonti luoghi»)")
            continue
        if source.kind == "overture" and overture is not None:
            if not whole:
                failures += 1
                refuse(schedule, "failed", "Overture si importa per paese, non per zona")
                continue
            state: dict[str, Any] = {"last_status": "completed", "last_error": None}
            try:
                overture.run(schedule, source)
                done += 1
            except (HostStoppedError, RobotsRefusedError) as exc:
                stopped += 1
                reason = f"fonte fermata: {exc}"[:300]
                switch_off(source.url, reason)
                refuse(schedule, "failed", reason)
                continue
            except Exception as exc:  # noqa: BLE001 - one country must not stop the others
                failures += 1
                print(f"{source.key}: {exc}", file=sys.stderr)
                reason = f"non importato ({type(exc).__name__})"
                state = {"last_status": "failed", "last_error": reason}
                refuse(schedule, "failed", reason)
            if not dry_run:
                client.table("place_sources").update({"last_run_at": now_iso(), **state}).eq(
                    "key", source.key
                ).execute()
            continue
        if source.key not in files:
            files[source.key] = places_of(source)
        places = files[source.key]
        if isinstance(places, str):
            failures += 1
            refuse(schedule, "failed", places)
            continue
        write = import_file if whole else import_zone
        try:
            write(client, schedule, source, places, excluded=excluded, dry_run=dry_run)
            done += 1
        except Exception as exc:  # noqa: BLE001 - nor one schedule the others
            failures += 1
            print(f"{schedule['name']}: {exc}", file=sys.stderr)
            refuse(schedule, "failed", f"non importato ({type(exc).__name__})")

    if dry_run:
        print("--dry-run: nessuna scrittura.")
    elif done:
        save_attribution(client)
    if not (done or failures):
        print("Niente da importare adesso (pannello admin, «Ingestion jobs»).")
    return EXIT_STOPPED if stopped else int(failures > 0)


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument(
        "--files-dir",
        type=Path,
        required=True,
        help="folder for the files, not in the repository",
    )
    parser.add_argument(
        "--cache-dir", type=Path, help="folder for the request log and pauses (.local/radar)"
    )
    parser.add_argument("--delete-files", action="store_true", help="delete each file once read")
    parser.add_argument("--check-file", help="only read and count this file, without a database")
    parser.add_argument("--dry-run", action="store_true", help="read and count, write nothing")
    add_allow_production(parser)
    args = parser.parse_args()
    if not outside_repository(args.files_dir):
        parser.error("--files-dir deve stare fuori dal repository")
    local_dir = args.cache_dir or LOCAL_DIR
    gate = RobotsGate(local_dir, USER_AGENT)

    if args.check_file:
        try:
            places = read_file(
                args.check_file,
                "",
                files_dir=args.files_dir,
                local_dir=local_dir,
                gate=gate,
                delete=args.delete_files,
            )
        except (HostStoppedError, RobotsRefusedError) as exc:
            print(f"Fermato: {exc}. Avvisare l'Orchestratore.", file=sys.stderr)
            return EXIT_STOPPED
        print(f"{len(places)} luoghi {dict(Counter(p.place_type for p in places.values()))}")
        return 0

    client = build_client(allow_production=args.allow_production)
    return import_due(
        client,
        files_dir=args.files_dir,
        local_dir=local_dir,
        gate=gate,
        delete=args.delete_files,
        dry_run=args.dry_run,
    )


if __name__ == "__main__":
    raise SystemExit(main())
