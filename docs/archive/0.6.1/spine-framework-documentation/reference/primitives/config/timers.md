---
title: Timers
primitive: timers
kind: config
surfaced_in_admin_ui: true
rls_enabled: true
status: stable
layer: reference
audience: [developer]
tags: [timers, pipelines, schedules]
related_primitives: [pipelines, schedules]
related_functions: [timers, system-cron]
description: "Scheduled job definitions binding a cron expression or interval to a pipeline."
related_guides: [add-a-scheduled-job]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

## Purpose

Scheduled job definitions. A timer binds a cron expression or interval to a pipeline or function.

## Problem it solves

You need recurring work such as score decay, cleanup, or report generation without an external scheduler.

**Why it exists (5-whys):**

1. Work like "follow up in 48h" or "decay score weekly" is bound to *this* app's data and account context — an external scheduler has to reach back in and loses both.
2. Each row is an armed instance: `config.interval_minutes`/`interval_seconds`/`run_at` declares the cadence; `next_execution` (reconciled in `020`) is the state; `update_timer_after_run` (`071`) advances or stops it atomically — missed/duplicate runs are a data problem, not a clock problem.
3. Typed rows (`type_id`, `UNIQUE(app_id, slug)`) make timers domain vocabulary — "SLA reminder" vs "score decay" are app-declared kinds.
4. Interval and one-shot share the table because both are "fire at time T" — the config distinguishes recurring from armed one-shots; one mechanism, two shapes.
5. **Root:** time is a trigger like any other event — `timers` makes "later" a governed, auditable, account-scoped primitive instead of an external dependency. *(confirmed 2026-11-13)*

See the long-form article: [Why timers exists](../../../../articles/timers.md).

## What it stores / does

- `name`, `timer_type` (`cron` or `interval`), `schedule`, `target_type`, `target_action`, and `pipeline_id`.
- Executed by the `system-cron` endpoint.

## How it works

- **Backend:** `.framework/functions/timers.ts` exposes CRUD. `.framework/functions/system-cron.ts` evaluates timers and threshold alerts on its scheduled run.
- **Frontend:** `TimersPage.tsx` and `TimerDetailPage.tsx`.

## When to use it in a custom app

Use timers for anything that must run on a schedule:

- Daily funnel-score decay.
- Periodic case-analysis queue processing.
- Periodic observability ingestion.

## How to use it

```json
{
  "name": "Daily Funnel Decay",
  "timer_type": "cron",
  "schedule": "0 0 * * *",
  "target_type": "function",
  "target_action": "custom_funnel-timers.scoreDecay",
  "pipeline_id": null
}
```

## Gotchas / rules

- Netlify cron/scheduled functions invoke `system-cron.ts` — make sure your deployment has a cron trigger configured.
- `system-cron.ts` evaluates both timers and threshold alerts.

## Related docs

- [Pipelines](pipelines.md)
- [Schedules](schedules.md)
