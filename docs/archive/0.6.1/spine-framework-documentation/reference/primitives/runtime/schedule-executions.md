---
title: Schedule Executions
primitive: schedule-executions
kind: runtime
surfaced_in_admin_ui: false
rls_enabled: true
status: stable
layer: reference
audience: [developer]
tags: [executions, logs, permissions]
related_primitives: [trigger-executions, pipeline-executions]
related_functions: [system-cron]
description: "Audit trail of scheduled action runs executed by the cron runner."
related_guides: [add-a-scheduled-job]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Schedule Executions

## Purpose

Audit trail of `actions`/`schedules` runs executed by the cron runner.

## Problem it solves

Scheduled actions run outside of user sessions; you need a record of success/failure, input/output, and duration for debugging when a schedule misbehaves.

Companion of `schedules` — its full reasoning is level 4 of the chain in [schedules](../config/schedules.md) `## Problem it solves` and the [schedules article](../../../../articles/schedules.md).

## What it stores / does

- Stores `schedule_id`, `account_id`, `machine_principal_id`, `status`, `input_params`, `output_result`, `error_message`, and `duration_ms`.

## How it works

**Backend:** `.framework/functions/system-cron.ts` inserts a row after each scheduled action execution, whether it succeeds or fails. There is no dedicated API endpoint or admin page for querying this table.

**Frontend:** No admin page.

## When to use it in a custom app

You do not query this table directly under normal circumstances; it is maintained by the cron runner. It is useful only if you build a custom schedule-monitoring page.

## How to use it

There is no public endpoint; read directly with the service role if needed:
```ts
const { data } = await adminDb
  .from('schedule_executions')
  .select('*')
  .eq('schedule_id', scheduleId)
  .order('created_at', { ascending: false })
```

## Gotchas / rules

- No admin UI or framework endpoint exposes schedule execution history — you must query the table directly with a service-role client.
- This table is tied to the older `actions`/`schedules` scheduler, not to `timers`/`pipelines`. Do not confuse it with pipeline execution history.

## Related docs

- [Runtime primitives index](index.md)
- [Trigger Executions](trigger-executions.md)
- [Pipeline Executions](pipeline-executions.md)
