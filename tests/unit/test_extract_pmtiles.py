"""The polite PMTiles cutter (scripts/maps/extract_pmtiles.py; plan in
docs/features/mappe_mattonelle_proprie.md). No network: a synthetic archive in memory."""

from __future__ import annotations

import importlib
import io
import itertools
import json
import sys
import time
from pathlib import Path
from typing import Any
from urllib import error

import pytest

ROOT = Path(__file__).resolve().parents[2]


def _load() -> Any:
    folder = str(ROOT / "scripts" / "maps")
    if folder not in sys.path:
        sys.path.insert(0, folder)
    return importlib.import_module("extract_pmtiles")


px = _load()
ITALY = px.BBox(6.6, 35.4, 18.6, 47.1)


class BytesSource:
    """An archive in memory that counts the reads like the HTTP source."""

    def __init__(self, data: bytes) -> None:
        self.data = data
        self.requests = 0

    def read(self, offset: int, length: int) -> bytes:
        self.requests += 1
        return self.data[offset : offset + length]


def _payload(z: int, x: int, y: int) -> bytes:
    # Every tile of zoom 6 south of the equator is "sea": one shared payload (a run).
    if z == 6 and y >= 32:
        return b"sea"
    return f"t{z}/{x}/{y}".encode()


def _archive(max_zoom: int = 7) -> tuple[bytes, dict[int, bytes]]:
    """A world archive, zoom 0..max_zoom, deduplicated and run-length encoded like the
    real ones; with zoom 7 it has more than 16384 entries, so it needs leaf directories."""
    tiles = {
        px.zxy_to_tile_id(z, x, y): _payload(z, x, y)
        for z in range(max_zoom + 1)
        for x in range(1 << z)
        for y in range(1 << z)
    }
    entries: list[Any] = []
    data = bytearray()
    seen: dict[bytes, int] = {}
    for tile_id in sorted(tiles):
        blob = tiles[tile_id]
        last = entries[-1] if entries else None
        if last is not None and blob in seen and seen[blob] == last.offset:
            if last.tile_id + last.run_length == tile_id:
                entries[-1] = px.Entry(last.tile_id, last.offset, last.length, last.run_length + 1)
                continue
        if blob not in seen:
            seen[blob] = len(data)
            data += blob
        entries.append(px.Entry(tile_id, seen[blob], len(blob), 1))
    root, leaves = px.build_directories(entries)
    metadata = px.compress(json.dumps({"attribution": "© OpenStreetMap"}).encode())
    root_offset = px.HEADER_LENGTH
    header = px.Header(
        root_offset=root_offset,
        root_length=len(root),
        metadata_offset=root_offset + len(root),
        metadata_length=len(metadata),
        leaf_offset=root_offset + len(root) + len(metadata),
        leaf_length=len(leaves),
        data_offset=root_offset + len(root) + len(metadata) + len(leaves),
        data_length=len(data),
        addressed_tiles=len(tiles),
        tile_entries=len(entries),
        tile_contents=len(seen),
        clustered=True,
        internal_compression=px.COMPRESSION_GZIP,
        tile_compression=px.COMPRESSION_GZIP,
        tile_type=1,
        min_zoom=0,
        max_zoom=max_zoom,
        min_lon_e7=-1800000000,
        min_lat_e7=-850000000,
        max_lon_e7=1800000000,
        max_lat_e7=850000000,
        center_zoom=0,
        center_lon_e7=0,
        center_lat_e7=0,
    )
    archive = px.serialize_header(header) + root + metadata + leaves + bytes(data)
    return archive, tiles


def _all_tiles(archive: bytes) -> dict[int, bytes]:
    """Every tile of an archive, read back through the cutter's own planner."""
    source = BytesSource(archive)
    world = px.BBox(-180, -85, 180, 85)
    header = px.parse_header(archive)
    plan = px.plan_extract(source, world, header.min_zoom, header.max_zoom)
    base = header.data_offset
    out: dict[int, bytes] = {}
    for entry in plan.entries:
        blob = archive[base + entry.offset : base + entry.offset + entry.length]
        for tile_id in range(entry.tile_id, entry.tile_id + entry.run_length):
            out[tile_id] = blob
    return out


# ---------------------------------------------------------------- format


@pytest.mark.parametrize(
    ("zxy", "tile_id"),
    [
        ((0, 0, 0), 0),
        ((1, 0, 0), 1),
        ((1, 0, 1), 2),
        ((1, 1, 1), 3),
        ((1, 1, 0), 4),
        ((2, 0, 0), 5),
    ],
)
def test_tile_ids_follow_the_pmtiles_spec(zxy: tuple[int, int, int], tile_id: int) -> None:
    assert px.zxy_to_tile_id(*zxy) == tile_id


