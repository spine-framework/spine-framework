---
title: system-cron
description: Scheduled endpoint for due timers, schedules, and dispatching handlers.
function: system-cron
status: stable
layer: reference
audience: [operator]
tags: [functions, api, triggers, pipelines, runtime]
related_primitives: [pipelines, pipeline-executions]
related_functions: [pipelines, triggers]
related_guides: [add-a-scheduled-job]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# system-cron

## What it is

Scheduled endpoint invoked by the Netlify cron scheduler. Runs due schedules and timers, then dispatches the configured handler modules (`functions` or `integrations`).

## Route it handles

`/api/system-cron`

## Key actions / endpoints

Single scheduled run. No public actions are exposed.

## Request / response shape

```
GET /api/system-cron?scheduler_key=<key>
```

```json
{
  "message": "Executed 3 schedules",
  "executed": 3,
  "results": [
    { "scheduleId": "...", "actionId": "...", "status": "success", "durationMs": 120 }
  ]
}
```

## Example usage

This endpoint is not called from app code. Configure Netlify to invoke it on a schedule:

```toml
[functions.schedule]
function = "system-cron"
cron = "0 * * * *"
```

## Gotchas

- Requires a valid `scheduler_key` query parameter or an internal machine principal.
- Do not call this endpoint from app code.
- Runs both schedules and timers.
- Built-in function handlers include `send_email`, `generate_report`, `notify_watchers`, and `run_pipeline`.

## Related docs

- [pipelines](./pipelines.md)
- [triggers](./triggers.md)
