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
    assert (
        "if: ${{ !cancelled() && steps.install.outcome == 'success' "
        "&& github.event_name == 'schedule' }}\n"
    ) in step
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


@pytest.mark.parametrize("workflow", ["events-import.yml", "radar-places-import.yml"])
def test_an_import_started_by_hand_is_a_trial_by_default(workflow: str) -> None:
    text = (WORKFLOWS / workflow).read_text(encoding="utf-8")
    dispatch = text.split("  workflow_dispatch:\n", 1)[1].split("\npermissions:", 1)[0]
    assert "      dry_run:\n" in dispatch
    assert "        default: true" in dispatch
    assert "if: ${{ failure() && !inputs.dry_run }}\n" in _step(workflow, "Report the failure")


def test_a_trial_of_the_events_import_runs_no_step_that_writes() -> None:
    for name in ("Check secrets", "Import curated events", "Import public calendars"):
        assert "if: ${{ !inputs.dry_run }}\n" in _step("events-import.yml", name)
    trial = _step("events-import.yml", "Try the import (writes nothing)")
    assert "if: ${{ inputs.dry_run }}\n" in trial
    assert "import_curated.py --dry-run" in trial
    assert "--allow-production" not in trial


def _run_script(workflow: str, name: str) -> str:
    return textwrap.dedent(_step(workflow, name).split("        run: |\n", 1)[1])


@pytest.mark.skipif(
    sys.platform != "linux" or not shutil.which("bash"), reason="the job runs on a Linux runner"
)
@pytest.mark.parametrize(
    ("check_file", "key", "code"),
    [("https://files.example.com/x.osm.pbf", "", 0), ("", "", 1), ("", "k", 0)],
)
def test_the_places_import_asks_the_secrets_unless_it_tries_one_file(
    check_file: str, key: str, code: int
) -> None:
    result = subprocess.run(
        ["bash", "-ec", _run_script("radar-places-import.yml", "Check secrets")],
        env={
            "PATH": os.environ["PATH"],
            "CHECK_FILE": check_file,
            "SUPABASE_URL": key,
            "SUPABASE_SERVICE_ROLE_KEY": key,
        },
        capture_output=True,
        text=True,
        check=False,
    )
    assert result.returncode == code, result.stdout + result.stderr


@pytest.mark.skipif(
    sys.platform != "linux" or not shutil.which("bash"), reason="the job runs on a Linux runner"
)
@pytest.mark.parametrize(
    ("dry_run", "check_file", "flags"),
    [
        # A trial reads the zones of production, and `--dry-run` writes nothing.
        ("true", "", {"--allow-production", "--dry-run"}),
        ("false", "", {"--allow-production"}),
        ("false", "https://files.example.com/x.osm.pbf", {"--check-file"}),
    ],
)
def test_the_places_import_writes_only_outside_a_trial(
    tmp_path: Path, dry_run: str, check_file: str, flags: set[str]
) -> None:
    fake = tmp_path / "uv"
    fake.write_text('#!/usr/bin/env bash\necho "$@"\n', encoding="utf-8")
    fake.chmod(0o755)
    name = "Import the zones that are due"
    result = subprocess.run(
        ["bash", "-ec", _run_script("radar-places-import.yml", name)],
        env={
            "PATH": f"{tmp_path}:{os.environ['PATH']}",
            "DRY_RUN": dry_run,
            "CHECK_FILE": check_file,
            "RUNNER_TEMP": str(tmp_path),
        },
        capture_output=True,
        text=True,
        check=True,
    )
    every = {"--allow-production", "--dry-run", "--check-file"}
    assert every & set(result.stdout.split()) == flags


def test_the_trial_on_the_twin_never_gets_the_way_into_production() -> None:
    step = _step("radar-places-import.yml", "Try a country on the collaudo twin")
    assert "scripts.collaudo.luoghi prova" in step and "inputs.twin_country != ''" in step
    assert "--allow-production" not in step and "RADAR_SUPABASE" not in step
    assert "--allow-production" not in (
        WORKFLOWS.parents[1] / "scripts/collaudo/luoghi.py"
    ).read_text(encoding="utf-8").replace("without `--allow-production`", "")


def test_the_scheduler_starts_the_import_of_the_zones_for_real() -> None:
    step = _step("admin-scheduler.yml", "Start the import of the zones that are due")
    assert "steps.tick.outputs.places_due == 'true'" in step
    assert "gh workflow run radar-places-import.yml" in step and "-f dry_run=false" in step
    assert "places_due=" in _step("admin-scheduler.yml", "Run due admin schedules")
    zones = _step("radar-places-import.yml", "Import the zones that are due")
    # The monthly run is for the retention of the reports: it imports nothing.
    assert "github.event_name == 'workflow_dispatch' && inputs.twin_country == ''" in zones


def test_a_missing_scheduler_endpoint_turns_the_job_red() -> None:
    step = _step("admin-scheduler.yml", "Run due admin schedules")
    missing = step.split('if [ "$HTTP_CODE" = "404" ]; then\n', 1)[1].split("fi\n", 1)[0]
    assert "::error::" in missing
    assert "exit 1" in missing