def test_tile_ids_walk_a_hilbert_curve() -> None:
    z = 5
    where = {px.zxy_to_tile_id(z, x, y): (x, y) for x in range(32) for y in range(32)}
    base = (4**z - 1) // 3
    assert sorted(where) == list(range(base, base + 4**z))
    for tile_id in range(base, base + 4**z - 1):
        (x1, y1), (x2, y2) = where[tile_id], where[tile_id + 1]
        assert abs(x1 - x2) + abs(y1 - y2) == 1


def test_directories_and_header_survive_a_round_trip() -> None:
    entries = [
        px.Entry(0, 0, 10, 1),
        px.Entry(1, 10, 5, 3),  # contiguous: written as offset 0
        px.Entry(9, 0, 10, 1),  # points back to a shared tile
        px.Entry(400, 123456789, 70000, 0),  # a leaf
    ]
    assert px.deserialize_directory(px.serialize_directory(entries)) == entries
    archive, _ = _archive(max_zoom=3)
    header = px.parse_header(archive)
    assert px.parse_header(px.serialize_header(header)) == header


def test_a_big_directory_is_split_into_leaves_and_the_root_fits() -> None:
    entries = [px.Entry(i, i * 10, 10, 1) for i in range(40000)]
    root, leaves = px.build_directories(entries)
    assert len(root) <= px.ROOT_MAX - px.HEADER_LENGTH and leaves
    children = px.deserialize_directory(px.decompress(root, px.COMPRESSION_GZIP))
    assert all(child.run_length == 0 for child in children)


def test_coalesce_joins_close_pieces_and_caps_each_read() -> None:
    spans = [(0, 10), (15, 10), (1000, 10), (1012, 10), (1012, 10)]
    assert px.coalesce(spans, max_gap=5, max_request=10_000) == [(0, 25), (1000, 22)]
    assert px.coalesce(spans, max_gap=10_000, max_request=30) == [(0, 25), (1000, 22)]
    assert px.coalesce([(0, 50)], max_gap=0, max_request=10) == [(0, 50)]


def test_wanted_tiles_cover_italy_and_nothing_far_away() -> None:
    wanted = set(px.wanted_tile_ids(ITALY, 0, 10))
    rome = (10, int((12.5 + 180) / 360 * 1024), 380)  # Rome at zoom 10: y ~ 380
    assert px.zxy_to_tile_id(*rome) in wanted
    new_york = (10, 301, 384)
    assert px.zxy_to_tile_id(*new_york) not in wanted


# ---------------------------------------------------------------- cutting


def test_the_cut_holds_exactly_the_tiles_of_the_box(tmp_path: Path) -> None:
    archive, tiles = _archive()
    source = BytesSource(archive)
    plan = px.plan_extract(source, ITALY, 0, 7, max_gap=256, max_request=4096)
    out = px.write_extract(source, plan, ITALY, tmp_path / "italia.pmtiles", {"fonte": "test"})

    cut = out.read_bytes()
    header = px.parse_header(cut)
    assert (header.min_zoom, header.max_zoom) == (0, 7)
    assert header.min_lon_e7 == 66000000 and header.max_lat_e7 == 471000000
    got = _all_tiles(cut)
    wanted = px.wanted_tile_ids(ITALY, 0, 7)
    assert sorted(got) == wanted
    assert all(got[tile_id] == tiles[tile_id] for tile_id in wanted)
    assert header.addressed_tiles == len(wanted)
    meta = json.loads(px.decompress(cut[header.metadata_offset :][: header.metadata_length], 2))
    assert meta["attribution"] == "© OpenStreetMap" and meta["quokka_extract"] == {"fonte": "test"}
    assert not (tmp_path / "italia.pmtiles.dati.tmp").exists()


def test_a_shared_sea_tile_is_stored_once(tmp_path: Path) -> None:
    archive, _ = _archive()
    south = px.BBox(-30, -60, 30, -10)
    source = BytesSource(archive)
    plan = px.plan_extract(source, south, 6, 6)
    assert {(e.offset, e.length) for e in plan.entries} == {plan.unique_blobs[0]}
    out = px.write_extract(source, plan, south, tmp_path / "sud.pmtiles", {})
    got = _all_tiles(out.read_bytes())
    assert set(got.values()) == {b"sea"} and len(got) == len(px.wanted_tile_ids(south, 6, 6))


def test_the_dry_run_reads_only_directories_and_few_pieces() -> None:
    archive, _ = _archive()
    source = BytesSource(archive)
    plan = px.plan_extract(source, ITALY, 0, 7)
    # header + root in one read, then the leaves joined in few reads; no tile data yet.
    assert source.requests <= 3
    assert plan.read_bytes >= plan.data_bytes > 0


