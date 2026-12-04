---
title: Environment Variables
operation: environment-variables
status: stable
layer: reference
description: "Complete reference for every required and optional environment variable used by Spine, Supabase, Vite, and the CLI."
audience: [developer, operator]
tags: [environment-variables, operations, cli, deployment, build]
related_primitives: [apps, api-keys, people, accounts]
related_functions: [auth, api-keys, invites]
related_guides: [quickstart, deployment, migrations, troubleshooting, security-audit-checklist]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Environment Variables

Spine reads environment variables from `.env` and `.xenv` in the project root. Copy `.framework/.xenv.example` to `.env` for local development. No env file should be committed.

## Supabase / core

| Variable | Required for | Description |
|---|---|---|
| `SUPABASE_URL` | CLI, functions | Server-side Supabase project URL |
| `SUPABASE_SERVICE_ROLE_KEY` | CLI, functions | Service role key; bypasses RLS |
| `SUPABASE_ANON_KEY` | functions, debug | Anon key for user auth operations |
| `SUPABASE_DB_PASSWORD` | migrations | Postgres password for direct SQL migrations |
| `DB_SCHEMA` | functions, CLI | Schema name (default: `public`) |

## Frontend (Vite)

| Variable | Required for | Description |
|---|---|---|
| `VITE_SUPABASE_URL` | browser app | Supabase project URL |
| `VITE_SUPABASE_ANON_KEY` | browser app | Anon key |
| `VITE_SUPABASE_SERVICE_ROLE_KEY` | browser app (admin ops) | Service role key for privileged frontend actions |
| `VITE_API_BASE_URL` | browser app | Edge functions base URL |
| `VITE_DB_SCHEMA` | browser app | Database schema name |
| `VITE_APP_NAME` | browser app | Application display name |
| `VITE_ENVIRONMENT` | browser app | Environment label (`prod`, `preview`, etc.) |
| `VITE_SETUP_MODE` | browser app | Show setup page instead of login when `true` |

## AI / LLM

| Variable | Required for | Description |
|---|---|---|
| `OPENAI_API_KEY` | AI features | OpenAI API key for embeddings and inference |
| `LLM_API_KEY` | AI features | Generic LLM fallback key |
| `OPENAI_BASE_URL` / `LLM_BASE_URL` | AI features | Custom API base URL |
| `LLM_DEFAULT_MODEL` | AI features | Default model (defaults to `gpt-4o` family) |
| `ANTHROPIC_API_KEY` | AI features | Anthropic alternative |

## CLI / development

| Variable | Required for | Description |
|---|---|---|
| `SPINE_CLI_ACCOUNT_ID` | CLI | Default account ID for CLI ops |
| `SPINE_CLI_API_KEY` | CLI | Machine API key for CLI auth |
| `SPINE_CLI_JWT` | CLI | User JWT for CLI auth |
| `SPINE_CLI_DEBUG` | CLI | Set to `1` to include stack traces |
| `SPINE_DEV` | dev server | Set to `true` when running `netlify dev` |
| `SPINE_DEV_URL` | tests | Dev server URL (default `http://localhost:8888`) |
| `SPINE_DEV_JWT` | API tests | User JWT for HTTP tests |
| `SPINE_TEST_ACCOUNT_ID` | integration tests | Account UUID for test fixtures |
| `SPINE_TEST_API_KEY` | API tests | Machine key for HTTP tests |
| `SPINE_INTEGRITY` | build | `warn` or `enforce` for integrity checks |

## App-specific

| Variable | Required for | Description |
|---|---|---|
| `APP_BASE_URL` | invites | Base URL for invite links |
| `PORTAL_CLAIM_SECRET` | portal | Secret for signing claim tokens |
| `URL` | some functions | Base URL for internal fetch calls |

## Important notes

- The CLI loads variables from `.xenv`. Vite exposes only `VITE_*` variables to the browser.
- Service role keys must never be sent to the browser except through the `VITE_SUPABASE_SERVICE_ROLE_KEY` path for explicitly privileged admin operations.
- Keep `.env` out of version control. Use a secrets manager in production.
