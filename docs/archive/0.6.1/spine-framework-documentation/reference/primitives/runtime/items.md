---
title: Items
primitive: items
kind: runtime
surfaced_in_admin_ui: true
rls_enabled: true
status: stable
layer: reference
audience: [developer]
tags: [runtime, items, crud, permissions]
related_primitives: [threads, links, attachments, watchers, item-progress, types]
related_functions: [admin-data]
description: "The primary typed record store for deals, tickets, posts, KB articles, and more."
related_guides: [create-a-type, add-a-crud-type]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Items

## Purpose

The primary typed record store. Almost every domain object in a Spine app is an `item`.

## Problem it solves

You need a single table that can hold deals, tickets, posts, KB articles, or any other record type without a separate table per entity.

**Why it exists (5-whys):**

1. Per-entity tables mean per-entity CRUD, RLS policies, UI, and permissions — the foundation rebuilt inside the app layer.
2. An unstructured document store pushes typed fields, permissions, triggers, and schema validation back into app code.
3. `type_id` + `data` JSONB means apps declare entities as seed data and ship zero DDL; `design_schema` is stamped at creation so records carry their contract.
4. The `system` field split puts indexable fields (title, status) on real columns and arbitrary fields in `data` — typed columns where needed, freedom where not.
5. **Root:** `types` is the seam where the domain enters as data; `items` is the governed store that makes it real — any declared type becomes a first-class record with permissions, validation, triggers, and audit for free. *(confirmed 2026-11-13)*

See the long-form article: [Why items exists](../../../../articles/items.md).

## What it stores / does

- Stores `type_id`, `account_id`, `title`, `status`, `data` (JSONB), and system fields.
- Validates incoming data against the type's `validation_schema`.
- Stamps each record with the type's `design_schema` at creation time.
- Fires create/update/delete triggers.

## How it works

**Backend:** `.framework/functions/admin-data.ts` is the generic CRUD backend for `items`. It resolves `type_slug` → `type_id`, sanitizes fields, enforces record/field permissions, writes audit logs, and fires `fireCreateTriggers` / `fireUpdateTriggers` / `fireDeleteTriggers`.

**Frontend:** Generic apps use `GenericListPage.tsx` / `GenericDetailPage.tsx`, driven entirely by the type's `design_schema.views`. Custom apps use `useEntityList` / `useEntityRecord` or call `apiFetch` directly.

## When to use it in a custom app

Use `items` for nearly every domain entity your app owns, for example: a support ticket, a deal, a KB article, a work item, a community post, or a course lesson.

## How to use it

List:
```tsx
const res = await apiFetch('/api/admin-data?action=list&entity=items&type_slug=support_ticket')
const tickets = (await res.json()).data
```

Create:
```tsx
const res = await apiFetch('/api/admin-data?entity=items', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({
    entity: 'items',
    type_slug: 'support_ticket',
    title: 'Cannot log in',
    status: 'open',
    data: { priority: 'high' }
  })
})
```

Update:
```tsx
await apiFetch('/api/admin-data?entity=items&id=<id>', {
  method: 'PATCH',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({ status: 'resolved' })
})
```

## Gotchas / rules

- Always use `/api/admin-data` from custom apps; do not write directly to the `items` table in custom functions unless implementing a special backend utility.
- `system: true` fields go at the top level of the payload; non-system fields go inside `data`.
- `type_slug` must be globally unique per `kind`.
- Records are stamped with `design_schema` at creation time. Later type changes do not retroactively restamp existing records.

## Related docs

- [Runtime primitives index](index.md)
- [Config primitives: Types](../config/types.md)
- [Threads](threads.md)
