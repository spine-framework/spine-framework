---
title: Schedules
primitive: schedules
kind: config
surfaced_in_admin_ui: false
rls_enabled: true
status: stable
layer: reference
audience: [developer]
tags: [schedules, actions, timers, api-keys]
related_primitives: [actions, timers]
related_functions: [system-cron, principal]
description: "Cron-style schedule definitions bound to an action and a machine principal."
related_guides: [add-a-scheduled-job]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

## Purpose

Cron-style schedule definitions bound to an `action` and a machine principal.

## Problem it solves

You need recurring execution of a specific action with its own credentials and config.

**Why it exists (5-whys):**

1. Different granularity than `timers`: timers are app-declared jobs; schedules bind a registered *action* to a cron expression with explicit ownership — the 018-generation machinery for "run this operation on this calendar."
2. `action_id` binding means the schedule inherits the action's schemas, scopes, machine principal, and retry policy — it reuses the contract instead of re-declaring it.
3. `machine_principal_id` (resolved by `resolve_machine_principal` in `principal.ts`, falling back to `actions.default_machine_principal_id`) gives cron runs a declared identity — no human actor exists, but the writes still need scope and auditability.
4. `next_run_at`/`last_run_at` on the row + `schedule_executions` per run = the same durable-state pattern as timers/executions — a crashed run is visible, a duplicate is a constraint violation.
5. **Root:** recurring platform work must carry its own identity — `schedules` binds the action registry to calendar time under a machine principal, closing the loop "autonomous execution is always attributable." *(confirmed 2026-11-13)*

See the long-form article: [Why schedules exists](../../../../articles/schedules.md).

## What it stores / does

- `action_id`, `schedule_type` (`cron`/`interval`), `cron_expression`, `next_run_at`, `last_run_at`, `machine_principal_id`, and execution config.

## How it works

- **Backend:** `.framework/functions/system-cron.ts` calls the `get_due_schedules` RPC, loads the related `action`, creates a machine principal from `machine_principal_id`, and executes the action via `executeAction()`. `.framework/functions/_shared/principal.ts` also resolves schedules into principals.
- **Frontend:** No admin page.

## When to use it in a custom app

Use schedules only when you need the older action-based scheduler. For new code, prefer `timers` + `pipelines`.

## How to use it

```json
{
  "action_id": "<action-uuid>",
  "name": "Hourly sync",
  "schedule_type": "cron",
  "cron_expression": "0 * * * *",
  "machine_principal_id": "<api-key-uuid>"
}
```

## Gotchas / rules

- Schedules and `timers` are evaluated by the same `system-cron.ts` run but use separate tables and code paths.
- Schedule executions are recorded in `schedule_executions` (also not surfaced).
- Requires a valid machine principal/API key with the action's required scope.

## Related docs

- [Actions](actions.md)
- [Timers](timers.md)
