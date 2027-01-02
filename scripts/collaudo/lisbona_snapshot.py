"""One Lisbon bubble through the app's authenticated HTTP routes on the twin."""

from __future__ import annotations

import json
import os
import secrets
from datetime import UTC, datetime
from pathlib import Path
from time import perf_counter

from scripts.collaudo.config import GemelloNonSicuro, load_gemello

RELEASE = "2026-12-16.0"
SOURCE_KEY = "collaudo-lisbona-overture"
COUNTRY = "PT"
# The app rounds the bubble centre to this grid. Use the grid point for an exact 5 km test.
POINT = {"latitude": 38.72, "longitude": -9.14}
RADIUS_KM = 5


class TrialFailure(RuntimeError):
    """Sanitized evidence from the trial."""


def require(condition: bool, message: str) -> None:
    if not condition:
        raise TrialFailure(message)


def run() -> None:
    twin = load_gemello(
        {**os.environ, "COLLAUDO_ENV_FILE": "/dev/null"}, need_service_key=True, need_api=False
    )
    os.environ.update(
        ENVIRONMENT="development",
        AUTH_BACKEND="supabase",
        PERSISTENCE_BACKEND="supabase",
        SUPABASE_URL=twin.supabase_url,
        SUPABASE_ANON_KEY=twin.anon_key,
        SUPABASE_SERVICE_ROLE_KEY=twin.service_key,
        RADAR_LIVE_SEARCH_ENABLED="false",
        OVERPASS_BASE_URL="",
        OVERPASS_FALLBACK_URLS="[]",
    )

    from fastapi.testclient import TestClient

    from apps.api.main import app
    from packages.core.application.services.list_nearby_radar_places import bounding_box
    from packages.core.domain.geo.models import Coordinates
    from packages.infrastructure.persistence.supabase.client import (
        build_supabase_client,
        build_supabase_public_client,
    )
    from packages.infrastructure.radar_places.overture_snapshot import (
        OBJECT_PREFIX,
        read_country_snapshot,
        rows_within,
    )
    from packages.shared.config.settings import get_settings

    db = build_supabase_client(get_settings())
    public = build_supabase_public_client(get_settings())
    centre = Coordinates(**POINT)
    box = bounding_box(centre, RADIUS_KM)
    tables = ("radar_places_open", "radar_places_osm", "radar_country_coverage")

    def national_counts() -> list[int | None]:
        return [
            db.table(table)
            .select("*", count="exact", head=True)
            .eq("country", COUNTRY)
            .execute()
            .count
            for table in tables
        ]

    def zones() -> list[dict]:
        return (
            db.rpc(
                "place_zones_at", {"p_latitude": centre.latitude, "p_longitude": centre.longitude}
            )
            .execute()
            .data
        )

    def request_json(response):
        require(response.status_code == 200, f"HTTP {response.status_code} su {response.url.path}")
        return response.json()

    print(f"Overture {RELEASE}; origine sintetica {POINT}; raggio {RADIUS_KM} km")
    counts = national_counts()
    print(f"A freddo, PT (open, OSM, copertura nazionale): {counts}")
    require(counts == [0, 0, 0] and not zones(), "Il Portogallo o il punto risultano già coperti.")
    for table in ("radar_places_open", "radar_places_osm", "radar_places_cache"):
        area_count = (
            db.table(table)
            .select("*", count="exact", head=True)
            .gte("latitude", box.min_latitude)
            .lte("latitude", box.max_latitude)
            .gte("longitude", box.min_longitude)
            .lte("longitude", box.max_longitude)
            .execute()
            .count
        )
        print(f"A freddo, riquadro {table}: {area_count}")
        require(area_count == 0, f"Riquadro non vuoto: {table}")
    initial = db.table("place_import_settings").select("*").eq("id", True).single().execute().data
    require(not initial["bubble_enabled"], "La bolla del gemello risulta già accesa.")
    sources = db.table("place_sources").select("key").eq("kind", "live").eq("enabled", True)
    require(not sources.execute().data, "Esiste già una fonte live attiva.")
    require(
        not db.table("place_sources").select("key").eq("key", SOURCE_KEY).execute().data,
        "La fonte dedicata esiste già.",
    )
    require(initial["min_confidence"] is not None, "Confidenza minima Overture non configurata.")

    source_created = False
    was_enabled = False
    owner_id = None
    try:
        db.table("place_sources").insert(
            {
                "key": SOURCE_KEY,
                "name": f"Overture Places {RELEASE} — snapshot collaudo Lisbona",
                "kind": "live",
                "country": COUNTRY,
                "url": f"{twin.supabase_url}{OBJECT_PREFIX}{RELEASE}/{COUNTRY}.json.gz",
                "license": "CDLA-Permissive-2.0 / Apache-2.0",
                "terms_url": "https://docs.overturemaps.org/attribution/",
                "terms_status": "allowed",
                "checked_on": datetime.now(UTC).date().isoformat(),
                "notes": "Snapshot già nel bucket privato. Una sola area di collaudo a Lisbona.",
                "enabled": True,
            }
        ).execute()
        source_created = True
        db.table("place_import_settings").update(
            {
                "bubble_enabled": True,
                "bubble_radii_km": [RADIUS_KM],
                "bubble_valid_days": 1,
                "bubble_wait_hours": 1,
            }
        ).eq("id", True).execute()
        was_enabled = True

        email = f"lisbona-{secrets.token_hex(8)}@example.com"
        password = secrets.token_urlsafe(24)
        owner = db.auth.admin.create_user(
            {"email": email, "password": password, "email_confirm": True}
        )
        require(owner.user is not None, "Creazione utente sintetico fallita.")
        owner_id = owner.user.id
        search = {**POINT, "radius_km": RADIUS_KM}
        with TestClient(app, raise_server_exceptions=False) as api:
            require(
                api.post("/local-services/coverage/open", json=POINT).status_code == 401,
                "La bolla deve richiedere autenticazione.",
            )

            def cycle() -> tuple[dict, dict, list[float]]:
                started = perf_counter()
                session = public.auth.sign_in_with_password({"email": email, "password": password})
                require(session.session is not None, "Login sintetico senza sessione.")
                headers = {"Authorization": f"Bearer {session.session.access_token}"}
                trigger = perf_counter()
                opened = request_json(
                    api.post(
                        "/local-services/coverage/open",
                        json=POINT,
                        headers=headers,
                    )
                )
                persisted = perf_counter()
                places = request_json(
                    api.post(
                        "/local-services/places/search",
                        json=search,
                        headers=headers,
                    )
                )
                visible = perf_counter()
                return opened, places, [trigger - started, persisted - started, visible - started]

            opened, cold, times = cycle()
            print(f"A freddo: {json.dumps(opened)}")
            print(f"Secondi dal login a trigger / risposta bolla / risultati API: {times}")
            require(
                opened["status"] == "imported"
                and opened["radius_km"] == RADIUS_KM
                and opened["place_count"] > 0
                and not opened["more"],
                "Il trigger non ha completato la bolla di 5 km.",
            )
            after_cold = national_counts()
            require(
                after_cold == [opened["place_count"], 0, 0],
                f"Persistenza o copertura nazionale inattesa: {after_cold}",
            )
            recorded = zones()
            require(
                len(recorded) == 1
                and recorded[0]["radius_km"] == RADIUS_KM
                and recorded[0]["source_key"] == SOURCE_KEY,
                "Zona persistita inattesa.",
            )
            require(
                bool(cold["places"]) and cold["context"]["coverage_level"] == "complete",
                "La rotta dell'app non mostra i luoghi o la copertura locale attesa.",
            )
            first = cold["places"][0]
            print(
                f"Primo luogo nell'API: tipo {first['place_type']}, "
                f"distanza {first['distance_km']} km. Visibili: {len(cold['places'])}"
            )

            reopened, warm, warm_times = cycle()
            print(f"A caldo: {json.dumps(reopened)}")
            print(
                f"Secondi a caldo da login a trigger / risposta bolla / risultati API: {warm_times}"
            )
            require(reopened["status"] == "covered", "La riapertura ha ignorato la zona in cache.")
            require(
                national_counts() == after_cold and zones() == recorded,
                "La riapertura ha modificato conteggi o zona.",
            )
            require(
                [p["id"] for p in warm["places"]] == [p["id"] for p in cold["places"]],
                "I risultati a caldo differiscono.",
            )
        local_rows = rows_within(read_country_snapshot(db, RELEASE, COUNTRY), centre, RADIUS_KM)
        print(
            f"Righe snapshot nel raggio: {len(local_rows)}. Persistite: {after_cold[0]}. "
            f"Visibili a freddo/caldo: {len(cold['places'])}/{len(warm['places'])}."
        )
        print("Copertura nazionale PT: 0. Esito bolla: importata a freddo, coperta a caldo.")
    finally:
        try:
            if was_enabled:
                settings = {key: value for key, value in initial.items() if key != "id"}
                db.table("place_import_settings").update(settings).eq("id", True).execute()
        finally:
            try:
                if source_created:
                    db.table("place_sources").update({"enabled": False}).eq(
                        "key", SOURCE_KEY
                    ).execute()
            finally:
                if owner_id is not None:
                    db.table("place_bubble_usage").delete().eq("owner_id", owner_id).execute()
                    db.auth.admin.delete_user(owner_id)
        print("Impostazioni ripristinate, fonte di prova disattivata, account sintetico rimosso.")


def main() -> int:
    import contextlib
    from io import StringIO

    report = StringIO()
    result = "PASS"
    with contextlib.redirect_stdout(report):
        print(f"SHA: {os.getenv('GITHUB_SHA', 'locale')}")
        try:
            run()
        except GemelloNonSicuro as error:
            result = "BLOCKED"
            print(error)
        except TrialFailure as error:
            result = "FAIL"
            print(error)
        except Exception as error:
            result = "FAIL"
            print(f"Errore tecnico del collaudo: {type(error).__name__}.")
        print(f"Esito chunk 02 (rotte HTTP): {result}")
    print(report.getvalue(), end="")
    if summary := os.getenv("GITHUB_STEP_SUMMARY"):
        with Path(summary).open("a", encoding="utf-8") as output:
            output.write(f"### Chunk 02 Lisbona — {result}\n\n```text\n{report.getvalue()}```\n")
    return 0 if result == "PASS" else 1


if __name__ == "__main__":
    raise SystemExit(main())
