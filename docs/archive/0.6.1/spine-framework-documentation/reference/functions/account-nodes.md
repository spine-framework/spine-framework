---
title: account-nodes
description: Returns an account node plus its ancestors, children, and descendants for org-tree navigation.
function: account-nodes
status: stable
layer: reference
audience: [developer]
tags: [functions, api, admin-data, items]
related_primitives: [accounts]
related_functions: [admin-data, auth]
related_guides: []
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# account-nodes

## What it is

Returns the hierarchy around a single account node: the node itself, its ancestors, direct children, and descendants. Useful for org-tree navigation in custom apps.

## Route it handles

`/api/account-nodes?node_id=<uuid>`

## Key actions / endpoints

Single endpoint that accepts `node_id` and returns the surrounding hierarchy.

## Request / response shape

```
GET /api/account-nodes?node_id=<uuid>
```

```json
{
  "node": { "id": "...", "display_name": "...", "parent_id": "...", "type": { ... } },
  "ancestors": [...],
  "children": [...],
  "descendants": [...]
}
```

## Example usage

```tsx
const res = await apiFetch('/api/account-nodes?node_id=123e4567-e89b-12d3-a456-426614174000')
const { node, children, descendants } = await res.json()
```

## Gotchas

- `node_id` is required.
- Uses the `get_account_ancestors` and `get_account_descendants` RPCs.
- Returns only active accounts.

## Related docs

- [admin-data](./admin-data.md)
- [auth](./auth.md)
