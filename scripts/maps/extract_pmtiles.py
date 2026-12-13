"""Cut a region out of a remote PMTiles v3 archive (the Protomaps basemap), politely.

Plan: docs/features/mappe_mattonelle_proprie.md. Protomaps' download page asks
users not to point apps at its build URLs but to copy a region to their own
storage; its `pmtiles extract` tool does that, but runs many requests in
parallel and does not name itself, so it does not fit CLAUDE.md "Richieste a
siti esterni". This program does the same cut with the standard library only:

- one request at a time, User-Agent `QuokkaMaps/1.0`, at least 30 s plus a
  random wait of up to 15 s between two requests (HostTurns, shared with the
  radar importers), every request in `.local/radar/requests.log`;
- 403/429 stops the host (no retry, no other tool); a file that changes under
  us (ETag, HTTP 412) stops the run;
- neighbouring pieces are joined into few large Range requests (`--max-gap`,
  `--max-request`), so a country is tens of requests, not thousands;
- `--dry-run` reads only the header and the directories: it prints the exact
  size and the number of requests before anything big is downloaded.

Only OpenStreetMap-derived basemap data goes into the output (ODbL produced
work, OpenStreetMap attribution required): never add our own data to it.

    uv run python scripts/maps/extract_pmtiles.py \\
        --source https://build.protomaps.com/YYYYMMDD.pmtiles \\
        --bbox 6.6,35.4,18.6,47.1 --maxzoom 14 --out E:/tmp/mappe/italia.pmtiles --dry-run
"""

from __future__ import annotations

import argparse
import bisect
import gzip
import json
import math
import struct
import sys
import time
from collections.abc import Callable, Iterable
from dataclasses import astuple, dataclass, replace
from datetime import UTC, datetime
from pathlib import Path
from typing import Any, Protocol
from urllib import error, request
from urllib.parse import urlsplit

ROOT = Path(__file__).resolve().parents[2]
for _path in (str(ROOT), str(ROOT / "scripts" / "radar")):
    if _path not in sys.path:
        sys.path.insert(0, _path)

from request_log import (  # type: ignore[import-not-found]  # noqa: E402
    LOG_NAME,
    STOP_STATUSES,
    HostStoppedError,
    HostTurns,
    log_request,
)

USER_AGENT = "QuokkaMaps/1.0 (+https://quokkapet.net; ritaglio mappa di base)"
LOCAL_DIR = ROOT / ".local" / "radar"

HEADER_LENGTH = 127
ROOT_MAX = 16384  # header + root directory always fit in the first 16 KiB
MAGIC = b"PMTiles"
VERSION = 3
COMPRESSION_NONE = 1
COMPRESSION_GZIP = 2
DEFAULT_MAX_GAP = 4 * 1024 * 1024
DEFAULT_MAX_REQUEST = 64 * 1024 * 1024
DEFAULT_MAX_REQUESTS = 400


class ExtractError(Exception):
    """The run cannot go on (bad archive, changed file, too many requests)."""


# ---------------------------------------------------------------- format


@dataclass(frozen=True)
class Header:
    root_offset: int
    root_length: int
    metadata_offset: int
    metadata_length: int
    leaf_offset: int
    leaf_length: int
    data_offset: int
    data_length: int
    addressed_tiles: int
    tile_entries: int
    tile_contents: int
    clustered: bool
    internal_compression: int
    tile_compression: int
    tile_type: int
    min_zoom: int
    max_zoom: int
    min_lon_e7: int
    min_lat_e7: int
    max_lon_e7: int
    max_lat_e7: int
    center_zoom: int
    center_lon_e7: int
    center_lat_e7: int


_HEADER_STRUCT = struct.Struct("<7sB QQ QQ QQ QQ QQQ BBBB BB iiii B ii")
assert _HEADER_STRUCT.size == HEADER_LENGTH


