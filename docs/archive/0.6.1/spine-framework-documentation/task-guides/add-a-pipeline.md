---
title: Add a Pipeline
description: "Guide to creating reusable pipelines, seeding triggers, and wiring them to record events through /api/admin-data."
guide_type: task
status: stable
layer: guide
audience: [developer]
tags: [pipelines, crud, custom-apps]
related_primitives: [pipelines, triggers]
related_functions: [pipelines, triggers, admin-data]
related_guides: [create-a-function]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Add a Pipeline

This guide creates a reusable workflow and binds it to record events.

## 1. Seed the pipeline

Create or edit `custom/apps/<app>/seed/pipelines.json`:

```json
[
  {
    "name": "Archive Asset on Approval",
    "trigger_type": "item_updated",
    "stages": [
      {
        "name": "check_status",
        "action": "condition",
        "config": { "field": "status", "op": "eq", "value": "approved" }
      },
      {
        "name": "update_asset",
        "action": "update_field",
        "config": { "field": "status", "value": "archived" }
      },
      {
        "name": "notify",
        "action": "send_notification",
        "config": { "channel": "in_app", "message": "Asset archived automatically." }
      }
    ]
  }
]
```

## 2. Seed the trigger

Create or edit `custom/apps/<app>/seed/triggers.json`. The pipeline ID is resolved after the seed runs, so store the pipeline by name and resolve it at runtime, or hardcode the UUID after first install.

```json
[
  {
    "name": "Asset Approved",
    "trigger_type": "event",
    "event_type": "item.updated",
    "pipeline_id": "<pipeline-uuid>",
    "config": {
      "conditions": [
        { "entity": "items", "field": "type_slug", "op": "eq", "value": "asset" }
      ]
    }
  }
]
```

Reference both in `manifest.json`:

```json
{
  "seed": [
    { "file": "seed/pipelines.json", "table": "pipelines", "conflict": "name", "inject_app_id": true },
    { "file": "seed/triggers.json", "table": "triggers", "conflict": "name", "inject_app_id": true }
  ]
}
```

## 3. Verify the trigger engine

Triggers fire inside `/api/admin-data` on `item.created`, `item.updated`, and `item.deleted`. Test by updating an asset record:

```tsx
await apiFetch('/api/admin-data?entity=items&id=<id>', {
  method: 'PATCH',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({ status: 'approved' })
})
```

## Common pitfalls

- `trigger_type` on the pipeline must match the trigger's `trigger_type` for selection to work.
- Triggers only fire when mutations go through `/api/admin-data`. Direct DB writes bypass them.
- Event types follow the pattern `<entity>.<action>` (e.g., `item.updated`, `message.created`).
- Monitor pipeline runs in `/spine-framework/admin/observability/executions`.
