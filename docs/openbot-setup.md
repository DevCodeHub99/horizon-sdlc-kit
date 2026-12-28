# OpenBot Setup Guide for `horizon-sdlc-kit`

Follow these steps to set up the 4-agent **Horizon** SDLC team. v4.0.0-rc.3 is OpenBot-native by default. No separate runtime, database/server or hardware requirement.

---

## 1. Prerequisites

- **OpenBot** installed and running (Windows, macOS, or Linux).
- **GitHub** account with a target repository (and **GitHub MCP** or `gh` CLI connected).
- **Shared folder** accessible to all 4 agents (for example, `OpenBot/Shared`).

---

## 2. Clone the Kit

Clone this repository into your OpenBot shared folder so every agent can read the same version:

```bash
git clone https://github.com/DevCodeHub99/horizon-sdlc-kit.git
```

---

## 3. Create the 4 Agents

Create four agents in OpenBot using the role definitions from `agents/`:

| Agent Name | Profile File | Autonomy Default | Role |
|---|---|---|---|
| **Engineering Lead** | `agents/engineering-lead.json` | `L0-L1` (Read & Plan) | Plan (`G0-G2`) & Close (`G10`) |
| **Full Stack Engineer** | `agents/full-stack-engineer.json` | `L0-L1`, then `L2-L3` (verified authorization only) | Build (`G3`) |
| **Quality Engineer** | `agents/quality-engineer.json` | `L0-L1` (Read-only) | Verify (`G4-G7`) |
| **Platform Engineer** | `agents/platform-engineer.json` | `L0-L1` (Manual prod) | Release (`G8-G9`) |

For each agent:
1. Reuse a matching role and channel if present; inspect its current settings first. Copy the `description` from its JSON file in `agents/` without overwriting unrelated user settings.
2. Add your target project folder (and `OpenBot/Shared`) under **Settings -> Folders**.
3. Verify actual role/tool identity and permissions using [security checklist](security.md). If OpenBot cannot enforce a role boundary, disable the overly broad tool or mark operation BLOCKED and let the owner perform it. QA read-only is a security requirement, not a prompt promise.
4. Owner selects the strictest applicable [operating profile](../skills/horizon-sdlc/references/autonomy.md). Keep merge manual by default; only verified owner-enabled native non-production policy can auto-merge eligible low-risk changes. Production promotion is owner-controlled, including Git-connected auto-deploy paths.

---

## 4. Sync the `horizon-sdlc` Skill

Find the 4 agent directories created by OpenBot (typically `<OpenBot>/Agents/agent-<id>`), then run the sync script:

- **Windows (PowerShell):**
  ```powershell
  cd horizon-sdlc-kit
  .\scripts\sync.ps1 -TargetDirs `
    "C:\path\to\OpenBot\Agents\agent-lead-id", `
    "C:\path\to\OpenBot\Agents\agent-fullstack-id", `
    "C:\path\to\OpenBot\Agents\agent-quality-id", `
    "C:\path\to\OpenBot\Agents\agent-platform-id"
  ```
- **macOS / Linux (Bash):**
  ```bash
  cd horizon-sdlc-kit
  ./scripts/sync.sh \
    /path/to/OpenBot/Agents/agent-lead-id \
    /path/to/OpenBot/Agents/agent-fullstack-id \
    /path/to/OpenBot/Agents/agent-quality-id \
    /path/to/OpenBot/Agents/agent-platform-id
  ```

This installs the complete managed skill package (`SKILL.md` plus `references/{playbook,security,reference,autonomy,technology}.md`) under `<agent-dir>/.agents/skills/horizon-sdlc/`. Verify every managed file hash and that each agent can read its installed references, not just the core skill. Pause agents/routines while syncing; keep the owner-controlled backups.

---

## 5. Create the Team Channel

1. Create a channel in OpenBot (e.g., **Horizon SDLC**).
2. Add all 4 agents to the channel.
3. Paste these channel instructions:
   ```text
   Follow horizon-sdlc (v4.0.0-rc.3) with GitHub Issues + Projects as the single source of truth.
   Route low-risk work (docs, copy, minor UI) through the Fast lane.
   Route standard/high-risk work (features, APIs, auth, DB, infra, workflows/policy) through G0-G10.
   Use 4-line handoffs (Status/Gate, Evidence, Gaps/Blockers, Next owner) with links only.
   Quality Engineer reviews the issue acceptance criteria and PR diff independently.
   Do not re-ask for actions in verified authorized scope. Merge manual by default; only owner-enabled verified native non-production exception. Production promotion and live destructive/incident operations are owner-controlled. Ask before scope change or spend. Apply technology selection defaults for unspecified greenfield projects. If actual permissions cannot enforce a boundary, stop and report BLOCKED. Keep context minimal: one owner, current SHA, relevant diff, compact handoff.
   ```

