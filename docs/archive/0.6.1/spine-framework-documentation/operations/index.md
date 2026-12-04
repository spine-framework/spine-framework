---
title: Operations
operation: index
status: stable
layer: overview
description: "Hub for Spine operational runbooks covering deployment, migrations, environment setup, troubleshooting, and security audits."
audience: [developer, operator]
tags: [operations, deployment, migrations, troubleshooting, security]
related_primitives: [_spine-migrations, apps, types, items]
related_functions: [admin-data]
related_guides: [environment-variables, deployment, migrations, troubleshooting, security-audit-checklist, quickstart]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Operations

This section contains practical runbooks for running, deploying, and maintaining Spine. Use it when you need to configure a new environment, deploy a release, run migrations, or investigate failures.

## Runbooks

| Topic | What it covers |
|---|---|
| [Environment variables](./environment-variables.md) | Required and optional env vars for Supabase, Vite, AI, CLI, and app-specific features |
| [Deployment](./deployment.md) | Build, assemble, verify, and deploy steps for Netlify |
| [Migrations](./migrations.md) | How to author, run, and rollback SQL migrations |
| [Troubleshooting](./troubleshooting.md) | Common symptoms with causes and fixes |
| [Security audit checklist](./security-audit-checklist.md) | Periodic checks for RLS, secrets, permissions, and auth |

## Operational principles

1. **Keep framework code read-only.** Treat `.framework/` as managed by the Spine team. App code belongs in `custom/`.
2. **Run migrations before deploying code that depends on them.** Migrations use direct Postgres access and are recorded in `public._spine_migrations`.
3. **Never expose service role keys in the browser bundle.** Only `VITE_*` variables reach the frontend.
4. **Route runtime record CRUD through `/api/admin-data`.** Direct DB writes bypass validation, triggers, and audit logging.
5. **Prefer base-restrictive permissions.** Start with the smallest `record_permissions` and loosen specific fields when needed.

## Quick reference commands

| Task | Command |
|---|---|
| Install an app | `npm run spine-framework install-app <slug>` |
| Run migrations | `npm run spine-framework migrate` |
| Preview pending migrations | `npm run spine-framework migrate -- --dry-run` |
| Assemble and verify | `npm run assemble && npm run verify` |
| Production build | `npm run build` |
| Local dev server | `npm run dev` / `netlify dev` |

## Getting help

- [Framework architecture](../concepts/architecture-overview.md)
- [CLI guide](../reference/cli/index.md)
- [Design schema spec](../design-schema/spec.md)
- [Authorization model](../concepts/auth-permissions-rls.md)
