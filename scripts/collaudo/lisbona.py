"""Verifica in sola lettura i prerequisiti del collaudo live a Lisbona."""

from __future__ import annotations

import json
import math
import os
from pathlib import Path
from urllib.error import HTTPError, URLError
from urllib.parse import urlencode
from urllib.request import HTTPRedirectHandler, Request, build_opener

from scripts.collaudo.config import GemelloNonSicuro, load_gemello

LATITUDE = 38.7223
LONGITUDE = -9.1393
COUNTRY = "PT"
KM_PER_DEGREE_LATITUDE = 111.32
PLACE_TABLES = ("radar_places_open", "radar_places_osm")


class NoRedirect(HTTPRedirectHandler):
    """Do not forward the twin's credentials to a redirect target."""

    def redirect_request(self, req, fp, code, msg, headers, newurl):  # type: ignore[no-untyped-def]
        return None


def main() -> int:
    lines = [
        "## Prerequisiti del chunk 02",
        "",
        f"SHA: `{os.getenv('GITHUB_SHA', 'locale')}`",
        f"Lisbona (PT): {LATITUDE}, {LONGITUDE}",
    ]
    step = "configurazione gemello"
    try:
        # Only the variables scoped to this job may supply the credentials.
        twin = load_gemello(
            {**os.environ, "COLLAUDO_ENV_FILE": "/dev/null"}, need_service_key=True, need_api=False
        )
        opener = build_opener(NoRedirect())
        headers = {
            "apikey": twin.service_key,
            "Authorization": f"Bearer {twin.service_key}",
            "User-Agent": "QuokkaCollaudo/0.1",
        }

        def request(path: str, query: list[tuple[str, str]], method: str = "GET"):
            req = Request(
                f"{twin.supabase_url}/rest/v1/{path}?{urlencode(query)}",
                headers={**headers, "Prefer": "count=exact"},
                method=method,
            )
            with opener.open(req, timeout=15) as response:
                if method == "HEAD":
                    return int(response.headers["Content-Range"].rsplit("/", 1)[1])
                return json.load(response)

        step = "conteggi nazionali"
        counts = {}
        for table in (*PLACE_TABLES, "radar_country_coverage"):
            counts[table] = request(table, [("country", f"eq.{COUNTRY}")], "HEAD")
        lines.append(f"- Conteggi Portogallo: `{json.dumps(counts)}`")

        step = "inventario snapshot Overture"
        # Storage list uses POST but only returns object metadata.
        storage_request = Request(
            f"{twin.supabase_url}/storage/v1/object/list/place-extracts",
            headers={**headers, "Content-Type": "application/json"},
            data=json.dumps(
                {
                    "prefix": "2026-12-16.0/",
                    "limit": 10,
                    "search": "PT.json.gz",
                }
            ).encode(),
            method="POST",
        )
        with opener.open(storage_request, timeout=15) as response:
            entries = json.load(response)
        portugal = [entry for entry in entries if entry["name"] == "PT.json.gz"]
        if portugal:
            size = (portugal[0].get("metadata") or {}).get("size")
            lines.append(f"- Overture 2026-12-16.0 PT.json.gz: presente, {size} byte.")
        else:
            lines.append("- Overture 2026-12-16.0 PT.json.gz: assente.")

        step = "impostazioni bolla"
        (settings,) = request(
            "place_import_settings",
            [
                ("select", "bubble_enabled,bubble_radii_km,bubble_valid_days,bubble_wait_hours"),
                ("id", "eq.true"),
            ],
        )
        step = "fonti live"
        sources = request(
            "place_sources",
            [
                ("select", "key,enabled,terms_status,checked_on,last_status"),
                ("kind", "eq.live"),
            ],
        )
        lines.append(f"- Impostazioni: `{json.dumps(settings)}`")
        lines.append(f"- Fonti live: `{json.dumps(sources)}`")
        step = "zone locali"
        zones = request(
            "rpc/place_zones_at",
            [
                ("p_latitude", str(LATITUDE)),
                ("p_longitude", str(LONGITUDE)),
            ],
        )
        lines.append(f"- Zone che contengono il punto: {len(zones)}")
        radii = settings["bubble_radii_km"]
        area_counts = {}
        if radii:
            latitude_delta = max(radii) / KM_PER_DEGREE_LATITUDE
            longitude_delta = latitude_delta / max(0.1, math.cos(math.radians(LATITUDE)))
            step = "conteggi area massima"
            area_filter = [
                ("latitude", f"gte.{LATITUDE - latitude_delta}"),
                ("latitude", f"lte.{LATITUDE + latitude_delta}"),
                ("longitude", f"gte.{LONGITUDE - longitude_delta}"),
                ("longitude", f"lte.{LONGITUDE + longitude_delta}"),
            ]
            area_counts = {table: request(table, area_filter, "HEAD") for table in PLACE_TABLES}
            lines.append(f"- Conteggi area locale: `{json.dumps(area_counts)}`")

        reasons = []
        if any(counts.values()) or zones or any(area_counts.values()):
            reasons.append("Paese o area già presenti nel gemello.")
        if not settings["bubble_enabled"]:
            reasons.append("Bolla disattivata.")
        if not radii or not settings["bubble_valid_days"] or not settings["bubble_wait_hours"]:
            reasons.append("Raggi, validità o attesa della bolla non impostati.")
        if not any(
            s["enabled"] and s["terms_status"] == "allowed" and s["checked_on"] for s in sources
        ):
            reasons.append("Nessuna fonte live attiva con condizioni approvate.")
        if reasons:
            lines.extend(["", "**BLOCKED**", *[f"- {reason}" for reason in reasons]])
        else:
            lines.extend(
                [
                    "",
                    "**Prerequisiti DB verificati.**",
                    "Verificare limiti, versione provider e percorso login prima della prova live.",
                ]
            )
    except GemelloNonSicuro as error:
        lines.append(f"**BLOCKED** — {error}")
    except HTTPError as error:
        lines.append(f"**BLOCKED** — {step}, HTTP {error.code}.")
    except (URLError, TimeoutError, ValueError, KeyError) as error:
        lines.append(f"**BLOCKED** — {step}, {type(error).__name__}.")
    report = "\n".join(lines) + "\n"
    print(report)
    if summary := os.getenv("GITHUB_STEP_SUMMARY"):
        with Path(summary).open("a", encoding="utf-8") as output:
            output.write(report)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
