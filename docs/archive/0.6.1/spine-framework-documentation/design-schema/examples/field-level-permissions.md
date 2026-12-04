---
title: Field-Level Permissions Example
description: "Design_schema example using field-level permission overrides to hide sensitive fields or lock writes per role."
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

# Field-Level Permissions Example

Field-level permissions override the base `record_permissions` grant for a specific field. They are typically used to:

- Hide sensitive fields from lower-privilege roles.
- Lock `system: true` fields so only `system_admin` can write them.
- Allow a role to see a field but not edit it.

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
        "member": ["read"]
      }
    },
    "status": {
      "data_type": "select",
      "label": "Status",
      "required": true,
      "options": ["draft", "review", "approved", "rejected"]
    },
    "approver_notes": {
      "data_type": "textarea",
      "label": "Approver Notes",
      "required": false,
      "permissions": {
        "system_admin": ["read", "write"],
        "admin": ["read", "write"],
        "member": []
      }
    },
    "cost_center": {
      "data_type": "text",
      "label": "Cost Center",
      "required": false,
      "permissions": {
        "system_admin": ["read", "write"],
        "admin": ["read", "write"],
        "member": ["read"]
      }
    }
  },
  "views": {
    "default_list": {
      "type": "list",
      "display": "table",
      "label": "Proposals",
      "fields": {
        "title": { "sortable": true, "display_type": "text" },
        "status": { "sortable": true, "display_type": "badge" },
        "cost_center": { "sortable": true, "display_type": "text" },
        "created_at": { "sortable": true, "display_type": "timestamp" }
      },
      "default_sort": { "field": "created_at", "direction": "desc" }
    },
    "default_detail": {
      "type": "detail",
      "label": "Proposal",
      "sections": [
        {
          "title": "Details",
          "fields": {
            "title": { "display_type": "input" },
            "status": { "display_type": "select" },
            "cost_center": { "display_type": "input" },
            "approver_notes": { "display_type": "textarea" }
          }
        }
      ]
    }
  },
  "record_permissions": {
    "system_admin": ["create", "read", "update", "delete"],
    "admin": ["create", "read", "update", "delete"],
    "member": ["create", "read", "update"]
  },
  "functionality": null
}
```

## What this demonstrates

- `title` is `system: true` and writeable by `system_admin` and `admin`; `member` can read it but not change it.
- `approver_notes` is hidden from `member` because its field-level permission array is empty.
- `cost_center` is visible to `member` but read-only.
- `status` has no field-level override, so `member` can read and write it through the base `update` grant.

## Important rule

Field-level actions are `read` and `write` only. `create` and `delete` are controlled by `record_permissions`. A role that cannot `read` a record cannot see any field, even if a field-level permission grants `read`.
