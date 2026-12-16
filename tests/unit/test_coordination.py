"""Pure registry state tests; these do not contact GitHub."""

import argparse
import datetime as dt
from typing import Any

import pytest

from scripts.dev.coordination import apply


def registry() -> dict[str, Any]:
    return {"version": 1, "revision": 0, "active": True, "claims": {}}


def args(
    command: str = "claim",
    issue: int = 1,
    actor: str = "maintainer-a",
    resources: tuple[str, ...] = ("api",),
) -> argparse.Namespace:
    return argparse.Namespace(
        command=command,
        issue=issue,
        actor=actor,
        agent="ROB-01",
        session="00000000-0000-4000-8000-000000000001",
        resources=resources,
    )


def test_inactive_registry_blocks_claim() -> None:
    state = registry()
    state["active"] = False
    with pytest.raises(ValueError, match="not active"):
        apply(state, args())


def test_same_issue_and_overlapping_resource_are_exclusive() -> None:
    state = apply(registry(), args())
    with pytest.raises(ValueError, match="Issue already claimed"):
        apply(state, args(resources=("mobile",)))
    with pytest.raises(ValueError, match="Resource already claimed"):
        apply(state, args(issue=2))
    assert state["revision"] == 1
    apply(state, args(issue=2, resources=("mobile",)))
    assert state["revision"] == 2


def test_global_conflicts_in_both_directions() -> None:
    state = apply(registry(), args(resources=("global",)))
    with pytest.raises(ValueError, match="Resource already claimed"):
        apply(state, args(issue=2))
    state = apply(registry(), args())
    with pytest.raises(ValueError, match="Resource already claimed"):
        apply(state, args(issue=2, resources=("global",)))


def test_wrong_actor_cannot_release() -> None:
    state = apply(registry(), args())
    with pytest.raises(ValueError, match="not owned"):
        apply(state, args(command="release", actor="maintainer-b"))
    assert "1" in state["claims"]


def test_expiry_blocks_renewal_and_new_claim_until_release() -> None:
    state = apply(registry(), args())
    state["claims"]["1"]["expires_at"] = (
        dt.datetime.now(dt.UTC) - dt.timedelta(minutes=1)
    ).isoformat()
    with pytest.raises(ValueError, match="Expired"):
        apply(state, args(command="renew"))
    with pytest.raises(ValueError, match="Resource already claimed"):
        apply(state, args(issue=2))
    apply(state, args(command="release"))
    apply(state, args(issue=2))


def test_extend_is_all_or_nothing_and_check_does_not_mutate() -> None:
    state = apply(registry(), args())
    apply(state, args(issue=2, resources=("mobile",)))
    with pytest.raises(ValueError, match="Resource already claimed"):
        apply(state, args(command="extend", resources=("mobile", "ci")))
    assert state["claims"]["1"]["resources"] == ["api"]
    apply(state, args(command="extend", resources=("ci",)))
    revision = state["revision"]
    apply(state, args(command="check"))
    assert state["revision"] == revision
    assert state["claims"]["1"]["resources"] == ["api", "ci"]
