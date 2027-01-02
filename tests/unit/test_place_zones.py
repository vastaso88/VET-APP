"""Places by country, by zones and by bubbles: what the app reads, when a bubble opens, what
an import writes and deletes, and what the portal may set. No request leaves: the sources are
stubs and the database a small table in memory."""

from __future__ import annotations

import gzip
import importlib
import re
import sys
from collections.abc import Callable, Sequence
from datetime import UTC, datetime, timedelta
from pathlib import Path
from types import SimpleNamespace
from typing import Any
from unittest.mock import Mock

import pytest
from fastapi.testclient import TestClient
from pydantic import ValidationError

from apps.api.main import app
from packages.bootstrap.container import get_container
from packages.core.application.ports.auth_provider import AuthenticatedUser
from packages.core.application.services.list_nearby_radar_places import (
    ListNearbyRadarPlacesInput,
    ListNearbyRadarPlacesService,
)
from packages.core.application.services.open_place_bubble import OpenPlaceBubbleService
from packages.core.application.services.request_radar_places_ingestion import (
    RequestRadarPlacesIngestionInput,
    RequestRadarPlacesIngestionService,
)
from packages.core.domain.geo.models import Coordinates
from packages.core.domain.radar_places.models import (
    OSM_SOURCE_NAME,
    RadarCountryCoverage,
    RadarDataSource,
    RadarPlace,
)
from packages.core.domain.radar_places.zones import (
    PlaceImportSettings,
    PlaceSource,
    PlaceZone,
    next_bubble_radius,
)
from packages.infrastructure.persistence.in_memory_repositories import (
    InMemoryPlaceZonesRepository,
    InMemoryRadarCatalogRepository,
    InMemoryRadarPlacesRepository,
)
from packages.shared.errors.base import ProviderBlockedError, ProviderError

ROOT = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(ROOT / "scripts" / "radar"))
importer = importlib.import_module("import_places")

NOW = datetime.now(UTC)
BERLIN = Coordinates(latitude=52.52, longitude=13.405)
# In no country the radar knows: bubbles open there too.
UTRECHT = Coordinates(latitude=52.0907, longitude=5.1214)


def _place(external_id: str, latitude: float, longitude: float, name: str = "Praxis") -> RadarPlace:
    return RadarPlace.model_validate(
        {
            "coverage_key": "catalog",
            "place_type": "veterinary",
            "name": name,
            "latitude": latitude,
            "longitude": longitude,
            "source_name": OSM_SOURCE_NAME,
            "source_external_id": external_id,
        }
    )


def _zone(point: Coordinates, radius_km: float, **changes: Any) -> PlaceZone:
    values: dict[str, Any] = {
        "id": f"zone:{radius_km}",
        "origin": "zone",
        "latitude": point.latitude,
        "longitude": point.longitude,
        "radius_km": radius_km,
        "source_key": "esempio-de",
        "imported_at": NOW,
    }
    return PlaceZone.model_validate({**values, **changes})


# -- what the app reads


def _search(
    catalog: InMemoryRadarCatalogRepository,
    zones: InMemoryPlaceZonesRepository,
    point: Coordinates,
    radius_km: float,
    *more_sources: str,
) -> Any:
    repository = InMemoryRadarPlacesRepository()
    catalog.sources = [
        RadarDataSource(source=name, release="x", license="x", attribution="x", imported_at=NOW)
        for name in (OSM_SOURCE_NAME, *more_sources)
    ]
    return ListNearbyRadarPlacesService(
        repository,
        RequestRadarPlacesIngestionService(repository, Mock()),
        catalog,
        max_search_radius_km=50,
        freshness_ttl_hours=1,
        zones=zones,
    ).execute(
        ListNearbyRadarPlacesInput(
            latitude=point.latitude, longitude=point.longitude, radius_km=radius_km
        )
    )


@pytest.mark.parametrize("point", [BERLIN, UTRECHT])
def test_a_zone_is_served_without_its_country(point: Coordinates) -> None:
    catalog, zones = InMemoryRadarCatalogRepository(), InMemoryPlaceZonesRepository()
    catalog.osm_places = [_place("node/1", point.latitude, point.longitude)]
    zones.zones = [_zone(point, 20)]

    whole = _search(catalog, zones, point, 10)
    assert [item.place.name for item in whole.places] == ["Praxis"]
    assert (whole.coverage_level, whole.coverage_status) == ("complete", "fresh")
    assert [source.source for source in whole.sources] == [OSM_SOURCE_NAME]

    wider = _search(catalog, zones, point, 50)
    assert (wider.coverage_level, wider.search_radius_km) == ("partial", 20)


def test_outside_every_zone_nothing_is_declared_covered() -> None:
    result = _search(InMemoryRadarCatalogRepository(), InMemoryPlaceZonesRepository(), BERLIN, 10)
    assert (result.places, result.coverage_level) == ([], "live")