def parse_header(data: bytes) -> Header:
    if len(data) < HEADER_LENGTH:
        raise ExtractError("archivio troppo corto per l'intestazione PMTiles")
    fields = _HEADER_STRUCT.unpack_from(data)
    if fields[0] != MAGIC:
        raise ExtractError("non è un archivio PMTiles")
    if fields[1] != VERSION:
        raise ExtractError(f"PMTiles versione {fields[1]}: serve la 3")
    values = list(fields[2:])
    values[11] = bool(values[11])
    return Header(*values)


def serialize_header(header: Header) -> bytes:
    values = list(astuple(header))
    values[11] = int(values[11])
    return _HEADER_STRUCT.pack(MAGIC, VERSION, *values)


@dataclass(frozen=True)
class Entry:
    """A directory entry: run_length 0 points to a leaf directory."""

    tile_id: int
    offset: int
    length: int
    run_length: int


def _read_varint(data: bytes, pos: int) -> tuple[int, int]:
    value = shift = 0
    while True:
        if pos >= len(data):
            raise ExtractError("directory troncata")
        byte = data[pos]
        pos += 1
        value |= (byte & 0x7F) << shift
        if byte < 0x80:
            return value, pos
        shift += 7


def _write_varint(out: bytearray, value: int) -> None:
    while value >= 0x80:
        out.append((value & 0x7F) | 0x80)
        value >>= 7
    out.append(value)


def deserialize_directory(data: bytes) -> list[Entry]:
    count, pos = _read_varint(data, 0)
    ids: list[int] = []
    last = 0
    for _ in range(count):
        delta, pos = _read_varint(data, pos)
        last += delta
        ids.append(last)
    runs = []
    for _ in range(count):
        run, pos = _read_varint(data, pos)
        runs.append(run)
    lengths = []
    for _ in range(count):
        length, pos = _read_varint(data, pos)
        lengths.append(length)
    entries: list[Entry] = []
    for i in range(count):
        raw, pos = _read_varint(data, pos)
        if raw == 0 and i > 0:
            offset = entries[i - 1].offset + entries[i - 1].length
        else:
            offset = raw - 1
        entries.append(Entry(ids[i], offset, lengths[i], runs[i]))
    return entries


def serialize_directory(entries: list[Entry]) -> bytes:
    out = bytearray()
    _write_varint(out, len(entries))
    last = 0
    for entry in entries:
        _write_varint(out, entry.tile_id - last)
        last = entry.tile_id
    for entry in entries:
        _write_varint(out, entry.run_length)
    for entry in entries:
        _write_varint(out, entry.length)
    for i, entry in enumerate(entries):
        previous = entries[i - 1] if i > 0 else None
        if previous is not None and entry.offset == previous.offset + previous.length:
            _write_varint(out, 0)
        else:
            _write_varint(out, entry.offset + 1)
    return bytes(out)


def decompress(data: bytes, compression: int) -> bytes:
    if compression == COMPRESSION_NONE:
        return data
    if compression == COMPRESSION_GZIP:
        return gzip.decompress(data)
    raise ExtractError(f"compressione interna {compression} non gestita (solo nessuna o gzip)")


def compress(data: bytes) -> bytes:
    return gzip.compress(data, compresslevel=9, mtime=0)


# ---------------------------------------------------------------- tiles


def zxy_to_tile_id(z: int, x: int, y: int) -> int:
    """Hilbert tile id of the PMTiles v3 spec: all tiles of lower zooms first."""
    if z > 31 or not (0 <= x < (1 << z) and 0 <= y < (1 << z)):
        raise ValueError(f"tile fuori dai limiti: {z}/{x}/{y}")
    acc = ((1 << (2 * z)) - 1) // 3
    s = 1 << z >> 1
    while s > 0:
        rx = 1 if x & s else 0
        ry = 1 if y & s else 0
        acc += s * s * ((3 * rx) ^ ry)
        if ry == 0:
            if rx == 1:
                x = s - 1 - (x & (s - 1))
                y = s - 1 - (y & (s - 1))
            else:
                x &= s - 1
                y &= s - 1
            x, y = y, x
        else:
            x &= s - 1
            y &= s - 1
        s >>= 1
    return acc


