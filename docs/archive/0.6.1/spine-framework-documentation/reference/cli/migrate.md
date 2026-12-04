---
title: migrate
description: Applies framework and custom SQL migrations in dependency order.
cli: migrate
status: stable
layer: reference
audience: [developer]
tags: [cli, migrate, migrations, operations]
related_primitives: [_spine-migrations, items, accounts]
related_functions: []
related_guides: [write-a-migration, troubleshooting]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# `migrate`

Applies plain SQL migrations in dependency order and records each applied file in `public._spine_migrations`.

## Command

```bash
npx tsx .framework/cli/index.ts migrate
```

or

```bash
npm run spine-framework migrate
```

## Options

| Option | Default | Description |
|---|---|---|
| `--framework-only` | `false` | Skip custom app migrations and apply only `.framework/migrations/` |
| `--dry-run` | `false` | List pending migrations without applying them |
| `--db-password <password>` | from env | Override `SUPABASE_DB_PASSWORD` |

## What it does

1. Loads environment variables from `.env` / `.xenv`.
2. Collects migration files from `.framework/migrations/` and `custom/migrations/`.
3. Connects directly to Postgres using `SUPABASE_URL` and `SUPABASE_DB_PASSWORD`.
4. Creates `public._spine_migrations` if it does not exist.
5. Applies every pending SQL file in alphanumeric order and records the filename.

## Migration directories

| Directory | Purpose |
|---|---|
| `.framework/migrations/` | Framework schema, RPCs, RLS policies, system seeds |
| `custom/migrations/` | App-specific or project-specific schema changes |

## Examples

```bash
# Apply all pending migrations
npm run spine-framework migrate

# Preview what would run
npm run spine-framework migrate -- --dry-run

# Apply only framework migrations
npm run spine-framework migrate -- --framework-only

# Override the database password for one run
npx tsx .framework/cli/index.ts migrate --db-password <password>
```

## Required environment variables

| Variable | Required | Description |
|---|---|---|
| `SUPABASE_URL` | Yes | Server-side Supabase project URL |
| `SUPABASE_DB_PASSWORD` | Yes | Postgres password for direct SQL migrations |

## Gotchas

- Migrations run in strict alphanumeric order. Renumber files if you need to insert one between existing prefixes.
- `CREATE OR REPLACE FUNCTION` cannot change a function signature. Drop the old overload first or create a new function name.
- Migrations must be idempotent. Use `IF NOT EXISTS`, `DROP POLICY IF EXISTS`, and `DO` blocks for conditional changes.
- A failed statement logs an error but the migration runner continues with the next file; review output carefully.
- Do not commit raw database passwords. Use `.env` or a secrets manager and keep `.env` out of version control.
