---
title: Roles
primitive: roles
kind: config
surfaced_in_admin_ui: true
rls_enabled: true
status: stable
layer: reference
audience: [developer, ai]
tags: [roles, apps, types, security]
related_primitives: [types, apps]
related_functions: [roles, permissions]
description: "Named role definitions and permission blobs used by RLS and the permission engine."
related_guides: [create-an-app, create-a-type]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

## Purpose

Defines named roles and what they can do. Spine has system roles (`system_admin`, `system_operator`, `support_operator`) and account roles (`admin`, `member`, `operator`). Custom apps can add their own.

## Problem it solves

Multi-tenant SaaS needs per-account, per-app role definitions that RLS and the permission engine can enforce.

**Why it exists (5-whys):**

1. Permission vocabularies are domain-shaped — a support app's roles aren't a CRM's — and hardcoding them freezes domain into core.
2. `permissions` JSONB (a document per role) beats join tables here: role definitions are small, config-shaped, and read whole — the consumer needs "what can this role do?" in one row.
3. `UNIQUE(slug)` is global while `app_id`/`account_id` columns scope ownership — slugs resolve globally (`role_slug` lookups in `invites.ts`), but system roles are platform-wide while apps/accounts can define domain vocabularies.
4. `is_system` + `is_protected` keep framework roles (`system_admin`, `member`) intact — installs and seeds can't rewrite the vocabulary the platform depends on.
5. **Root:** permissions need a name before they need enforcement — `roles` is the shared vocabulary that `record_permissions`, `required_roles`, `min_role`, and RLS policies all dereference. *(confirmed 2026-11-13)*

See the long-form article: [Why roles exists](../../../../articles/roles.md).

## What it stores / does

- `slug`, `name`, `is_system`, and a `permissions` JSON blob.
- Used by `permissions.ts` and RLS policies to resolve record and field access.

## How it works

- **Backend:** `.framework/functions/roles.ts` exposes CRUD. `_shared/permissions.ts` resolves effective permissions against `design_schema`.
- **Frontend:** `RolesPage.tsx` and `RoleDetailPage.tsx`.

## When to use it in a custom app

Add roles in `seed/roles.json` when your app introduces new personas (for example `engineering`, `support`). Then reference them in type `record_permissions`.

## How to use it

```json
// custom/apps/my-app/seed/roles.json
[
  { "slug": "my_role", "name": "My Role", "is_system": false,
    "permissions": { "item": ["read", "write"] } }
]
```

```tsx
const { user } = useAuth()
if (user?.roles?.includes('my_role')) { ... }
```

## Gotchas / rules

- `system_admin` bypasses field-level checks in the frontend, but RLS is still enforced.
- Field permissions use `read`/`write` only; record permissions also include `create`/`delete`.
- Do not confuse Spine roles with Supabase `auth.role()` — RLS uses the authenticated user's account membership, not the role slug.

## Related docs

- [Types](types.md)
- [Apps](apps.md)
