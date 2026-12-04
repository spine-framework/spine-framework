---
title: Pipelines
primitive: pipelines
kind: config
surfaced_in_admin_ui: true
rls_enabled: true
status: stable
layer: reference
audience: [developer]
tags: [pipelines, triggers, timers, actions, ai-agents]
related_primitives: [triggers, timers, ai-agents, actions]
related_functions: [pipelines, pipeline-executions, pipeline-runner]
description: "Named, ordered sequences of stages that perform actions on records."
related_guides: [add-a-pipeline]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

## Purpose

Named, ordered sequences of stages that perform actions on records. Pipelines are the backbone of automation in Spine.

## Problem it solves

You need repeatable workflows such as "validate schema, notify Slack, transition stage" without hardcoding them in every custom function.

**Why it exists (5-whys):**

1. "Validate → notify → transition" sequences get re-coded per app if there's no declared flow — same logic, N handlers.
2. `stages` is a real column (reconciled in migration `020` — dev lineage had it, `001` dropped it) interpreted by `pipeline-runner.ts`, so every app's workflow shares one executor instead of bespoke code.
3. `UNIQUE(app_id, slug)` + `type_id` make pipelines domain vocabulary — apps declare flows (triage, escalation) scoped to their app, typed like everything else.
4. `pipeline_executions` records status, input/output data, and errors per run — async workflows are unauditable without a durable run log.
5. **Root:** automation is domain behavior, so it must be declarable like the rest of the domain — `pipelines` turns multi-step business logic into seeded data the platform executes and audits. *(confirmed 2026-11-13)*

See the long-form article: [Why pipelines exists](../../../../articles/pipelines.md).

## What it stores / does

- `name`, `trigger_type`, and ordered `stages`.
- Each stage has an action such as `validate_schema`, `send_notification`, `transition`, `emit_event`, `webhook`, or `update_field`.
- Triggered by events, timers, or AI-agent runs.

## How it works

- **Backend:** `.framework/functions/pipelines.ts` defines the pipeline. `pipeline-executions.ts` records runs. The trigger engine or code calls `runPipeline()`.
- **Frontend:** `PipelinesPage.tsx` and `PipelineDetailPage.tsx`.

## When to use it in a custom app

Use pipelines when you want event-driven automation configurable from the admin UI. Examples:

- Generate embeddings when a KB article is published.
- Escalate a low-confidence support ticket to a human queue.
- Capture AI interactions for training feedback.

## How to use it

```json
// seed/pipelines.json
{
  "name": "Auto Embed on Publish",
  "trigger_type": "item_updated",
  "stages": [
    { "name": "check_published", "action": "condition",
      "config": { "field": "status", "op": "eq", "value": "published" } },
    { "name": "generate_embedding", "action": "function.execute",
      "config": { "function": "embeddings", "action": "generate" } }
  ]
}
```

Bind in `seed/triggers.json`:

```json
{
  "name": "KB Article Published",
  "trigger_type": "event",
  "event_type": "item.updated",
  "pipeline_id": "<pipeline-uuid>",
  "config": { "conditions": [{ "entity": "items", "field": "type_slug", "op": "eq", "value": "kb_article" }] }
}
```

## Gotchas / rules

- `trigger_type` determines when the pipeline can be selected by triggers.
- Pipeline executions are recorded in `pipeline_executions`; monitor them in `/spine-framework/admin/observability/executions`.
- Custom functions can call `runPipeline()` directly, but prefer triggers so behavior is visible in admin.

## Related docs

- [Triggers](triggers.md)
- [Timers](timers.md)
