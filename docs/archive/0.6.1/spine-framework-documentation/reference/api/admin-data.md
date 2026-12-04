---
title: admin-data
description: Generic CRUD endpoint for runtime records, type resolution, permissions, and triggers.
function: admin-data
status: stable
layer: reference
audience: [developer]
tags: [functions, api, admin-data, crud, items]
related_primitives: [items, threads, messages, links, attachments, watchers, accounts, people]
related_functions: [types, item-progress, triggers]
related_guides: [create-an-app, create-a-type, create-a-function, add-a-crud-type]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# `/api/admin-data`

Generic CRUD endpoint for runtime records. It resolves `type_slug` to `type_id`, enforces permissions and validation, fires triggers, and writes audit logs.

## Endpoint

```
GET|POST|PATCH|DELETE /api/admin-data
```

## Actions

| Action | Method | Description |
|---|---|---|
| `list` | `GET` | Query records with filters, pagination, sorting, search |
| `get` | `GET` | Fetch a single record by `id` |
| `stats` | `GET` | Return aggregate counts for the entity |
| `create` | `POST` | Insert a new record |
| `update` | `PATCH` | Update an existing record by `id` |
| `delete` | `DELETE` | Remove a record by `id` |

When `action` is omitted, the HTTP method implies the action.

## Valid entities

```
accounts, people, items, threads, messages, links, attachments,
watchers, item_progress, logs, test_runs, observability, test_cases
```

Raw entities (`logs`, `test_runs`, `observability`, `test_cases`) skip type stamping and trigger logic.

## Query parameters

| Parameter | Used with | Description |
|---|---|---|
| `entity` | all | Target table (required) |
| `action` | all | Explicit action; defaults by method |
| `id` | `get`, `update`, `delete` | Record UUID |
| `type_slug` | `list`, `create` | Resolves to `type_id` for typed entities |
| `limit` / `offset` | `list` | Pagination (default limit 50) |
| `sort_field` / `sort_direction` | `list` | Sort column and direction |
| `search` | `list` | Free-text search on the title/name field |
| `view` | `list` | Return schema/view metadata with records |
| extra filters | `list` | Additional params are equality filters |

## Request body

| Field | Description |
|---|---|
| `entity` | Target table |
| `type_slug` | Type slug for typed entities |
| `id` | Record UUID for updates/deletes |
| system fields (`title`, etc.) | Top-level fields marked `system: true` |
| `data` | Object containing non-system field values |

## Examples

```tsx
// List records of a type
const res = await apiFetch('/api/admin-data?action=list&entity=items&type_slug=support_ticket&limit=100')
const tickets = (await res.json()).data

// Get one record
const ticket = await apiFetch(`/api/admin-data?action=get&entity=items&id=${id}`)
  .then(r => r.json()).then(j => j.data)

// Create a record
const created = await apiFetch('/api/admin-data?entity=items', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({
    entity: 'items',
    type_slug: 'support_ticket',
    title: 'Login failure',
    data: { status: 'open', priority: 'high' }
  })
}).then(r => r.json()).then(j => j.data)

// Update a record
await apiFetch('/api/admin-data?entity=items&id=<id>', {
  method: 'PATCH',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({ entity: 'items', data: { status: 'closed' } })
})

// Add a message to a thread
await apiFetch('/api/admin-data?entity=messages', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({
    entity: 'messages',
    type_slug: 'support_reply',
    thread_id: threadId,
    content: 'We are looking into this.'
  })
})
```

## Gotchas

- Use `type_slug`, not `type_id`, in API calls. The framework resolves the slug to the live ID.
- `system: true` fields go at the top level of the payload; non-system fields go inside `data`.
- Triggers only fire when mutations go through `/api/admin-data`. Direct DB writes bypass them.
- Custom functions should call `/api/admin-data` helpers rather than writing to runtime tables directly.
- Extra list filters are exact equality matches. Use `search` for partial text matches.
- `type_slug` must be globally unique per `kind`; duplicate slugs break type resolution.
