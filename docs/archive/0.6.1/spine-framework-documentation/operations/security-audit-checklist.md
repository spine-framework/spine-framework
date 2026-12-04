---
title: Security Audit Checklist
operation: security-audit-checklist
status: stable
layer: reference
description: "Pre-production and periodic security checklist covering RLS, secrets, permissions, auth, and deployment hygiene."
audience: [operator, ai]
tags: [security, rls, permissions, operations, troubleshooting]
related_primitives: [items, threads, messages, links, logs, _spine-migrations, accounts, types, roles, apps, api-keys, webhook-handlers]
related_functions: [admin-data, auth, api-keys, webhooks]
related_guides: [create-an-app, migrations, troubleshooting, environment-variables, deployment]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Security Audit Checklist

Run this checklist before shipping to production and periodically afterward.

## Environment and secrets

- [ ] `.env` and `.xenv` are not committed to version control.
- [ ] `SUPABASE_SERVICE_ROLE_KEY` is only used in server-side code and the CLI.
- [ ] `VITE_SUPABASE_SERVICE_ROLE_KEY` is used only for intentionally privileged admin UI paths.
- [ ] `OPENAI_API_KEY`, `LLM_API_KEY`, `ANTHROPIC_API_KEY`, and `PORTAL_CLAIM_SECRET` are stored in a secrets manager.
- [ ] Production secrets differ from staging and local development secrets.

## Database and RLS

- [ ] Every table that holds tenant data has RLS enabled.
- [ ] RLS policies use `current_actor_id()` or equivalent account-scoping functions.
- [ ] The `spine-system` account scope is used only for genuine platform-wide data.
- [ ] Migrations drop and recreate policies rather than creating duplicates.
- [ ] No migration grants broad `SELECT` or `ALL` access outside RLS policies.

## Permissions

- [ ] `record_permissions` are the base, most restrictive grant for each type.
- [ ] `fields.*.permissions` are used only for overrides, not as the primary grant.
- [ ] Custom roles are seeded with the minimum actions each persona needs.
- [ ] `system_admin` still respects RLS even though it bypasses frontend field checks.
- [ ] New types are tested with a non-admin role to confirm access is correctly restricted.

## API and runtime records

- [ ] Custom apps call `/api/admin-data` for runtime record CRUD.
- [ ] No custom function writes directly to `items`, `threads`, `messages`, `links`, etc.
- [ ] API keys have scoped permissions and are rotated on a regular schedule.
- [ ] Webhook handlers validate signatures and reject unknown event types.

## Migrations

- [ ] Migrations are idempotent (`IF NOT EXISTS`, `DROP ... IF EXISTS`, `ON CONFLICT`).
- [ ] Function signature changes drop the old overload first.
- [ ] A database backup is taken before running destructive migrations.
- [ ] Migration file prefixes are unique and ordered.

## Build and deployment

- [ ] `npm run assemble && npm run verify` passes in CI.
- [ ] The production build does not include debug-only code paths.
- [ ] Netlify environment variables are scoped per deploy context (production, deploy-preview, branch-deploy).
- [ ] Preview deploys do not share production database credentials.

## Authentication

- [ ] Session tokens expire and refresh correctly.
- [ ] Account switching validates that the user belongs to the target account.
- [ ] Machine principals and API keys are documented and audited.

## Logging and monitoring

- [ ] The `logs` table schema matches the current migration.
- [ ] Sensitive values are not logged in plain text.
- [ ] Failed login attempts and permission denials are visible in observability tooling.
