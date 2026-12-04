---
title: Create a Type
guide_type: how-to
audience: [developer]
prerequisites: []
layer: guide
status: stable
description: "Define a design_schema for a new record kind with fields, views, and permissions."
tags: [types, design-schema, permissions, backend, custom-apps]
related_primitives: [types, roles, apps]
related_functions: [admin-data, types]
related_guides: [create-an-app, create-a-function, write-a-migration, test-your-code]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Create a Type

How to define a schema for a new kind of record so Spine knows its fields,
views, and permissions.

## 1. Decide the `kind`

Every type is bound to a runtime table via `kind`: `item`, `thread`,
`message`, `link`, `attachment`, `watcher`, `person`, `account`, etc. Most
custom app data is `kind: "item"`.

## 2. Write the type definition

Add it to your app's seed file — this is installed automatically when the app
is installed.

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
      "status": {
        "data_type": "select", "label": "Status", "required": true,
        "options": ["open", "closed"]
      }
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
          { "title": "Details", "fields": {
              "title": { "display_type": "input" },
              "status": { "display_type": "select" } } }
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

Reference it in `manifest.json`:

```json
"seed": [
  { "file": "seed/types.json", "table": "types", "conflict": "kind,slug", "inject_app_id": false }
]
```

## 3. Choose field data types

Use only known `data_type` values: `text`, `textarea`, `rich_text`, `email`,
`phone`, `url`, `number`, `currency`, `range`, `date`, `datetime`,
`boolean`/`checkbox`, `select`, `multiselect`, `radio`, `color`, `file`,
`image`, `json`, `reference`, `address`.

`select`, `multiselect`, and `radio` require an `options` array. `reference`
fields should set `validation.reference_kind` and `validation.reference_type`.

## 4. Set record permissions

```json
"record_permissions": {
  "system_admin": ["create", "read", "update", "delete"],
  "admin": ["create", "read", "update"],
  "member": ["read"]
}
```

`record_permissions` are the base, most restrictive grant. Add
`fields.<name>.permissions` only to loosen or further restrict a specific
field beyond the record-level grant.

## 5. Install and verify

```bash
npm run spine-framework install-app my-app
```

Then query at runtime:

```tsx
const res = await apiFetch('/api/admin-data?action=list&entity=items&type_slug=my_record')
const records = (await res.json()).data
```

Verify the schema was generated:

```sql
SELECT slug, design_schema, validation_schema FROM types WHERE slug = 'my_record';
```

## Gotchas

- `slug` must be globally unique per `kind`. The install-app seed uses
  `conflict: "kind,slug"` with `inject_app_id: false` — types are shared
  across apps, not namespaced per app.
- `system: true` fields live on the record row (`record.title`); everything
  else lives in `record.data.title`.
- `validation_schema` is auto-generated from `design_schema`. Never hand-edit it.
- Every app that uses the generic renderer needs at least `default_list` and
  `default_detail` views with real field references and known `display_type`
  values.
- Restrict `write` on `system: true` fields to `system_admin` if the
  record-level grant would otherwise let members edit them.
