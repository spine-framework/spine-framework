---
title: Accounts & Tenancy
concept: accounts-tenancy
status: stable
layer: concept
description: "How Spine isolates tenant data with accounts, manages user identity with people, and enforces multi-tenant access."
audience: [developer]
tags: [tenancy, accounts, auth, security]
related_primitives: [accounts, people, roles]
related_functions: [admin-data, auth]
related_guides: [create-an-app, write-a-migration]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Accounts & Tenancy

## What it is

Spine is multi-tenant by default. An **account** is a tenant organization — every runtime record (except platform-scoped records) belongs to exactly one account. A **person** is a user identity that can hold memberships in one or more accounts, each with its own role.

- `accounts` stores the tenant record: `name`, `slug`, `parent_id`, `data`, status flags. Accounts can be nested (parent/child) to model hierarchies such as master accounts and their clients.
- `people` stores user identity (`id`, `full_name`, `email`, `status`) and links to Supabase Auth. Roles are attached through membership tables, not stored directly on the person.

## Why it matters

Multi-tenant SaaS needs strict data isolation between customers while still supporting legitimate cross-account access, such as platform support staff or a master account managing several client accounts. Getting this model wrong either leaks tenant data or makes cross-account support impossible. Spine solves this with one identity table (`people`) and one tenant table (`accounts`), joined by role-bearing memberships, with isolation enforced by RLS rather than trusted application code.

## Key principles

1. **Every request runs in an account context.** `ctx.accountId` is derived from the authenticated user's active membership and is used to scope nearly every query.
2. **System admins see across accounts; everyone else sees their own.** Regular users only ever see records inside their own account(s).
3. **Master/client access is just roles, not special-case code.** A master-account user gets access to a client account's records by being assigned a role inside that client account (via role/membership tables), and that role being recognized in the client record's type schema. There is no special-cased "master account" logic in the permission engine.
4. **Account switching is explicit.** Users with memberships in multiple accounts switch their active account through the auth API (`/api/auth?action=switch-account`); this changes which `account_id` scopes their subsequent requests.
5. **`person.role` shape can vary.** Supabase may return a joined role as either an object or an array depending on the query; normalize it (e.g. `Array.isArray(person.role) ? person.role[0] : person.role`) before reading `.slug`.

## How to use it

Listing the current tenant or building an account tree from a custom app:

```tsx
const res = await apiFetch('/api/admin-data?action=list&entity=accounts')
const accounts = (await res.json()).data
```

Listing people (e.g. for an assignee picker):

```tsx
const res = await apiFetch('/api/admin-data?action=list&entity=people')
const people = (await res.json()).data
```

## Gotchas / rules

- Don't create accounts from custom apps unless you are explicitly building a provisioning/signup flow.
- Account hierarchy (parent/child) is managed through `account-nodes.ts`, separate from basic CRUD on `accounts`.
- Memberships (account ↔ person ↔ role) live in their own table(s); check migrations for the exact schema before assuming a shape.

## Related docs / next steps

- [Auth, Permissions & RLS](./auth-permissions-rls.md) — how account context feeds into permission resolution.
- [Design Schema](./design-schema.md) — how `record_permissions` reference roles that are themselves scoped per account.
- [`../reference/primitives/index.md`](../reference/primitives/index.md) — "Accounts" and "People" runtime primitives.
