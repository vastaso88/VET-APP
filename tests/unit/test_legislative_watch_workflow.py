"""Run the workflow publication step with a local Git remote and a fake GitHub CLI."""

from __future__ import annotations

import os
import shutil
import subprocess
import sys
import textwrap
from pathlib import Path

import pytest

WORKFLOW = Path(__file__).resolve().parents[2] / ".github/workflows/legislative-watch.yml"
BRANCH = "automation/legislative-watch-123-1"
STATE = "docs/compliance/legislative-watch/state.json"
REPORT = "docs/compliance/legislative-watch/reports/today.md"


def _git(cwd: Path, *args: str) -> str:
    return subprocess.run(
        ["git", *args], cwd=cwd, check=True, capture_output=True, text=True
    ).stdout.strip()


@pytest.mark.skipif(
    sys.platform != "linux" or not shutil.which("bash") or not shutil.which("git"),
    reason="The publication workflow runs on a Linux GitHub Actions runner",
)
@pytest.mark.parametrize(
    ("scenario", "expected_code", "expected_calls"),
    [
        ("no_change", 0, 0),
        ("generated", 0, 2),
        ("unexpected_staged_file", 1, 0),
        ("merge_blocked", 1, 2),
    ],
)
def test_legislative_watch_publication(
    tmp_path: Path, scenario: str, expected_code: int, expected_calls: int
) -> None:
    remote = tmp_path / "remote.git"
    work = tmp_path / "work"
    work.mkdir()
    _git(tmp_path, "init", "--bare", "--initial-branch=main", str(remote))
    _git(work, "init", "--initial-branch=main")
    _git(work, "config", "user.name", "test")
    _git(work, "config", "user.email", "test@example.com")
    (work / STATE).parent.mkdir(parents=True)
    (work / REPORT).parent.mkdir(parents=True)
    (work / STATE).write_text("baseline\n", encoding="utf-8")
    (work / REPORT).write_text("baseline report\n", encoding="utf-8")
    (work / "app.py").write_text("baseline\n", encoding="utf-8")
    _git(work, "add", ".")
    _git(work, "commit", "-m", "baseline")
    _git(work, "remote", "add", "origin", str(remote))
    _git(work, "push", "origin", "main")
    base = _git(work, "rev-parse", "HEAD")

    bin_dir = tmp_path / "bin"
    bin_dir.mkdir()
    fake_gh = bin_dir / "gh"
    fake_gh.write_text(
        """#!/usr/bin/env bash
set -euo pipefail
printf '%s\\n' "$*" >> "$GH_CALLS"
if [[ "$1 $2" == "pr create" ]]; then
  [[ " $* " == *" --base main "* ]]
  [[ " $* " == *" --head automation/legislative-watch-123-1 "* ]]
  echo https://github.com/example/test/pull/42
elif [[ "$1 $2" == "pr merge" ]]; then
  [[ " $* " == *" --squash "* ]]
  [[ " $* " == *" --match-head-commit $(git rev-parse HEAD) "* ]]
  [[ " $* " == *" --delete-branch "* ]]
  [[ " $* " != *" --admin "* ]]
  [[ "${FAIL_MERGE:-0}" == 0 ]] || exit 1
else
  exit 99
fi
""",
        encoding="utf-8",
    )
    fake_gh.chmod(0o755)
    calls = tmp_path / "gh-calls.log"
    calls.touch()
    env = {
        **os.environ,
        "PATH": f"{bin_dir}{os.pathsep}{os.environ['PATH']}",
        "GITHUB_REPOSITORY": "example/test",
        "GITHUB_RUN_ID": "123",
        "GITHUB_RUN_ATTEMPT": "1",
        "GH_CALLS": str(calls),
        "FAIL_MERGE": "1" if scenario == "merge_blocked" else "0",
    }
    env.pop("GH_TOKEN", None)
    env.pop("GITHUB_TOKEN", None)
    if scenario in ("generated", "merge_blocked"):
        (work / STATE).write_text("changed state\n", encoding="utf-8")
        (work / REPORT).write_text("new report\n", encoding="utf-8")
        (work / "app.py").write_text("unrelated unstaged change\n", encoding="utf-8")
    elif scenario == "unexpected_staged_file":
        (work / "app.py").write_text("unexpected staged change\n", encoding="utf-8")
        _git(work, "add", "app.py")

    step = WORKFLOW.read_text(encoding="utf-8").split(
        "      - name: Publish the state and the reports via pull request\n", 1
    )[1]
    script = textwrap.dedent(
        step.split("        run: |\n", 1)[1].split("\n      # Same scheme", 1)[0]
    )
    result = subprocess.run(
        ["bash", "-c", script], cwd=work, env=env, capture_output=True, text=True, check=False
    )
    assert result.returncode == expected_code, result.stdout + result.stderr
    assert len(calls.read_text(encoding="utf-8").splitlines()) == expected_calls
    assert _git(work, "ls-remote", "origin", "refs/heads/main").split()[0] == base
    if expected_calls:
        head = _git(work, "rev-parse", "HEAD")
        assert _git(work, "ls-remote", "origin", f"refs/heads/{BRANCH}").split()[0] == head
        assert set(_git(work, "diff", "--name-only", base, head).splitlines()) == {
            STATE,
            REPORT,
        }
    else:
        assert not _git(work, "ls-remote", "origin", f"refs/heads/{BRANCH}")


def test_the_workflow_keeps_the_text_in_an_artifact_and_out_of_the_repository() -> None:
    workflow = WORKFLOW.read_text(encoding="utf-8")
    upload = workflow.split("uses: actions/upload-artifact@", 1)[1].split("- name:", 1)[0]
    assert "path: ${{ runner.temp }}/legislative-watch\n" in upload
    days = int(upload.split("retention-days:", 1)[1].split()[0])
    assert days <= 30
    publish = workflow.split("- name: Publish the state and the reports via pull request", 1)[1]
    assert "snapshots" not in publish and ".txt" not in publish


def test_a_source_not_read_opens_the_issue_of_failed_jobs_with_date_and_link_only() -> None:
    workflow = WORKFLOW.read_text(encoding="utf-8")
    assert "  issues: write\n" in workflow
    step = workflow.split("- name: Open or update the issue on failure", 1)[1]
    assert "if: failure()" in step
    assert 'title="Lavoro automatico fallito: ${GITHUB_WORKFLOW}"' in step
    assert 'body="Esecuzione del $(date -u +%Y-%m-%d) fallita: ${RUN_URL}"' in step
    assert "gh issue comment" in step and "gh issue create" in step
    # the token travels only as an environment variable, never echoed or traced
    assert "set -x" not in workflow and "echo $GH_TOKEN" not in workflow
    assert workflow.count("secrets.GITHUB_TOKEN") == workflow.count(
        "GH_TOKEN: ${{ secrets.GITHUB_TOKEN }}"
    )
    publish = workflow.split("- name: Publish the state and the reports", 1)[1]
    assert "if: ${{ !cancelled() }}" in publish.split("run: |", 1)[0]
