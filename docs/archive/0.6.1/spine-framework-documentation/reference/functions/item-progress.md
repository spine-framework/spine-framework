---
title: item-progress
description: Tracks state-machine progress for items against a type's design-schema pipeline.
function: item-progress
status: stable
layer: reference
audience: [developer]
tags: [functions, api, items, admin-data]
related_primitives: [item-progress, items]
related_functions: [admin-data, types]
related_guides: []
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# item-progress

## What it is

Tracks state-machine-like progress for items, such as course completion or task workflows. Validates transitions against the type's `design_schema.pipeline`.

## Route it handles

`/api/item-progress`

## Key actions / endpoints

| Action | Method | Purpose |
|---|---|---|
| `list` | GET | List progress records |
| `get` | GET | Progress by `id` |
| `upsert`/`create` | POST | Create or update progress |
| `update` | PATCH | Patch progress |
| `transition` | via POST/PATCH | Move to the next allowed status |

## Request / response shape

```
GET /api/item-progress?item_id=<uuid>&person_id=<uuid>
```

```json
{
  "item_id": "<uuid>",
  "person_id": "<uuid>",
  "status": "in_progress",
  "score": 85,
  "attempts": 1,
  "data": {}
}
```

## Example usage

```tsx
const res = await apiFetch('/api/item-progress', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({ item_id, person_id, status: 'completed', score: 100 })
})
```

## Gotchas

- Valid transitions are computed from `typeRecord.design_schema.pipeline`; the default pipeline is `["not_started", "in_progress", "completed"]`.
- Any status not in the pipeline array is treated as always allowed.
- Pass `force=true` to bypass pipeline validation when needed.
- `item_progress` can also be read/written generically through `/api/admin-data`.

## Related docs

- [admin-data](./admin-data.md)
- [types](./types.md)
