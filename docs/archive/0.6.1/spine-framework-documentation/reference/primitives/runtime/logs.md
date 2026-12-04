---
title: Logs
primitive: logs
kind: runtime
surfaced_in_admin_ui: true
rls_enabled: true
status: stable
layer: reference
audience: [operator]
tags: [logs, observability, executions, permissions]
related_primitives: [pipeline-executions, trigger-executions]
related_functions: [logs, admin-data]
description: "System-wide audit and event log for significant backend actions."
related_guides: [create-a-function]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Logs

## Purpose

The system-wide audit and event log. Every significant backend action (record mutation, trigger fire, pipeline step, admin action) can emit a log row.

## Problem it solves

You need a single, queryable, account-scoped audit trail across every function in the framework, instead of scattered `console.log` calls or per-feature log tables.

**Why it exists (5-whys):**

1. Scattered logs aren't queryable — "what happened to this record in this account" needs structured rows, not stdout.
2. One table instead of per-feature log tables because cross-cutting questions (everything in account X around time T) are impossible when each feature logs differently.
3. `level` + `context`/`metadata` JSONB make logs filterable and forensically rich — severity for noise control, structured context for "what exactly happened."
4. `account_id` + `created_by` on every row make audit attributable — the account boundary applies to observability data too.
5. **Root:** a governed platform can't have unobserved writes — `logs` is the single append-only trail (`emitAudit`/`emitLog` in `_shared/audit.ts`) that makes every action attributable and queryable. *(confirmed 2026-11-13)*

See the long-form article: [Why logs exists](../../../../articles/logs.md).

## What it stores / does

- Stores `level` (mapped to `event_type` in the API), `person_id` (`actor_id`), `source_type`/`source_id` (`target_type`/`target_id`), `source` (`action`), `message`, `context` (`details`), `metadata`, plus tracing fields: `span_name`, `trace_id`, `span_id`, `parent_span_id`, `duration_ms`, `outcome`, `event_category`, `kind`.
- Rows are always scoped to `account_id`.

## How it works

**Backend:** `.framework/functions/logs.ts` exposes `listAccount` (filterable by `event_type`, `target_type`, `source`, `source_id`, `actor_id`, free-text `query`, date range, `trace_id`) and `listTarget` (logs for one specific record) plus `create`. The shared `emitLog`/`emitAudit` helpers in `.framework/functions/_shared/audit.ts` are called throughout the codebase (`admin-data.ts`, `pipeline-executions.ts`, etc.) to write rows without every function reimplementing logging.

**Frontend:** Admin Observability → Logs renders `listAccount` results with filters; a record detail page can show `listTarget` results inline.

## When to use it in a custom app

You rarely write to `logs` directly. Call `emitLog(ctx, eventType, target, { before, after })` from custom backend functions when you want an action to show up in the audit trail, or query logs for a specific record to build an activity feed.

## How to use it

```ts
import { emitLog } from './_shared/audit'
await emitLog(ctx, 'ticket.escalated', { type: 'item', id: ticketId }, { after: { priority: 'high' } })
```

```tsx
const res = await apiFetch('/api/logs?action=listTarget&target_type=items&target_id=' + ticketId)
const logs = (await res.json()).data
```

## Gotchas / rules

- `logs` is a "raw" entity — it skips type-stamping and trigger logic in `admin-data.ts` because it is platform-generated, not user-typed.
- The API field names differ from the DB column names (`level` → `event_type`, `person_id` → `actor_id`, `source_type`/`source_id` → `target_type`/`target_id`); use `mapLogRow` conventions when reading raw DB output.
- At ~22k rows in a modest deployment, logs grow quickly — plan for retention/archival if you rely on this table long-term.
- Historical schema drift: ensure migration `037_logs_schema_fix.sql` (or later) has run before assuming current column names.

## Related docs

- [Runtime primitives index](index.md)
- [Pipeline Executions](pipeline-executions.md)
- [Trigger Executions](trigger-executions.md)
