# Horizon Project Rules

This repository follows the **Horizon** lean 4-agent SDLC workflow.

- **Single source of truth:** GitHub Issues + Projects.
- **Two lanes:** Low-risk changes (non-operational docs, copy, minor UI) use the Fast lane; features, APIs, auth, DB, security, dependencies, CI, policy and infra use the Full lane (`G0-G10`).
- **CI first:** All applicable mandatory checks (lint, typecheck, test, build) must execute and pass in GitHub Actions. Never weaken checks to force a pass.
- **Separation of duties:** Authors never approve their own PRs. Merge manual by default; only a verified owner-enabled native non-production low-risk policy may auto-merge. Production promotion is owner-controlled.
- **Repair budget:** Max 2 auto-fix patches + 1 transient retry per incident.
- **Handoffs:** Pass issue #, PR link, changed files, and a 4-line summary (`Status/Gate`, `Evidence`, `Gaps/Blockers`, `Next owner`).

- **Safety boundary:** verify actual tool and repo permissions; prompt rules are not enforcement. No direct default-branch write, force push, repo deletion, admin policy edit or production credential access. Owner approval must bind target and current SHA. Unknown controls or stale evidence -> BLOCKED.
- **Context budget:** one gate owner, targeted diff and failing checks, reuse current-SHA CI evidence, no full logs/transcripts. Do not start additional services by default.

- **Technology:** Preserve the existing stack; for greenfield with no preference follow Horizon technology defaults. Ask the owner only for consequential stack, spend, security or scope decisions.
