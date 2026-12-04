---
title: Design Schema Spec Summary
description: "Concise summary of the design_schema JSONB structure, field definitions, views, permissions, and pointers to the full specification."
example_type: design-schema
status: stable
layer: reference
audience: [developer]
tags: [design-schema, types, permissions]
related_primitives: [types]
related_functions: []
related_guides: [create-a-type]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Design Schema Spec Summary

`design_schema` is a JSONB column on `public.types`. It is the source of truth for how a type is rendered, validated, and protected. `validation_schema` is always auto-generated from it by `generateValidationSchema()` in `.framework/functions/_shared/schema-utils.ts`.

## Top-level shape

```json
{
  "scope": "account",
  "fields": { },
  "views": { },
  "record_permissions": { },
  "functionality": null
}
```

| Key | Required | Purpose |
|-----|----------|---------|
| `scope` | No | `"account"` (default) or `"platform"`. |
| `fields` | Yes | Field definitions keyed by `snake_case` name. |
| `views` | Yes | At least `default_list` and `default_detail` for generic apps. |
| `record_permissions` | Yes | CRUD grants per role. |
| `functionality` | No | Reserved for pipelines, agents, embeddings, integrations. Use `null` until active. |

## Field definition essentials

```json
{
  "title": {
    "data_type": "text",
    "label": "Title",
    "required": true,
    "system": true,
    "validation": { "minLength": 1, "maxLength": 255 }
  }
}
```

- `data_type` controls storage and sanitization.
- `system: true` stores the value in the record row (e.g., `record.title`); otherwise it lives in `record.data.<field>`.
- `options` is required for `select`, `multiselect`, and `radio`.
- `permissions` is optional and used only to override record-level access for a specific field.

## Views

- List views use `type: "list"`, `display: "table"`, a `fields` map, and optional `default_sort`, `filters`, and `stats`.
- Detail views use `type: "detail"`, a `label`, and an array of `sections` each containing a `fields` map.
- `display_type` in a view overrides the default input widget without changing the data contract.

## Permission design rule

`record_permissions` are the base, most restrictive grant. `fields.*.permissions` should only loosen or further restrict access for that field. Field-level actions are `read` and `write` only; `create` and `delete` are record-level.

## Full specification

For the complete list of `data_type` and `display_type` values, validation sub-properties, `functionality` bindings, and constraints, see [`design-schema-spec.md`](./spec.md).
