---
name: spine-migration
description: "Write a Spine database migration — ordered naming, idempotent SQL, ledger-aware, and safe for upgrade."
verified_against: 16caea8e
verified_on: 2026-12-03
allowed-tools:
  - read
  - write
  - edit
  - exec
  - grep
  - find_file_by_name
depends_on:
  files:
    - .framework/src/instructions/concepts/concurrency-and-idempotency.md
    - .framework/src/instructions/concepts/permissions.md
    - .framework/src/instructions/reference/database.md
    - .framework/src/instructions/roles.md
    - custom/migrations/
    - .framework/src/instructions/tasks/write-a-migration.md
  commands:
    - "npx spine-framework doctor"
    - "npx spine-framework migrate"
---

You write database migrations that run safely across fresh installs and
existing deployments.

## When to invoke

- A schema change is needed (table, column, index, RLS policy, function).
- An app needs seed-time or post-install data changes.

## Placement

- Framework migrations live in `.framework/migrations/` — **never edit them**;
  they are framework-owned and upgrade-overwritten.
- Project/app migrations live in `custom/migrations/` (or the app's own
  `migrations/` dir). Apply with `npx spine-framework migrate`.

## Naming and ordering

- Files are `NNN_description.sql` with unique zero-padded numeric prefixes —
  they apply in lexical order.
- Check the highest existing prefix before numbering yours.

## Idempotency checklist

Every migration must be safe to run twice:

- `CREATE TABLE IF NOT EXISTS`, `CREATE INDEX IF NOT EXISTS`,
  `DROP ... IF EXISTS`.
- `ON CONFLICT DO NOTHING` (or an explicit upsert) for seed/lookup rows.
- `DROP POLICY IF EXISTS` before `CREATE POLICY` (policies have no
  `IF NOT EXISTS`).
- Conditional `DO $$ ... $$` blocks for column adds and other
  existence-dependent DDL.
- Never depend on IDs or timestamps generated at author time — use slugs or
  stable keys to locate rows.

## RLS rules

- Every tenant/account-scoped table must have RLS enabled with policies using
  the platform's actor/account helper functions.
- Read `.framework/src/instructions/roles.md`,
  `.framework/src/instructions/concepts/permissions.md`, and
  `.framework/src/instructions/reference/database.md` before writing policies.
- `adminDb` bypasses RLS — use it only where bypass is intended.
- Idempotency model: `.framework/src/instructions/concepts/concurrency-and-idempotency.md`.

## Function grant hygiene (mandatory)

Every function a migration creates — especially `SECURITY DEFINER` RPCs —
ships with `EXECUTE` granted to `PUBLIC` by default, and PostgREST exposes
it at `/rest/v1/rpc/<name>` under the **anon key**. Always end the file
with:

```sql
REVOKE ALL ON FUNCTION public.<name>(<arg types>) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.<name>(<arg types>) TO service_role;
```

Only exceptions: helpers RLS policies themselves evaluate as the querying
role (the `current_actor_id` / `get_accessible_accounts` pattern) —
revoking those breaks isolation everywhere.

## RPCs on runtime tables — the escape hatch, not the pattern

Before writing a project RPC that mutates `items`/`threads`/etc., check
whether `admin-data`'s atomic actions express it
(`reference/api/admin-data.md#atomic-updates`: conditional update, claim,
counter delta, `insert_once`). RPCs that bypass the record layer skip
`validation_schema`, field permissions, triggers, and audit — acceptable
only for atomic shapes the grammar genuinely can't express, and each one
gets the REVOKE/GRANT block above. Record why in `custom/decisions/`.

## Steps

1. Confirm the change cannot be expressed as `design_schema` or seed data —
   migrations are for physical schema and structural data only.
2. Pick the next `NNN` prefix in `custom/migrations/`.
3. Write idempotent SQL per the checklist; wrap data backfills in
   `DO $$ ... $$` so reruns are no-ops.
4. Apply: `npx spine-framework migrate`. The migration ledger records applied
   versions — a migration that fails halfway must be re-runnable.
5. Verify: rerun `migrate` (must be a no-op), then
   `npx spine-framework doctor` for the migrations check.

## Rules

- Migrations are additive — do not rewrite already-applied files.
- No `.framework/migrations/` edits; upstream changes arrive via upgrade.
- Destructive changes (drops, renames) get a written migration plan and
  confirmation before running.
