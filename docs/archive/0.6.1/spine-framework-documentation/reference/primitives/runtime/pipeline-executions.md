---
title: Pipeline Executions
primitive: pipeline-executions
kind: runtime
surfaced_in_admin_ui: true
rls_enabled: true
status: stable
layer: reference
audience: [developer]
tags: [executions, logs, permissions, runtime]
related_primitives: [logs, trigger-executions, pipelines, triggers]
related_functions: [pipeline-executions, pipelines, triggers]
description: "Audit trail of individual pipeline runs with status, duration, and results."
related_guides: [add-a-pipeline]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Pipeline Executions

## Purpose

Audit trail of individual pipeline runs: one row per invocation of a configured pipeline.

## Problem it solves

Pipelines can be triggered by events, timers, or AI agents and run asynchronously. You need a durable record of when each run started, what triggered it, how long it took, and whether it succeeded.

Companion of `pipelines` — its full reasoning is level 4 of the chain in [pipelines](../config/pipelines.md) `## Problem it solves` and the [pipelines article](../../../../articles/pipelines.md).

## What it stores / does

- Stores `pipeline_id`, `status` (`pending` → `running` → `completed`/`failed`/`cancelled`), `trigger_data`, `result` (output), `error_message`, `started_at`, `completed_at`, `duration_ms`, and `created_by`.
- `duration_ms` is computed by subtracting `started_at` from the completion timestamp.

## How it works

**Backend:** `.framework/functions/pipeline-executions.ts` exposes `list` (filterable by `pipeline_id`/`status`), `get`, `create` (inserts a `pending` row), `start` (sets `running` + `started_at`), `complete` (computes duration, sets final status based on whether `error_message` is present, stores `result`), `cancel`, and `getRunning`. Each state transition also calls `emitLog` so the change appears in [Logs](logs.md). The trigger engine (in `admin-data.ts` / `triggers.ts`) drives pipelines through this lifecycle when a trigger fires.

**Frontend:** Admin Observability → Executions lists and inspects runs.

## When to use it in a custom app

You generally do not create pipeline executions directly — they are created by the trigger engine when a pipeline runs. Query them when building a monitoring dashboard or debugging why an automation did not fire.

## How to use it

```tsx
const res = await apiFetch('/api/pipeline-executions?action=list&pipeline_id=<id>&status=failed')
const failedRuns = (await res.json()).data
```

## Gotchas / rules

- `status` transitions are one-directional (`pending` → `running` → terminal state); do not attempt to resurrect a `completed`/`failed`/`cancelled` run.
- `complete` derives `duration_ms` from the row's own `started_at`, so calling `start` is required before `complete` for accurate timing.
- Custom apps can call `runPipeline()` directly from backend code, but prefer wiring pipelines through triggers so runs stay visible in the admin UI.

## Related docs

- [Runtime primitives index](index.md)
- [Logs](logs.md)
- [Config primitives: Pipelines](../config/pipelines.md)
- [Config primitives: Triggers](../config/triggers.md)
