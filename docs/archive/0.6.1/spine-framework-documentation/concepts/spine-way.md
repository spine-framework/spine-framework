---
title: Spine Way
concept: spine-way
status: stable
layer: concept
description: "Eleven fundamental rules every custom app, function, and migration must satisfy to stay aligned with the framework."
audience: [ai, developer]
tags: [spine-way, fundamentals, core, custom, boundary, permissions, rls, migrations, types, admin-data]
related_primitives: [apps, types, roles, items, accounts, people]
related_functions: [admin-data, auth, types]
related_guides: [create-an-app, create-a-type, create-a-function, write-a-migration, test-your-code]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Spine Way

A concise checklist of rules every Spine extension, skill, or proposal must satisfy. Use it to evaluate designs before writing code.

## 1. Core never imports from custom

- `.framework/` must not contain `import ... from 'custom/'`, `import ... from '../custom/'`, or hardcoded custom app slugs.
- Custom code must extend core through data (apps, types, roles, webhooks) or custom functions placed in `custom/`.

## 2. Custom code uses `@core/*` aliases, not relative paths into `.framework/`

- From custom apps: `import { useAppPath } from '@core/hooks/useAppPath'`.
- From custom functions after assembly: `import { createHandler } from './_shared/middleware'` (the shared layer is copied next to the function).

## 3. Custom apps register through `public.apps`

- A custom app is defined by a `manifest.json`, installed via `install-app`, and represented as a row in `public.apps`.
- Do not statically import custom app components into `.framework/src/`.

## 4. Runtime record CRUD goes through `/api/admin-data`

- Use `/api/admin-data` for creating, reading, updating, and deleting `items`, `threads`, `messages`, `links`, `attachments`, `watchers`.
- Do not write custom Netlify function wrappers for runtime CRUD; that bypasses validation, permissions, triggers, and audit.

## 5. Types define behavior via `design_schema`

- Domain logic belongs in the type's `design_schema` (fields, views, permissions, functionality), not in hardcoded handler branches.
- `validation_schema` is auto-generated from `design_schema`; do not hand-edit it.

## 6. `record_permissions` are the base grant; field permissions are overrides

- Start with the most restrictive `record_permissions` per role.
- Add `fields.<name>.permissions` only to loosen or further restrict a specific field.
- `system: true` fields should restrict `write` to `system_admin`.

## 7. RLS must be enabled with correct policies

- Every table storing tenant or account data must have RLS enabled.
- Policies must use `current_actor_id()` and `get_accessible_accounts()` correctly.
- Use `adminDb` only when bypassing RLS is necessary; prefer `ctx.db` for user-scoped work.

## 8. Migrations are idempotent and ordered

- File naming: `NNN_description.sql` with unique 3-digit prefixes.
- Use `IF NOT EXISTS`, `DROP POLICY IF EXISTS`, `ON CONFLICT DO NOTHING`, and conditional `DO $$` blocks.
- Framework migrations run before custom migrations unless `--framework-only` is set.

## 9. Field storage follows the system flag

- `system: true` fields are stored as top-level record columns (`record.title`, `record.status`).
- Non-system fields are stored inside `record.data.<field>`.
- Send payloads accordingly to `/api/admin-data`.

## 10. Secrets and service keys stay on the backend

- Browser code uses `VITE_SUPABASE_ANON_KEY` and `VITE_SUPABASE_URL` only.
- `SUPABASE_SERVICE_ROLE_KEY`, `SUPABASE_DB_PASSWORD`, and app secrets never appear in frontend code or committed env files.

## 11. Single-flight work claims via an atomic DB lease

- Long-running or side-effecting work that must have exactly one driver claims a lease through an atomic statement (`INSERT ... ON CONFLICT`, row lock, conditional `UPDATE`) — never a read-then-write check.
- The holder heartbeats and releases with a token; a failed token check is a write fence, not an error.
- Supervisors recover by watching persisted state, not by trusting the HTTP response, and bound their retry attempts.
- See [Concurrency & Idempotency](./concurrency-and-idempotency.md) for the full pattern and the anti-patterns it replaces.

## Applying the checklist

Before approving or implementing a change, confirm every relevant item is satisfied. If a change violates the Spine Way, either redesign it or document an explicit exception with a migration and security review.

## Related docs

- [Core vs Custom Boundary](./core-vs-custom-boundary.md)
- [Concurrency & Idempotency](./concurrency-and-idempotency.md)
- [Auth, Permissions & RLS](./auth-permissions-rls.md)
- [Design Schema](./design-schema.md)
- [App Lifecycle](./app-lifecycle.md)
- [Write a Migration](../developer-guide/write-a-migration.md)
- [admin-data](../reference/functions/admin-data.md)
