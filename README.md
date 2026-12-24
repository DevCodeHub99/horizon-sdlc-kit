# horizon-sdlc-kit

Lean, reusable 4-agent SDLC kit for AI-assisted software delivery. Built around **GitHub Issues + Projects**, a **2-lane risk workflow**, **CI-first verification**, and **compact 4-line handoffs** to keep token usage low without sacrificing quality.

## Layout

```text
horizon-sdlc-kit/
├── VERSION                        # Semantic version (3.3.0)
├── skills/horizon-sdlc/SKILL.md   # Single source of truth for agent rules
├── docs/
│   ├── openbot-setup.md           # Step-by-step OpenBot installation guide
│   ├── playbook.md                # Lean 2-lane workflow & team rules
│   └── reference.md               # On-demand auth, DB, incident & failure checklists
├── agents/                        # Portable role definitions (4 agents)
│   ├── engineering-lead.json
│   ├── full-stack-engineer.json
│   ├── quality-engineer.json
│   └── platform-engineer.json
├── templates/                     # Drop into any target project repo
│   ├── AGENTS.md
│   └── .github/
│       ├── workflows/ci.yml
│       └── ISSUE_TEMPLATE/
│           ├── low-risk.md
│           └── full-lane.md
└── scripts/
    ├── sync.ps1                   # Sync skill into OpenBot / agent folders (Windows)
    └── sync.sh                    # Sync skill into agent folders (macOS / Linux)
```

## One-Prompt OpenBot Setup

Paste this single prompt into any OpenBot agent to set up the entire 4-agent **Horizon** team automatically:

```text
Set up the Horizon SDLC v3.3.0 team from https://github.com/DevCodeHub99/horizon-sdlc-kit.git using docs/openbot-setup.md:
1. Clone the repo into the OpenBot shared folder (or pull if it already exists).
2. Read agents/*.json and reuse matching existing agents or create the 4 missing ones: Engineering Lead (L0-L1), Full Stack Engineer (L2-L3), Quality Engineer (read-only L0-L1), and Platform Engineer (L0-L1, manual prod promotion).
3. Run scripts/sync.ps1 (Windows) or scripts/sync.sh (macOS/Linux) to install skills/horizon-sdlc/SKILL.md into all 4 agents.
4. Create or update a team channel named "Horizon SDLC", add all 4 agents, and apply the channel instructions from docs/openbot-setup.md.
5. Keep production deployments, scope changes, and destructive actions behind manual human approval.
6. Return a short summary with what was created/reused, synced skill paths, and any remaining gaps.
```

## Quick Start

For the full OpenBot walkthrough (creating the 4 agents, syncing skills, setting up the channel, and running your first smoke test), see **[docs/openbot-setup.md](docs/openbot-setup.md)**.

1. **Adopt in a target project:** Copy `templates/AGENTS.md` and `templates/.github/` into your project repository. Adjust the CI commands in `.github/workflows/ci.yml` to match your stack.
2. **Sync the core skill to your agents:**
   - Windows (PowerShell):
     ```powershell
     .\scripts\sync.ps1 -TargetDirs "path\to\agent1","path\to\agent2"
     ```
   - macOS / Linux (Bash):
     ```bash
     ./scripts/sync.sh /path/to/agent1 /path/to/agent2
     ```
3. **Create the 4 agents:** Use the profiles in `agents/` (`engineering-lead`, `full-stack-engineer`, `quality-engineer`, `platform-engineer`).

## Upgrading

Edit rules in `skills/horizon-sdlc/SKILL.md` or `docs/`, bump `VERSION`, commit and tag (e.g. `git tag v3.4.0`), then re-run `sync.ps1` / `sync.sh` on any system to roll out the update cleanly.
