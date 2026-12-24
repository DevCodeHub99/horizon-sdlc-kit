# horizon-sdlc-kit

Lean, reusable 4-agent SDLC kit for AI-assisted software delivery. Built around **GitHub Issues + Projects**, a **2-lane risk workflow**, **CI-first verification**, and **compact 4-line handoffs** to keep token usage low without sacrificing quality.

## Layout

```text
horizon-sdlc-kit/
├── VERSION                        # Semantic version (3.3.0)
├── skills/horizon-sdlc/SKILL.md   # Single source of truth for agent rules
├── docs/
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

## Quick Start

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
