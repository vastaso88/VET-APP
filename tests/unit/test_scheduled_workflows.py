"""Steps of the GitHub Actions files, read from the files themselves. No request leaves: the
Android tools are small local scripts."""

from __future__ import annotations

import os
import shutil
import subprocess
import sys
import textwrap
from pathlib import Path

import pytest

WORKFLOWS = Path(__file__).resolve().parents[2] / ".github/workflows"


def _step(workflow: str, name: str) -> str:
    text = (WORKFLOWS / workflow).read_text(encoding="utf-8")
    return text.split(f"      - name: {name}\n", 1)[1].split("\n      - ", 1)[0]


def test_the_report_retention_runs_also_when_the_import_of_the_places_failed() -> None:
    step = _step("radar-places-import.yml", "Apply report retention")
    # not `always()` nor a bare `!cancelled()`: without the dependencies it cannot start
    assert "if: ${{ !cancelled() && steps.install.outcome == 'success' }}\n" in step
    assert "cleanup_reports.py" in step
    assert "        id: install\n" in _step("radar-places-import.yml", "Install dependencies")


PACKAGE, VERSION, CERT = "net.example.app", "42", "ab" * 32


@pytest.mark.skipif(
    sys.platform != "linux" or not shutil.which("bash"), reason="the job runs on a Linux runner"
)
@pytest.mark.parametrize(("version", "code"), [(VERSION, 0), ("41", 1)])
def test_the_apk_check_reads_tools_that_write_a_lot(
    tmp_path: Path, version: str, code: int
) -> None:
    """More than a pipe holds after the line we want: `| head -1` under `pipefail` stopped the
    job with 141 on a good APK."""
    tools = tmp_path / "build-tools" / "35.0.0"
    tools.mkdir(parents=True)
    noise = "for i in $(seq 1 20000); do echo \"uses-permission: name='x$i'\"; done\n"
    first = {
        "aapt2": f"package: name='{PACKAGE}' versionCode='{version}' versionName='1'",
        "apksigner": f"Signer #1 certificate SHA-256 digest: {CERT}",
    }
    for name, line in first.items():
        script = tools / name
        script.write_text(f'#!/usr/bin/env bash\nset -e\necho "{line}"\n{noise}', encoding="utf-8")
        script.chmod(0o755)
    run = _step("ci.yml", "Check package, version code and signing certificate")
    result = subprocess.run(
        ["bash", "-c", textwrap.dedent(run.split("        run: |\n", 1)[1])],
        env={
            **os.environ,
            "ANDROID_HOME": str(tmp_path),
            "APK": "app.apk",
            "EXPECTED_PACKAGE": PACKAGE,
            "EXPECTED_VERSION_CODE": VERSION,
            "EXPECTED_CERT_SHA256": CERT.upper(),
        },
        capture_output=True,
        text=True,
        check=False,
    )
    assert result.returncode == code, result.stdout + result.stderr
    assert f"package={PACKAGE} versionCode={version} cert={CERT}" in result.stdout


def test_the_scheduled_events_import_may_write_to_production() -> None:
    """Without the flag `build_client` refuses the production project and nothing is written."""
    for script in ("import_curated.py", "import_feeds.py"):
        workflow = (WORKFLOWS / "events-import.yml").read_text(encoding="utf-8")
        source = (WORKFLOWS.parents[1] / "scripts/events" / script).read_text(encoding="utf-8")
        assert f"scripts/events/{script} --allow-production\n" in workflow
        assert "add_allow_production(parser)" in source
        assert "build_client(allow_production=args.allow_production)" in source
