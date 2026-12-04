---
title: Write a Migration
guide_type: how-to
audience: [developer]
prerequisites: []
layer: guide
status: stable
description: "Add or change raw database schema safely with idempotent SQL migrations."
tags: [migrations, backend, types, custom-apps]
related_primitives: [types]
related_functions: []
related_guides: [create-a-type, test-your-code]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Write a Migration

How to add or change raw database schema (tables, columns, RPCs, RLS
policies) that go beyond what `design_schema` can express.

> Most new fields on your data belong in a type's `design_schema` (see
> [Create a Type](./create-a-type.md)), not in a migration. Use a migration
> only for real schema changes: new tables, indexes, constraints, RPC
> functions, or RLS policies.

## 1. Create the migration file

Custom migrations live in `custom/migrations/` as plain `.sql` files, applied
after core's own migrations in `.framework/migrations/`.

```bash
touch custom/migrations/001_my_feature_table.sql
```

Naming convention: `NNN_description.sql`, zero-padded, applied in filename
order. Framework migrations use the same scheme in `.framework/migrations/`
(e.g. `023_match_embeddings_rpc.sql`).

## 2. Write idempotent SQL

```sql
-- custom/migrations/001_my_feature_table.sql
CREATE TABLE IF NOT EXISTS my_feature_logs (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  account_id UUID NOT NULL REFERENCES accounts(id),
  event_name TEXT NOT NULL,
  payload JSONB,
  created_at TIMESTAMPTZ DEFAULT NOW()
);

ALTER TABLE my_feature_logs ENABLE ROW LEVEL SECURITY;

CREATE POLICY my_feature_logs_tenant_isolation ON my_feature_logs
  USING (account_id = current_account_id());
```

Prefer `CREATE TABLE IF NOT EXISTS`, `ADD COLUMN IF NOT EXISTS`, and
`ON CONFLICT DO NOTHING/UPDATE` so migrations are safe to re-run.

## 3. Apply the migration

```bash
# Preview what would run
npm run spine-framework migrate -- --dry-run

# Apply framework + custom migrations
npm run spine-framework migrate

# Apply only framework migrations, skipping custom/
npm run spine-framework migrate -- --framework-only
```

This requires `SUPABASE_URL` and `SUPABASE_DB_PASSWORD` in `.env`. Applied
filenames are tracked in the `_spine_migrations` table so each migration runs
exactly once.

## 4. Verify

```sql
SELECT filename, applied_at FROM _spine_migrations ORDER BY applied_at DESC;
```

```bash
# Confirm the new table/column exists
psql "$SUPABASE_URL" -c "\d my_feature_logs"
```

## Next steps

- [Create a Type](./create-a-type.md) — for schema that belongs in `design_schema` instead
- [Test Your Code](./test-your-code.md) — cover code that depends on new schema

## Gotchas

- Migrations are tracked by filename in `_spine_migrations`; renaming an
  already-applied file causes it to be re-run as "new" — don't rename applied
  migrations.
- Write migrations idempotently (`IF NOT EXISTS`, `ON CONFLICT`) since a
  failed migration can leave a partially-applied statement and require a
  manual fix before re-running.
- New tables need RLS enabled and a tenant-isolation policy, or they will be
  fully open (if RLS is off) or fully closed (if RLS is on with no policy).
- Every `SECURITY DEFINER` function must pin `SET search_path = public` and,
  in the same migration, revoke the default public grant:

  ```sql
  REVOKE ALL ON FUNCTION public.my_rpc(<arg types>) FROM PUBLIC, anon, authenticated;
  GRANT EXECUTE ON FUNCTION public.my_rpc(<arg types>) TO service_role;
  ```

  Skipping this leaves the function callable at `/rest/v1/rpc/my_rpc` with
  nothing but the public anon key. The only sanctioned exceptions are the
  RLS-helper allowlist (`current_actor_id`, `get_accessible_accounts`) — RLS
  policies evaluate those as the querying role, so revoking them would break
  isolation schema-wide. `.framework/tests/unit/security-definer-grants.test.ts`
  enforces both rules.
- `npm run spine-framework migrate` with no `--framework-only` flag runs both
  `.framework/migrations/` and `custom/migrations/` — be careful running it
  against a shared/staging database without reviewing pending files first via
  `--dry-run`.
- Prefer `design_schema` field additions over new columns whenever the data
  is per-record and doesn't need dedicated indexes or constraints.
