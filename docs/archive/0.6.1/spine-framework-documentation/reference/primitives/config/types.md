---
title: Types
primitive: types
kind: config
surfaced_in_admin_ui: true
rls_enabled: true
status: stable
layer: reference
audience: [developer, ai]
tags: [types, apps, roles, link-types]
related_primitives: [apps, roles, links]
related_functions: [types, admin-data]
description: "The central schema registry defining fields, views, permissions, and validation rules."
related_guides: [create-a-type]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

## Purpose

The central schema registry. Every runtime record is stamped with a `type_id` that defines its fields, views, permissions, and validation rules.

## Problem it solves

Without `types`, a row in `items` could be any kind of record. Types turn generic tables into domain-specific records.

**Why it exists (5-whys):**

1. A table per entity means the shared runtime (CRUD, permissions, triggers, views, admin UI) needs custom code per entity — the domain gets tangled back into the platform.
2. Letting every app write its own handlers means each re-implements validation, permission checks, and audit differently — the foundation bugs the framework exists to eliminate.
3. The schema lives in the database, not app code, because a schema in code only runs where that code is deployed; a schema in the database is enforced on every write path — UI, API, pipelines, agents, integrations.
4. The schema is declarative (`design_schema`), not code, because declarative data can be validated, diffed, seeded, reconciled on upgrade, and interpreted generically by UI and validators alike.
5. **Root:** reusable foundations die when domain knowledge is hardcoded. `types` is the seam where the platform ends and the app begins — without a data-defined schema registry there is no generic middle layer at all. *(confirmed 2026-11-13)*

See the long-form article: [Why types exists](../../../../articles/types.md).

## What it stores / does

- `kind`, `slug`, `name`, `design_schema`, and auto-generated `validation_schema`; `design_schema` defines `fields`, `views`, `record_permissions`, and `functionality` bindings.

## How it works

- **Backend:** `.framework/functions/types.ts` exposes CRUD and `getSchema`. It calls `generateValidationSchema()` and writes both schemas to `public.types`. Reads are also served through `admin-data.ts`.
- **Frontend:** `TypeDetailPage.tsx` and `TypesPage.tsx` in the Configs section.

## When to use it in a custom app

Every custom app defines one or more `item`, `thread`, `message`, or `link` types in `seed/types.json`.

## How to use it

```json
// custom/apps/my-app/seed/types.json
{
  "kind": "item",
  "slug": "task",
  "name": "Task",
  "design_schema": {
    "scope": "account",
    "fields": {
      "title": { "data_type": "text", "label": "Title", "required": true, "system": true },
      "status": { "data_type": "select", "label": "Status", "required": true,
                  "options": ["todo", "done"] }
    },
    "views": { "default_list": { ... }, "default_detail": { ... } },
    "record_permissions": {
      "system_admin": ["create", "read", "update", "delete"],
      "member": ["read"]
    },
    "functionality": null
  }
}
```

Query at runtime:

```tsx
const res = await apiFetch('/api/admin-data?action=list&entity=items&type_slug=task')
const records = (await res.json()).data
```

## Gotchas / rules

- `slug` must be globally unique per `kind`.
- `record_permissions` are the base, most restrictive grant; field-level `permissions` are overrides only.
- `system: true` fields live on the record row; non-system fields live in `record.data`.
- `validation_schema` is auto-generated; do not hand-edit it.
- Generic apps need `default_list` and `default_detail` views.
- See [Design schema spec](../../../design-schema/spec.md) for full `data_type` and `display_type` lists.

## Related docs

- [Apps](apps.md)
- [Roles](roles.md)
- [Design schema spec](../../design-schema/spec.md)
- [Runtime primitives](../runtime/index.md)
