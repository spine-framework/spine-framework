---
title: People
primitive: people
kind: runtime
surfaced_in_admin_ui: true
rls_enabled: true
status: stable
layer: reference
audience: [developer]
tags: [runtime, people, accounts, permissions]
related_primitives: [accounts, roles]
related_functions: [admin-data, auth]
description: "User identities that can have memberships across multiple accounts and roles."
related_guides: [add-a-crud-type]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# People

## Purpose

Users of the system. A person can have memberships in multiple accounts with different roles.

## Problem it solves

You need a single identity table that works across accounts and integrates with Supabase Auth.

**Why it exists (5-whys):**

1. Supabase Auth proves *who* signed in; the platform needs *who they are to each account* — role, app membership, display identity.
2. `auth_uid` + `account_id` + `role_id` on one row collapses the principal join: person → role → account → accessible accounts must be resolvable in one table read per request, not a multi-hop lookup.
3. `email` unique + `auth_uid` nullable means identity precedes authentication — invites create the person row before auth exists (pending invites are `people` rows carrying `data.invite_token`, per `invites.ts`).
4. People are typed (`type_id`) because person records are domain-shaped too — customer vs staff vs agent personas.
5. **Root:** the principal is the unit every security decision flows through — `people` fuses auth identity, account membership, and role into the row `current_actor_id` and every RLS policy resolve first. *(confirmed 2026-11-13)*

See the long-form article: [Why people exists](../../../../articles/people.md).

## What it stores / does

- Stores `id`, `full_name`, `email`, `status`, and auth linkage.
- Roles are stored in the `roles` table and linked through memberships (account ↔ person ↔ role).

## How it works

**Backend:** `.framework/functions/auth.ts` loads the person plus their role on login (joining `people` with `role:roles(...)`). `.framework/functions/admin-data.ts` serves the `people` entity for generic CRUD.

**Frontend:** The auth context provides the current user everywhere in the app; admin Runtime → People lists all users for an account.

## When to use it in a custom app

Use people when you need to:

- Show assignee or owner names.
- Build team/owner pickers.
- Relate records to a person, e.g. an `owner_person_id` field on an item.

## How to use it

```tsx
const res = await apiFetch('/api/admin-data?action=list&entity=people')
const people = (await res.json()).data
```

## Gotchas / rules

- `person.role` returned by Supabase can be an object or an array depending on the join; normalize it (`Array.isArray(person.role) ? person.role[0] : person.role`) before reading `.slug`.
- Memberships (account ↔ person ↔ role) live in a separate table — check migrations for the exact table name before assuming a column exists on `people`.
- Prefer `getUserDb(token)` + `.single()` patterns for auth lookups; `.maybeSingle()` with joins can silently return an empty role.

## Related docs

- [Runtime primitives index](index.md)
- [Accounts](accounts.md)
- [Config primitives: Roles](../config/roles.md)
