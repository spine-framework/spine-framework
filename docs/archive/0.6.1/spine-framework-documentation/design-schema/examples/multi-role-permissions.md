---
title: Multi-Role Permissions Example
description: "Design_schema that grants different record-level CRUD abilities to system_admin, admin, member, and guest roles."
example_type: design-schema
status: stable
layer: guide
audience: [developer]
tags: [design-schema, permissions, types, examples]
related_primitives: [types, roles]
related_functions: []
related_guides: [create-a-type]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Multi-Role Permissions Example

This schema shows how to grant different record-level CRUD abilities to four common roles. Roles referenced here must exist in the `public.roles` table, either as system roles or seeded by your app.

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
        "system_admin": ["read", "write"],
        "admin": ["read", "write"],
        "member": ["read", "write"],
        "guest": ["read"]
      }
    },
    "category": {
      "data_type": "select",
      "label": "Category",
      "required": true,
      "options": ["feature", "bug", "question"]
    },
    "description": {
      "data_type": "textarea",
      "label": "Description",
      "required": false
    }
  },
  "views": {
    "default_list": {
      "type": "list",
      "display": "table",
      "label": "Requests",
      "fields": {
        "title": { "sortable": true, "display_type": "text" },
        "category": { "sortable": true, "display_type": "badge" },
        "created_at": { "sortable": true, "display_type": "timestamp" }
      },
      "default_sort": { "field": "created_at", "direction": "desc" }
    },
    "default_detail": {
      "type": "detail",
      "label": "Request",
      "sections": [
        {
          "title": "Details",
          "fields": {
            "title": { "display_type": "input" },
            "category": { "display_type": "select" },
            "description": { "display_type": "textarea" }
          }
        }
      ]
    }
  },
  "record_permissions": {
    "system_admin": ["create", "read", "update", "delete"],
    "admin": ["create", "read", "update", "delete"],
    "member": ["create", "read", "update"],
    "guest": ["read"]
  },
  "functionality": null
}
```

## What this demonstrates

- `record_permissions` acts as the base grant.
- `system_admin` and `admin` have full CRUD.
- `member` can create, read, and update, but not delete.
- `guest` is read-only at the record level.
- Field-level `permissions` are not needed here because the base grant matches the desired access. They would only be added for overrides.

## Important rule

If a role is not listed in `record_permissions`, it has no access to records of this type, regardless of app membership.
