---
title: admin-data
description: Generic CRUD backend for Spine runtime records with permissions, validation, triggers, and audit logging.
function: admin-data
status: stable
layer: reference
audience: [developer]
tags: [functions, api, admin-data, crud, items]
related_primitives: [items, threads, messages, links, attachments, watchers, item-progress, logs, observability, accounts, people]
related_functions: [types, item-progress, logs, triggers]
related_guides: [create-an-app, create-a-type, create-a-function, add-a-crud-type]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# admin-data

## What it is

The generic CRUD backend for Spine runtime records. Almost every read or write of `accounts`, `people`, `items`, `threads`, `messages`, `links`, `attachments`, `watchers`, `item_progress`, `logs`, `test_runs`, `observability`, and `test_cases` goes through this handler.

## Route it handles

`/api/admin-data`

## Key actions / endpoints

| Action | Method | Purpose |
|---|---|---|
| `list` | GET | Paginated list with filters and optional view/schema |
| `get` | GET | Single record by `id` |
| `create` | POST | Insert a new record |
| `update` | PATCH | Patch an existing record |
| `delete` | DELETE | Remove a record |
| `stats` | GET | Count records for an entity/type |

## Request / response shape

List query:

```
GET /api/admin-data?action=list&entity=items&type_slug=support_ticket&limit=50&offset=0
```

Create body:

```json
{
  "entity": "items",
  "type_slug": "support_ticket",
  "title": "Cannot log in",
  "status": "open",
  "data": { "priority": "high" }
}
```

Update:

```
PATCH /api/admin-data?entity=items&id=<id>
```

```json
{ "status": "resolved" }
```

Response is the sanitized record or array of records. When `view=<slug>` is supplied, returns `{ data, schema, view }`.

## Example usage

```tsx
const res = await apiFetch('/api/admin-data?action=list&entity=items&type_slug=support_ticket')
const tickets = (await res.json()).data
```

## Gotchas

- Always use `/api/admin-data` from custom apps; do not write directly to runtime tables.
- `system: true` fields live at the top level of the payload; non-system fields live inside `data`.
- Triggers fire only when mutations go through this endpoint.
- `logs`, `test_runs`, `observability`, and `test_cases` are treated as raw entities and skip type-stamping.

## Related docs

- [types](./types.md)
- [item-progress](./item-progress.md)
- [logs](./logs.md)
