---
title: Observability
primitive: observability
kind: runtime
surfaced_in_admin_ui: partial
rls_enabled: false
status: stable
layer: reference
audience: [operator]
tags: [observability, logs, executions, permissions]
related_primitives: [logs, pipeline-executions]
related_functions: [observability, admin-data]
description: "Time-series metrics and monitoring events for dashboards and alerts."
related_guides: [create-a-function, build-a-custom-dashboard]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Observability

## Purpose

Time-series metrics and monitoring events for dashboards and alerts.

## Problem it solves

You need stored numeric/business metrics (event volume, error rates, latency percentiles) that can be charted and alerted on, separate from the free-text `logs` table.

**Why it exists (5-whys):**

1. `logs` answers "what happened"; metrics answer "how much/how fast" — you can't chart `metric_value` out of a message string.
2. `metric_name`/`metric_value`/`metric_unit` make metrics queryable series — named, numeric, unit-tagged, the shape charts and threshold checks need.
3. Metrics live in the governed schema because they're account-scoped tenant data — error rates and latencies differ per tenant; external-only metrics lose the account dimension.
4. `context`/`metadata` carry dimensions — a metric without which-function/which-span is a number with no debugging value.
5. **Root:** "is the system healthy" is a data question — `observability` keeps measurable signals queryable where the rest of the governed data lives. *(confirmed 2026-11-13)*

See the long-form article: [Why observability exists](../../../../articles/observability.md).

## What it stores / does

- Stores `metric_name`, `metric_value`, `metric_unit`, `context`, and `metadata`.

## How it works

**Backend:** `.framework/functions/observability.ts` exposes `getEventVolume`, `getErrorRate`, `getLatencyPercentiles`, and other endpoints that call Postgres RPCs for aggregation rather than scanning the raw table. `.framework/functions/admin-data.ts` lists `observability` as a `RAW_ENTITY`, so it can also be written to directly. Custom apps such as Workbench's DevOps dashboard call these RPCs to build their own charts.

**Frontend:** Surfaced through Observability → Dashboard in the admin UI and through custom app dashboards.

## When to use it in a custom app

Use observability when your app emits custom metrics (e.g. queue depth, job duration) or when you want to consume framework-level metrics for your own dashboard.

## How to use it

Emit a metric via `admin-data`:
```tsx
await apiFetch('/api/admin-data?entity=observability', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({
    entity: 'observability',
    metric_name: 'pipeline_executions',
    metric_value: 1,
    metric_unit: 'count',
    context: { pipeline_id: '...' }
  })
})
```

## Gotchas / rules

- `observability` is a raw entity, so writes bypass type stamping and trigger logic.
- **RLS is currently disabled** on `observability`. Treat it as internal-only; see the security advisory in [Primitives reference index](../index.md).
- Most aggregation is done via Postgres RPCs (`getEventVolume`, etc.), not by querying the table directly — prefer those endpoints over raw selects for dashboards.

## Related docs

- [Runtime primitives index](index.md)
- [Logs](logs.md)
- [Pipeline Executions](pipeline-executions.md)
