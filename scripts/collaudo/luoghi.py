"""Trial of the places on the online twin: a whole country imported, then read as the app does.

    uv run --extra radar-import python -m scripts.collaudo.luoghi prova IT --files-dir /tmp/files

Before: the schema of the twin up to date (`gemello.py schema-sql`, applied by hand) and the
`COLLAUDO_*` names set. Never production: the project comes only from `config.load_gemello`, and
the import is started without `--allow-production`.

`prova` puts the country in the calendar for now, runs the same import the scheduler starts, runs
the checks, then runs the import again (nothing must be written twice). `verifica` runs only the
checks. The report has numbers and names of checks, never names of places: it goes to
`.local/collaudo/luoghi_<paese>.md`. Exit 1 when a check fails.
"""

from __future__ import annotations

import argparse
import os
import subprocess
import sys
import time
from collections import Counter
from datetime import UTC, datetime
from pathlib import Path
from typing import Any

from packages.core.application.services.list_nearby_radar_places import (
    ListNearbyRadarPlacesInput,
    ListNearbyRadarPlacesService,
)
from packages.core.application.services.request_radar_places_ingestion import (
    RequestRadarPlacesIngestionService,
)
from packages.core.domain.coverage.models import RADAR_COVERAGE_TIERS
from packages.core.domain.radar_places.models import OVERTURE_SOURCE_NAME, RadarPlace
from packages.core.domain.radar_places.person_names import is_hidden_person
from scripts.collaudo.config import ROOT, Gemello, GemelloNonSicuro, load_gemello, output_root

IMPORT_SCRIPT = ROOT / "scripts" / "radar" / "import_places.py"
PAGE = 1000
# Tables of the team: the app's own key must read nothing in them.
INTERNAL_TABLES = (
    "place_sources",
    "place_import_settings",
    "place_zones",
    "place_bubble_usage",
    "event_sources",
    "event_import_settings",
    "radar_places_open",
    "radar_places_osm",
)
SLOW_SECONDS = 20.0  # the rule of the collaudo (docs/collaudo/00_metodo.md)


class _NoSource:
    """The checks read the database only: a live search would be a mistake."""

    name = "none"

    def fetch_places(self, request_data: object) -> list[RadarPlace]:
        raise AssertionError("nessuna richiesta esterna nelle verifiche")


def programma(client: Any, country: str) -> None:
    """The country in the calendar, due now: a row of its own, reused at the next trial."""
    source = (
        client.table("place_sources")
        .select("key,name,enabled")
        .eq("kind", "overture")
        .eq("country", country)
        .limit(1)
        .execute()
        .data
    )
    if not source or not source[0]["enabled"]:
        raise SystemExit(f"nessuna fonte Overture accesa per {country} sul gemello")
    name = f"Collaudo: {source[0]['name']}"
    table = client.table("admin_ingestion_schedules")
    values = {
        "name": name,
        "engine": "geographic",
        "enabled": True,
        "interval_hours": 168,
        "payload": {"source_key": source[0]["key"], "whole": True},
        "next_run_at": datetime.now(UTC).isoformat(),
        "locked_at": None,
        "created_by": "collaudo",
    }
    found = table.select("id").eq("name", name).limit(1).execute().data
    if found:
        client.table("admin_ingestion_schedules").update(values).eq("id", found[0]["id"]).execute()
    else:
        client.table("admin_ingestion_schedules").insert(values).execute()


def importa(gemello: Gemello, files_dir: Path) -> tuple[int, float]:
    """The import as the scheduler starts it, on the twin."""
    started = time.monotonic()
    result = subprocess.run(
        [sys.executable, str(IMPORT_SCRIPT), "--files-dir", str(files_dir), "--delete-files"],
        cwd=ROOT,
        env={
            **os.environ,
            "SUPABASE_URL": gemello.supabase_url,
            "SUPABASE_SERVICE_ROLE_KEY": gemello.service_key,
        },
        check=False,
    )
    return result.returncode, time.monotonic() - started


def luoghi_importati(client: Any, country: str) -> list[dict[str, Any]]:
    rows: list[dict[str, Any]] = []
    while True:
        page = (
            client.table("radar_places_open")
            .select("id,name,place_type,latitude,longitude,imported_at")
            .eq("country", country)
            .eq("source", OVERTURE_SOURCE_NAME)
            .order("id")
            .range(len(rows), len(rows) + PAGE - 1)
            .execute()
            .data
            or []
        )
        rows.extend(page)
        if len(page) < PAGE:
            return rows


def zona_piu_densa(rows: list[dict[str, Any]]) -> tuple[float, float]:
    """The centre of the tenth of a degree with the most places: the hardest search."""
    cells = Counter((round(row["latitude"], 1), round(row["longitude"], 1)) for row in rows)
    return cells.most_common(1)[0][0]


