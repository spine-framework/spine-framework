---
title: Auth, Permissions & RLS
concept: auth-permissions-rls
status: stable
layer: concept
description: "How authentication, application-level permissions, and Row Level Security cooperate to authorize every request."
audience: [developer, ai]
tags: [auth, permissions, rls, security, accounts]
related_primitives: [roles, types, people, accounts, items]
related_functions: [admin-data, auth]
related_guides: [create-a-type, write-a-migration]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Auth, Permissions & RLS

## What it is

Spine authorizes every request through three cooperating layers:

1. **Authentication** — Supabase Auth issues a JWT for the signed-in person.
2. **Application-level permissions** — resolved per request from the record's type schema and the caller's roles.
3. **Row Level Security (RLS)** — PostgreSQL policies that enforce tenant and role isolation directly in the database, independent of application code.

Authorization in Spine also distinguishes two "surfaces" of actor:

- **First surface (user interactions):** a human user is the actor. Permissions come from `type.design_schema` plus DB role assignments. Examples: a user creates an account, opens a ticket, sends a message.
- **Second surface (system interactions):** the system itself is the actor — an AI agent processing a ticket, a timer firing, an integration syncing data. These run with a system role and capture the triggering user/system UUID for audit purposes.

`system_admin` is a complete bypass of both surfaces' restrictions (it can read/write/lock/unlock anything), but audit logs still record every action it takes.

## Why it matters

Trusting only the application layer for authorization is fragile — a missed check in one code path can leak data across tenants. RLS-first security means the database itself refuses to return or write rows the caller isn't entitled to, so even a bug in an edge function cannot bypass tenant isolation. Meanwhile, the application-level permission model gives fine-grained, per-role, per-field control that would be painful to express purely in SQL policies.

## Permission resolution steps

1. **Authentication** — validate the JWT, resolve `personId`.
2. **Account context** — determine the acting account from headers or membership.
3. **Role resolution** — get the person's active roles for that account.
4. **Schema loading** — load `type.design_schema` for the target record type.
5. **Permission evaluation** — apply `record_permissions` plus any field-level overrides.
6. **Multi-role merge** — if a person has multiple roles, use the highest effective permission per action ("if any role allows it, it's allowed").
7. **System admin bypass** — skip all checks if the caller is `system_admin`.

## Key principles

1. **`record_permissions` are the base, most restrictive grant.** If a role can `read`/`update` a record, every field defaults to that access unless a field-level override says otherwise.
2. **Field-level `permissions` are for overrides only** — typically to loosen access for a specific field beyond the record-level grant, or to explicitly restrict a `system: true` field (e.g. hiding a sensitive `arr` field from a support role while a CSM role can see and edit only that field).
3. **Field actions are `read`/`write` only.** `create`/`delete` are record-level concepts, not field-level.
4. **Multi-role merge is additive, not restrictive.** Having an extra role can only grant more access, never take access away.
5. **`system_admin` bypasses field-level checks in the frontend, but RLS is still enforced** at the database layer regardless of application-level role.
6. **RLS is the backstop for every table.** Example policy shape:

```sql
CREATE POLICY item_access ON items
  FOR ALL USING (
    auth.role() = 'system_admin'
    OR
    account_id IN (
      SELECT account_id FROM public.memberships
      WHERE person_id = auth.uid()
    )
  );
```

7. **Don't confuse Spine roles with Supabase `auth.role()`.** RLS uses the authenticated Supabase role/session, not the app-level `roles` table directly; the two are related but not identical.
8. **Master/client access uses ordinary role assignment.** A master-account person is granted a role inside a client account, and that role is recognized in the client record's type schema — no special-case logic is needed.

## Example: field-level override

```json
{
  "record_permissions": {
    "user": { "create": true, "read": "own", "update": "own", "delete": false },
    "master-support": { "create": false, "read": "all", "update": "all", "delete": false },
    "master-csm": { "create": false, "read": "all", "update": false, "delete": false }
  },
  "fields": {
    "arr": {
      "type": "number",
      "permissions": {
        "master-support": { "read": false, "write": false },
        "master-csm": { "read": true, "write": true }
      }
    }
  }
}
```

Here, a customer (`user`) can only see and edit their own tickets and never sees `arr`. `master-support` can read/update all tickets except the `arr` field. `master-csm` can read all tickets but can only touch the `arr` field.

## Gotchas / rules

- Accessing a table with `adminDb` (service role) bypasses RLS entirely — use it only when you deliberately need to escape RLS, and be sure application-level checks compensate.
- Records are stamped with `design_schema` at creation time. If a type's schema changes later, existing records keep the schema they were stamped with until they are re-saved.
- Permission checks in custom code should go through the shared resolver rather than hand-rolled role checks, to stay consistent with the multi-role merge and system-admin bypass rules.

## Related docs / next steps

- [Design Schema](./design-schema.md) — where `record_permissions` and field `permissions` are authored.
- [Accounts & Tenancy](./accounts-tenancy.md) — how account context feeds into role resolution.
- [`./auth-permissions-rls.md`](./auth-permissions-rls.md) — full authorization model reference.
- [`../reference/primitives/index.md`](../reference/primitives/index.md) — "Roles" primitive and "Auth & permission essentials" section.
