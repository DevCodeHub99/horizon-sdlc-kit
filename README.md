# Horizon SDLC Kit

A lean OpenBot-native skill and reusable 4-agent team setup for AI-assisted software delivery. GitHub Issues + Projects, two risk lanes, G0-G10 gates, CI-first verification and compact handoffs.

**No application runtime, separate database, VPS, polling service or extra AI provider is required.** Horizon is a skill, not an enforcement gateway. Permissions and approval boundaries must be implemented and verified through the actual installed services.

Version: **4.0.0-rc.3** (release candidate).

## Layout

```text
horizon-sdlc-kit/
├── VERSION
├── skills/horizon-sdlc/
│   ├── SKILL.md                 # Concise core rules
│   └── references/              # Load only when needed
│       ├── playbook.md
│       ├── security.md
│       ├── reference.md
│       ├── autonomy.md
│       └── technology.md
├── docs/openbot-setup.md        # Human/installer setup
├── agents/                     # Four portable role profiles
├── templates/                  # Optional target-repo rules, issue and CI templates
├── scripts/                    # Skill sync and maintainer checks
└── .github/workflows/kit-ci.yml  # Checks for this kit only
```

## One-prompt OpenBot setup

Paste into your OpenBot installer agent:

```text
Set up or upgrade Horizon SDLC v4.0.0-rc.3 from https://github.com/DevCodeHub99/horizon-sdlc-kit using docs/openbot-setup.md.
1. Clone into OpenBot Shared or inspect the existing clone and update only with owner approval; preserve local changes.
2. Reuse the four matching agents (Engineering Lead, Full Stack Engineer, Quality Engineer, Platform Engineer) and Horizon SDLC channel; do not duplicate agents or reset unrelated settings.
3. Verify the actual installed OpenBot capabilities and token scopes before granting autonomy. No source writes for QA, no broad admin or production credentials, no direct main writes. Unsupported access is BLOCKED and must stay manual.
4. Run the appropriate sync script to install the complete horizon-sdlc skill package and verify every managed file. Keep references on demand. Do not resume a partially failed sync.
5. Keep GitHub Issues + Projects as SSOT. Use native routines only after separately verified permission, dedup, budget and recovery controls; otherwise human-triggered. No extra infrastructure.
6. Owner selects the strictest applicable operating profile (see references/autonomy.md). Merge manual by default; only verified owner-enabled native non-production policy can automate eligible merges. Production promotion is owner-controlled.
7. Preserve existing stack; select greenfield defaults per references/technology.md and ask only consequential decisions. Return four-line handoff: verified evidence and BLOCKED items.
```

See [setup and upgrade guide](docs/openbot-setup.md), [security checklist](skills/horizon-sdlc/references/security.md) [playbook](skills/horizon-sdlc/references/playbook.md), [operating profiles](skills/horizon-sdlc/references/autonomy.md) and [technology selection](skills/horizon-sdlc/references/technology.md).

## Sync

Pass existing, owner-verified agent directories. Stop relevant agents/routines during sync; scripts preserve existing user files, back up changed managed files, and verify copies. Do not run sync against a directory chosen by an untrusted agent.

Windows PowerShell:

```powershell
.\scripts\sync.ps1 -TargetDirs "path\to\agent1","path\to\agent2"
```

macOS/Linux:

```bash
bash scripts/sync.sh /path/to/agent1 /path/to/agent2
```

## Maintainer validation

Run `python3 scripts/validate.py` using Python 3 standard library, only for development/CI; an OpenBot installation does not need Python. GitHub Actions checks package consistency and both platform sync scripts. Application repositories use their own CI and must adapt the optional Node starter to their stack. No target-repo setup or security settings are changed automatically.

Do not publish a stable release until a live isolated OpenBot smoke test proves role/tool enforcement and recovery.
