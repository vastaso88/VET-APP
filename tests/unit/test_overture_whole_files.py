"""The Overture importer downloads the release's place files whole, one at a
time, and reads them locally: no ranged requests in parallel, no network
from DuckDB."""

from __future__ import annotations

import importlib
import io
import sys
from pathlib import Path
from typing import Any

import pytest

from packages.core.domain.geo.countries import get_radar_country
from packages.infrastructure.radar_places.overture_mapping import build_overture_query

ROOT = Path(__file__).resolve().parents[2]

_LISTING = """<?xml version="1.0" encoding="UTF-8"?>
<ListBucketResult xmlns="http://s3.amazonaws.com/doc/2006-03-01/">
  <IsTruncated>{truncated}</IsTruncated>
  {token}
  <Contents><Key>release/r/theme=places/type=place/part-0.parquet</Key><Size>7</Size></Contents>
  <Contents><Key>release/r/theme=places/type=place/_SUCCESS</Key><Size>0</Size></Contents>
</ListBucketResult>"""


def _importer() -> Any:
    scripts = str(ROOT / "scripts" / "radar")
    if scripts not in sys.path:
        sys.path.insert(0, scripts)
    return importlib.import_module("import_overture_places")


def _listing(truncated: bool, token: str | None = None) -> bytes:
    tag = f"<NextContinuationToken>{token}</NextContinuationToken>" if token else ""
    return _LISTING.format(truncated="true" if truncated else "false", token=tag).encode()


def test_listing_keeps_parquet_files_and_follows_pages() -> None:
    importer = _importer()
    files, token = importer.parse_listing(_listing(truncated=True, token="abc"))
    assert [(item.name, item.size) for item in files] == [("part-0.parquet", 7)]
    assert token == "abc"
    assert importer.parse_listing(_listing(truncated=False))[1] is None


def test_files_are_downloaded_whole_one_request_each_and_kept(
    tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    importer = _importer()
    calls: list[tuple[str, Path | None]] = []

    def fake_request(url: str, target: Path | None = None) -> bytes:
        calls.append((url, target))
        if target is None:
            return _listing(truncated=False)
        target.write_bytes(b"PARQUET")  # 7 bytes, the listed size
        return b""

    monkeypatch.setattr(importer, "_paced_request", fake_request)
    (tmp_path / "r").mkdir()
    (tmp_path / "r" / "old.parquet").write_bytes(b"x")  # not in the listing

    folder = importer.download_release_files("r", tmp_path)

    assert [target for _, target in calls] == [None, folder / "part-0.parquet"]
    assert calls[1][0].startswith(importer.S3_BUCKET_URL + "/release/r/theme=places/")
    assert sorted(path.name for path in folder.iterdir()) == ["part-0.parquet"]

    calls.clear()
    importer.download_release_files("r", tmp_path)
    assert [target for _, target in calls] == [None]  # complete file: not asked again


def test_a_partial_download_leaves_nothing_behind(
    tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    importer = _importer()

    class _Broken(io.BytesIO):
        status = 200

        def read(self, size: int | None = -1) -> bytes:
            if self.tell() >= 4:
                raise TimeoutError
            return super().read(4)

        def __enter__(self) -> _Broken:
            return self

        def __exit__(self, *_: object) -> None:
            self.close()

    monkeypatch.setattr(importer, "LOCAL_DIR", tmp_path / "radar")
    monkeypatch.setattr(importer.time, "sleep", lambda _seconds: None)
    monkeypatch.setattr(importer, "urlopen", lambda *_a, **_k: _Broken(b"PARQUET-DATA"))
    target = tmp_path / "part-0.parquet"

    with pytest.raises(TimeoutError):
        importer._paced_request("https://bucket.example.com/part-0.parquet", target)

    assert not target.exists()
    assert not target.with_name("part-0.parquet.part").exists()
    log = (tmp_path / "radar" / "requests.log").read_text(encoding="utf-8")
    assert "bucket.example.com" in log and "TimeoutError" in log


def test_the_query_reads_local_files_and_duckdb_stays_offline(tmp_path: Path) -> None:
    duckdb = pytest.importorskip("duckdb")
    importer = _importer()
    paris = get_radar_country("FR")
    assert paris is not None
    folder = tmp_path / "r"
    folder.mkdir()
    duckdb.sql(
        """
        COPY (
          SELECT 'a' AS id, {'primary': 'Clinique'} AS names,
                 {'primary': 'veterinarian'} AS taxonomy, 0.9 AS confidence,
                 'open' AS operating_status,
                 {'xmin': 2.35, 'ymin': 48.85} AS bbox,
                 [{'freeform': '1 rue', 'locality': 'Paris', 'country': 'FR'}] AS addresses,
                 ['+33 1'] AS phones, ['https://example.com'] AS websites,
                 [{'license': 'CDLA-Permissive-2.0'}] AS sources
          UNION ALL
          SELECT 'b', {'primary': 'Tierarzt'}, {'primary': 'veterinarian'}, 0.9, 'open',
                 {'xmin': 2.35, 'ymin': 48.85},
                 [{'freeform': 'x', 'locality': 'x', 'country': 'DE'}], [], [], []
        ) TO '"""
        + (folder / "part-0.parquet").as_posix()
        + "' (FORMAT parquet)"
    )

    rows = importer.fetch_rows("r", paris, folder)

    assert [(row["id"], row["locality"], row["license"]) for row in rows] == [
        ("a", "Paris", "CDLA-Permissive-2.0")
    ]
    connection = importer._connect()
    autoload = connection.execute("SELECT current_setting('autoload_known_extensions')").fetchone()
    assert autoload == (False,)


def test_without_a_local_source_the_query_still_names_the_release_on_s3() -> None:
    country = get_radar_country("FR")
    assert country is not None
    assert "s3://overturemaps-us-west-2/release/r/" in build_overture_query("r", country)
    local = build_overture_query("r", country, source="C:/data/r/*.parquet")
    assert "s3://" not in local and "C:/data/r/*.parquet" in local
