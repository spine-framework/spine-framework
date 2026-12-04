---
title: Add a CRUD Type
description: "Step-by-step guide to defining a new type, seeding it through manifest.json, and creating records via /api/admin-data."
guide_type: task
status: stable
layer: guide
audience: [developer]
tags: [crud, types, design-schema, custom-apps]
related_primitives: [types, roles, apps]
related_functions: [admin-data]
related_guides: [create-a-type]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Add a CRUD Type

This guide adds a new item type to a Spine app and exposes list and detail pages.

## 1. Define the type

Create or edit `custom/apps/<app>/seed/types.json`. Add a row with a globally unique `slug` and a complete `design_schema`:

```json
{
  "kind": "item",
  "slug": "asset",
  "name": "Asset",
  "ownership": "tenant",
  "design_schema": {
    "scope": "account",
    "fields": {
      "title": { "data_type": "text", "label": "Title", "required": true, "system": true },
      "status": { "data_type": "select", "label": "Status", "required": true, "options": ["active", "archived"] },
      "purchase_date": { "data_type": "date", "label": "Purchase Date", "required": false }
    },
    "views": {
      "default_list": {
        "type": "list", "display": "table", "label": "Assets",
        "fields": {
          "title": { "sortable": true, "display_type": "text" },
          "status": { "sortable": true, "display_type": "badge" },
          "created_at": { "sortable": true, "display_type": "timestamp" }
        },
        "default_sort": { "field": "created_at", "direction": "desc" }
      },
      "default_detail": {
        "type": "detail", "label": "Asset",
        "sections": [
          { "title": "Details", "fields": { "title": { "display_type": "input" }, "status": { "display_type": "select" }, "purchase_date": { "display_type": "date_picker" } } }
        ]
      }
    },
    "record_permissions": {
      "system_admin": ["create", "read", "update", "delete"],
      "admin": ["create", "read", "update"],
      "member": ["read"]
    },
    "functionality": null
  }
}
```

## 2. Reference the seed in your manifest

Ensure `custom/apps/<app>/manifest.json` includes:

```json
{
  "seed": [
    { "file": "seed/types.json", "table": "types", "conflict": "kind,slug", "inject_app_id": false }
  ]
}
```

## 3. Add roles if needed

If you introduce new role slugs, add them to `seed/roles.json` and include that file in the manifest too.

## 4. List and create records

Use `/api/admin-data` from your frontend:

```tsx
import { apiFetch } from '@core/lib/api'

const list = await apiFetch('/api/admin-data?action=list&entity=items&type_slug=asset&limit=100')
  .then(r => r.json()).then(j => j.data)

const create = await apiFetch('/api/admin-data?entity=items', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({ entity: 'items', type_slug: 'asset', title: 'Laptop', data: { status: 'active' } })
})
```

## Common pitfalls

- `slug` must be globally unique per `kind`. The seed uses `conflict: "kind,slug"` with `inject_app_id: false`.
- `system: true` fields go at the top level of the payload; custom fields go inside `data`.
- Generic apps require `default_list` and `default_detail` views. Custom apps should keep them for admin/runtime fallback.
- Do not write directly to the `items` table; always route CRUD through `/api/admin-data`.
