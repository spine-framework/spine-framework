---
title: Invites
primitive: invites
kind: runtime
surfaced_in_admin_ui: false
rls_enabled: true
status: stable
layer: reference
audience: [developer, ai]
tags: [invites, people, accounts, registration]
related_primitives: [people, roles, accounts]
related_functions: [invites]
description: "Pending account invitations — implemented as people rows carrying an invite token; the invites table itself is declared but unused."
related_guides: []
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Invites

## Purpose

The mechanism for adding a person to an account before they authenticate. **Important:** the invite lifecycle does not use the `public.invites` table — pending invites are `people` rows in a pending state carrying `data.invite_token`. The `invites` table was created in `001_core_schema.sql` (~line 285) with the generic config-table shape, had **zero readers or writers** in the codebase, and was dropped by `080_vestigial_table_drops.sql` (decision `spine-framework:0016`).

## Problem it solves

You need to add someone to an account with a specific role before they sign up — and the row that eventually becomes their identity should already exist so nothing re-binds at acceptance time.

**Why it exists (5-whys):**

1. Invites need a pre-auth identity — the account, role, and email must be bound *before* the person authenticates, or acceptance becomes a placement problem.
2. Reusing `people` for pending invites means acceptance is a status transition, not a row migration — the person record, its `account_id`, and `role_id` are already correct; only `auth_uid` is missing.
3. `data.invite_token` (looked up via `data->>invite_token`) keeps the secret on the row it activates — no separate token table to keep in sync with people.
4. Placement runs through the service-role-only `complete_registration_placement` RPC (migration 052) because client-supplied email/role/account previously steered placement — an identity-spoofing vector. Server-resolved placement closes it.
5. **Root:** an invite is a person who hasn't authenticated yet — modeling it as a `people` row keeps the identity lifecycle single-table and makes "who can join, as what role" governed data rather than an auth-side channel. *(confirmed 2026-11-13)*

See the long-form article: [Why invites works this way](../../../../articles/invites.md).

## What it stores / does

- `invites.ts` `createInvite`: requires `*_admin` role, enforces per-account rate-limit caps and registration blocklist checks, generates a token, and inserts a `people` row (`status` pending, `data.invite_token`, resolved `role_id`/`account_id`).
- Acceptance resolves the token against `people.data->>invite_token`, then `complete_registration_placement` performs server-side placement.
- Expiry: `INVITE_EXPIRY_DAYS` constant in `invites.ts`; `MAX_ATTEMPTS` caps resolution attempts.

## How it works

- **Backend:** `.framework/functions/invites.ts` (create/accept/revoke); placement RPC in migration `052`.
- **Table:** `public.invites` — dropped by `080`; existed unused since 001.

## When to use it in a custom app

Use the `invites` function endpoint to add people to an account with a chosen role. Do not write to the `invites` table directly — nothing reads it.

## Gotchas / rules

- Do not model new features on the `invites` *table*; model on the `people`-row mechanism.
- Client-supplied `role_slug`, `account_id`, and email must never steer placement — that was the 052 hardening.
- Invite creation requires an `*_admin` role and is rate-capped per account.

## Related docs

- [People](people.md)
- [Roles](../config/roles.md)
- [Accounts](accounts.md)
