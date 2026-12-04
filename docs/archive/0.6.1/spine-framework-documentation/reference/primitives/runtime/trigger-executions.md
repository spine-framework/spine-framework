---
title: Trigger Executions
primitive: trigger-executions
kind: runtime
surfaced_in_admin_ui: false
rls_enabled: true
status: stable
layer: reference
audience: [developer]
tags: [executions, logs, permissions]
related_primitives: [pipeline-executions, logs, triggers]
related_functions: [triggers]
description: "Audit trail of trigger firings with status, data, and results."
related_guides: [add-a-pipeline]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Trigger Executions

## Purpose

Audit trail of trigger firings.

## Problem it solves

Triggers fire asynchronously in response to events; you need a record of when they ran, what data they received, and whether they succeeded.

Companion of `triggers` — its full reasoning is level 4 of the chain in [triggers](../config/triggers.md) `## Problem it solves` and the [triggers article](../../../../articles/triggers.md).

## What it stores / does

- Stores `trigger_id`, `status`, `trigger_data`, `result`, `error_message`, `duration_ms`, and timestamps.

## How it works

**Backend:** `.framework/functions/triggers.ts` exposes a `getExecutions` handler that queries `trigger_executions` by `trigger_id`. The insert side lives in the trigger engine (the same file or its callers) that runs when a mutation matches a trigger's conditions.

**Frontend:** No admin page; execution history is not exposed in the UI even though the backend supports fetching it.

## When to use it in a custom app

You generally do not interact with this table directly; it is maintained by the framework's trigger engine. Query it only if you are building a custom automation-monitoring page.

## How to use it

```tsx
const res = await apiFetch('/api/triggers?action=get_executions&trigger_id=<id>&limit=50')
const executions = (await res.json()).data
```

## Gotchas / rules

- No UI exists for browsing trigger executions even though `getExecutions` is available.
- `trigger_executions` has RLS enabled; queries require account context.
- Triggers only fire when mutations go through `/api/admin-data`; direct DB writes bypass the trigger engine entirely, so no execution row will be created.

## Related docs

- [Runtime primitives index](index.md)
- [Pipeline Executions](pipeline-executions.md)
- [Config primitives: Triggers](../config/triggers.md)
