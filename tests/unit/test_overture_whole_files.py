"""The Overture importer downloads the release's place files whole, one at a
time, and reads them locally: no ranged requests in parallel, no network
from DuckDB."""

from __future__ import annotations

import importlib
import io
import sys
from pathlib import Path
from typing import Any
from unittest.mock import Mock

import pytest

from packages.infrastructure.radar_places.overture_mapping import build_overture_query

ROOT = Path(__file__).resolve().parents[2]

BUCKET = "https://bucket.example.com"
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
    return importlib.import_module("overture_release")


def _listing(truncated: bool, token: str | None = None) -> bytes:
    tag = f"<NextContinuationToken>{token}</NextContinuationToken>" if token else ""
    return _LISTING.format(truncated="true" if truncated else "false", token=tag).encode()


def test_listing_keeps_parquet_files_and_follows_pages() -> None:
    importer = _importer()
    files, token = importer.parse_listing(_listing(truncated=True, token="abc"))
    assert [(item.name, item.size) for item in files] == [("part-0.parquet", 7)]
    assert token == "abc"
    assert importer.parse_listing(_listing(truncated=False))[1] is None


def _release(importer: Any, monkeypatch: pytest.MonkeyPatch, size: int = 7) -> list[str]:
    calls: list[str] = []

    def fake_request(url: str, target: Path | None = None, *, local_dir: Path) -> bytes:
        calls.append(url)
        if target is None:
            return _listing(truncated=False)
        # The disk holds one file at a time.
        assert not list(target.parent.iterdir())
        target.write_bytes(b"P" * size)
        return b""

    monkeypatch.setattr(importer, "paced_request", fake_request)
    monkeypatch.setattr(
        importer,
        "read_rows",
        lambda *_: [{"id": "a", "country": "FR"}, {"id": "b", "country": "NL"}],
    )
    return calls


def test_a_release_is_read_one_file_at_a_time_for_every_country(
    tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    importer = _importer()
    calls = _release(importer, monkeypatch)
    rows = importer.read_release(
        BUCKET, "r", {"FR", "NL", "MT"}, files_dir=tmp_path / "f", local_dir=tmp_path
    )
    assert rows == {"FR": [{"id": "a"}], "NL": [{"id": "b"}], "MT": []}
    assert calls[1] == f"{BUCKET}/release/r/theme=places/type=place/part-0.parquet"
    assert not list((tmp_path / "f").iterdir())


def test_a_file_shorter_than_listed_stops_the_release(
    tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    importer = _importer()
    _release(importer, monkeypatch, size=3)
    with pytest.raises(ValueError):
        importer.read_release(BUCKET, "r", {"FR"}, files_dir=tmp_path / "f", local_dir=tmp_path)
    assert not list((tmp_path / "f").iterdir())


def test_the_latest_release_is_the_newest_date(
    tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    importer = _importer()
    ns = 'xmlns="http://s3.amazonaws.com/doc/2006-03-01/"'
    names = "".join(
        f"<CommonPrefixes><Prefix>release/{name}/</Prefix></CommonPrefixes>"
        for name in ("2026-12-16.0", "2026-11-18.0")
    )
    answer = f"<ListBucketResult {ns}><Prefix>release/</Prefix>{names}</ListBucketResult>"
    monkeypatch.setattr(importer, "paced_request", lambda *_, **__: answer.encode())
    gate = Mock()
    assert importer.latest_release(BUCKET, local_dir=tmp_path, gate=gate) == "2026-12-16.0"
    # robots.txt before anything else.
    gate.check.assert_called_once()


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

    monkeypatch.setattr(importer.time, "sleep", lambda _seconds: None)
    monkeypatch.setattr(importer, "urlopen", lambda *_a, **_k: _Broken(b"PARQUET-DATA"))
    target = tmp_path / "part-0.parquet"

    with pytest.raises(TimeoutError):
        importer.paced_request(
            "https://bucket.example.com/part-0.parquet", target, local_dir=tmp_path / "radar"
        )

    assert not target.exists()
    assert not target.with_name("part-0.parquet.part").exists()
    log = (tmp_path / "radar" / "requests.log").read_text(encoding="utf-8")
    assert "bucket.example.com" in log and "TimeoutError" in log


def test_the_query_reads_local_files_and_duckdb_stays_offline(tmp_path: Path) -> None:
    duckdb = pytest.importorskip("duckdb")
    importer = _importer()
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

    rows = importer.read_rows(folder / "part-0.parquet", {"FR", "NL"})

    assert [(row["id"], row["locality"], row["license"], row["country"]) for row in rows] == [
        ("a", "Paris", "CDLA-Permissive-2.0", "FR")
    ]
    connection = importer._connect()
    autoload = connection.execute("SELECT current_setting('autoload_known_extensions')").fetchone()
    assert autoload == (False,)


def test_a_country_code_is_never_free_text() -> None:
    with pytest.raises(ValueError):
        build_overture_query({"FR') OR ('1'='1"}, source="x")