@dataclass(frozen=True)
class BBox:
    min_lon: float
    min_lat: float
    max_lon: float
    max_lat: float

    @classmethod
    def parse(cls, text: str) -> BBox:
        parts = [float(p) for p in text.split(",")]
        if len(parts) != 4:
            raise ValueError("--bbox vuole quattro numeri: lon_min,lat_min,lon_max,lat_max")
        box = cls(*parts)
        if not (
            -180 <= box.min_lon < box.max_lon <= 180 and -85 <= box.min_lat < box.max_lat <= 85
        ):
            raise ValueError("--bbox fuori dai limiti o invertito")
        return box


def _tile_x(lon: float, z: int) -> int:
    n = 1 << z
    return min(n - 1, max(0, int((lon + 180.0) / 360.0 * n)))


def _tile_y(lat: float, z: int) -> int:
    n = 1 << z
    rad = math.radians(lat)
    y = (1.0 - math.asinh(math.tan(rad)) / math.pi) / 2.0 * n
    return min(n - 1, max(0, int(y)))


def wanted_tile_ids(box: BBox, min_zoom: int, max_zoom: int) -> list[int]:
    ids: list[int] = []
    for z in range(min_zoom, max_zoom + 1):
        x0, x1 = _tile_x(box.min_lon, z), _tile_x(box.max_lon, z)
        y0, y1 = _tile_y(box.max_lat, z), _tile_y(box.min_lat, z)
        ids.extend(zxy_to_tile_id(z, x, y) for x in range(x0, x1 + 1) for y in range(y0, y1 + 1))
    ids.sort()
    return ids


def _any_between(sorted_ids: list[int], start: int, end: int) -> bool:
    """Is there a wanted id in [start, end)?"""
    i = bisect.bisect_left(sorted_ids, start)
    return i < len(sorted_ids) and sorted_ids[i] < end


def coalesce(
    spans: Iterable[tuple[int, int]], max_gap: int, max_request: int
) -> list[tuple[int, int]]:
    """Joins (offset, length) spans into few reads: a gap up to `max_gap` is
    read and thrown away, a read never grows past `max_request` (a single span
    longer than that is read alone)."""
    reads: list[tuple[int, int]] = []
    for offset, length in sorted(set(spans)):
        if reads:
            start, size = reads[-1]
            end = start + size
            new_end = max(end, offset + length)
            if offset - end <= max_gap and new_end - start <= max_request:
                reads[-1] = (start, new_end - start)
                continue
        reads.append((offset, length))
    return reads


# ---------------------------------------------------------------- reading


class RangeSource(Protocol):
    requests: int

    def read(self, offset: int, length: int) -> bytes: ...


class HttpRangeSource:
    """One Range request at a time, named, paced and logged."""

    def __init__(
        self,
        url: str,
        *,
        turns: HostTurns,
        log_path: Path,
        max_requests: int,
        opener: Callable[..., Any] = request.urlopen,
        sleep: Callable[[float], None] = time.sleep,
    ) -> None:
        self.url = url
        self.host = urlsplit(url).hostname or ""
        self._turns = turns
        self._log_path = log_path
        self._max_requests = max_requests
        self._opener = opener
        self._sleep = sleep
        self._etag: str | None = None
        self.requests = 0
        self.bytes_read = 0

    def read(self, offset: int, length: int) -> bytes:
        if reason := self._turns.stopped_reason(self.host):
            raise HostStoppedError(self.host, reason)
        if self.requests >= self._max_requests:
            raise ExtractError(
                f"limite di {self._max_requests} richieste raggiunto (--max-requests)"
            )
        self._sleep(self._turns.seconds_to_wait(self.host))
        end = offset + length - 1
        headers = {"User-Agent": USER_AGENT, "Range": f"bytes={offset}-{end}"}
        if self._etag:
            headers["If-Match"] = self._etag
        started = datetime.now(UTC).isoformat(timespec="seconds")
        self.requests += 1
        try:
            asked = request.Request(self.url, headers=headers)
            with self._opener(asked, timeout=180) as answer:
                status = int(answer.status)
                body = bytes(answer.read())
                etag = answer.headers.get("ETag")
        except error.HTTPError as exc:
            self._log(started, f"GET {exc.code} bytes={offset}-{end}")
            if exc.code in STOP_STATUSES:
                self._turns.stop(self.host, f"HTTP {exc.code}")
                raise HostStoppedError(self.host, f"HTTP {exc.code}") from None
            if exc.code == 412:
                raise ExtractError(
                    "il file è cambiato durante la lettura (ETag): rilanciare"
                ) from None
            raise ExtractError(f"HTTP {exc.code}") from None
        except (error.URLError, TimeoutError, OSError) as exc:
            self._log(started, f"errore di rete {type(exc).__name__}")
            raise ExtractError(f"errore di rete: {type(exc).__name__}") from None
        finally:
            self._turns.record(self.host)
        self._log(started, f"GET {status} bytes={offset}-{end}")
        if status != 206:
            raise ExtractError(
                f"risposta {status} invece di 206: il server non serve parti del file"
            )
        if self._etag is None and etag:
            self._etag = etag
        if len(body) != length:
            raise ExtractError(f"ricevuti {len(body)} byte invece di {length}")
        self.bytes_read += len(body)
        return body

    def _log(self, started: str, outcome: str) -> None:
        log_request(
            self._log_path, user_agent=USER_AGENT, url=self.url, outcome=outcome, started=started
        )


