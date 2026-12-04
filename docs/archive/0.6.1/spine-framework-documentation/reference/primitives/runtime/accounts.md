---
title: Accounts
primitive: accounts
kind: runtime
surfaced_in_admin_ui: true
rls_enabled: true
status: stable
layer: reference
audience: [developer]
tags: [runtime, accounts, permissions, crud]
related_primitives: [people, items]
related_functions: [admin-data, account-nodes]
description: "Multi-tenant organizations that own runtime records and form account hierarchies."
related_guides: [add-a-crud-type]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Accounts

## Purpose

Multi-tenant organizations. Every runtime record (except platform-scoped records) belongs to an account.

## Problem it solves

You need isolation between customers while still allowing cross-account support and system administration.

**Why it exists (5-whys):**

1. Multi-tenancy needs a unit of isolation — every record, role, and policy must answer "whose data is this?"
2. `parent_id` makes tenancy hierarchical — orgs contain sub-orgs, agencies manage client accounts; support sees down the tree without seeing sideways.
3. `account_paths` (closure table, ancestor/descendant/depth) exists because hierarchy lookups run inside RLS policies on every governed read — they must be a fast join, not a recursive CTE per row. `get_accessible_accounts` resolves the accessible set in one service-role RPC.
4. Accounts are typed (`type_id` + stamped `design_schema`) because accounts are domain-shaped too — a "client org" and a "sandbox" can carry different fields, same types-as-data pattern as items.
5. **Root:** tenancy is the foundation's non-negotiable — `accounts` defines the boundary, `account_paths` makes it traversable at policy speed, and every other primitive's `account_id` borrows this isolation. *(confirmed 2026-11-13)*

See the long-form article: [Why accounts exists](../../../../articles/accounts.md).

## What it stores / does

- The tenant record: `name`, `slug`, `parent_id`, `data` (JSONB), and status flags.
- Account hierarchy through `parent_id` and the `account_paths` closure table.
- RLS policies and `ctx.accountId` scope queries to the current account.

## How it works

**Backend:** `.framework/functions/admin-data.ts` serves the `accounts` entity for generic CRUD. `.framework/functions/account-nodes.ts` handles hierarchy traversal (building org/sub-account trees).

**Frontend:** Runtime → Accounts in the admin UI. Custom app dashboards read the current account through auth/app context rather than calling `admin-data` directly for the logged-in tenant.

## When to use it in a custom app

Use accounts when you need to:

- List the current user's tenant or its metadata.
- Build account hierarchy / sub-account trees.
- Read account-specific configuration stored in `account.data`.

## How to use it

```tsx
const res = await apiFetch('/api/admin-data?action=list&entity=accounts')
const accounts = (await res.json()).data
```

## Gotchas / rules

- `ctx.accountId` is derived from the authenticated user's active membership, not from client-supplied input.
- System admins can see across accounts; regular users see only their own.
- Don't create accounts from custom apps unless you are building provisioning/signup flows.

## Related docs

- [Runtime primitives index](index.md)
- [People](people.md)
- [Items](items.md)
