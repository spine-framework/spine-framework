---
title: triggers
description: CRUD backend for event-to-pipeline trigger bindings and conditions.
function: triggers
status: stable
layer: reference
audience: [developer]
tags: [functions, api, triggers, pipelines, crud]
related_primitives: [triggers, trigger-executions]
related_functions: [pipelines, admin-data]
related_guides: [add-a-pipeline]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# triggers

## What it is

CRUD backend for event-to-pipeline bindings. A trigger says "when event X happens, run pipeline Y if conditions match."

## Route it handles

`/api/triggers`

## Key actions / endpoints

| Action | Method | Purpose |
|---|---|---|
| `list` | GET | List triggers |
| `get` | GET | Trigger by `id` |
| `create` | POST | New trigger |
| `update` | PATCH | Update trigger |
| `delete` | DELETE | Remove trigger |
| `get_executions` | GET | Execution history for a trigger |

## Request / response shape

```
POST /api/triggers?action=create
```

```json
{
  "name": "On Deal Closed",
  "trigger_type": "event",
  "event_type": "item.updated",
  "pipeline_id": "<uuid>",
  "config": {
    "conditions": [
      { "entity": "items", "field": "data.status", "op": "eq", "value": "closed_won" }
    ]
  }
}
```

## Example usage

```tsx
const res = await apiFetch('/api/triggers?action=list')
const triggers = (await res.json()).data
```

## Gotchas

- Triggers only fire when mutations go through `/api/admin-data`. Direct DB writes bypass them.
- Event types follow `<entity>.<action>` patterns such as `item.created`, `item.updated`, `item.deleted`, `message.created`.
- Conditions can reference `record.data.*` for custom fields or top-level record fields.

## Related docs

- [pipelines](./pipelines.md)
- [admin-data](./admin-data.md)