@dataclass
class Plan:
    header: Header
    metadata: bytes  # decompressed JSON
    entries: list[Entry]  # output entries, source offsets, sorted by tile id
    data_reads: list[tuple[int, int]]  # coalesced reads inside the tile data section

    @property
    def unique_blobs(self) -> list[tuple[int, int]]:
        return sorted({(e.offset, e.length) for e in self.entries})

    @property
    def data_bytes(self) -> int:
        return sum(length for _, length in self.unique_blobs)

    @property
    def read_bytes(self) -> int:
        return sum(length for _, length in self.data_reads)


def _clip(entry: Entry, wanted: list[int]) -> list[Entry]:
    """The wanted part of a tile entry, as runs of consecutive tile ids."""
    out: list[Entry] = []
    i = bisect.bisect_left(wanted, entry.tile_id)
    end = entry.tile_id + entry.run_length
    while i < len(wanted) and wanted[i] < end:
        start = wanted[i]
        j = i
        while j + 1 < len(wanted) and wanted[j + 1] == wanted[j] + 1 and wanted[j + 1] < end:
            j += 1
        out.append(Entry(start, entry.offset, entry.length, j - i + 1))
        i = j + 1
    return out


def plan_extract(
    source: RangeSource,
    box: BBox,
    min_zoom: int,
    max_zoom: int,
    *,
    max_gap: int = DEFAULT_MAX_GAP,
    max_request: int = DEFAULT_MAX_REQUEST,
) -> Plan:
    """Reads header, metadata and the directories that cover `box`."""
    first = source.read(0, ROOT_MAX)
    header = parse_header(first)
    min_zoom = max(min_zoom, header.min_zoom)
    max_zoom = min(max_zoom, header.max_zoom)
    if min_zoom > max_zoom:
        raise ExtractError("nessuno zoom in comune con l'archivio")
    internal = header.internal_compression

    def section(offset: int, length: int) -> bytes:
        if offset + length <= len(first):
            return first[offset : offset + length]
        return source.read(offset, length)

    root = deserialize_directory(
        decompress(section(header.root_offset, header.root_length), internal)
    )
    metadata = decompress(section(header.metadata_offset, header.metadata_length), internal)
    wanted = wanted_tile_ids(box, min_zoom, max_zoom)

    tiles: list[Entry] = []
    # (entries of one directory, tile id where the next sibling starts)
    level: list[tuple[list[Entry], int]] = [(root, 1 << 62)]
    while level:
        leaves: list[tuple[Entry, int]] = []
        for entries, upper in level:
            for i, entry in enumerate(entries):
                if entry.run_length > 0:
                    if _any_between(wanted, entry.tile_id, entry.tile_id + entry.run_length):
                        tiles.extend(_clip(entry, wanted))
                    continue
                end = entries[i + 1].tile_id if i + 1 < len(entries) else upper
                if _any_between(wanted, entry.tile_id, end):
                    leaves.append((entry, end))
        level = []
        if not leaves:
            break
        spans = [(e.offset, e.length) for e, _ in leaves]
        chunks: dict[int, bytes] = {}
        for offset, length in coalesce(spans, max_gap, max_request):
            chunks[offset] = source.read(header.leaf_offset + offset, length)
        starts = sorted(chunks)
        for entry, end in leaves:
            start = starts[bisect.bisect_right(starts, entry.offset) - 1]
            blob = chunks[start][entry.offset - start : entry.offset - start + entry.length]
            level.append((deserialize_directory(decompress(blob, internal)), end))

    tiles.sort(key=lambda e: e.tile_id)
    reads = coalesce(((e.offset, e.length) for e in tiles), max_gap, max_request)
    narrowed = replace(header, min_zoom=min_zoom, max_zoom=max_zoom)
    return Plan(narrowed, metadata, tiles, reads)


