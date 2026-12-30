"""Regression tests for the conservative CI component selector."""

from __future__ import annotations

import subprocess
import tempfile
import unittest
from pathlib import Path

from scripts.ci.select_jobs import ADMIN, JOBS, MOBILE, PYTHON, changed_paths, select_jobs


class SelectJobsTest(unittest.TestCase):
    def test_selection(self) -> None:
        cases = [
            (["pyproject.toml"], PYTHON),
            (["pyproject.toml", "uv.lock"], PYTHON),
            (["packages/infrastructure/radar_places/overture_mapping.py"], PYTHON),
            (["scripts/radar/import_overture_places.py"], PYTHON),
            (
                ["apps/admin_portal/package.json", "apps/admin_portal/package-lock.json"],
                ADMIN,
            ),
            (["tests/sql/admin_user_operations.mjs"], ADMIN),
            (["apps/admin_portal/src/app/page.tsx"], ADMIN | PYTHON),
            (["apps/mobile_app/lib/features/home/home.dart"], MOBILE),
            (["apps/mobile_app/android/app/build.gradle.kts"], MOBILE),
            (["apps/mobile_app/lib/l10n/app_it.arb"], MOBILE),
            (["apps/mobile_app/pubspec.lock", "uv.lock"], MOBILE | PYTHON),
            (
                ["apps/mobile_app/pubspec.yaml", "apps/admin_portal/package.json"],
                MOBILE | ADMIN,
            ),
            (["apps/api/routes/pets.py"], JOBS),
            (["packages/sdk/client.py"], JOBS),
            (["supabase/migrations/new.sql"], JOBS),
            ([".github/workflows/ci.yml"], JOBS),
            (["scripts/i18n/check_i18n.py"], JOBS),
            (["unknown/new_component.py"], JOBS),
            ([], JOBS),
        ]
        for paths, expected in cases:
            with self.subTest(paths=paths):
                self.assertEqual(select_jobs(paths), expected)

    def test_event_diff_includes_renames_and_deletions(self) -> None:
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            git(root, "init", "-q")
            git(root, "config", "user.email", "ci@example.com")
            git(root, "config", "user.name", "CI fixture")
            backend = root / "pyproject.toml"
            backend.write_text("test", encoding="utf-8")
            git(root, "add", ".")
            git(root, "commit", "-qm", "base")
            base = git(root, "rev-parse", "HEAD")
            mobile = root / "apps" / "mobile_app" / "moved.txt"
            mobile.parent.mkdir(parents=True)
            backend.rename(mobile)
            git(root, "add", "-A")
            git(root, "commit", "-qm", "rename")
            head = git(root, "rev-parse", "HEAD")

            for event in ("pull_request", "push"):
                with self.subTest(event=event):
                    paths = changed_paths(event, base, head, root)
                    assert paths is not None
                    self.assertEqual(
                        set(paths), {"pyproject.toml", "apps/mobile_app/moved.txt"}
                    )
                    self.assertEqual(select_jobs(paths), MOBILE | PYTHON)

    def test_unavailable_diff_defaults_to_full(self) -> None:
        with tempfile.TemporaryDirectory() as folder:
            root = Path(folder)
            for event in ("workflow_dispatch", "pull_request", "push"):
                with self.subTest(event=event):
                    self.assertIsNone(changed_paths(event, "0" * 40, "a" * 40, root))
                    self.assertIsNone(changed_paths(event, "a" * 40, "b" * 40, root))


def git(root: Path, *args: str) -> str:
    return subprocess.check_output(["git", *args], cwd=root, text=True).strip()
