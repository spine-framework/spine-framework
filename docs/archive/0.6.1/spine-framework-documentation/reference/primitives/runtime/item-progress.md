---
title: Item Progress
primitive: item-progress
kind: runtime
surfaced_in_admin_ui: true
rls_enabled: true
status: stable
layer: reference
audience: [developer]
tags: [runtime, items, people, permissions]
related_primitives: [items, people]
related_functions: [admin-data, item-progress]
description: "Tracks per-person, per-item progress or state transitions."
related_guides: [add-a-crud-type]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Item Progress

## Purpose

Tracks per-person, per-item progress or state transitions, such as lesson completion.

## Problem it solves

You need to know "User X has completed 7 of 10 lessons" without adding progress fields to every item type.

**Why it exists (5-whys):**

1. Progress is per-person per-item (N×M) — a field can hold one value; "User X completed 7/10 lessons" needs rows.
2. Completion/state tracking is a universal capability (courses, checklists, onboarding) that would otherwise be rebuilt per type.
3. Rows are typed (`type_id`) because progress isn't just a percent — it's a state machine: the type's `design_schema.pipeline` declares valid states and `isValidTransition` gates `not_started → in_progress → completed` (or whatever pipeline the app declares).
4. Person-scoped rows with RLS keep progress personal — each person sees their own; aggregate views are queries, not stored fields.
5. **Root:** cross-cutting state (per-person, per-record) is the second dimension a single record can't express — `item_progress` is the platform's generic pattern for "every record × every person" state, complete with a declarable transition machine. *(confirmed 2026-11-13)*

See the long-form article: [Why item-progress exists](../../../../articles/item-progress.md).

## What it stores / does

- Stores `item_id`, `person_id`, `status`, `progress_percent`, `completed_at`, and custom data.

## How it works

**Backend:** `.framework/functions/item-progress.ts` exposes a dedicated `transition` action for state-machine-like progressions. `.framework/functions/admin-data.ts` also serves `item_progress` as a standard entity for generic reads/writes.

**Frontend:** Admin Runtime → Progress; custom apps typically wrap this in their own hooks (e.g. a course progress hook).

## When to use it in a custom app

Use item progress for:

- Course completion tracking.
- Onboarding checklists.
- Workflow stage completion tied to a person and an item.

## How to use it

```tsx
await apiFetch('/api/admin-data?entity=item_progress', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({
    entity: 'item_progress',
    item_id: lessonId,
    person_id: user.id,
    status: 'completed',
    progress_percent: 100
  })
})
```

## Gotchas / rules

- The `item_progress` API has a dedicated `transition` action for state-machine-like progressions — prefer it over raw updates when modeling a sequence of states.
- `item_progress` is listed in `admin-data.ts`'s `VALID_ENTITIES`, so it can be read/written generically like items, threads, and messages.

## Related docs

- [Runtime primitives index](index.md)
- [Items](items.md)
- [People](people.md)
