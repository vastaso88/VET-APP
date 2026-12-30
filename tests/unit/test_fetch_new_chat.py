"""The build step that brings the new chat from its private storage: never half a server."""

from __future__ import annotations

import hashlib
import io
import json
import tarfile
import tomllib
from pathlib import Path

import pytest

from scripts.release import fetch_new_chat as module
from scripts.release.fetch_new_chat import fetch, pack

ENV = {
    "NEW_CHAT_ENABLED": "true",
    "SUPABASE_URL": "https://project.example.com/",
    "SUPABASE_SERVICE_ROLE_KEY": "secret",
}


def _package(tmp_path: Path) -> tuple[bytes, dict[str, str]]:
    folder = tmp_path / "from" / "quokka_chat"
    (folder / "leggi" / "__pycache__").mkdir(parents=True)
    (folder / "__init__.py").write_text("VERSION = 1\n", "utf-8")
    (folder / "leggi" / "it.txt").write_text("Art. 1\n", "utf-8")
    (folder / "leggi" / "__pycache__" / "x.pyc").write_bytes(b"x")
    target = tmp_path / "package.tgz"
    digest = pack(tmp_path / "from", target)
    return target.read_bytes(), {"bucket": "private", "file": "chat.tgz", "sha256": digest}


def _never(url: str, key: str) -> bytes:
    raise AssertionError("nothing to download")


def test_the_package_lands_beside_the_app(tmp_path: Path) -> None:
    data, pinned = _package(tmp_path)
    asked: list[tuple[str, str]] = []

    def download(url: str, key: str) -> bytes:
        asked.append((url, key))
        return data

    root = tmp_path / "server"
    root.mkdir()
    said = fetch(ENV, root, pinned, download)

    path = "/storage/v1/object/authenticated/private/chat.tgz"
    assert asked == [(f"https://project.example.com{path}", "secret")]
    assert "secret" not in said
    files = {p.relative_to(root).as_posix() for p in root.rglob("*") if p.is_file()}
    assert files == {"quokka_chat/__init__.py", "quokka_chat/leggi/it.txt"}
    # A second run (a folder prepared on this computer) downloads nothing.
    assert "already" in fetch(ENV, root, pinned, _never)


def test_the_same_files_give_the_same_package(tmp_path: Path) -> None:
    _, pinned = _package(tmp_path)
    assert pack(tmp_path / "from", tmp_path / "again.tgz") == pinned["sha256"]


@pytest.mark.parametrize("switch", ["", "false", "0"])
def test_switched_off_it_does_nothing(tmp_path: Path, switch: str) -> None:
    fetch({**ENV, "NEW_CHAT_ENABLED": switch}, tmp_path, {}, _never)
    assert list(tmp_path.iterdir()) == []


def test_another_package_stops_the_build(tmp_path: Path) -> None:
    data, pinned = _package(tmp_path)
    root = tmp_path / "server"
    root.mkdir()
    with pytest.raises(SystemExit, match="not the package"):
        fetch(ENV, root, pinned, lambda url, key: data + b"x")
    assert list(root.iterdir()) == []


def test_a_file_outside_the_package_stops_the_build(tmp_path: Path) -> None:
    plain = io.BytesIO()
    with tarfile.open(fileobj=plain, mode="w:gz") as archive:
        archive.addfile(tarfile.TarInfo("app.py"), io.BytesIO())
    data = plain.getvalue()
    pinned = {"bucket": "b", "file": "f", "sha256": hashlib.sha256(data).hexdigest()}
    with pytest.raises(SystemExit, match="outside"):
        fetch(ENV, tmp_path, pinned, lambda url, key: data)
    assert list(tmp_path.iterdir()) == []


def test_without_the_servers_key_the_build_stops(tmp_path: Path) -> None:
    with pytest.raises(SystemExit, match="SUPABASE_SERVICE_ROLE_KEY"):
        fetch({**ENV, "SUPABASE_SERVICE_ROLE_KEY": ""}, tmp_path, {}, _never)


def test_vercel_runs_this_step_and_the_pinned_name_carries_the_digest() -> None:
    project = tomllib.loads((module.ROOT / "pyproject.toml").read_text("utf-8"))
    build = project["tool"]["vercel"]["scripts"]["build"]
    assert build == "python scripts/release/fetch_new_chat.py"
    assert (module.ROOT / build.split()[1]).is_file()
    pinned = json.loads(module.PINNED.read_text("utf-8"))
    assert pinned["sha256"][:12] in pinned["file"]
