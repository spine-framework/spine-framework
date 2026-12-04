---
title: Webhook Deliveries
primitive: webhook-deliveries
kind: runtime
surfaced_in_admin_ui: false
rls_enabled: true
status: stable
layer: reference
audience: [developer, ai]
tags: [webhooks, deliveries, integrations, retry, ledger]
related_primitives: [webhook-handlers, integrations, api-keys]
related_functions: [deliveries, integration-routes, integration-outbound]
description: "Durable ledger for inbound and outbound webhook traffic — status lifecycle, retry state, and forensic payload."
related_guides: []
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Webhook Deliveries

## Purpose

The durable ledger for webhook traffic in both directions. Every inbound receipt and outbound send is a row with a status lifecycle, retry state, and the forensic payload needed to answer "did it get through?"

## Problem it solves

Webhooks are unreliable by nature — arrivals get lost, retries duplicate, senders time out. Without a ledger, "did the delivery happen?" is a guess.

**Why it exists (5-whys):**

1. Async external I/O needs durability — arrivals get lost and retries duplicate; the crossing of the trust boundary must be recorded.
2. `direction` + `status` lifecycle (`pending → processing → delivered/failed/cancelled`) covers both inbound receipt and outbound send — same reliability problem, one ledger.
3. `attempt_count`/`max_attempts`/`next_attempt_at` put retry state on the row, not in-process memory — `deliveries.ts` redrives failed sends after restarts (manual `retry` for outbound is permission-checked).
4. `external_id` + `payload` + `response_*` provide idempotency and forensics — dedupe redeliveries, reconstruct what happened without guessing.
5. **Root:** async external I/O needs a ledger like pipelines need executions — `webhook_deliveries` makes every crossing of the trust boundary durable, retryable, and inspectable. *(confirmed 2026-11-13)*

See the long-form article: [Why webhook-handlers exists](../../../../articles/webhook-handlers.md).

## What it stores / does

- `direction` (`inbound`/`outbound`), `status` lifecycle, `attempt_count`/`max_attempts`/`next_attempt_at`, `external_id`, `payload`, `response_status`/`response_body`, `duration_ms`, `handler_name`/`action_slug`/`integration_id`/`api_key_id`/`record_id` linkage.
- Defined in `.framework/migrations/004_core_rpc_and_broker.sql` (~line 240).

## How it works

- **Inbound:** `integration-routes.ts` records receipt, resolves the handler via `webhook-registry`, updates status.
- **Outbound:** `integration-outbound.ts` queues sends and updates the ledger; `deliveries.ts` exposes permission-checked manual retry.
- **Frontend:** none — inspect via queries.

## Gotchas / rules

- `status` transitions are the source of truth for delivery state — don't infer from HTTP responses.
- Manual retry is outbound-only in the current release (see `deliveries.ts`).

## Related docs

- [Webhook Handlers](../config/webhook-handlers.md)
- [Integrations](../config/integrations.md)
