---
title: pipelines
description: CRUD backend for automation pipelines of ordered, conditional stages.
function: pipelines
status: stable
layer: reference
audience: [developer]
tags: [functions, api, pipelines, triggers, crud]
related_primitives: [pipelines, pipeline-executions]
related_functions: [pipeline-executions, triggers, system-cron]
related_guides: [add-a-pipeline]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# pipelines

## What it is

CRUD backend for automation pipelines. A pipeline is a named, ordered sequence of stages that perform actions such as validation, notifications, field updates, webhooks, and transitions.

## Route it handles

`/api/pipelines`

## Key actions / endpoints

| Action | Method | Purpose |
|---|---|---|
| `list` | GET | List pipelines |
| `get` | GET | Pipeline by `id` |
| `create` | POST | New pipeline |
| `update` | PATCH | Update pipeline |
| `delete` | DELETE | Remove pipeline |
| `toggle` | POST | Toggle active/paused status |
| `by-trigger` | GET | Pipelines matching a trigger type |
| `executions` | GET | Executions for a pipeline |

## Request / response shape

```
POST /api/pipelines?action=create
```

```json
{
  "name": "Auto Embed on Publish",
  "trigger_type": "item_updated",
  "stages": [
    { "name": "check_published", "action": "condition", "config": { "field": "status", "op": "eq", "value": "published" } },
    { "name": "generate_embedding", "action": "function.execute", "config": { "function": "embeddings", "action": "generate" } }
  ]
}
```

## Example usage

```tsx
const res = await apiFetch('/api/pipelines?action=list')
const { data } = await res.json()
```

## Gotchas

- `trigger_type` determines which triggers can reference the pipeline.
- The `runPipeline()` runner is invoked by triggers, timers, or backend code; it is not exposed as a direct HTTP action here.
- Pipeline execution records live under `/api/pipeline-executions`.

## Related docs

- [pipeline-executions](./pipeline-executions.md)
- [triggers](./triggers.md)
- [system-cron](./system-cron.md)
