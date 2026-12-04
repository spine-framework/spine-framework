---
title: Migrations
operation: migrations
status: stable
layer: reference
description: "How to author, name, run, and roll back idempotent SQL migrations in Spine."
audience: [developer, operator]
tags: [migrations, operations, rls, permissions, build]
related_primitives: [_spine-migrations, items, accounts]
related_functions: []
related_guides: [write-a-migration, troubleshooting, security-audit-checklist, deployment]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Migrations

Migrations are plain SQL files applied in alphanumeric order. Framework migrations live in `.framework/migrations/`; project-specific migrations live in `custom/migrations/`. Applied files are recorded in `public._spine_migrations`.

## File naming

| Format | Example |
|---|---|
| `{3-digit number}_{descriptive_name}.sql` | `001_schema.sql`, `026_fix_rls_policies.sql` |

Use gaps (`003`, `010`, `015`) so future migrations can be inserted without renumbering. Old migrations can be archived to `.framework/migrations/archive/`.

## Recommended order inside a migration

1. Extensions: `CREATE EXTENSION IF NOT EXISTS`
2. Tables: `CREATE TABLE IF NOT EXISTS`
3. Columns, constraints, foreign keys
4. Functions: `CREATE OR REPLACE FUNCTION`
5. Triggers and trigger functions
6. RLS policies (drop then recreate)
7. Indexes: `CREATE INDEX IF NOT EXISTS`
8. Seed data: `INSERT ... ON CONFLICT DO NOTHING`

## Idempotency patterns

```sql
-- Tables
CREATE TABLE IF NOT EXISTS public.accounts (...);

-- Indexes
CREATE INDEX IF NOT EXISTS idx_accounts_parent ON public.accounts(parent_id);

-- Functions
CREATE OR REPLACE FUNCTION public.current_actor_id() RETURNS uuid AS $$...$$;

-- Policies
DROP POLICY IF EXISTS items_access ON public.items;
CREATE POLICY items_access ON public.items FOR ALL USING (...);

-- Constraints in a DO block
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_constraint WHERE conname = 'uq_my_constraint'
  ) THEN
    ALTER TABLE public.my_table ADD CONSTRAINT uq_my_constraint UNIQUE (...);
  END IF;
END $$;
```

## Function signature changes

`CREATE OR REPLACE FUNCTION` cannot change parameters. To change a signature:

- Drop the old overload in one migration, then create the new signature in the same or next migration; or
- Create a new function with a different name.

## Running migrations

```bash
# Show pending migrations without applying
npm run spine-framework migrate -- --dry-run

# Apply framework + custom migrations
npm run spine-framework migrate

# Apply only framework migrations
npm run spine-framework migrate -- --framework-only
```

Migrations use a direct Postgres connection via `SUPABASE_URL` + `SUPABASE_DB_PASSWORD`.

## Migration checklist

- [ ] File name uses a unique 3-digit prefix.
- [ ] SQL is idempotent (uses `IF NOT EXISTS`, `DROP ... IF EXISTS`, `ON CONFLICT`).
- [ ] Policies are dropped before recreating.
- [ ] Function signature changes drop the old overload first.
- [ ] Seed data uses `ON CONFLICT DO NOTHING` or proper upsert.
- [ ] Migrations run successfully with `--dry-run` before being committed.
- [ ] New columns have sensible defaults or backfill scripts if required.

## Gotchas

- Duplicate 3-digit prefixes break ordering. Renumber files if collisions occur.
- A failed statement logs an error but the runner continues with the next file. Always review output.
- Migration records are stored in `public._spine_migrations`. Do not edit this table manually unless recovering from a failed run.
- There is no automatic down-migration runner. Back up the database before destructive changes.