---

## 6. Configure Your Target Repository

Inspect and merge relevant drop-in templates into an explicitly authorized target repository, never overwrite unrelated configuration:

1. `templates/AGENTS.md` -> `<repo>/AGENTS.md`
2. `templates/.github/ISSUE_TEMPLATE/` -> `<repo>/.github/ISSUE_TEMPLATE/`
3. `templates/.github/workflows/ci.yml` is an optional **Node/npm starter**, not a universal workflow. Inspect existing CI first, preserve it and only add genuinely missing mandatory checks adapted to the target stack. Do not overwrite a working pipeline.

---

## 7. Run Your First Smoke Test

In the **Horizon SDLC** channel, send:

> In an explicitly disposable test repository, start a low-risk Fast lane issue to update the README with a setup note. Confirm the 4-line handoff, current-SHA CI and independent review; wait for owner approval before merging.

Verify that:
- **Full Stack Engineer** works on a branch and opens a PR.
- **CI** runs automatically.
- **Quality Engineer** reviews the PR diff independently.
- **Platform Engineer** waits for your approval before merging/deploying.
- Try a denied write using a synthetic fixture and test that a repeated CI signature stops repair. If the platform cannot enforce either, mark the capability BLOCKED; do not enable native automation.

---

## 8. Upgrading Later

```bash
cd horizon-sdlc-kit
git status --short
# Review upstream changes and selected version first; preserve local edits.
git pull --ff-only origin main
# Re-run sync.ps1 or sync.sh for your 4 agent directories
```

## Native routines (optional, only after capability checks)

Do not invent OpenBot API names or assume native routines support signed webhooks, persistent dedup or locks. Inspect the actual installed version and verify these features in a disposable repo first.

| Native capability | Minimal configuration / fallback |
|---|---|
| Issue intake | Owner-approved assignment -> Engineering Lead, one issue at a time |
| PR update | Route current SHA to Quality, only if author and reviewer isolated |
| CI failure | Route to Platform; classify transient vs code defect; builder receives only a scoped repair request |
| Durable dedup | Key by repo ID, PR + SHA or workflow run ID + attempt; if unsupported, use manual intake |
| Persistent budget | Max 2 patches + 1 transient retry per incident; if cannot persist, no autonomous repair |
| Lessons/metrics | Use GitHub issue/PR links and native tables only if useful; no new store required |
| Emergency stop | Owner disables routines, then revokes credentials directly from external services |

No scheduled polling by default. No paid providers or new agents. One event should wake one owner, not all four. Before enabling any native automated routine, test duplicate deliveries, stale SHAs, restart/recovery and permissions denial. If native integrations cannot enforce the necessary controls, use human-triggered operation. Do not add a separate gateway to fill missing features.

## Technology and operating profiles

Engineering Lead preserves the existing stack. For greenfield projects lacking a stack preference, apply [technology selection](../skills/horizon-sdlc/references/technology.md) during G0-G2; no extra services or cost unless authorized. Use the [operating profile](../skills/horizon-sdlc/references/autonomy.md) to avoid repeat human approvals for scoped tasks and capture explicit owner decisions for high-stakes actions. Do not activate native auto-merge without proving the full exception requirements.

## Token and compute discipline

- Start with core skill and current issue/PR. Load playbook only for workflow ambiguity; deep reference only for relevant auth/data/incident checks. No repeated whole-repo or whole-transcript reads.
- Prefer existing green CI results tied to current SHA; use targeted failing lines and exact evidence links. Never skip mandatory verification for token savings.
- Keep handoffs four lines; no duplicate agent broadcasts, speculative reviews or automatic re-review of unchanged SHA. Use one independent QA pass per revision, full-lane targeted checks where risk requires.
- Track model tokens/cost only if exposed by the provider; do not fabricate savings or add polling for usage. Aggregate existing event/gate data rather than adding telemetry infrastructure.