def test_zooms_outside_the_archive_are_refused() -> None:
    archive, _ = _archive(max_zoom=3)
    with pytest.raises(px.ExtractError, match="zoom"):
        px.plan_extract(BytesSource(archive), ITALY, 5, 6)


# ---------------------------------------------------------------- the polite HTTP source


class _Answer:
    def __init__(self, status: int, body: bytes, etag: str = '"v1"') -> None:
        self.status = status
        self._body = body
        self.headers = {"ETag": etag}

    def read(self) -> bytes:
        return self._body

    def __enter__(self) -> _Answer:
        return self

    def __exit__(self, *exc: object) -> None:
        return None


def _http_source(tmp_path: Path, opener: Any, waits: list[float], clock: Any = time.time) -> Any:
    return px.HttpRangeSource(
        "https://build.example.org/20261210.pmtiles",
        turns=px.HostTurns(tmp_path, clock=clock, jitter=lambda: 0.0),
        log_path=tmp_path / "requests.log",
        max_requests=3,
        opener=opener,
        sleep=waits.append,
    )


def test_each_request_is_named_paced_ranged_and_logged(tmp_path: Path) -> None:
    asked: list[Any] = []

    def opener(req: Any, timeout: float) -> _Answer:
        asked.append(req)
        start, end = (int(n) for n in req.get_header("Range").split("=")[1].split("-"))
        return _Answer(206, b"x" * (end - start + 1))

    waits: list[float] = []
    source = _http_source(tmp_path, opener, waits)
    assert source.read(0, 100) == b"x" * 100
    assert source.read(500, 10) == b"x" * 10
    first, second = asked
    assert first.get_header("User-agent").startswith("Quokka")
    assert first.get_header("Range") == "bytes=0-99"
    assert second.get_header("If-match") == '"v1"'  # the same file, or stop
    assert waits[0] == 0 and waits[1] > 29  # 30 s from the end of the first request
    lines = [json.loads(line) for line in (tmp_path / "requests.log").read_text().splitlines()]
    assert [line["esito"] for line in lines] == ["GET 206 bytes=0-99", "GET 206 bytes=500-509"]
    assert all(line["nome"] == "QuokkaMaps/1.0" for line in lines)
    source.read(0, 1)
    with pytest.raises(px.ExtractError, match="limite"):
        source.read(0, 1)


def test_429_stops_the_host_for_good(tmp_path: Path) -> None:
    def opener(req: Any, timeout: float) -> _Answer:
        raise error.HTTPError(req.full_url, 429, "Too Many Requests", {}, io.BytesIO())  # type: ignore[arg-type]

    source = _http_source(tmp_path, opener, [])
    with pytest.raises(px.HostStoppedError):
        source.read(0, 10)
    again = _http_source(tmp_path, lambda *a, **k: pytest.fail("contacted again"), [])
    with pytest.raises(px.HostStoppedError):
        again.read(0, 10)


@pytest.mark.parametrize(("status", "message"), [(200, "206"), (412, "cambiato")])
def test_a_whole_file_answer_or_a_changed_file_stops_the_run(
    tmp_path: Path, status: int, message: str
) -> None:
    def opener(req: Any, timeout: float) -> _Answer:
        if status == 412:
            raise error.HTTPError(req.full_url, 412, "Precondition Failed", {}, io.BytesIO())  # type: ignore[arg-type]
        return _Answer(status, b"x" * 10)

    with pytest.raises(px.ExtractError, match=message):
        _http_source(tmp_path, opener, []).read(0, 10)


def test_the_command_keeps_the_big_file_out_of_the_repository(tmp_path: Path) -> None:
    common = ["--source", "https://build.example.org/x.pmtiles", "--bbox", "6.6,35.4,18.6,47.1"]
    with pytest.raises(SystemExit):
        px.main([*common, "--out", str(ROOT / "italia.pmtiles")])
    with pytest.raises(SystemExit):
        px.main(["--source", "http://build.example.org/x.pmtiles", "--bbox", "6,35,18,47"])
    with pytest.raises(SystemExit):
        px.main(common)  # no --out and no --dry-run


def test_the_first_request_waits_exactly_zero_with_a_clock_that_moves(tmp_path: Path) -> None:
    ticks = itertools.count(1000.0, 0.001)
    waits: list[float] = []
    source = _http_source(
        tmp_path, lambda _req, timeout: _Answer(206, b"x" * 100), waits, lambda: next(ticks)
    )
    source.read(0, 100)
    assert waits == [0]