# ---------------------------------------------------------------- writing


def build_directories(entries: list[Entry]) -> tuple[bytes, bytes]:
    """Root directory and leaf directories (gzip), like the reference writer:
    everything in the root if it fits, otherwise leaves of growing size."""
    root_room = ROOT_MAX - HEADER_LENGTH
    if len(entries) < 16384:
        root = compress(serialize_directory(entries))
        if len(root) <= root_room:
            return root, b""
    leaf_size = 4096
    while True:
        root_entries: list[Entry] = []
        leaves = bytearray()
        for i in range(0, len(entries), leaf_size):
            chunk = entries[i : i + leaf_size]
            blob = compress(serialize_directory(chunk))
            root_entries.append(Entry(chunk[0].tile_id, len(leaves), len(blob), 0))
            leaves += blob
        root = compress(serialize_directory(root_entries))
        if len(root) <= root_room:
            return root, bytes(leaves)
        leaf_size *= 2


def write_extract(
    source: RangeSource, plan: Plan, box: BBox, out: Path, note: dict[str, object]
) -> Path:
    """Downloads the planned reads and writes the new archive to `out`."""
    blobs = plan.unique_blobs
    new_offset: dict[int, int] = {}
    out.parent.mkdir(parents=True, exist_ok=True)
    data_path = out.with_name(out.name + ".dati.tmp")
    written = 0
    with data_path.open("wb") as data:
        b = 0
        for start, length in plan.data_reads:
            chunk = source.read(plan.header.data_offset + start, length)
            while b < len(blobs) and blobs[b][0] < start + length:
                offset, size = blobs[b]
                if offset < start:
                    raise ExtractError("pezzo fuori dalla lettura: piano incoerente")
                data.write(chunk[offset - start : offset - start + size])
                new_offset[offset] = written
                written += size
                b += 1
        if b != len(blobs):
            raise ExtractError("mancano pezzi di mattonelle: piano incoerente")

    entries = [replace(e, offset=new_offset[e.offset]) for e in plan.entries]
    clustered = True
    end = 0
    for entry in entries:
        if entry.offset >= end:
            if entry.offset != end:
                clustered = False
            end = entry.offset + entry.length
    root, leaves = build_directories(entries)
    meta = json.loads(plan.metadata.decode("utf-8")) if plan.metadata else {}
    if isinstance(meta, dict):
        meta["quokka_extract"] = note
    metadata = compress(json.dumps(meta, ensure_ascii=False).encode("utf-8"))

    h = plan.header
    root_offset = HEADER_LENGTH
    metadata_offset = root_offset + len(root)
    leaf_offset = metadata_offset + len(metadata)
    data_offset = leaf_offset + len(leaves)
    zoom = max(h.min_zoom, min(h.max_zoom, 6))
    header = replace(
        h,
        root_offset=root_offset,
        root_length=len(root),
        metadata_offset=metadata_offset,
        metadata_length=len(metadata),
        leaf_offset=leaf_offset,
        leaf_length=len(leaves),
        data_offset=data_offset,
        data_length=written,
        addressed_tiles=sum(e.run_length for e in entries),
        tile_entries=len(entries),
        tile_contents=len(blobs),
        clustered=clustered,
        internal_compression=COMPRESSION_GZIP,
        min_lon_e7=round(max(box.min_lon, h.min_lon_e7 / 1e7) * 1e7),
        min_lat_e7=round(max(box.min_lat, h.min_lat_e7 / 1e7) * 1e7),
        max_lon_e7=round(min(box.max_lon, h.max_lon_e7 / 1e7) * 1e7),
        max_lat_e7=round(min(box.max_lat, h.max_lat_e7 / 1e7) * 1e7),
        center_zoom=zoom,
        center_lon_e7=round((box.min_lon + box.max_lon) / 2 * 1e7),
        center_lat_e7=round((box.min_lat + box.max_lat) / 2 * 1e7),
    )
    with out.open("wb") as target:
        target.write(serialize_header(header))
        target.write(root)
        target.write(metadata)
        target.write(leaves)
        with data_path.open("rb") as data:
            while block := data.read(8 * 1024 * 1024):
                target.write(block)
    data_path.unlink()
    return out


