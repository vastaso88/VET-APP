# P0 governance bootstrap — observed repository inventory
Snapshot: 2026-12-16. Remote state only; local/unpushed work is unknown. All numbers may change.

Repository: vastaso88/VET-APP (public, active); default main. The similarly named erykwest/VET-APP is archived.
 
| Branch | Ahead of main | Behind main |
|---|---:|---:|
| Francesco | 263 | 15 |
| roberto | 266 | 15 |
| collaudo | 317 | 15 |
| pasticcio-di-ciccio | 1 | 21 |

roberto is 3 ahead / 0 behind Francesco; collaudo is 51 ahead / 0 behind roberto. This does not establish release readiness. Main is not protected; rulesets returned empty. Issue creation returned HTTP 410 (Issues disabled). Current connector has push/triage but no repository administration permission.

Open PRs:
- #69 admin deploy filter
- #66 iOS readiness
- #65 admin pricing and TOTP
- #64 Android readiness
- #54 Supabase Flutter dependency
- #50 Actions upload-artifact
- #47 shared_preferences
- #46 crypto
- #45 image_picker

No issue backlog available from Issues. Existing product documents remain intact. AGENTS.md exists on main only among the four compared branches; CLAUDE.md exists on active branches.

## P0 work packages (provisional IDs, migrate to approved Issues)
| ID | Deliverable | State |
|---|---|---|
| GOV-01 | Protocol, agent instructions, templates, draft registry CLI | Draft PR |
| GOV-02 | Reconcile branch/PR/local activity inventory | Remote snapshot complete; human reconciliation open |
| GOV-03 | Convert VET-APP to private; enable Issues; GitHub Project and branch protection | Blocked: admin |
| GOV-04 | Reconcile existing product roadmap and verified Ready backlog | Pending joint review |
| GOV-05 | Initialize isolated registry and verify CAS/concurrent claims | Pending admin/review/tests |
| GOV-06 | Rollout and activate on all active branches | Blocked by GOV-02/03/04/05 |

No PR or branch is authorized for deletion or merge by this inventory. Maintainers must declare in-flight work, select integration baseline and approve final plan. Keep current production and release workflows unchanged.

## Updated decision (2026-12-16)
Use a single private VET-APP repository, not a second PM repository. Privacy conversion and enabling Issues require admin. Draft PR #80 compares roberto into main and is currently not mergeable; main-only changes span 42 files relative to the merge base. Preserve intended changes on both sides; no force push. Exclude the isolated coordination branch from Vercel and Actions before initializing locks. Do not initialize the registry while public.