def verifica(client: Any, anon: Any, country: str) -> tuple[list[str], list[str]]:
    """(problems, what was measured)."""
    from packages.infrastructure.persistence.supabase.supabase_place_zones import (
        SupabasePlaceZonesRepository,
    )
    from packages.infrastructure.persistence.supabase.supabase_repositories import (
        SupabaseRadarCatalogRepository,
        SupabaseRadarPlacesRepository,
    )

    problems: list[str] = []
    notes: list[str] = []
    now = datetime.now(UTC)

    def check(good: bool, problem: str) -> None:
        if not good:
            problems.append(problem)

    rows = luoghi_importati(client, country)
    if not rows:
        return ["nessun luogo importato"], notes
    notes.append(
        f"{len(rows)} luoghi: {dict(Counter(r['place_type'] for r in rows).most_common())}"
    )
    check(len({row["imported_at"] for row in rows}) == 1, "righe di importazioni diverse")
    people = sum(is_hidden_person(row["name"], row["place_type"]) for row in rows)
    check(people == 0, f"{people} nomi di sole persone nel database")

    covered = (
        client.table("radar_country_coverage").select("*").eq("country", country).execute().data
    )
    check(bool(covered), "manca la riga di copertura del paese")
    if covered:
        row = covered[0]
        notes.append(f"versione {row['overture_release']}, licenze {row['overture_licenses']}")
        check(row["overture_place_count"] == len(rows), "il conteggio della copertura è diverso")
        until = row["overture_fresh_until"]
        check(bool(until) and datetime.fromisoformat(until) > now, "il paese non è aggiornato")

    schedule = (
        client.table("admin_ingestion_schedules")
        .select("name,last_status,next_run_at,locked_at,payload")
        .eq("engine", "geographic")
        .like("name", "Collaudo:%")
        .execute()
        .data
    )
    mine = [
        item
        for item in schedule or []
        if str(item["payload"].get("source_key", "")).endswith(f"-{country.lower()}")
    ]
    check(
        bool(mine)
        and mine[0]["last_status"] == "completed"
        and mine[0]["locked_at"] is None
        and datetime.fromisoformat(mine[0]["next_run_at"]) > now,
        "la programmazione non risulta conclusa e rimandata",
    )

    service = ListNearbyRadarPlacesService(
        SupabaseRadarPlacesRepository(client),
        RequestRadarPlacesIngestionService(SupabaseRadarPlacesRepository(client), _NoSource()),
        SupabaseRadarCatalogRepository(client),
        max_search_radius_km=RADAR_COVERAGE_TIERS[-1].search_radius_km,
        freshness_ttl_hours=1,
        zones=SupabasePlaceZonesRepository(client),
    )
    latitude, longitude = zona_piu_densa(rows)
    for tier in RADAR_COVERAGE_TIERS:
        started = time.monotonic()
        answer = service.execute(
            ListNearbyRadarPlacesInput(
                latitude=latitude,
                longitude=longitude,
                radius_km=tier.search_radius_km,
                per_type_limit=400,
            )
        )
        seconds = time.monotonic() - started
        where = f"ricerca di {tier.search_radius_km:g} km nella zona più densa"
        notes.append(f"{where}: {len(answer.places)} luoghi in {seconds:.1f} s")
        check(bool(answer.places), f"{where}: nessun luogo")
        check(answer.country == country, f"{where}: paese {answer.country}")
        check(answer.coverage_level == "complete", f"{where}: copertura {answer.coverage_level}")
        check(answer.coverage_status == "fresh", f"{where}: dati {answer.coverage_status}")
        check(seconds < SLOW_SECONDS, f"{where}: troppo lenta")

    for table in INTERNAL_TABLES:
        try:
            seen = anon.table(table).select("*").limit(1).execute().data
        except Exception:  # noqa: BLE001 - refused: what we want
            continue
        check(not seen, f"la chiave pubblica dell'app legge {table}")
    try:
        opened = anon.storage.from_("place-extracts").list("", {"limit": 1})
    except Exception:  # noqa: BLE001 - refused: what we want
        opened = []
    check(not opened, "la chiave pubblica dell'app vede il bucket place-extracts")
    return problems, notes


def righe_scritte(client: Any, country: str) -> set[str]:
    """The moments the country was written: one, and the same after an import with no news."""
    return {row["imported_at"] for row in luoghi_importati(client, country)}


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(prog="luoghi", description=__doc__.splitlines()[0])
    parser.add_argument("comando", choices=("prova", "verifica"))
    parser.add_argument("paese", help="sigla del paese, per esempio IT")
    parser.add_argument("--files-dir", type=Path, help="cartella per i file, non nel repository")
    args = parser.parse_args(argv)
    country = args.paese.strip().upper()
    if args.comando == "prova" and args.files_dir is None:
        parser.error("serve --files-dir")
    try:
        gemello = load_gemello(need_service_key=True, need_api=False)
    except GemelloNonSicuro as error:
        print(f"FERMO: {error}")
        return 2
    from supabase import create_client

    client = create_client(gemello.supabase_url, gemello.service_key)
    anon = create_client(gemello.supabase_url, gemello.anon_key)

    problems: list[str] = []
    notes: list[str] = []
    if args.comando == "prova":
        programma(client, country)
        code, seconds = importa(gemello, args.files_dir)
        notes.append(f"primo import: {seconds / 60:.1f} minuti")
        if code:
            problems.append(f"il primo import è finito con codice {code}")
    found, measured = verifica(client, anon, country)
    problems += found
    notes += measured
    if args.comando == "prova" and not problems:
        before = righe_scritte(client, country)
        programma(client, country)
        code, seconds = importa(gemello, args.files_dir)
        notes.append(f"secondo import, senza novità: {seconds:.0f} s")
        if code:
            problems.append(f"il secondo import è finito con codice {code}")
        if righe_scritte(client, country) != before:
            problems.append("il secondo import ha riscritto i luoghi senza novità")

    lines = [f"# Luoghi sul gemello: {country} ({datetime.now(UTC):%Y-%m-%d %H:%M} UTC)", ""]
    lines += [f"- NO: {problem}" for problem in problems] or ["- Tutte le verifiche superate."]
    lines += ["", *[f"- {note}" for note in notes]]
    report = output_root() / f"luoghi_{country}.md"
    report.parent.mkdir(parents=True, exist_ok=True)
    report.write_text("\n".join(lines) + "\n", encoding="utf-8")
    print("\n".join(lines))
    return 1 if problems else 0


if __name__ == "__main__":
    raise SystemExit(main())
