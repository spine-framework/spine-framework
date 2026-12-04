---
title: Triggers
primitive: triggers
kind: config
surfaced_in_admin_ui: true
rls_enabled: true
status: stable
layer: reference
audience: [developer]
tags: [triggers, pipelines, timers]
related_primitives: [pipelines, timers]
related_functions: [triggers, admin-data]
description: "Event-to-pipeline bindings that run pipelines when conditions match."
related_guides: [add-a-pipeline]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

## Purpose

Event-to-pipeline bindings. A trigger says "when X happens, run pipeline Y if conditions match."

## Problem it solves

Pipelines are reusable, but you need a separate mechanism to decide which pipeline runs for each event.

**Why it exists (5-whys):**

1. "What runs" (pipeline) and "when it runs" (trigger) change independently — rebinding shouldn't mean editing the workflow.
2. Event routing per app in code means platform edits per app — declared triggers make reactivity config. `admin-data` fires `fireCreate/Update/DeleteTriggers` on the governed write path, so every write is a potential event.
3. `event_type` + `pipeline_id` columns (reconciled in migration `020`) plus `config` conditions make the trigger a declarable rule: fire *this* pipeline when *this* event on *this* type matches.
4. `trigger_executions` records which rule matched — "why did that pipeline run?" is unanswerable without it.
5. **Root:** reactivity needs a seam between event and action — `triggers` is that seam as data, so apps get event-driven behavior without platform code changes. *(confirmed 2026-11-13)*

See the long-form article: [Why triggers exists](../../../../articles/triggers.md).

## What it stores / does

- `event_type` (`item.created`, `item.updated`, etc.), `trigger_type` (`event`, `timer`, `webhook`), `pipeline_id`, and condition filters.
- Evaluated by the trigger engine inside `admin-data.ts` on writes.

## How it works

- **Backend:** `.framework/functions/triggers.ts` exposes CRUD and `listByEvent`. `admin-data.ts` calls `fireCreateTriggers`, `fireUpdateTriggers`, and `fireDeleteTriggers` after mutating runtime records.
- **Frontend:** `TriggersPage.tsx` and `TriggerDetailPage.tsx`.

## When to use it in a custom app

Use triggers to react to Spine events without writing custom functions:

- Send a webhook when a ticket is created.
- Run AI analysis when a message is added.
- Update a parent record when a child record changes.

## How to use it

```json
// seed/triggers.json
{
  "name": "On Deal Closed",
  "trigger_type": "event",
  "event_type": "item.updated",
  "pipeline_id": "<pipeline-uuid>",
  "config": {
    "conditions": [
      { "entity": "items", "field": "data.status", "op": "eq", "value": "closed_won" }
    ]
  }
}
```

## Gotchas / rules

- Triggers only fire when mutations go through `/api/admin-data`.
- Event types follow the pattern `<entity>.<action>`: `item.created`, `item.updated`, `item.deleted`, `message.created`, etc.
- Conditions can reference `record.data.*` for custom fields or top-level record fields.

## Related docs

- [Pipelines](pipelines.md)
- [Timers](timers.md)
