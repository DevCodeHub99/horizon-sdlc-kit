# Horizon Optional Reference Checklists

Open this file **only** when a task involves **authentication**, **database migrations**, **production incidents**, or **deep failure analysis**. For everyday work, use [playbook.md](playbook.md).

---

## 1. Authentication & Origin Matrix

| Role | Required check |
|---|---|
| **Engineering Lead (G1-G2)** | Specify exact trusted origins per environment (local, preview alias, production) and behavior when secrets are missing. |
| **Full Stack Engineer (G3)** | Fail fast on missing `AUTH_SECRET` / env vars; separate public URL from trusted origin policy; share server-side validation across register/reset. |
| **Quality Engineer (G4-G7)** | Run browser E2E on a production build and protected preview (register, verify, login, dashboard, logout, reset, re-login) on desktop + mobile; verify expired tokens, revoked sessions, and unrelated origins are denied. |
| **Platform Engineer (G8-G9)** | Confirm live public host and auth journey; monitor unexpected `403` responses alongside `5xx` and latency. |

---

## 2. Database Migration Sequence (Expand -> Contract)

1. **Expand:** Add compatible columns/tables. Rehearse on representative data and confirm a recent backup can be restored.
2. **Deploy compatible code:** Keep the previous app version working; make writes idempotent.
3. **Backfill:** Run in bounded batches with checkpoints and a pause control; stop on lock waits or unexpected row counts.
4. **Verify:** Reconcile row counts and business totals under both old and new versions.
5. **Contract:** Remove obsolete fields in a later approved release after the rollback window closes.

---

## 3. Incident Runbook (SEV1-SEV3)

- **SEV1:** Widespread outage, data exposure, or corruption. Page incident owner, freeze releases, contain first.
- **SEV2:** Core journey unavailable for a subset of users. Assign lead, quantify impact, prepare mitigation.
- **SEV3:** Limited defect with workaround. Open a prioritized GitHub issue with reproduction.

Steps:
1. Assign one human incident lead; record UTC start time, affected service, revision, and impact.
2. Freeze conflicting deployments; preserve redacted logs.
3. Execute the safest reversible action with explicit approval; verify recovery on the original failing journey.
4. Draft stakeholder update (approval required before sending).
5. Within 2 working days, record root cause, detection gap, and a prevention issue + regression test.

---

## 4. Failure Analysis Probes

| Family | Probe | Expected property |
|---|---|---|
| Input & time | Empty, oversized, Unicode, timezone/expiry boundary | Consistent validation and agreed decision time |
| Identity | Revoked session, role change, wrong tenant, guessed ID | No unauthorized read, mutation, or disclosure |
| Concurrency | Double click, stale tab, duplicate/reordered event | One intended effect or clear conflict |
| Storage | Deadlock, partial write, interrupted backfill | Invariants hold and recovery resumes safely |
| External systems | Timeout after success, rate limit, late callback | Reconcile state before retrying |
| UX | Keyboard only, slow network, small screen | Clear status, accessible recovery, preserved input |
