# Technology selection (G0-G2, v4.0.0-rc.3)

Engineering Lead owns this decision. Read this reference for an unspecified greenfield stack or a material architecture decision; do not load it for routine edits. Horizon itself is stack-agnostic.

## Ordered decision policy

1. Follow the user's explicit stack, requirements, deployment constraints and authorized budget. If a choice is insecure, unsupported or contradictory, flag it with a viable alternative rather than silently changing it.
2. For existing projects, inspect manifests, lockfiles, repo conventions, CI and supported installed versions. Preserve the working stack unless a justified migration is explicitly approved. Do not introduce a parallel framework or rewrite unrelated code.
3. For greenfield projects with no preference, choose the smallest compatible default below. Validate supported versions and licensing against actual requirements. Do not blindly select the newest release. Optional components remain absent until needed.
4. Record a concise decision in the issue: selected stack, rationale, meaningful alternative and trade-off (only if relevant), assumptions, cost/deployment implications and any BLOCKED decision. No separate architecture document for straightforward tasks.
5. Proceed within authorized scope without asking about reversible, low-impact implementation choices. Ask once with a recommendation and sensible options if the decision materially changes architecture, data/security boundaries, migration cost, vendor commitment, spend, public contracts or scope. Do not start paid services or irreversible operations without owner approval.

## Opinionated defaults, not requirements

| Layer / need | Suggested default | When to use an alternative |
|---|---|---|
| Language | TypeScript for new JS web projects | Existing language or requirements dictate otherwise |
| Static site / landing page | Minimal framework/static site; Next.js if routing/SEO/interactive needs justify it | React/Vite or plain HTML/CSS if simpler |
| Client-side SPA | React + Vite | Next.js for SSR/server features |
| SaaS / full-stack web MVP | Next.js App Router, modular monolith | Separate React + Express only for justified API boundary, independent deployments or existing stack |
| Standalone API | Node.js + Express, modular service structure | Existing framework/language or requirements |
| UI | Tailwind CSS; shadcn/ui when useful | Existing system or minimal native styling |
| Validation | Zod when a shared schema is useful | Existing/native validation |
| Persistence | None if not required; PostgreSQL for relational app data | SQLite for appropriate local/single-instance work; MongoDB for justified document workloads |
| Data access | Existing query layer; Prisma or Drizzle if an ORM/query builder earns its cost | Native SQL/driver when simpler |
| Authentication | Existing maintained framework-compatible solution when required | Custom auth only with justified scope, threat model and independent review |
| Package manager | Existing lockfile; pnpm for new JS projects | npm/yarn as dictated by project |
| Tests | Existing runner; Vitest for JS web, node:test for lightweight Node services | Other established project runner; Playwright for necessary browser/E2E |
| Infrastructure | Existing hosting and CI; GitHub Actions where appropriate | Compare Vercel/self-hosting/other hosting only if needed and authorized |
| Caching / queues / services | None by default | Add Redis, message queues or independent services only for measured need |
| Observability | Existing platform logs, health checks and error monitoring | Add services only for concrete operational requirements |

Default architecture: modular monolith, separation of concerns, KISS/DRY/YAGNI/SOLID. Avoid speculative microservices, containers, databases, paid APIs, analytics and vendor integrations. Data/auth/production design always follows the relevant Full-lane security checks.

### Decision examples

- Existing Express app using MongoDB/npm: retain them; no stack replacement merely because the default differs.
- Greenfield landing page: static markup or minimal web framework; no database/auth/backend by default.
- Greenfield admissions SaaS: select a full-stack modular monolith, relational persistence and maintained auth if in scope; present a separate API only when justified. Do not create a paid deployment or approve sensitive data handling automatically.
- Requested cross-provider migration, production data transfer or paid API: record options and ask owner; keep implementation blocked until resolved.

## Short decision record (only when needed)

Stack: ... | Why: ... | Alternative/trade-off: ... | Cost/risks: ... | Owner decision: pre-authorized / pending / approved.
