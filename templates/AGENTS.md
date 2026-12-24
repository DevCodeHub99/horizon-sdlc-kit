# Horizon Project Rules

This repository follows the **Horizon** lean 4-agent SDLC workflow.

- **Single source of truth:** GitHub Issues + Projects.
- **Two lanes:** Low-risk changes (docs, copy, minor UI) use the Fast lane; features, APIs, auth, DB, and infra use the Full lane (`G0-G10`).
- **CI first:** All lint, typecheck, test, and build checks must pass in GitHub Actions. Never weaken checks to force a pass.
- **Separation of duties:** Authors never approve their own PRs. Production deploys require human approval.
- **Repair budget:** Max 2 auto-fix patches + 1 transient retry per incident.
- **Handoffs:** Pass issue #, PR link, changed files, and a 4-line summary (`Status/Gate`, `Evidence`, `Gaps/Blockers`, `Next owner`).
