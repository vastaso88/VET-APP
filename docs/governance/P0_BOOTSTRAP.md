# P0 governance bootstrap

Repository: vastaso88/VET-APP, public. Main is the integration baseline. Do not publish sensitive internal planning here.

## Verified state (2026-12-16)

PR #81 merged main reconciliation; CI on main succeeded (run 49806976641). Both previous main and roberto histories are preserved. iOS validation remains out of scope of that reconciliation.

| Branch | Ahead of main | Behind main |
|---|---:|---:|
| roberto | 0 | 22 |
| Francesco | 0 | 25 |
| collaudo | 51 | 22 |

Collaudo's exclusive diff spans two admin files; review before synchronization. These are remote observations, not evidence that local work is absent. Issues are enabled. Main protection and Project setup still require appropriate admin access.

## Work packages

| Issue | Deliverable | State |
|---|---|---|
| #82 | Protocol and templates | Draft PR #79 |
| #83 | Remaining branch/PR/local-work reconciliation | Pending |
| #84 | Project and ready label | Pending admin setup |
| #85 | Verified technical backlog | Pending joint review |
| #86 | Registry initialization and concurrent claims | Draft CLI; not active |
| #87 | Branch protection and rollout | Pending prerequisites |

Use a single public repo and public-safe registry. No second repository. Exclude coordination from all deployment and CI integrations before initialization. No production changes, deletion or merge authorized by this document.
