"""Vercel's build step (`[tool.vercel.scripts]` in pyproject.toml): brings in the new chat.

The `quokka_chat` package carries the texts of the laws and never enters this public repository
(docs/features/new_chat.md). It waits, compressed, in a private Supabase bucket nobody but the
server's own key can open; this step downloads it beside `app.py`, checks that it is exactly the
one named in `new_chat_package.json`, and unpacks it. Every push to `main` therefore builds a
complete server by itself. When something is wrong the build fails and the server already online
stays as it is.

With NEW_CHAT_ENABLED off (previews, the test twin) it does nothing. A folder prepared on this
computer (`new_chat_server_bundle.py`) already carries the package: nothing to download.

    python scripts/release/fetch_new_chat.py                    the build step
    python scripts/release/fetch_new_chat.py pack <folder with quokka_chat> <new .tgz>
"""

from __future__ import annotations

import gzip
import hashlib
import io
import json
import os
import sys
import tarfile
import urllib.error
import urllib.request
from collections.abc import Callable, Mapping
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
PINNED = Path(__file__).with_name("new_chat_package.json")
PACKAGE = "quokka_chat"
MAX_BYTES = 60_000_000
SECONDS = 60


def fetch(
    environ: Mapping[str, str],
    root: Path,
    pinned: Mapping[str, str],
    download: Callable[[str, str], bytes],
) -> str:
    """What was done, in words for the build log. Raises SystemExit when the build must stop."""
    if environ.get("NEW_CHAT_ENABLED", "").strip().lower() not in ("1", "true", "yes", "on"):
        return "new chat off: nothing to bring in"
    if (root / PACKAGE / "__init__.py").is_file():
        return f"{PACKAGE} is already in the folder"
    address = environ.get("SUPABASE_URL", "").strip().rstrip("/")
    key = environ.get("SUPABASE_SERVICE_ROLE_KEY", "").strip()
    if not address or not key:
        raise SystemExit("new chat: SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY are needed")
    url = f"{address}/storage/v1/object/authenticated/{pinned['bucket']}/{pinned['file']}"
    data = download(url, key)
    if hashlib.sha256(data).hexdigest() != pinned["sha256"]:
        raise SystemExit(f"new chat: {pinned['file']} is not the package that was approved")
    with tarfile.open(fileobj=io.BytesIO(data), mode="r:gz") as archive:
        if any(name.split("/")[0] != PACKAGE for name in archive.getnames()):
            raise SystemExit(f"new chat: files outside {PACKAGE} in the package")
        archive.extractall(root, filter="data")
    if not (root / PACKAGE / "__init__.py").is_file():
        raise SystemExit(f"new chat: no {PACKAGE} in {pinned['file']}")
    return f"{PACKAGE} brought in from {pinned['file']}"


def _download(url: str, key: str) -> bytes:
    request = urllib.request.Request(
        url,
        headers={
            "Authorization": f"Bearer {key}",
            "apikey": key,
            "User-Agent": "QuokkaBuild/1.0",
        },
    )
    try:
        with urllib.request.urlopen(request, timeout=SECONDS) as answer:
            data: bytes = answer.read(MAX_BYTES + 1)
    except urllib.error.HTTPError as error:
        raise SystemExit(f"new chat: the private storage answered {error.code}") from None
    except OSError as error:
        raise SystemExit(f"new chat: no private storage ({type(error).__name__})") from None
    if len(data) > MAX_BYTES:
        raise SystemExit("new chat: the package is too big")
    return data


def pack(parent: Path, target: Path) -> str:
    """The same files always give the same package, so the digest says whether it changed."""
    files = sorted(
        path
        for path in (parent / PACKAGE).rglob("*")
        if path.is_file() and "__pycache__" not in path.parts
    )
    if parent / PACKAGE / "__init__.py" not in files:
        raise SystemExit(f"no {PACKAGE} package in {parent}")
    if any(path.name.startswith(".env") for path in files):
        raise SystemExit("an environment file is in the package")
    if target.exists():
        raise SystemExit(f"{target} exists already")
    plain = io.BytesIO()
    with tarfile.open(fileobj=plain, mode="w", format=tarfile.PAX_FORMAT) as archive:
        for path in files:
            content = path.read_bytes()
            entry = tarfile.TarInfo(path.relative_to(parent).as_posix())
            entry.size = len(content)
            entry.mode = 0o644
            archive.addfile(entry, io.BytesIO(content))
    target.write_bytes(gzip.compress(plain.getvalue(), 9, mtime=0))
    return hashlib.sha256(target.read_bytes()).hexdigest()


if __name__ == "__main__":
    if sys.argv[1:2] == ["pack"] and len(sys.argv) == 4:
        print(pack(Path(sys.argv[2]), Path(sys.argv[3])))
    elif len(sys.argv) == 1:
        print(fetch(os.environ, ROOT, json.loads(PINNED.read_text("utf-8")), _download))
    else:
        raise SystemExit(__doc__)