def test_a_country_imported_before_stays_visible_but_not_as_up_to_date() -> None:
    catalog, zones = InMemoryRadarCatalogRepository(), InMemoryPlaceZonesRepository()
    catalog.osm_places = [_place("node/1", BERLIN.latitude, BERLIN.longitude)]
    long_ago = NOW - timedelta(days=80)
    catalog.country_coverage = [RadarCountryCoverage(country="DE", osm_complete_at=long_ago)]

    before = _search(catalog, zones, BERLIN, 10)
    assert (len(before.places), before.coverage_status) == (1, "stale")
    assert before.refreshed_at == long_ago.isoformat()

    zones.zones = [_zone(BERLIN, 5)]
    inside = _search(catalog, zones, BERLIN, 10)
    # Beyond the circle the older import still answers.
    assert (inside.coverage_level, inside.search_radius_km) == ("complete", 10)


def test_a_country_outside_the_registry_is_served_and_up_to_date() -> None:
    catalog, zones = InMemoryRadarCatalogRepository(), InMemoryPlaceZonesRepository()
    catalog.osm_places = [_place("node/1", UTRECHT.latitude, UTRECHT.longitude)]
    zones.country = RadarCountryCoverage(
        country="NL", osm_complete_at=NOW, osm_fresh_until=NOW + timedelta(days=1)
    )
    result = _search(catalog, zones, UTRECHT, 50)
    assert (len(result.places), result.country) == (1, "NL")
    assert (result.coverage_level, result.coverage_status) == ("complete", "fresh")

    zones.country.osm_fresh_until = NOW - timedelta(days=1)
    assert _search(catalog, zones, UTRECHT, 50).coverage_status == "stale"


# -- the bubble


class _Live:
    name = OSM_SOURCE_NAME

    def __init__(self, failure: Exception | None = None) -> None:
        self.asked: list[tuple[float, float, float]] = []
        self.failure = failure

    def fetch_places(self, request: RequestRadarPlacesIngestionInput) -> list[RadarPlace]:
        self.asked.append((request.center_latitude, request.center_longitude, request.radius_km))
        if self.failure:
            raise self.failure
        return [_place("node/9", request.center_latitude, request.center_longitude)]


def _bubble(live: _Live) -> tuple[InMemoryPlaceZonesRepository, Callable[..., Any]]:
    catalog = InMemoryRadarCatalogRepository()
    zones = InMemoryPlaceZonesRepository(catalog)
    zones.import_settings = PlaceImportSettings(
        bubble_enabled=True, bubble_radii_km=[6, 2, 15], bubble_valid_days=30, bubble_wait_hours=12
    )
    zones.source = PlaceSource.model_validate(_source(kind="live", url="https://live.example.com"))
    service = OpenPlaceBubbleService(zones, catalog, lambda _source, _settings: live)

    def open_at(point: Coordinates, owner: str = "a") -> Any:
        return service.execute(owner_id=owner, point=point)

    return zones, open_at


def test_the_nearest_places_come_first_then_the_bubble_widens() -> None:
    live = _Live()
    _, open_at = _bubble(live)
    answers = [open_at(UTRECHT) for _ in range(4)]
    assert [(answer.status, answer.radius_km, answer.more) for answer in answers] == [
        ("imported", 2, True),
        ("imported", 6, True),
        ("imported", 15, False),
        ("covered", None, False),
    ]
    # The provider gets a point rounded to about a kilometre, never the owner's.
    assert {asked[:2] for asked in live.asked} == {(52.09, 5.12)}


def test_whoever_opens_the_app_along_a_journey_starts_one_bubble() -> None:
    live = _Live()
    _, open_at = _bubble(live)
    assert open_at(UTRECHT).status == "imported"
    assert [open_at(point).status for point in (BERLIN, Coordinates(latitude=50, longitude=8))] == [
        "wait",
        "wait",
    ]
    assert len(live.asked) == 1
    assert open_at(BERLIN, owner="b").status == "imported"


def test_no_bubble_where_a_zone_or_an_older_import_already_is() -> None:
    live = _Live()
    zones, open_at = _bubble(live)
    zones.zones = [_zone(BERLIN, 1)]
    assert open_at(BERLIN).status == "covered"
    assert zones.catalog is not None
    zones.catalog.osm_places = [_place("node/1", UTRECHT.latitude + 0.1, UTRECHT.longitude)]
    assert open_at(UTRECHT).status == "covered"
    assert (live.asked, zones.last_bubbles) == ([], {})


def test_the_bubble_is_off_until_the_portal_switches_it_on() -> None:
    live = _Live()
    zones, open_at = _bubble(live)
    zones.source = None
    assert open_at(UTRECHT).status == "off"
    zones.import_settings = PlaceImportSettings()
    assert open_at(UTRECHT).status == "off"
    assert live.asked == []


def test_a_block_switches_the_source_off_and_a_failure_does_not() -> None:
    zones, open_at = _bubble(_Live(ProviderError("timeout")))
    assert open_at(UTRECHT).status == "unavailable"
    assert (zones.stopped, zones.zones) == ({}, [])

    zones, open_at = _bubble(_Live(ProviderBlockedError("429")))
    assert open_at(UTRECHT).status == "unavailable"
    assert list(zones.stopped) == ["esempio-de"]
    assert open_at(UTRECHT).status == "off"


def test_an_expired_bubble_is_done_again() -> None:
    old = _zone(UTRECHT, 15, origin="bubble", expires_at=NOW - timedelta(days=1))
    assert next_bubble_radius([2, 15], [old], now=NOW) == 2


# -- the import of the zones


