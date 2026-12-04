---
title: Troubleshooting
operation: troubleshooting
status: stable
layer: reference
description: "Symptom-cause-fix tables for common Spine errors across auth, types, RLS, migrations, and custom apps."
audience: [operator, ai]
tags: [troubleshooting, operations, rls, permissions, migrations]
related_primitives: [types, apps, items, logs, _spine-migrations, accounts, people, roles]
related_functions: [admin-data, auth, tests, logs]
related_guides: [test-your-code, write-a-migration, migrations, security-audit-checklist, environment-variables, deployment]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Troubleshooting

Use these tables to diagnose common Spine errors.

## Auth and account scoping

| Symptom | Cause | Fix |
|---|---|---|
| `isSystemAdmin()` always returns false | Function expects the full `RequestContext`, not `ctx.principal` | Pass the full `ctx` object |
| "Cannot coerce the result to a single JSON object" | Supabase joins return arrays or objects inconsistently | Normalize with `Array.isArray(role) ? role[0] : role` |
| RPC call hangs | No timeout on RPC | Wrap with `Promise.race()` and a short timeout |

## Type schema

| Symptom | Cause | Fix |
|---|---|---|
| `resolveTypeId()` returns the wrong type | Duplicate `kind,slug` pair across apps | Ensure global slug uniqueness; use `conflict: "kind,slug"` |
| Permissions or validation silently fail | Missing or stale `design_schema` | Re-run `install-app` after changing `seed/types.json` |
| Field permissions ignored | `fields.*.permissions` are overrides, not base grants | Set base grant in `record_permissions`; add field overrides only when needed |
| Writes to `types.created_by` fail | `public.types` has no `created_by`/`updated_by` columns | Remove those writes or add the columns via migration |

## Database and RLS

| Symptom | Cause | Fix |
|---|---|---|
| "relation does not exist" | `DB_SCHEMA` default mismatches migration schema | Set `DB_SCHEMA` consistently; default is `public` |
| Query returns empty despite permissions | RLS policy depends on auth context / `current_actor_id()` | Verify account header is set; check `design_schema.scope` |
| `logs` writes fail with column errors | Logs schema drift | Ensure migration `037_logs_schema_fix.sql` has run |

## Migrations and build

| Symptom | Cause | Fix |
|---|---|---|
| Migration order broken | Duplicate 3-digit prefix | Renumber to unique prefixes |
| Function signature error after migration | `CREATE OR REPLACE FUNCTION` cannot change signature | Drop old overload, then create new one |
| Netlify dev serves stale files | `dist/` not cleaned | Run full `npm run assemble`; it removes `dist/` first |
| Edited a function but netlify dev still runs the old code | netlify dev serves `.assembled/netlify/functions`, a copy built by the assemble script; saving a source file does not rebuild it | Run `npm run assemble:functions` (only changed functions rebundle). If netlify dev dies during the reload, restart it with `npm run dev:netlify` |
| App route 404 | `route_prefix` changed but hardcoded paths remain | Use `useAppPath()` for all internal links |

## Custom app development

| Symptom | Cause | Fix |
|---|---|---|
| Permissions or audit missing on custom records | Custom CRUD wrapper bypasses `admin-data` | Use `/api/admin-data` for runtime record CRUD |
| Seed overwrites other apps' data | Wrong `conflict` key | Roles: `app_id,slug`; Types: `kind,slug` with `inject_app_id: false` |
| `.single()` throws unexpectedly | Zero or multiple rows returned | Use `.maybeSingle()` when zero rows is acceptable; normalize joins |

## Quarantined endpoints

A few legacy endpoints reference tables that no longer exist (`ai-orchestrator.ts`, `pending-actions.ts`, `apps-accounts.ts`). Do not use them; they are kept out of the active API surface.
