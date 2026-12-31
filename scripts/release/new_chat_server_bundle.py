"""Prepares the folder uploaded to the Vercel project that serves Quokka Francesco alone.

    python scripts/release/new_chat_server_bundle.py <folder with quokka_chat> <new folder>

The `quokka_chat` package carries the texts of the laws and never enters this public repository
(docs/features/new_chat.md): the folder is made beside it, from the committed code, and uploaded
from this computer. No key and no `.env` file is ever copied.
"""

from __future__ import annotations

import json
import shutil
import subprocess
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
PACKAGE = "quokka_chat"
# What the server needs to run, and nothing else.
CODE = (
    "app.py",
    "pyproject.toml",
    "uv.lock",
    "README.md",
    "apps/api",
    "packages",
    "data/manuale",
    # The build step named in pyproject.toml.
    "scripts/release/fetch_new_chat.py",
    "scripts/release/new_chat_package.json",
)


def build(package_parent: Path, target: Path) -> int:
    package = package_parent / PACKAGE
    if not (package / "__init__.py").is_file():
        raise SystemExit(f"no {PACKAGE} package in {package_parent}")
    if target.exists():
        raise SystemExit(f"{target} exists already: choose a new folder")
    changed = subprocess.run(
        ["git", "status", "--porcelain", "--", *CODE],
        cwd=REPO,
        capture_output=True,
        text=True,
        check=True,
    ).stdout
    if changed.strip():
        raise SystemExit("commit first: the server must run code that is in the repository")
    target.mkdir(parents=True)
    archive = target.parent / f"{target.name}.zip"
    subprocess.run(
        ["git", "archive", "--format=zip", f"--output={archive}", "HEAD", *CODE],
        cwd=REPO,
        check=True,
    )
    shutil.unpack_archive(archive, target)
    archive.unlink()
    shutil.copytree(
        package, target / PACKAGE, ignore=shutil.ignore_patterns("__pycache__", ".env*")
    )
    regions = json.loads((REPO / "vercel.json").read_text(encoding="utf-8"))["regions"]
    # Without the framework a new Vercel project serves the folder as plain files, for
    # everybody to read, instead of running it.
    config = {"framework": "fastapi", "regions": regions}
    (target / "vercel.json").write_text(json.dumps(config, indent=2) + "\n", "utf-8")
    secrets = [path for path in target.rglob(".env*") if path.is_file()]
    if secrets:
        raise SystemExit(f"environment files in the folder: {[path.name for path in secrets]}")
    return sum(1 for path in target.rglob("*") if path.is_file())


if __name__ == "__main__":
    if len(sys.argv) != 3:
        raise SystemExit(__doc__)
    print(build(Path(sys.argv[1]), Path(sys.argv[2])), "files")
