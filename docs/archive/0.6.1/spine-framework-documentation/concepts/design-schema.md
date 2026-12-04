---
title: Design Schema
concept: design-schema
status: stable
layer: concept
description: "How the design_schema JSON on each type drives field definitions, views, permissions, and validation for every record."
audience: [developer, ai]
tags: [design-schema, types, permissions, apps, security]
related_primitives: [types, items, threads, messages, apps]
related_functions: [admin-data]
related_guides: [create-a-type, create-an-app]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Design Schema

## What it is

The `design_schema` is a JSON document stored on every row of the `types` table. It is the single source of truth for what a record of that type looks like: its fields, how those fields render in list/detail views, who can create/read/update/delete records of that type, and any automation bindings. Every runtime record (`items`, `threads`, `messages`, etc.) is stamped with `type_id`, and the framework auto-generates a `validation_schema` from `design_schema` whenever a type is created or updated.

Minimal shape:

```json
{
  "scope": "account",
  "fields": {
    "title": { "data_type": "text", "label": "Title", "required": true, "system": true }
  },
  "views": {
    "default_list": { "type": "list", "display": "table", "label": "List", "fields": { ... } },
    "default_detail": { "type": "detail", "label": "Detail", "sections": [ ... ] }
  },
  "record_permissions": {
    "system-admin": ["create", "read", "update", "delete"]
  },
  "functionality": null
}
```

## Why it matters

Without `types` and their `design_schema`, Spine's generic tables (`items`, `threads`, ...) would be meaningless blobs — the framework wouldn't know whether a row is a sales deal, a support ticket, or a KB article. The design schema is what turns a generic storage layer into a domain-specific application: it drives validation, permission enforcement, and (for generic apps) the entire list/detail UI, all from data instead of hand-written code per type.

## Key principles

1. **`slug` must be globally unique per `kind`.** The `install-app` seed step upserts types with `conflict: "kind,slug"` and `inject_app_id: false`, so types are global, not namespaced per app.
2. **System vs. non-system fields live in different places.** `system: true` fields are columns on the record row (e.g. `record.title`); everything else lives inside `record.data.<field>` (e.g. `record.data.status`).
3. **`validation_schema` is generated, never hand-edited.** It is derived automatically from `design_schema` on every create/update of a type.
4. **`record_permissions` are the base, most restrictive grant;** `fields.*.permissions` exist only to override that base grant per field (usually to loosen it, sometimes to restrict a sensitive `system: true` field). See [Auth, Permissions & RLS](./auth-permissions-rls.md).
5. **Generic apps need complete views.** If `apps.renderer = "generic"`, the framework renders `GenericListPage`/`GenericDetailPage` directly from `design_schema.views`, so `default_list` and `default_detail` must exist and reference real fields.
6. **Custom apps need less.** A custom-rendered app still needs `fields` and `record_permissions` (so `admin-data` can stamp and validate records), but `views` can be omitted if the app renders everything itself — though keeping `default_list`/`default_detail` preserves a generic admin/runtime fallback.
7. **Records are stamped at creation time.** Changing a type's `design_schema` later does not retroactively restamp existing records.
8. **Only use known `data_type` and `display_type` values** (see [`../design-schema/spec.md`](../design-schema/spec.md) for the full list) — e.g. `text`, `select`, `multiselect`, `reference`, `json`; and `input`, `select`, `badge`, `timestamp`, etc. for display. `select`/`multiselect`/`radio` fields require `options`.

## How to use it

```json
// custom/apps/my-app/seed/types.json
{
  "kind": "item",
  "slug": "my_record",
  "name": "My Record",
  "ownership": "tenant",
  "design_schema": {
    "scope": "account",
    "fields": {
      "title": { "data_type": "text", "label": "Title", "required": true, "system": true },
      "status": { "data_type": "select", "label": "Status", "required": true, "options": ["open", "closed"] }
    },
    "views": {
      "default_list": {
        "type": "list", "display": "table", "label": "Records",
        "fields": {
          "title": { "sortable": true, "display_type": "text" },
          "status": { "sortable": true, "display_type": "badge" },
          "created_at": { "sortable": true, "display_type": "timestamp" }
        },
        "default_sort": { "field": "created_at", "direction": "desc" }
      },
      "default_detail": {
        "type": "detail", "label": "Record",
        "sections": [
          { "title": "Details", "fields": { "title": { "display_type": "input" }, "status": { "display_type": "select" } } }
        ]
      }
    },
    "record_permissions": {
      "system_admin": ["create", "read", "update", "delete"],
      "member": ["read"]
    },
    "functionality": null
  }
}
```

Then query records at runtime through `/api/admin-data`, always using `type_slug` rather than `type_id`:

```tsx
const res = await apiFetch('/api/admin-data?action=list&entity=items&type_slug=my_record')
const records = (await res.json()).data
```

## Gotchas / rules

- `types.ts` requires `system_admin` to create/update/delete types; it calls `generateValidationSchema()` and writes both schemas back to the `types` table.
- Every generic app needs at least `default_list` and `default_detail` views to render.
- `functionality` should stay `null` until automation bindings are confirmed active.
- Check `record.design_schema` on an existing record to see how it was actually stamped — it may not match the current type definition.

## Related docs / next steps

- [Auth, Permissions & RLS](./auth-permissions-rls.md) — how `record_permissions` and field overrides are evaluated.
- [App Lifecycle](./app-lifecycle.md) — how `seed/types.json` gets installed into the `types` table.
- [`../design-schema/spec.md`](../design-schema/spec.md) — full field/display-type spec.
- [`../reference/primitives/index.md`](../reference/primitives/index.md) — "Types" and "Items" primitives, "Design schema examples" section.
