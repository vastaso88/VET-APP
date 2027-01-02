"""Read-only evidence for Lisbon and map/event coverage on the collaudo twin."""

from __future__ import annotations

import json
import os
from collections import Counter
from collections.abc import Callable
from datetime import UTC, datetime, timedelta
from pathlib import Path
from typing import Any
from urllib.error import HTTPError, URLError
from urllib.parse import urlencode
from urllib.request import Request, build_opener

from packages.core.application.services.list_nearby_radar_places import bounding_box
from packages.core.domain.geo.models import Coordinates, haversine_distance_km
from packages.core.domain.radar_places.person_names import is_person_only
from scripts.collaudo.config import Gemello, GemelloNonSicuro, load_gemello
from scripts.collaudo.lisbona import NoRedirect

POINT = Coordinates(latitude=38.72, longitude=-9.14)
RADIUS_KM = 5.0
COUNTRIES = ("PT", "IT", "US")
PAGE = 500


class TwinReader:
    def __init__(self, twin: Gemello) -> None:
        self._url = twin.supabase_url
        self._opener = build_opener(NoRedirect())
        self._headers = {
            "apikey": twin.service_key,
            "Authorization": f"Bearer {twin.service_key}",
            "User-Agent": "QuokkaCollaudo/0.1 (+https://quokkapet.net)",
        }

    def _read(self, path: str, params: list[tuple[str, str]], *, count: bool = False) -> Any:
        request = Request(
            f"{self._url}/rest/v1/{path}?{urlencode(params)}",
            headers={**self._headers, **({"Prefer": "count=exact"} if count else {})},
            method="HEAD" if count else "GET",
        )
        with self._opener.open(request, timeout=15) as response:
            if count:
                return int(response.headers["Content-Range"].rsplit("/", 1)[1])
            return json.load(response)

    def count(self, table: str, *filters: tuple[str, str]) -> int:
        return int(self._read(table, [("select", "*"), *filters], count=True))

    def rows(
        self, table: str, columns: str, *filters: tuple[str, str], order: str = "id"
    ) -> list[dict[str, Any]]:
        result: list[dict[str, Any]] = []
        while True:
            page = self._read(
                table,
                [
                    ("select", columns),
                    ("order", order),
                    ("limit", str(PAGE)),
                    ("offset", str(len(result))),
                    *filters,
                ],
            )
            result.extend(page)
            if len(page) < PAGE:
                return result

    def zones_at_lisbon(self) -> list[dict[str, Any]]:
        return list(
            self._read(
                "rpc/place_zones_at",
                [
                    ("select", "origin,radius_km,source_key,place_count,imported_at,expires_at"),
                    ("p_latitude", str(POINT.latitude)),
                    ("p_longitude", str(POINT.longitude)),
                ],
            )
        )


def lisbon(db: TwinReader) -> str:
    box = bounding_box(POINT, RADIUS_KM)
    records: list[tuple[float, dict[str, Any]]] = []
    for table in ("radar_places_open", "radar_places_osm"):
        rows = db.rows(
            table,
            "id,name,place_type,latitude,longitude",
            ("latitude", f"gte.{box.min_latitude}"),
            ("latitude", f"lte.{box.max_latitude}"),
            ("longitude", f"gte.{box.min_longitude}"),
            ("longitude", f"lte.{box.max_longitude}"),
            ("country", "eq.PT"),
        )
        for row in rows:
            point = Coordinates(latitude=row["latitude"], longitude=row["longitude"])
            if (distance := haversine_distance_km(POINT, point)) <= RADIUS_KM:
                records.append((distance, row))
    hidden = [row for _, row in records if is_person_only(row["name"])]
    visible = sorted(
        ((distance, row) for distance, row in records if not is_person_only(row["name"])),
        key=lambda pair: pair[0],
    )
    first = (
        {"tipo": visible[0][1]["place_type"], "distanza_m": round(visible[0][0] * 1000)}
        if visible
        else None
    )
    result = {
        "raggio_km": RADIUS_KM,
        "persistiti": len(records),
        "esclusi": dict(Counter(row["place_type"] for row in hidden)),
        "dopo_filtro": len(visible),
        "veterinari_dopo_filtro": sum(row["place_type"] == "veterinary" for _, row in visible),
        "primo_dopo_filtro": first,
    }
    status = "PASS (applicazione del filtro ai dati letti)" if records else "BLOCKED (area vuota)"
    return f"{status} · {json.dumps(result, ensure_ascii=False)}"


