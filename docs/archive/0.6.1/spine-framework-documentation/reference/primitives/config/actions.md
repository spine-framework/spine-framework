---
title: Actions
primitive: actions
kind: config
surfaced_in_admin_ui: false
rls_enabled: true
status: stable
layer: reference
audience: [developer]
tags: [actions, pipelines, schedules, ai-agents]
related_primitives: [pipelines, schedules, ai-agents]
related_functions: [pipeline-runner, agent-runner, system-cron]
description: "Executable action registry used by pipelines, agents, schedules, and cron jobs."
related_guides: [add-a-pipeline]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

## Purpose

The executable-action registry. Defines handlers that pipelines, agents, schedules, and cron jobs can invoke.

## Problem it solves

Pipelines and AI agents need a catalog of available operations without hardcoding function paths in every pipeline stage or tool call.

**Why it exists (5-whys):**

1. Pipelines (`pipeline-runner.ts:289`), agents (`agent-runner.ts:1387` — tool calls), and schedules all *invoke* operations — hardcoded handler paths per caller mean no validation, no discovery, no permission surface.
2. `input_schema`/`output_schema` give an invocable operation a contract — callers (including agents picking tools) can't validate arguments or render results without declared shapes.
3. `required_scopes` + `default_machine_principal_id` declare *who* an autonomous run is — without a machine identity, "the system did it" is unauditable and unscoped.
4. `timeout_seconds` + `retry_count` per row make failure policy config — a sync lookup and an outbound integration need different retry semantics.
5. **Root:** anything the platform invokes on its own must exist as governed data first — `actions` is the catalog where "things that can run" get schemas, identities, and failure policies. *(confirmed 2026-11-13)*

See the long-form article: [Why actions exists](../../../../articles/actions.md).

## What it stores / does

- `slug`, `name`, `handler` (function path), `handler_module`, `config`, `input_schema`, `output_schema`, `required_scopes`, timeout, and retry policy.

## How it works

- **Backend:** `.framework/functions/_shared/pipeline-runner.ts` looks up the action for each pipeline stage by `stage_type` slug. `.framework/functions/_shared/agent-runner.ts` looks up tool actions by tool slug. `.framework/functions/system-cron.ts` loads the action referenced by a schedule.
- **Frontend:** No admin page.

## When to use it in a custom app

Use actions when your app adds reusable pipeline stages or agent tools that need to be discoverable by slug.

## How to use it

Reference an action slug from a pipeline stage:

```json
{
  "name": "Send notification",
  "stage_type": "send_notification",
  "config": { "channel": "slack" }
}
```

The runner resolves `send_notification` against `public.actions`.

## Gotchas / rules

- Built-in CIL tools in `agent-runner.ts` bypass the `actions` table; only custom tools need a row here.
- `handler_module` and `handler` determine which file is dynamically loaded.
- There are two overlapping scheduling systems: `actions`/`schedules` and `timers`/`pipelines`. Prefer `timers` + `pipelines` for new work unless you need action-level scheduling.

## Related docs

- [Pipelines](pipelines.md)
- [Schedules](schedules.md)
- [AI Agents](ai-agents.md)
