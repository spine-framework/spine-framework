---
title: Spine Migrations
primitive: _spine-migrations
kind: internal
surfaced_in_admin_ui: false
rls_enabled: false
status: stable
layer: reference
audience: [operator]
tags: [migrations, internal]
related_primitives: []
related_functions: []
description: "Tracks which SQL migration files the framework has already applied."
related_guides: [write-a-migration]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

## Purpose

Tracks which SQL migration files the framework has already applied.

## Problem it solves

The migration CLI must know which files to skip on subsequent runs so it does not re-run migrations that have already been executed.

**Why it exists (5-whys):**

1. Migrations must be idempotent-checked — the system needs to know what already ran or every `migrate` replays everything.
2. Filenames (not version numbers or checksums) are ordered, human-readable identity (`NNN_description.sql`) — the ledger doubles as "what lineage built this database" for drift debugging.
3. The tooling creates it (`CREATE TABLE IF NOT EXISTS` in the migrate CLI / `apply-single-migration.mjs`), not a migration — the ledger must exist before the first migration runs. It can't be row 001 of the thing it tracks.
4. RLS is service-role-only (`046`) because the ledger is infrastructure — PostgREST exposure would leak platform internals, and tenants have no business in migration history.
5. **Root:** reproducibility requires memory — the ledger is the smallest possible "what is true about this database's lineage" record, deliberately dumb so every tool that touches it can agree. *(confirmed 2026-11-13)*

See the long-form article: [Why _spine_migrations exists](../../../../articles/_spine-migrations.md).

## What it stores / does

- Stores one row per applied migration with `filename` and `applied_at`.

## How it works

- **Backend:** `.framework/cli/commands/migrate.ts` creates the table if it does not exist, reads applied filenames, runs new migrations in alphanumeric order, and inserts a row for each file that succeeds.
- **Frontend:** None. This table is not exposed in the admin UI.

## When to use it in a custom app

You do not interact with this table directly. The framework manages it when you run migrations.

## How to use it

Run the `migrate` CLI command:

```bash
npx tsx .framework/cli/index.ts migrate
```

## Gotchas / rules

- Deleting rows from this table will cause migrations to rerun, which may fail on already-existing objects.
- RLS is disabled; this is generally safe because the table contains no tenant data.

## Related docs

- [CLI `migrate` command](../../cli/migrate.md)
- [Internal primitives index](index.md)
