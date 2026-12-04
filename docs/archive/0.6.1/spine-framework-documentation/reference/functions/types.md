---
title: types
description: CRUD backend for the central schema registry that defines runtime record types.
function: types
status: stable
layer: reference
audience: [developer]
tags: [functions, api, types, crud, admin-data]
related_primitives: [types]
related_functions: [admin-data]
related_guides: [create-a-type, add-a-crud-type]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# types

## What it is

CRUD backend for the central schema registry (`public.types`). Every runtime record in Spine is stamped with a `type_id` that defines its fields, views, permissions, and validation rules.

## Route it handles

`/api/types`

## Key actions / endpoints

| Action | Method | Purpose |
|---|---|---|
| `list` | GET | List types |
| `get` | GET | Type by `id` |
| `getBySlug` | GET | Type by `slug` and/or `kind` |
| `schema` | GET | Validation schema for a type |
| `create` | POST | New type |
| `update` | PATCH | Update type |
| `remove` | DELETE | Deactivate/delete type |

## Request / response shape

```
GET /api/types?action=schema&id=<uuid>
GET /api/types?slug=my_record&kind=item
POST /api/types?action=create
```

Create/update body:

```json
{
  "kind": "item",
  "slug": "my_record",
  "name": "My Record",
  "design_schema": { ... },
  "record_permissions": { "system_admin": ["create", "read", "update", "delete"], "member": ["read"] }
}
```

## Example usage

```tsx
const res = await apiFetch('/api/types?action=list')
const types = (await res.json()).data
```

## Gotchas

- Requires `system_admin` for writes.
- `slug` must be globally unique per `kind`.
- `validation_schema` is auto-generated from `design_schema`; never hand-edit it.
- `system: true` fields live on the record row; non-system fields live in `record.data`.

## Related docs

- [admin-data](./admin-data.md)
- [Primitives reference § Types](../primitives/index.md)
