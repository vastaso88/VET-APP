# QUOKKA — Development coordination protocol (P0, proposed)
 
Status: DRAFT — not active until the two maintainers approve the rollout and a shared registry passes the concurrency test. Do not treat this draft as a working lock.

## Source of truth
Use one shared GitHub issue backlog and Project. The product backlog and roadmap already exist in docs/product/06_backlog_prioritizzato.md and 07_roadmap_operativa_12_settimane.md; reconcile them, do not overwrite or assume completion. Use public VET-APP as the single repository for public technical work. Issues, Projects, PRs and every revision of the registry can be publicly visible. Never publish confidential planning, security findings, credentials, user data or model account details. Discuss sensitive work through an authorized private channel; use only non-sensitive issue titles and metadata here.

Statuses: Backlog → Ready → Claimed → In progress → Review → Done; Blocked may occur at any point. Each issue records objective, out of scope, acceptance criteria, dependencies, priority, affected resources, human owner, agent/session, base commit and PR. Ready requires agreement on scope, resources and dependencies; only approved Ready issues can be claimed.

## Identity and workflow
Use ROB-01/02/03/04 or FRA-01/02 as agent aliases, assigned locally by the human owner. Every new work session uses a fresh UUID; an approved resumption uses the recorded session. Aliases and session UUIDs are public identifiers, not authorization or secrets. Registry mutations require authenticated GitHub write access and ownership checks against the authenticated GitHub login. Never commit account credentials.

Before editing: refresh remote coordination state; read the issue and rules; confirm dependencies, base branch and resource inventory. Claim the issue and ALL affected resources in one atomic registry mutation. Publish the claim and branch/PR link to the issue. If registry unavailable, claim fails, or scope is unclear, stop edits. Read-only analysis is allowed. Create issue/<number>-<short-name> from refreshed main, now the integration baseline; collaudo remains a validation branch pending reconciliation. Do not edit long-lived shared branches directly once rollout is active.

During work: keep scope fixed; renew lease before expiry (default 120 minutes, renew at least hourly); before any additional write resource, atomically extend claim or stop and request a new plan. Check active ownership before commits, push, PR update and any shared side effect. Never run deploys, migrations, production operations or force pushes merely because a lock exists. Report blocks, changes, tests and handover on the issue. Subagents inherit the same claim, must not write outside it, and must not run conflicting writes inside one claim.

After work: open PR linked to issue, document changes, validation, migration/rollback and risks. A human reviews changes (especially database, auth, billing, security and infrastructure); hold claim until merge or explicitly approved handover/abandonment. Re-read integration base, rerun affected tests, satisfy acceptance criteria and applicable security checklist, then release claim and mark Done after merge. On handover record commit SHA, tests, remaining steps and risk; no automatic reassignment of expired locks.

## Resource inventory
Canonical exclusive resource IDs (initial coarse granularity): mobile, admin, api, core, infra, auth, billing, database, ai, config, ci, release-ios, release-android, documentation, governance, global. Global conflicts with every claim. Claim all impacted IDs including cross-cutting IDs, not just primary directory. Examples: an auth API change claims api + auth; schema change claims database + consuming modules. Shared config or ambiguous impact: claim config or global after review. Split resources only by updating the taxonomy jointly; never invent aliases to bypass collisions. Database migrations, production config and release operations require explicit human authorization in addition to locks.

## Lock design
One registry file (locks.json) on an isolated branch (coordination) in the same public VET-APP repository. GitHub Contents API update with current blob SHA is compare-and-swap; one write updates all resources and the task together. Competing stale writes must fail and reload, never blindly overwrite. Registry entries hold only public-safe issue numbers, agent aliases, session UUIDs, GitHub login, resource IDs and lease expiry. The file has a monotonically increasing revision and an explicit active flag. No secrets or sensitive descriptions. Expired entries remain blocking until owner reconciles open work and explicitly releases after reconciliation; expiry alone never permits another agent to write. A lease is cooperative, not a fencing token for external services; humans must retain production permissions and merge checks. GitHub assignments/labels alone are not locks.

The proposed CLI is scripts/dev/coordination.py. It uses authenticated gh CLI, not a new token embedded in code. Initialize the isolated coordination branch only after approval and verified deployment exclusions. Use an empty registry with version=1, revision=0, active=false, claims={}. Activate it only after successful tests and joint approval. The coordination branch must be excluded from Vercel deployments and GitHub Actions before any registry writes. No automatic retries of failed writes. On any failure stop, reload and inspect status; do not assume whether a network-failed write succeeded. Release only matching GitHub actor, agent and session, after human-approved handover or merge. Expired claims remain blocking; only the owner may release via CLI after reconciliation. Administrative recovery requires joint approval and an audited CAS update. This draft uses no production DB or application API.

## Cutover
1. Both maintainers declare current local work, PRs and resource ownership; stop starting uncoordinated work.
2. Main reconciliation completed in PR #81 with green CI. Review remaining collaudo changes and open PRs; no reset, merge or deletion until agreed.
3. Issues are enabled. Create the shared Project and ready label, establish approved public-safe backlog, configure deployment exclusions for the registry branch and verify both humans can write.
4. Test simultaneous same-issue and overlapping-resource claims from separate sessions, independent claims, stale CAS, renewal, expiry, handover and release. Confirm registry does not trigger Vercel deployments or CI. Review CLI and access policy.
5. Propagate AGENTS.md, CLAUDE.md, GEMINI.md and this protocol to every active branch. Protect integration branches using required PR/reviews and appropriate checks, confirm existing release workflows still operate.
6. Both maintainers approve activation; publish effective date and seed claims for in-flight work. Until then all writes require explicit human coordination; do not claim automation is live.

Governance issues: #82 protocol, #83 branch/PR reconciliation, #84 Project, #85 backlog, #86 claims, #87 activation.

Definition of Done: acceptance criteria met, tests recorded, no unauthorized scope expansion, PR reviewed and merged, documentation/ADR updated where required, issue and registry reconciled.
