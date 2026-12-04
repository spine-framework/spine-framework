---
title: Simple Item Example
description: "Minimal practical design_schema for a generic item with one system field, one custom field, and required list and detail views."
example_type: design-schema
status: stable
layer: guide
audience: [developer]
tags: [design-schema, types, crud, examples]
related_primitives: [types]
related_functions: []
related_guides: [create-a-type]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Simple Item Example

This is the smallest practical `design_schema` for a generic item type. It includes one system field and one custom field, plus the two required views.

Use it as a sanity-check when bootstrapping a new type or app.

## JSON

```json
{
  "scope": "account",
  "fields": {
    "title": {
      "data_type": "text",
      "label": "Title",
      "required": true,
      "system": true,
      "validation": { "minLength": 1, "maxLength": 255 },
      "permissions": {
        "system_admin": ["read", "write"]
      }
    },
    "notes": {
      "data_type": "textarea",
      "label": "Notes",
      "required": false
    }
  },
  "views": {
    "default_list": {
      "type": "list",
      "display": "table",
      "label": "Items",
      "fields": {
        "title": { "sortable": true, "display_type": "text" },
        "created_at": { "sortable": true, "display_type": "timestamp" }
      },
      "default_sort": { "field": "created_at", "direction": "desc" }
    },
    "default_detail": {
      "type": "detail",
      "label": "Item",
      "sections": [
        {
          "title": "Details",
          "fields": {
            "title": { "display_type": "input" },
            "notes": { "display_type": "textarea" }
          }
        }
      ]
    }
  },
  "record_permissions": {
    "system_admin": ["create", "read", "update", "delete"]
  },
  "functionality": null
}
```

## What this demonstrates

- `title` is a `system: true` field stored on the record row and writeable only by `system_admin`.
- `notes` is a custom field stored in `record.data.notes`; it inherits the record-level `update` permission.
- Both required views are present, so the generic runtime UI can render a list and detail page.
- `functionality` is set to `null` because no automation bindings are active.
