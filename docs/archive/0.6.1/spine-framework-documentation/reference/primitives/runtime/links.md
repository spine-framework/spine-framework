---
title: Links
primitive: links
kind: runtime
surfaced_in_admin_ui: true
rls_enabled: true
status: stable
layer: reference
audience: [developer]
tags: [runtime, links, items, crud]
related_primitives: [items, link-types]
related_functions: [admin-data]
description: "Typed relationships between records such as parent/child, blocks, and depends on."
related_guides: [create-a-type, add-a-crud-type]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Links

## Purpose

Typed relationships between records.

## Problem it solves

You need many-to-many or directed relationships (parent/child, blocks, depends on, verified by) without adding foreign keys to every type.

**Why it exists (5-whys):**

1. Relationships are many-to-many and open-ended — any record can relate to any other; foreign keys fix both cardinality and participants.
2. Polymorphic `source_type`/`target_type` connects anything to anything — item↔item, item↔thread, cross-app — without a column or join table per pairing.
3. `UNIQUE(source_type, source_id, target_type, target_id, link_type_id)` means the same pair can carry multiple *kinds* of relationship but not duplicates — dedup is a constraint, not application logic.
4. `metadata` + `data` on the link itself makes relationships first-class records — edges carry data (weight, provenance, reason), not just endpoints.
5. **Root:** domain models are graphs, and graphs can't be pre-declared in table structure — `links` makes the relationship layer as generic as the record layer, the only way a generic platform supports arbitrary domains. *(confirmed 2026-11-13)*

See the long-form article: [Why links exists](../../../../articles/links.md).

## What it stores / does

- Stores `source_type`, `source_id`, `target_type`, `target_id`, and `link_type_id`.
- Link types are defined in the `link_types` table, usually seeded per app.

## How it works

**Backend:** `.framework/functions/admin-data.ts` serves the `links` entity for generic CRUD.

**Frontend:** No generic admin UI for visualizing links; custom apps render their own components (e.g. a work-item links panel).

## When to use it in a custom app

Use links for:

- Parent/child, "depends on", or "blocks" relationships between work items.
- Tagging (`tagged_with`), analysis relationships (`analyzed_by`), or import/call/export relationships between code artifacts.

## How to use it

```tsx
await apiFetch('/api/admin-data?entity=links', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({
    entity: 'links',
    type_slug: 'workbench_parent',
    source_type: 'items',
    source_id: childId,
    target_type: 'items',
    target_id: parentId
  })
})
```

## Gotchas / rules

- Link types are seeded in `seed/link-types.json` and resolved by slug at creation time.
- There is no generic admin UI for visualizing links; if your app relies heavily on links, build a dedicated view.
- With 8,000+ rows typical even in a small deployment, consider indexing `source_id`/`target_id` lookups carefully when querying at scale.

## Related docs

- [Runtime primitives index](index.md)
- [Items](items.md)
- [Config primitives: Link Types](../config/link-types.md)