class _Table:
    """The few PostgREST steps the import uses, on rows in memory."""

    def __init__(self, rows: list[dict[str, Any]], log: list[Any], name: str) -> None:
        self.rows, self.log, self.name = rows, log, name
        self.tests: list[Callable[[dict[str, Any]], bool]] = []
        self.change: tuple[str, Any] | None = None

    def _where(self, test: Callable[[dict[str, Any]], bool]) -> _Table:
        self.tests.append(test)
        return self

    def select(self, *_: Any, **__: Any) -> _Table:
        return self

    order = limit = range = select

    def eq(self, column: str, value: Any) -> _Table:
        return self._where(lambda row: bool(row.get(column) == value))

    def gte(self, column: str, value: Any) -> _Table:
        return self._where(lambda row: bool(row[column] >= value))

    def lte(self, column: str, value: Any) -> _Table:
        return self._where(lambda row: bool(row[column] <= value))

    def in_(self, column: str, values: list[Any]) -> _Table:
        return self._where(lambda row: row[column] in values)

    def neq(self, column: str, value: Any) -> _Table:
        return self._where(lambda row: bool(row.get(column) != value))

    def or_(self, text: str) -> _Table:
        key = text.removeprefix("source_key.is.null,source_key.eq.")
        assert key != text
        return self._where(lambda row: row.get("source_key") in (None, key))

    def _write(self, kind: str, values: Any = None) -> _Table:
        self.change = (kind, values)
        return self

    def insert(self, values: Any) -> _Table:
        return self._write("insert", values)

    def upsert(self, values: Any, **_: Any) -> _Table:
        return self._write("upsert", values)

    def update(self, values: Any) -> _Table:
        return self._write("update", values)

    def delete(self) -> _Table:
        return self._write("delete")

    def execute(self) -> Any:
        found = [row for row in self.rows if all(test(row) for test in self.tests)]
        if self.change is None:
            return SimpleNamespace(data=[dict(row) for row in found], count=len(found))
        kind, values = self.change
        self.log.append((self.name, kind, values))
        if kind == "delete":
            self.rows[:] = [row for row in self.rows if row not in found]
        elif kind == "update":
            for row in found:
                row.update(values)
        else:
            for new in values if isinstance(values, list) else [values]:
                key = {"data_sources": "source", "radar_country_coverage": "country"}.get(
                    self.name, "id"
                )
                before = next((row for row in self.rows if row.get(key) == new.get(key)), {})
                new = {"id": f"nuovo-{len(self.rows)}", **before, **new}
                self.rows[:] = [row for row in self.rows if row.get(key) != new[key]]
                self.rows.append(dict(new))
        return SimpleNamespace(data=found, count=len(found))


def _source(**changes: Any) -> dict[str, Any]:
    return {
        "key": "esempio-de",
        "name": "Esempio",
        "kind": "file",
        "country": "DE",
        "whole_country": True,
        "url": "https://files.example.com/de.osm.pbf",
        "license": "ODbL 1.0",
        "terms_url": "https://files.example.com/terms",
        "terms_status": "allowed",
        "checked_on": "2026-12-30",
        "enabled": True,
        **changes,
    }


def _old(external_id: str, latitude: float, **changes: Any) -> dict[str, Any]:
    return {
        "id": f"{OSM_SOURCE_NAME}|{external_id}",
        "country": "DE",
        "source_key": None,
        "latitude": latitude,
        "longitude": BERLIN.longitude,
        "name": "vecchio",
        **changes,
    }


class _Bucket:
    def __init__(self, files: dict[str, bytes]) -> None:
        self.files = files

    def list(self, folder: str, _: Any) -> list[dict[str, str]]:
        start = f"{folder}/" if folder else ""
        names = {
            path.removeprefix(start).split("/")[0] for path in self.files if path.startswith(start)
        }
        return [{"name": name} for name in sorted(names)]

    def upload(self, path: str, content: bytes, _: Any) -> None:
        self.files[path] = content

    def download(self, path: str) -> bytes:
        return self.files[path]

    def remove(self, paths: Sequence[str]) -> None:
        for path in paths:
            del self.files[path]


class _Database:
    def __init__(self, source: dict[str, Any], *, has_users: bool = True) -> None:
        self.log: list[Any] = []
        self.has_users = has_users
        self.tables: dict[str, list[dict[str, Any]]] = {
            "place_sources": [source],
            "admin_ingestion_schedules": [
                {
                    "id": "s1",
                    "name": "Berlino",
                    "engine": "geographic",
                    "enabled": True,
                    "interval_hours": 100,
                    "next_run_at": (NOW - timedelta(hours=30)).isoformat(),
                    "payload": {
                        "latitude": BERLIN.latitude,
                        "longitude": BERLIN.longitude,
                        "radius_km": 10,
                        "source_key": "esempio-de",
                    },
                }
            ],
            "radar_places_osm": [
                _old("node/1", 52.52),  # still in the file
                _old("node/2", 52.53),  # gone from the file
                _old("node/3", 52.80),  # outside the zone
                _old("node/4", 52.53, country="PL"),  # another country's
                _old("node/6", 52.53),  # moved out of the zone, still in the file
            ],
        }

        self.files: dict[str, bytes] = {}
        self.storage = SimpleNamespace(from_=lambda _: _Bucket(self.files))

    def table(self, name: str) -> _Table:
        return _Table(self.tables.setdefault(name, []), self.log, name)

    def rpc(self, name: str, _: Any) -> Any:
        schedules = self.tables["admin_ingestion_schedules"]
        due = [row for row in schedules if row["next_run_at"] <= NOW.isoformat()]
        due.sort(key=lambda row: str(row["next_run_at"]))
        data = {
            "admin_claim_due_schedules": due[:1],
            "event_import_zones": [
                {"id": row["id"], "has_users": self.has_users} for row in schedules
            ],
        }[name]
        return SimpleNamespace(execute=lambda: SimpleNamespace(data=data))

    @property
    def ids(self) -> list[str]:
        return sorted(row["id"].split("|")[1] for row in self.tables["radar_places_osm"])

    @property
    def schedule(self) -> dict[str, Any]:
        return self.tables["admin_ingestion_schedules"][0]