# ---------------------------------------------------------------- command


def _mb(n: int) -> str:
    return f"{n / 1024 / 1024:,.1f} MB"


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0] if __doc__ else None)
    parser.add_argument(
        "--source", required=True, help="indirizzo dell'archivio PMTiles di origine"
    )
    parser.add_argument("--bbox", required=True, help="lon_min,lat_min,lon_max,lat_max")
    parser.add_argument("--minzoom", type=int, default=0)
    parser.add_argument("--maxzoom", type=int, default=14)
    parser.add_argument("--out", type=Path, help="file di arrivo (fuori dal repository)")
    parser.add_argument("--dry-run", action="store_true", help="legge solo indice e directory")
    parser.add_argument("--max-gap", type=int, default=DEFAULT_MAX_GAP)
    parser.add_argument("--max-request", type=int, default=DEFAULT_MAX_REQUEST)
    parser.add_argument("--max-requests", type=int, default=DEFAULT_MAX_REQUESTS)
    args = parser.parse_args(argv)

    if not args.source.startswith("https://"):
        parser.error("--source deve essere un indirizzo https")
    box = BBox.parse(args.bbox)
    if not args.dry_run:
        if args.out is None:
            parser.error("--out serve se non è una prova (--dry-run)")
        if ROOT in args.out.resolve().parents:
            parser.error("--out va fuori dal repository (il file pesa gigabyte)")

    source = HttpRangeSource(
        args.source,
        turns=HostTurns(LOCAL_DIR),
        log_path=LOCAL_DIR / LOG_NAME,
        max_requests=args.max_requests,
    )
    try:
        plan = plan_extract(
            source,
            box,
            args.minzoom,
            args.maxzoom,
            max_gap=args.max_gap,
            max_request=args.max_request,
        )
        print(
            f"zoom {plan.header.min_zoom}-{plan.header.max_zoom}: {len(plan.entries)} voci, "
            f"{len(plan.unique_blobs)} mattonelle distinte, {_mb(plan.data_bytes)} di mattonelle; "
            f"da scaricare {_mb(plan.read_bytes)} in {len(plan.data_reads)} richieste "
            f"(richieste fatte finora: {source.requests})"
        )
        if args.dry_run:
            return 0
        note: dict[str, object] = {
            "fonte": args.source,
            "bbox": args.bbox,
            "zoom": f"{plan.header.min_zoom}-{plan.header.max_zoom}",
            "data": datetime.now(UTC).date().isoformat(),
            "licenza": "ODbL, © OpenStreetMap (produced work della mappa di base Protomaps)",
        }
        out = write_extract(source, plan, box, args.out, note)
        print(f"scritto {out} ({_mb(out.stat().st_size)}); richieste totali: {source.requests}")
        return 0
    except (ExtractError, HostStoppedError) as exc:
        print(f"fermo: {exc}", file=sys.stderr)
        return 1


if __name__ == "__main__":
    raise SystemExit(main())
