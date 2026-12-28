# Changelog

## 4.0.0-rc.3 (proposed OpenBot skill-only candidate)

- Add risk-based Development, Controlled delivery, and High-stakes production profiles; pre-authorize scoped work, keep merge manual by default, and permit only an independently enforced owner-enabled non-production auto-merge exception. Production promotion remains owner-controlled.
- Add stack-agnostic technology selection and minimal greenfield defaults; preserve existing stack and escalate costly, irreversible or security-sensitive decisions. Both references load on demand.
- Include both references in sync scripts and verify them in maintainer CI.

- Keep Horizon a portable OpenBot skill kit: four roles, two lanes, G0-G10, L0-L6, compact handoffs, GitHub tracker.
- Add explicit trust boundaries, native capability checks, owner-controlled emergency steps and bounded retries. No runtime, custom gateway, database, new provider or background service.
- Package on-demand references with the skill; preserve old docs paths as links. Sync scripts verify all managed files, keep backups of changed files and skip identical copies.
- Add maintainer-only kit CI and checks for packaged files, profiles, version, links, installation and safe failures. Harden optional Node project CI starter; adapt explicitly to each project.
- Do not claim actual OpenBot permission enforcement, live event automation, Windows sync, or production readiness until those checks run in the real environment.

Unpublished rc.1 runtime experiment is intentionally excluded from this release.