IN_FILE = {
    place.source_external_id: place
    for place in (
        _place("node/1", 52.52, BERLIN.longitude, "nuovo"),
        _place("node/5", 52.54, BERLIN.longitude),
        _place("node/6", 52.90, BERLIN.longitude),
    )
}


def _import(
    monkeypatch: pytest.MonkeyPatch, database: _Database, answer: Any = IN_FILE, dry: bool = False
) -> tuple[int, list[str]]:
    read: list[str] = []

    def read_file(url: str, _country: str, **_: Any) -> Any:
        read.append(url)
        if isinstance(answer, Exception):
            raise answer
        return answer

    monkeypatch.setattr(importer, "read_file", read_file)
    code = importer.import_due(
        database, files_dir=Path(), local_dir=Path(), gate=Mock(), delete=False, dry_run=dry
    )
    return code, read


def test_an_import_touches_only_its_zone(monkeypatch: pytest.MonkeyPatch) -> None:
    database = _Database(_source())
    assert _import(monkeypatch, database)[0] == 0
    assert database.ids == ["node/1", "node/3", "node/4", "node/5", "node/6"]
    rows = {row["id"].split("|")[1]: row for row in database.tables["radar_places_osm"]}
    assert (rows["node/1"]["name"], rows["node/3"]["name"]) == ("nuovo", "vecchio")
    (zone,) = database.tables["place_zones"]
    assert (zone["origin"], zone["radius_km"], zone["place_count"]) == ("zone", 10, 2)
    assert database.schedule["last_status"] == "completed"
    assert database.schedule["next_run_at"] == (NOW + timedelta(hours=70)).isoformat()
    assert database.tables["scrape_runs"][0]["place_count"] == 2


