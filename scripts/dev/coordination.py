"""Draft cooperative claim registry on an isolated coordination branch."""

import argparse
import base64
import datetime as dt
import json
import os
import subprocess
import uuid
from typing import Any, cast

RESOURCES = set(
    (
        "mobile admin api core infra auth billing database ai config ci "
        "release-ios release-android documentation governance global"
    ).split()
)
AGENTS = set("ROB-01 ROB-02 ROB-03 ROB-04 FRA-01 FRA-02".split())
BRANCH = "coordination"


def gh(*args: str, payload: dict[str, Any] | None = None) -> dict[str, Any]:
    result = subprocess.run(
        ["gh", "api", *args],
        input=None if payload is None else json.dumps(payload),
        text=True,
        capture_output=True,
        check=True,
    )
    return cast(dict[str, Any], json.loads(result.stdout))


def now() -> dt.datetime:
    return dt.datetime.now(dt.UTC)


def apply(state: dict[str, Any], args: argparse.Namespace) -> dict[str, Any]:
    if state.get("version") != 1 or not isinstance(state.get("claims"), dict):
        raise ValueError("Invalid registry")
    if state.get("active") is not True:
        raise ValueError("Registry is not active")
    claims = state["claims"]
    key = str(args.issue)
    current = claims.get(key)
    expiry = (now() + dt.timedelta(minutes=120)).isoformat()
    if args.command == "claim":
        if current:
            raise ValueError("Issue already claimed; expiry does not release it")
        requested = set(args.resources)
        if not requested or not requested <= RESOURCES:
            raise ValueError("Unknown or empty resources")
        for other in claims.values():
            held = set(other["resources"])
            if requested & held or "global" in requested or "global" in held:
                raise ValueError("Resource already claimed")
        claims[key] = {
            "actor": args.actor,
            "agent": args.agent,
            "session": args.session,
            "resources": sorted(requested),
            "expires_at": expiry,
        }
    else:
        if not current or (current["actor"], current["agent"], current["session"]) != (
            args.actor,
            args.agent,
            args.session,
        ):
            raise ValueError("Claim not owned by this session")
        if args.command in {"renew", "check", "extend"}:
            if dt.datetime.fromisoformat(current["expires_at"]) <= now():
                raise ValueError("Expired: human reconciliation required")
            if args.command == "check":
                return state
            if args.command == "extend":
                requested = set(args.resources) | set(current["resources"])
                if not requested <= RESOURCES:
                    raise ValueError("Unknown resources")
                for other_key, other in claims.items():
                    if other_key == key:
                        continue
                    held = set(other["resources"])
                    if requested & held or "global" in requested or "global" in held:
                        raise ValueError("Resource already claimed")
                current["resources"] = sorted(requested)
            current["expires_at"] = expiry
        elif args.command == "release":
            del claims[key]
        else:
            raise ValueError("Unsupported command")
    state["revision"] = int(state.get("revision", 0)) + 1
    return state


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument(
        "command", choices=["status", "claim", "renew", "release", "check", "extend"]
    )
    parser.add_argument("--issue", type=int)
    parser.add_argument("--agent", choices=sorted(AGENTS))
    parser.add_argument("--session")
    parser.add_argument("--resources", nargs="*", default=[])
    args = parser.parse_args()
    repo = os.environ.get("QUOKKA_COORD_REPO", "vastaso88/VET-APP")
    if repo.lower() != "vastaso88/vet-app":
        parser.error("Registry must use the approved VET-APP repository")
    endpoint = f"repos/{repo}/contents/locks.json"
    try:
        remote = gh(f"{endpoint}?ref={BRANCH}")
        state = json.loads(base64.b64decode(remote["content"]))
        if args.command == "status":
            print(json.dumps(state, indent=2))
            return
        if not gh(f"repos/{repo}").get("permissions", {}).get("push"):
            raise ValueError("GitHub write access required")
        args.actor = gh("user")["login"]
        if not args.issue or args.issue <= 0 or not args.agent or not args.session:
            raise ValueError("Issue, agent and session required")
        if str(uuid.UUID(args.session)) != args.session:
            raise ValueError("Session must be a canonical UUID")
        if args.command == "claim":
            issue = gh(f"repos/{repo}/issues/{args.issue}")
            if issue.get("state") != "open" or "pull_request" in issue:
                raise ValueError("Claim requires an open issue")
            if "ready" not in {label["name"].lower() for label in issue["labels"]}:
                raise ValueError("Issue must have the ready label")
        updated = apply(state, args)
        if args.command == "check":
            print(f"Active claim verified for issue {args.issue}")
            return
        encoded = base64.b64encode(
            (json.dumps(updated, sort_keys=True, indent=2) + "\n").encode()
        ).decode()
        gh(
            "--method",
            "PUT",
            endpoint,
            "--input",
            "-",
            payload={
                "message": f"coordination: {args.command} issue {args.issue}",
                "content": encoded,
                "sha": remote["sha"],
                "branch": BRANCH,
            },
        )
        print(f"Recorded {args.command} for issue {args.issue}")
    except (ValueError, KeyError, TypeError, subprocess.CalledProcessError) as exc:
        parser.exit(
            1,
            f"STOP: registry operation failed ({type(exc).__name__}); "
            "reload status and reconcile before writing.\n",
        )


if __name__ == "__main__":
    main()
