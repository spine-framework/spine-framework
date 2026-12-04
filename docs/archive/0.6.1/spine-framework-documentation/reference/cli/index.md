---
title: CLI Reference
description: Overview of the spine-framework CLI commands, options, and invocation patterns.
cli: index
status: stable
layer: overview
audience: [developer]
tags: [cli, operations, install-app, migrate, migrations]
related_primitives: [apps, types, roles, _spine-migrations, items]
related_functions: []
related_guides: [install-app, migrate, create-an-app, write-a-migration]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# CLI Reference

The `spine-framework` CLI installs apps, runs migrations, and performs routine administrative tasks. It lives in `.framework/cli/` and is invoked with `npx tsx .framework/cli/index.ts` or through the `npm run spine-framework` script.

## Available commands

| Command | Purpose | Reference |
|---|---|---|
| `install-app <package>` | Install or update a Spine app and seed its config | [install-app](./install-app.md) |
| `migrate` | Apply framework and custom SQL migrations | [migrate](./migrate.md) |
| `init` | Create a fresh `.env` template | — |
| `status` | Show app registry and migration state | — |
| `auth` | Generate or validate machine API keys | — |
| `pipelines` | Run or inspect pipelines | — |
| `items` | Bulk import or export runtime records | — |
| `agents` | Run AI agents from the command line | — |
| `migrations` | Create new migration stubs | — |
| `doctor` | Diagnose common environment problems | — |
| `dev` | Start the dev server helpers | — |
| `test` | Run test suites | — |
| `system` | Health, manifest, and function discovery | — |
| `generate` | Generate code scaffolding | — |
| `create-app` | Scaffold a new custom app | — |

## Global options

| Option | Description |
|---|---|
| `--account <id>` | Override the account ID for this command |
| `--help` | Show command-specific help |
| `--version` | Show CLI version |

## Common invocation patterns

```bash
# Run through npm script
npm run spine-framework install-app my-app

# Run through tsx directly
npx tsx .framework/cli/index.ts migrate --dry-run

# Override account
npx tsx .framework/cli/index.ts --account <uuid> items export
```

## What the CLI loads

The CLI reads environment variables from `.xenv` and `.env` in the project root. Required variables vary by command:

- `migrate` requires `SUPABASE_URL` and `SUPABASE_DB_PASSWORD`.
- `install-app` requires `SUPABASE_URL` and `SUPABASE_SERVICE_ROLE_KEY`.
- Most runtime commands accept either `SPINE_CLI_API_KEY` or `SPINE_CLI_JWT` for authentication.

## Gotchas

- Commands that touch the database use a direct Postgres connection (`migrate`) or Supabase service role (`install-app`). Keep those credentials out of the browser bundle.
- The CLI operates outside RLS. Prefer service-role operations for admin tasks; do not use CLI credentials in client code.
- `npm run spine-framework` is a convenience wrapper for `npx tsx .framework/cli/index.ts`.
