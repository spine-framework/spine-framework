---
title: Webhook Handlers
primitive: webhook-handlers
kind: config
surfaced_in_admin_ui: false
rls_enabled: true
status: stable
layer: reference
audience: [developer]
tags: [webhook-handlers, integrations]
related_primitives: [integrations]
related_functions: [webhook-registration, webhook-registry, integration-routes]
description: "Dynamic registry for incoming webhook handlers self-registered by custom functions."
related_guides: [add-a-webhook-handler]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

## Purpose

Dynamic registry for incoming webhook handlers. Allows custom functions to self-register as webhook targets without changing core routing code.

## Problem it solves

Every new integration used to require a static import in `integration-routes.ts`. The registry lets apps register handlers at runtime.

**Why it exists (5-whys):**

1. A static route table means platform edits per app handler — `integration_routes` was exactly that, and `004` dropped it for this registry.
2. Self-registration (`function_name` + `events[]` via `_shared/webhook-registration.ts`) makes handlers discoverable at runtime — no central file, no import graph crossing the core/custom boundary.
3. `UNIQUE(app_id, account_id, name)` + a GIN index on `events` make dispatch a data lookup — `webhook-registry.ts` `resolveHandler` resolves by name/app/account, with caching.
4. `is_deleted` soft-delete keeps the audit of what was registered when deliveries arrived — unregistering shouldn't erase history.
5. **Root:** extensibility can't flow through core code — `webhook_handlers` makes inbound handlers discoverable data, so apps extend the integration surface without touching the framework. *(confirmed 2026-11-13)*

Companion ledger: [webhook-deliveries](../runtime/webhook-deliveries.md). See the long-form article: [Why webhook-handlers exists](../../../../articles/webhook-handlers.md).

## What it stores / does

- `name`, `function_name`, `description`, `events`, `account_id`, `is_active`, and soft-delete flags.

## How it works

- **Backend:** `.framework/functions/_shared/webhook-registration.ts` provides `registerWebhookHandler()`, `deregisterWebhookHandler()`, and `isHandlerRegistered()`. `.framework/functions/_shared/webhook-registry.ts` caches and resolves handler metadata, then dynamically imports the function. `.framework/functions/integration-routes.ts` uses the registry to dispatch incoming webhooks.
- **Frontend:** No admin page.

## When to use it in a custom app

Use this when your app exposes a webhook endpoint and you want it discovered automatically instead of editing `integration-routes.ts`.

## How to use it

Call at import time or on first request:

```ts
import { registerWebhookHandler } from './_shared/webhook-registration'
await registerWebhookHandler({
  name: 'my-app-webhook',
  functionName: 'custom_my-app-handler',
  description: 'Handles Stripe events',
  events: ['charge.succeeded']
})
```

## Gotchas / rules

- `name` must be unique; registration uses `onConflict: 'name'` upsert.
- `webhook-registry.ts` dynamically imports `../${functionName}`; the path must resolve relative to the registry file.
- There is no admin UI to inspect or manage registered handlers.

## Related docs

- [Integrations](integrations.md)