def test_the_file_of_a_region_does_not_delete_what_it_does_not_know(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    database = _Database(_source(whole_country=False))
    database.tables["radar_places_osm"].append(_old("node/7", 52.53, source_key="esempio-de"))
    assert _import(monkeypatch, database)[0] == 0
    assert "node/2" in database.ids and "node/7" not in database.ids


def _country(database: _Database, **changes: Any) -> None:
    database.schedule.update(
        name="Germania", payload={"source_key": "esempio-de", "whole": True}, **changes
    )


def test_a_country_is_replaced_whole_and_nothing_else(monkeypatch: pytest.MonkeyPatch) -> None:
    # No owner lives there: a country is refreshed anyway.
    database = _Database(_source(), has_users=False)
    places = database.tables["radar_places_osm"]
    places += [
        _old("node/7", 52.53, source_key="altra-regione"),
        _old("node/8", 48.1, source_key="esempio-de"),
    ]
    _country(database)
    assert _import(monkeypatch, database)[0] == 0
    # Gone: 2 and 3 (imported before) and 8 (this file's). Kept: another country's, another file's.
    assert database.ids == ["node/1", "node/4", "node/5", "node/6", "node/7"]
    (coverage,) = database.tables["radar_country_coverage"]
    assert (coverage["country"], coverage["osm_place_count"]) == ("DE", 3)
    # Every 100 hours, expected 30 hours ago: next in 70, and one missed round is forgiven.
    assert coverage["osm_fresh_until"] == (NOW + timedelta(hours=170)).isoformat()
    assert database.schedule["next_run_at"] == (NOW + timedelta(hours=70)).isoformat()
    assert "place_zones" not in database.tables


def test_a_region_with_its_own_file_does_not_declare_its_country(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    database = _Database(_source(whole_country=False))
    _country(database)
    assert _import(monkeypatch, database)[0] == 0
    assert database.ids == ["node/1", "node/2", "node/3", "node/4", "node/5", "node/6"]
    assert "radar_country_coverage" not in database.tables


def test_each_country_waits_for_its_own_hour(monkeypatch: pytest.MonkeyPatch) -> None:
    database = _Database(_source())
    _country(database, next_run_at=(NOW + timedelta(hours=1)).isoformat())
    assert _import(monkeypatch, database) == (0, [])


def test_two_zones_of_one_file_are_one_download(monkeypatch: pytest.MonkeyPatch) -> None:
    database = _Database(_source())
    database.tables["admin_ingestion_schedules"].append(
        {**database.schedule, "id": "s2", "name": "Altra"}
    )
    assert _import(monkeypatch, database)[1] == ["https://files.example.com/de.osm.pbf"]


def test_a_zone_without_owners_downloads_nothing(monkeypatch: pytest.MonkeyPatch) -> None:
    database = _Database(_source(), has_users=False)
    assert _import(monkeypatch, database) == (0, [])
    assert database.schedule["last_status"] == "skipped"
    assert len(database.ids) == 5


def test_a_block_switches_the_file_off(monkeypatch: pytest.MonkeyPatch) -> None:
    database = _Database(_source())
    blocked = importer.HostStoppedError("files.example.com", "HTTP 403")
    assert _import(monkeypatch, database, blocked)[0] == 4
    source = database.tables["place_sources"][0]
    assert (source["enabled"], source["last_status"]) == (False, "stopped")
    assert database.schedule["last_status"] == "failed"
    assert len(database.ids) == 5
    # The next round asks nothing: the source is off.
    database.schedule["next_run_at"] = NOW.isoformat()
    assert _import(monkeypatch, database) == (1, [])


def test_a_broken_file_deletes_nothing(monkeypatch: pytest.MonkeyPatch) -> None:
    database = _Database(_source())
    assert _import(monkeypatch, database, RuntimeError("SEGRETO"))[0] == 1
    assert len(database.ids) == 5
    assert "SEGRETO" not in str(database.log)


def test_a_dry_run_writes_nothing(monkeypatch: pytest.MonkeyPatch) -> None:
    database = _Database(_source())
    code, read = _import(monkeypatch, database, dry=True)
    assert (code, len(read), database.log) == (0, 1, [])


def test_a_real_file_is_read_and_removed(tmp_path: Path) -> None:
    osmium = pytest.importorskip("osmium")
    path = tmp_path / "de.osm.pbf"
    writer = osmium.SimpleWriter(str(path))
    vet = {"amenity": "veterinary", "name": "Tierklinik"}
    writer.add_node(osmium.osm.mutable.Node(id=1, location=(13.4, 52.5), tags=vet))
    writer.add_node(osmium.osm.mutable.Node(id=2, location=(13.4, 52.5), tags={"shop": "shoes"}))
    writer.close()
    places = importer.read_file(
        "https://files.example.com/de.osm.pbf",
        "DE",
        files_dir=tmp_path,
        local_dir=tmp_path,
        gate=Mock(),
        delete=True,
    )
    assert [place.name for place in places.values()] == ["Tierklinik"]
    assert not path.exists()


# -- the countries read from Overture


def _overture(code: str, **changes: Any) -> dict[str, Any]:
    return _source(
        key=f"overture-{code.lower()}",
        name=code,
        kind="overture",
        country=code,
        url="https://bucket.example.com",
        **changes,
    )


def _row(key: str, name: str, confidence: float = 0.9, latitude: float = 52.52) -> dict[str, Any]:
    return {
        "id": key,
        "name": name,
        "category": "veterinarian",
        "confidence": confidence,
        "operating_status": "open",
        "longitude": BERLIN.longitude,
        "latitude": latitude,
        "license": "CDLA-Permissive-2.0",
    }


class _Overture:
    """A database with Germany due and the Netherlands tomorrow, and the site of the release."""

    def __init__(self, monkeypatch: pytest.MonkeyPatch) -> None:
        self.database = _Database(_overture("DE"))
        self.tables = self.database.tables
        self.tables["place_sources"].append(_overture("NL"))
        self.tables["place_import_settings"] = [{"min_confidence": 0.7}]
        _country(self.database)
        self.schedules = self.tables["admin_ingestion_schedules"]
        self.schedules[0]["payload"] = {"source_key": "overture-de", "whole": True}
        self.schedules.append(
            {
                **self.schedules[0],
                "id": "s2",
                "name": "Olanda",
                "payload": {"source_key": "overture-nl", "whole": True},
                "next_run_at": (NOW + timedelta(hours=24)).isoformat(),
            }
        )
        self.tables["radar_places_open"] = [
            {"id": "overture|gone", "country": "DE", "source": "overture", "imported_at": "x"},
            {"id": "overture|fr", "country": "FR", "source": "overture", "imported_at": "x"},
            {"id": "comune|1", "country": "DE", "source": "comune", "imported_at": "x"},
        ]
        self.release = "2026-12-16.0"
        self.reads = 0
        self.failure: Exception | None = None
        monkeypatch.setattr(importer, "latest_release", lambda *_, **__: self.release)
        monkeypatch.setattr(importer, "read_release", self._read)

    def _read(self, _bucket: str, _release: str, countries: Any, **_: Any) -> dict[str, Any]:
        self.reads += 1
        if self.failure:
            raise self.failure
        assert set(countries) == {"DE", "NL"}
        return {
            "DE": [
                _row("a", "Tierarztpraxis Nord"),
                _row("b", "Tierklinik Ost", 0.5, 52.6),
                {**_row("c", "Dr. Max Beispiel", latitude=52.7), "category": "dog_trainer"},
            ],
            "NL": [_row("n", "Dierenkliniek Voorbeeld")],
        }

    def run(self, *, dry: bool = False) -> int:
        return int(
            importer.import_due(
                self.database,
                files_dir=Path(),
                local_dir=Path(),
                gate=Mock(),
                delete=True,
                dry_run=dry,
            )
        )

    @property
    def places(self) -> list[str]:
        return sorted(row["id"] for row in self.tables["radar_places_open"])


def test_a_release_is_read_once_and_each_country_written_on_its_day(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    world = _Overture(monkeypatch)
    assert world.run() == 0
    # Germany replaced; the municipal parks and France untouched; the unsure one and the person out.
    assert world.places == ["comune|1", "overture|a", "overture|fr"]
    (coverage,) = world.tables["radar_country_coverage"]
    assert (coverage["country"], coverage["overture_release"]) == ("DE", "2026-12-16.0")
    assert coverage["overture_licenses"] == {"CDLA-Permissive-2.0": 1}
    assert coverage["overture_fresh_until"] == (NOW + timedelta(hours=170)).isoformat()
    assert not any(
        b"Beispiel" in gzip.decompress(content)
        for path, content in world.database.files.items()
        if path.endswith(".gz")
    )

    # The day of the Netherlands: from what was kept, with no download.
    world.schedules[1]["next_run_at"] = NOW.isoformat()
    assert world.run() == 0
    assert "overture|n" in world.places and world.reads == 1


def test_an_unchanged_release_is_not_written_again(monkeypatch: pytest.MonkeyPatch) -> None:
    world = _Overture(monkeypatch)
    world.run()
    world.schedules[0]["next_run_at"] = NOW.isoformat()
    world.database.log.clear()
    assert world.run() == 0
    assert not [entry for entry in world.database.log if entry[0] == "radar_places_open"]
    assert world.schedules[0]["last_status"] == "completed"

    # A new release, or another confidence in the portal, writes again.
    world.tables["place_import_settings"][0]["min_confidence"] = 0.4
    world.schedules[0]["next_run_at"] = NOW.isoformat()
    world.run()
    assert "overture|b" in world.places and world.reads == 1
    world.release = "2027-01-20.0"
    world.schedules[0]["next_run_at"] = NOW.isoformat()
    world.run()
    assert world.reads == 2
    # Only the newest release is kept.
    assert {path.split("/")[0] for path in world.database.files} == {"2027-01-20.0"}


def test_a_release_not_read_to_the_end_changes_nothing(monkeypatch: pytest.MonkeyPatch) -> None:
    world = _Overture(monkeypatch)
    before = world.places
    world.failure = TimeoutError("SEGRETO")
    assert world.run() == 1
    assert (world.places, world.database.files) == (before, {})
    assert world.schedules[0]["last_status"] == "failed"
    assert "SEGRETO" not in str(world.database.log)


def test_a_block_switches_every_country_of_the_site_off(monkeypatch: pytest.MonkeyPatch) -> None:
    world = _Overture(monkeypatch)
    world.failure = importer.HostStoppedError("bucket.example.com", "HTTP 429")
    assert world.run() == 4
    assert [source["enabled"] for source in world.tables["place_sources"]] == [False, False]


def test_a_trial_of_overture_writes_nothing(monkeypatch: pytest.MonkeyPatch) -> None:
    world = _Overture(monkeypatch)
    assert world.run(dry=True) == 0
    assert (world.database.log, world.database.files, world.reads) == ([], {}, 1)


def test_a_country_kept_by_overture_alone_is_complete() -> None:
    catalog, zones = InMemoryRadarCatalogRepository(), InMemoryPlaceZonesRepository()
    catalog.open_places = [
        _place("n", UTRECHT.latitude, UTRECHT.longitude).model_copy(
            update={"source_name": "overture"}
        )
    ]
    zones.country = RadarCountryCoverage(
        country="NL", overture_imported_at=NOW, overture_fresh_until=NOW + timedelta(days=1)
    )
    result = _search(catalog, zones, UTRECHT, 25, "overture")
    assert (len(result.places), result.country) == (1, "NL")
    assert (result.coverage_level, result.coverage_status) == ("complete", "fresh")
    assert [source.source for source in result.sources] == ["overture"]


# -- what the portal may set


@pytest.mark.parametrize(
    "wrong",
    [
        {"terms_status": "to_check"},
        {"license": ""},
        {"url": "http://files.example.com/de.osm.pbf"},
        {"url": "https://files.example.com/de.zip"},
        {"country": None},
        {"country": "Germania"},
    ],
)
def test_an_incomplete_source_is_refused(wrong: dict[str, Any]) -> None:
    with pytest.raises(ValidationError):
        PlaceSource.model_validate(_source(**wrong))


def test_the_bubble_needs_every_value() -> None:
    with pytest.raises(ValidationError):
        PlaceImportSettings(bubble_enabled=True, bubble_radii_km=[2])
    with pytest.raises(ValidationError):
        PlaceImportSettings(bubble_radii_km=[0])


@pytest.fixture
def portal(monkeypatch: pytest.MonkeyPatch) -> _Database:
    monkeypatch.setattr(
        "apps.api.routes.admin_common._configured_admin_emails",
        lambda: frozenset({"admin@example.com"}),
    )
    database = _Database(_source())
    monkeypatch.setattr("apps.api.routes.admin_place_sources._admin_client", lambda: database)
    monkeypatch.setattr("apps.api.routes.admin_ingestion._admin_client", lambda: database)
    return database


def _sign_in(monkeypatch: pytest.MonkeyPatch, email: str) -> TestClient:
    monkeypatch.setattr(
        get_container().auth_provider,
        "get_current_user",
        lambda: AuthenticatedUser(id="u", email=email),
    )
    return TestClient(app)


ZONE = {"latitude": 45.46, "longitude": 9.19, "radius_km": 220, "source_key": "esempio-de"}


def test_only_an_administrator_changes_sources_zones_and_bubble(
    portal: _Database, monkeypatch: pytest.MonkeyPatch
) -> None:
    api = _sign_in(monkeypatch, "utente-b@example.com")
    body = {"name": "Milano", "interval_hours": 24, "payload": ZONE}
    answers = [
        api.get("/admin/place-sources"),
        api.post("/admin/place-sources", json={"source": _source()}),
        api.post("/admin/place-sources/settings", json={"settings": {}}),
        api.put("/admin/schedules/s1", json=body),
        api.post("/admin/geographic/preview", json=ZONE),
    ]
    assert [answer.status_code for answer in answers] == [403] * 5
    assert portal.log == []


def test_a_zone_is_changed_in_place_with_any_radius(
    portal: _Database, monkeypatch: pytest.MonkeyPatch
) -> None:
    api = _sign_in(monkeypatch, "admin@example.com")
    body = {"name": "Milano", "interval_hours": 24, "payload": ZONE}
    assert api.put("/admin/schedules/s1", json=body).status_code == 200
    assert portal.schedule["payload"] == ZONE
    refused = api.put("/admin/schedules/s1", json={**body, "payload": {**ZONE, "radius_km": 0}})
    assert refused.status_code == 422 and "radius_km" in refused.json()["detail"]
    assert api.put("/admin/schedules/altro", json=body).status_code == 404


def test_countries_are_spread_over_days_and_hours(
    portal: _Database, monkeypatch: pytest.MonkeyPatch
) -> None:
    body = {
        "source_keys": ["esempio-de", "esempio-nl", "esempio-de"],
        "first_run_at": "2027-01-04T02:00:00+01:00",
        "gap_hours": 26,
        "interval_hours": 336,
    }
    api = _sign_in(monkeypatch, "utente-b@example.com")
    assert api.post("/admin/schedules-spread", json=body).status_code == 403
    api = _sign_in(monkeypatch, "admin@example.com")
    assert api.post("/admin/schedules-spread", json=body).status_code == 422
    portal.tables["place_sources"].append(_source(key="esempio-nl", name="Olanda", country="NL"))
    for _ in range(2):  # The second time the same rows change, none is added.
        assert api.post("/admin/schedules-spread", json=body).json() == {"scheduled": 2}
        rows = [row for row in portal.tables["admin_ingestion_schedules"] if row["id"] != "s1"]
        assert [(row["payload"]["source_key"], row["next_run_at"]) for row in rows] == [
            ("esempio-de", "2027-01-04T02:00:00+01:00"),
            ("esempio-nl", "2027-01-05T04:00:00+01:00"),
        ]
    one = {
        "name": "Olanda",
        "interval_hours": 24,
        "payload": {"source_key": "esempio-nl", "whole": True},
        "first_run_at": "2027-02-01T03:30:00+01:00",
    }
    assert api.put(f"/admin/schedules/{rows[1]['id']}", json=one).status_code == 200
    assert rows[1]["next_run_at"] == "2027-02-01T03:30:00+01:00"


def test_run_now_queues_a_zone_for_the_job(
    portal: _Database, monkeypatch: pytest.MonkeyPatch
) -> None:
    api = _sign_in(monkeypatch, "admin@example.com")
    before = portal.schedule["next_run_at"]
    answer = api.post("/admin/schedules/s1", json={"action": "run_now"})
    assert answer.status_code == 200 and answer.json()["queued"] is True
    assert portal.schedule["next_run_at"] > before


def test_a_second_live_source_is_refused(
    portal: _Database, monkeypatch: pytest.MonkeyPatch
) -> None:
    api = _sign_in(monkeypatch, "admin@example.com")
    live = _source(key="vivo-1", kind="live", url="https://live.example.com")
    portal.tables["place_sources"].append(live)
    second = api.post("/admin/place-sources", json={"source": {**live, "key": "vivo-2"}})
    assert second.status_code == 422 and "già accesa" in second.json()["detail"]
    banned = _source(url="https://overpass-api.de/x.osm.pbf")
    refused = api.post("/admin/place-sources", json={"source": banned})
    assert refused.status_code == 422 and "sito escluso" in refused.json()["detail"]


def test_the_files_whose_robots_forbids_cannot_be_switched_on(
    portal: _Database, monkeypatch: pytest.MonkeyPatch
) -> None:
    api = _sign_in(monkeypatch, "admin@example.com")
    source = _source(url="https://download.geofabrik.de/europe/malta-latest.osm.pbf")
    answer = api.post("/admin/place-sources", json={"source": source})
    assert answer.status_code == 422 and "robots.txt" in answer.json()["detail"]


def test_opening_the_app_uses_the_signed_in_owner(monkeypatch: pytest.MonkeyPatch) -> None:
    api = _sign_in(monkeypatch, "utente@example.com")
    zones, _ = _bubble(live := _Live())
    monkeypatch.setattr(
        get_container(),
        "open_place_bubble_service",
        lambda: OpenPlaceBubbleService(
            zones, InMemoryRadarCatalogRepository(), lambda _source, _settings: live
        ),
    )
    answer = api.post(
        "/local-services/coverage/open",
        json={"latitude": UTRECHT.latitude, "longitude": UTRECHT.longitude},
    )
    assert (answer.json()["status"], answer.json()["more"]) == ("imported", True)
    assert list(zones.last_bubbles) == ["u"]


def test_no_value_of_the_portal_is_written_in_the_code() -> None:
    """Owner's rule of 30/12/2026: radius, source, country and frequency are set in the portal."""
    files = [
        "packages/core/domain/radar_places/zones.py",
        "packages/core/application/services/open_place_bubble.py",
        "packages/infrastructure/radar_places/osm_rows.py",
        "apps/api/routes/admin_place_sources.py",
        "apps/api/routes/admin_ingestion.py",
        "scripts/radar/import_places.py",
        "scripts/radar/osm_pbf.py",
        "scripts/radar/overture_release.py",
        "scripts/radar/overture_store.py",
        "packages/infrastructure/radar_places/overture_mapping.py",
        "apps/admin_portal/app/jobs/page.tsx",
        "apps/admin_portal/app/jobs/actions.ts",
        "apps/admin_portal/components/place-zones-panel.tsx",
        "apps/admin_portal/components/place-countries-panel.tsx",
        "apps/admin_portal/components/place-sources-panel.tsx",
        "apps/admin_portal/components/geographic-center-picker.tsx",
        ".github/workflows/radar-places-import.yml",
    ]
    code = "\n".join((ROOT / name).read_text("utf-8") for name in files)
    assert not re.search(r"(?i)(radius|raggio|radii)\w*\s*(:\s*[\w\[\]]+\s*)?=\s*[\"\[({]*\d", code)
    assert not re.search(
        r"(?i)geofabrik\.de|overturemaps-us|RADAR_COUNTRIES|45\.46|kidney|confidence\w* = 0", code
    )
    assert not re.search(r"defaultValue=\"\d", code)
    migration = (ROOT / "supabase/migrations/20261231090000_place_zones.sql").read_text("utf-8")
    assert migration in (ROOT / "scripts/setup/supabase_schema.sql").read_text("utf-8")


def test_overture_snapshot_bubble_filters_local_rows_and_reuses_the_zone(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    from packages.infrastructure.radar_places import overture_snapshot

    rows = [
        {
            "id": key,
            "name": f"Clinica per animali {key}",
            "category": "veterinarian",
            "confidence": 0.95,
            "latitude": latitude,
            "longitude": -9.14,
            "license": "Apache-2.0",
        }
        for key, latitude in (("near", 38.72), ("far", 39.0), ("excluded", 38.73))
    ]
    load = Mock(return_value=rows)
    monkeypatch.setattr(overture_snapshot, "read_country_snapshot", load)
    db = Mock()
    selection = db.table.return_value.select.return_value
    selection.eq.return_value = selection
    selection.execute.return_value = SimpleNamespace(data=[{"source_id": "excluded"}])
    host = "https://twin.example.com"
    catalog = InMemoryRadarCatalogRepository()
    zones = InMemoryPlaceZonesRepository(catalog)
    zones.source = PlaceSource(
        key="snapshot-pt",
        name="Overture snapshot PT",
        kind="live",
        country="PT",
        url=f"{host}{overture_snapshot.OBJECT_PREFIX}2026-12-16.0/PT.json.gz",
    )
    zones.import_settings = PlaceImportSettings(
        bubble_enabled=True,
        bubble_radii_km=[5],
        bubble_valid_days=1,
        bubble_wait_hours=1,
        min_confidence=0.7,
    )
    service = OpenPlaceBubbleService(
        zones,
        catalog,
        lambda source, settings: overture_snapshot.OvertureSnapshotPlacesSource(
            db,
            source=source,
            supabase_url=host,
            min_confidence=settings.min_confidence,
        ),
    )
    centre = Coordinates(latitude=38.72, longitude=-9.14)
    cold = service.execute(owner_id="synthetic", point=centre)
    assert (cold.status, cold.place_count, cold.more) == ("imported", 1, False)
    assert [place.id for place in catalog.open_places] == ["overture|near"]
    assert catalog.open_places[0].license == "Apache-2.0"
    assert catalog.osm_places == [] and zones.country is None
    assert service.execute(owner_id="synthetic", point=centre).status == "covered"
    load.assert_called_once_with(db, "2026-12-16.0", "PT")


def test_overture_snapshot_rejects_another_storage_host() -> None:
    from packages.infrastructure.radar_places.overture_snapshot import (
        OBJECT_PREFIX,
        OvertureSnapshotPlacesSource,
    )

    db = Mock()
    source = PlaceSource(
        key="snapshot-pt",
        name="Overture snapshot PT",
        kind="live",
        country="PT",
        url=f"https://other.example.com{OBJECT_PREFIX}2026-12-16.0/PT.json.gz",
    )
    snapshot = OvertureSnapshotPlacesSource(
        db,
        source=source,
        supabase_url="https://twin.example.com",
        min_confidence=0.7,
    )
    with pytest.raises(ProviderError, match="Invalid Overture snapshot"):
        snapshot.fetch_places(
            RequestRadarPlacesIngestionInput(
                owner_id="synthetic",
                center_latitude=38.72,
                center_longitude=-9.14,
                radius_km=5,
                freshness_ttl_hours=24,
            )
        )
    assert db.mock_calls == []
