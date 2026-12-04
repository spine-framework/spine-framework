---
title: API Key Usage Logs
primitive: api-key-usage-logs
kind: runtime
surfaced_in_admin_ui: false
rls_enabled: true
status: stable
layer: reference
audience: [operator]
tags: [logs, observability, permissions, rls]
related_primitives: [logs, api-keys]
related_functions: [api-keys]
description: "Audit log of every request made using an API key."
related_guides: []
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# API Key Usage Logs

## Purpose

Audit log of every request made using an API key.

## Problem it solves

API keys are machine principals; you need to track who/what called which endpoint, when, and whether it succeeded, separately from human-user activity in `logs`.

Companion of `api_keys` — its full reasoning is level 4 of the chain in [api-keys](../config/api-keys.md) `## Problem it solves` and the [api-keys article](../../../../articles/api-keys.md).

## What it stores / does

- Stores `api_key_id`, `request_method`, `request_path`, `response_status`, `duration_ms`, `success`, `error_message`, and metadata.

## How it works

**Backend:** `.framework/functions/api-keys.ts` exposes `listUsageLogs` to query the table. The API key authentication middleware inserts a row on every authenticated request made with a key.

**Frontend:** No admin page exists; usage logs are only queryable through the API.

## When to use it in a custom app

You generally do not write to this table; it is maintained automatically by the API key auth layer. Query it if you are building your own API key management/monitoring UI.

## How to use it

```tsx
const res = await apiFetch('/api/api-keys?action=list_usage_logs&api_key_id=<id>&limit=100')
const logs = (await res.json()).data
```

## Gotchas / rules

- No UI exists for browsing API key usage logs — build your own view if you need one.
- RLS is enabled, so logs are scoped to the key's account; you cannot see another account's key usage.

## Related docs

- [Runtime primitives index](index.md)
- [Logs](logs.md)
- [Config primitives: API Keys](../config/api-keys.md)
