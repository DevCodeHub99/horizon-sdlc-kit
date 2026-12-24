# OpenBot Setup Guide for `horizon-sdlc-kit`

Follow these steps to deploy the 4-agent **Horizon** SDLC team on any OpenBot installation in under 10 minutes.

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
| **Full Stack Engineer** | `agents/full-stack-engineer.json` | `L2-L3` (Branch & PR) | Build (`G3`) |
| **Quality Engineer** | `agents/quality-engineer.json` | `L0-L1` (Read-only) | Verify (`G4-G7`) |
| **Platform Engineer** | `agents/platform-engineer.json` | `L0-L1` (Manual prod) | Release (`G8-G9`) |

For each agent:
1. Copy the `description` from its JSON file in `agents/` into the OpenBot agent profile.
2. Add your target project folder (and `OpenBot/Shared`) under **Settings -> Folders**.
3. Keep **Quality Engineer** read-only (disable Computer Use / write tools where supported) so authors never approve their own code.
4. Keep **production deployment approval** manual for **Platform Engineer**.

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

This installs `skills/horizon-sdlc/SKILL.md` into `<agent-dir>/.agents/skills/horizon-sdlc/SKILL.md`.

---

## 5. Create the Team Channel

1. Create a channel in OpenBot (e.g., **Horizon SDLC**).
2. Add all 4 agents to the channel.
3. Paste these channel instructions:
   ```text
   Follow horizon-sdlc (v3.3.0) with GitHub Issues + Projects as the single source of truth.
   Route low-risk work (docs, copy, minor UI) through the Fast lane.
   Route standard/high-risk work (features, APIs, auth, DB, infra) through G0-G10.
   Use 4-line handoffs (Status/Gate, Evidence, Gaps/Blockers, Next owner) with links only.
   Quality Engineer reviews the issue acceptance criteria and PR diff independently.
   Always ask the human owner before production deploys, scope changes, or destructive actions.
   ```

---

## 6. Configure Your Target Repository

Copy the drop-in templates from `templates/` into every project repo the team works on:

1. `templates/AGENTS.md` -> `<repo>/AGENTS.md`
2. `templates/.github/ISSUE_TEMPLATE/` -> `<repo>/.github/ISSUE_TEMPLATE/`
3. `templates/.github/workflows/ci.yml` -> `<repo>/.github/workflows/ci.yml` (adjust Node version and `npm` scripts to match your stack).

---

## 7. Run Your First Smoke Test

In the **Horizon SDLC** channel, send:

> Start a low-risk Fast lane issue in `<owner>/<repo>` to update the README with a setup note. Confirm the 4-line handoff format and CI check before merging.

Verify that:
- **Full Stack Engineer** works on a branch and opens a PR.
- **CI** runs automatically.
- **Quality Engineer** reviews the PR diff independently.
- **Platform Engineer** waits for your approval before merging/deploying.

---

## 8. Upgrading Later

```bash
cd horizon-sdlc-kit
git pull origin main
# Re-run sync.ps1 or sync.sh for your 4 agent directories
```
