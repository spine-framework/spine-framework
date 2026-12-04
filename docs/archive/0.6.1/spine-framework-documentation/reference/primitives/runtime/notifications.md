---
title: Notifications
primitive: notifications
kind: runtime
surfaced_in_admin_ui: false
rls_enabled: true
status: stable
layer: reference
audience: [developer, ai]
tags: [notifications, people, pipelines, agents]
related_primitives: [people, watchers, pipeline-executions]
related_functions: [pipeline-runner]
description: "Durable, person-scoped messages produced by automation — the user's inbox, not a transport log."
related_guides: []
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Notifications

## Purpose

The user-facing message ledger. When a pipeline, agent, or other automation needs to reach a person durably — not fire-and-forget — it writes a `notifications` row: recipient, message, the thing it concerns, and read state.

## Problem it solves

Automation needs a way to reach humans that survives the request — a send receipt isn't an inbox.

**Why it exists (5-whys):**

1. A notification is user-facing state — unread/read, badge counts, a list — not just a send receipt. `webhook_deliveries` is transport; `notifications` is the user's inbox.
2. `person_id` recipient + polymorphic `target_type`/`target_id` tie the message to a person *and* a thing — "your ticket changed" links to the record it concerns.
3. `source_type`/`source_id` record provenance — which pipeline execution or request produced it. The default (`pipeline_execution`) shows automation, not humans, is the primary producer.
4. `is_read`/`read_at` keep read state on the row — the badge count is a query, not a counter to keep in sync.
5. **Root:** automation needs a way to reach humans — `notifications` is where pipelines and agents deposit durable, person-scoped messages so "tell someone" is a governed write, not an email bolted on. *(confirmed 2026-11-13)*

See the long-form article: [Why notifications exists](../../../../articles/notifications.md).

## What it stores / does

- `account_id`, `person_id` (recipient), `source_type`/`source_id` (producer, defaults `pipeline_execution`), `target_type`/`target_id` (subject), `message`, `data`, `is_read`/`read_at`.
- Defined in `.framework/migrations/050_notifications.sql`.

## How it works

- **Writers:** `pipeline-runner.ts` notify stages (~line 798, resolving `watchers` as recipients) and `agent-runner.ts` escalation paths (~line 2721).
- **Readers:** no generic reader endpoint exists yet — not in `admin-data`'s `VALID_ENTITIES`; app-level UIs read via RLS-scoped queries (`person_id` = viewer).

## Gotchas / rules

- Write-only from the platform's perspective today — the read surface is app-level.
- `source_id` is `text`, not `uuid` — producers aren't always UUID-keyed.

## Related docs

- [Watchers](watchers.md)
- [Pipeline Executions](pipeline-executions.md)
- [People](people.md)