def coverage(db: TwinReader) -> str:
    result = {}
    for country in COUNTRIES:
        result[country] = {
            "open": db.count("radar_places_open", ("country", f"eq.{country}")),
            "osm": db.count("radar_places_osm", ("country", f"eq.{country}")),
            "registri_nazionali": db.rows(
                "radar_country_coverage",
                "overture_release,overture_place_count,overture_fresh_until,"
                "osm_place_count,osm_fresh_until",
                ("country", f"eq.{country}"),
                order="country",
            ),
        }
    result["zone_lisbona"] = db.zones_at_lisbon()
    return json.dumps(result, ensure_ascii=False)


def future_events(db: TwinReader) -> str:
    day = datetime.now(UTC).date()
    today = day.isoformat()
    look_ahead = (day + timedelta(days=90)).isoformat()
    upcoming = db.rows(
        "events",
        "starts_on,ends_on,country,audience,source,status,last_verified_at",
        ("status", "in.(published,cancelled,postponed)"),
        ("ends_on", f"gte.{today}"),
    )
    public = [event for event in upcoming if event["audience"] == "public"]
    last_verified = max(
        (event["last_verified_at"] for event in public if event["last_verified_at"]),
        default=None,
    )
    sources = db.rows(
        "event_sources",
        "enabled,last_status,last_run_at,last_event_count",
        order="key",
    )
    result = {
        "oggi_utc": today,
        "admin_pubblicati_non_terminati": dict(
            Counter(row["country"] for row in upcoming if row["status"] == "published")
        ),
        "api_pubblici": dict(Counter(row["country"] for row in public)),
        "api_pubblici_entro_90gg": dict(
            Counter(row["country"] for row in public if row["starts_on"] <= look_ahead)
        ),
        "api_pubblici_per_fonte": dict(Counter(row["source"] for row in public)),
        "ultima_verifica_api_pubblici": last_verified,
        "country_has_events_api": {
            country: (
                db.count(
                    "events",
                    ("country", f"eq.{country}"),
                    ("audience", "eq.public"),
                    ("status", "in.(published,cancelled,postponed)"),
                )
                > 0
            )
            for country in COUNTRIES
        },
        "fonti_configurate": len(sources),
        "fonti_attive": sum(row["enabled"] for row in sources),
        "fonti_stati": dict(Counter(row["last_status"] or "mai" for row in sources)),
        "ultima_esecuzione_fonti": max(
            (row["last_run_at"] for row in sources if row["last_run_at"]), default=None
        ),
    }
    return json.dumps(result, ensure_ascii=False)


def schedule_state(db: TwinReader) -> str:
    now = datetime.now(UTC).isoformat()
    rows = db.rows(
        "admin_ingestion_schedules",
        "engine,enabled,last_status,last_run_at,next_run_at,locked_at",
    )
    result = {
        "totale": len(rows),
        "attivi_per_motore": dict(Counter(row["engine"] for row in rows if row["enabled"])),
        "dovuti": sum(row["enabled"] and row["next_run_at"] <= now for row in rows),
        "stati": dict(Counter(row["last_status"] or "mai" for row in rows)),
        "ultima_esecuzione": max(
            (row["last_run_at"] for row in rows if row["last_run_at"]), default=None
        ),
    }
    return json.dumps(result, ensure_ascii=False)


def main() -> int:
    report = [
        f"SHA: {os.getenv('GITHUB_SHA', 'locale')}",
        "Log del gemello: soli aggregati.",
    ]
    try:
        db = TwinReader(
            load_gemello(
                {**os.environ, "COLLAUDO_ENV_FILE": "/dev/null"},
                need_service_key=True,
                need_api=False,
            )
        )
    except GemelloNonSicuro as error:
        print(f"BLOCKED: {error}")
        return 1

    checks: list[tuple[str, Callable[[TwinReader], str]]] = [
        ("02 Lisbona dopo il filtro", lisbon),
        ("03 Copertura e freschezza dei luoghi", coverage),
        ("03 Eventi futuri e fonti", future_events),
        ("03 Stato scheduler sul gemello", schedule_state),
    ]
    for name, check in checks:
        try:
            report.append(f"{name}: {check(db)}")
        except HTTPError as error:
            report.append(f"{name}: BLOCKED, HTTP {error.code}.")
        except (URLError, TimeoutError, ValueError, KeyError) as error:
            report.append(f"{name}: BLOCKED, {type(error).__name__}.")
        if name.startswith("02"):
            report.append(
                "02 Rendering Flutter: BLOCKED. Owner: Roberto. Serve una build sul gemello "
                "con account sintetico e prova dal login al primo marker a freddo e a caldo."
            )
    rendered = "\n".join(report) + "\n"
    print(rendered, end="")
    if summary := os.getenv("GITHUB_STEP_SUMMARY"):
        with Path(summary).open("a", encoding="utf-8") as output:
            output.write(f"### Collaudo in sola lettura\n\n```text\n{rendered}```\n")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
