"""Select CI jobs from changed paths. Uncertain changes always run the full suite."""

from __future__ import annotations

import os
import re
import subprocess
from collections.abc import Iterable
from pathlib import Path

JOBS = frozenset({"flutter", "quality", "mobile_policy", "admin_portal", "sql_pglite"})
PYTHON = frozenset({"quality"})
MOBILE = frozenset({"flutter", "mobile_policy"})
ADMIN = frozenset({"admin_portal", "sql_pglite"})
PYTHON_CONFIG = frozenset(
    {"app.py", "pyproject.toml", "uv.lock", "mypy.ini", "pytest.ini", "ruff.toml"}
)
ADMIN_DEPENDENCIES = frozenset(
    {"apps/admin_portal/package.json", "apps/admin_portal/package-lock.json"}
)


def select_jobs(paths: Iterable[str]) -> frozenset[str]:
    """Take the union of affected components; unknown paths fail safely to all jobs."""
    selected: set[str] = set()
    for path in paths:
        if path in PYTHON_CONFIG or path.startswith(
            (
                "packages/core/",
                "packages/infrastructure/",
                "scripts/radar/",
                "scripts/events/",
                "scripts/news/",
                "scripts/maintenance/",
            )
        ):
            selected.update(PYTHON)
        elif path.startswith("apps/mobile_app/"):
            selected.update(MOBILE)
        elif path in ADMIN_DEPENDENCIES or path.startswith("tests/sql/"):
            selected.update(ADMIN)
        elif path.startswith("apps/admin_portal/"):
            # Portal source may also be inspected by the Python contract/policy suite.
            selected.update(ADMIN | PYTHON)
        elif path.startswith(("tests/unit/", "tests/integration/")):
            selected.update(PYTHON)
        else:
            # API/schema/SDK, migrations, shared config, CI, i18n, docs and new
            # modules are not assumed independent; preserve all checks.
            return JOBS
    return frozenset(selected) if selected else JOBS


def changed_paths(event: str, base: str, head: str, root: Path) -> list[str] | None:
    """Get event-specific changes. Deletions and both sides of renames are included."""
    if event not in {"pull_request", "push"}:
        return None
    if not all(re.fullmatch(r"[0-9a-f]{40}", sha) and sha != "0" * 40 for sha in (base, head)):
        return None
    # PR: changes introduced by the branch, rather than unrelated changes in base.
    # Push: changes since the previous tip, including reverts and merge commits.
    revision = f"{base}...{head}" if event == "pull_request" else f"{base}..{head}"
    try:
        raw = subprocess.check_output(
            ["git", "diff", "--name-only", "-z", "--no-renames", revision, "--"],
            cwd=root,
            stderr=subprocess.DEVNULL,
            timeout=30,
        )
        return [path for path in raw.decode("utf-8").split("\0") if path]
    except (OSError, UnicodeError, subprocess.SubprocessError):
        return None


def main() -> None:
    event = os.environ.get("EVENT_NAME", "")
    paths = changed_paths(
        event, os.environ.get("BASE_SHA", ""), os.environ.get("HEAD_SHA", ""), Path.cwd()
    )
    selected = select_jobs(paths or ())
    print("Selected CI jobs: " + ", ".join(sorted(selected)))
    with Path(os.environ["GITHUB_OUTPUT"]).open("a", encoding="utf-8") as output:
        for job in sorted(JOBS):
            output.write(f"{job}={'true' if job in selected else 'false'}\n")


if __name__ == "__main__":
    main()
