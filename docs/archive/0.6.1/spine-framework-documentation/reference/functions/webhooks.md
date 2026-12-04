---
title: webhooks
description: Receives external webhooks and dispatches them to registered handler scripts.
function: webhooks
status: stable
layer: reference
audience: [developer]
tags: [functions, api, webhooks, auth]
related_primitives: [webhook-handlers]
related_functions: [api-keys]
related_guides: [add-a-webhook-handler]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# webhooks

## What it is

Spine receives external webhooks through `integration-routes.ts` and dispatches them to dynamically registered handler scripts. Handlers self-register in the `webhook_handlers` table via `webhook-registration.ts`.

## Route it handles

`/.netlify/functions/integration-routes?slug=<integration>` (or `/api/integration-routes?slug=<integration>`)

## Key actions / endpoints

`integration-routes.ts` validates the `x-api-key` header, resolves the integration, validates/sanitizes the body, loads the registered handler, and executes it.

`webhook-registration.ts` exposes `registerWebhookHandler`, `deregisterWebhookHandler`, and `isHandlerRegistered`.

```ts
import { registerWebhookHandler } from './_shared/webhook-registration'

await registerWebhookHandler({
  name: 'stripe-webhook',
  functionName: 'custom_stripe-handler',
  description: 'Handle Stripe events',
  events: ['charge.succeeded'],
  accountId: '<uuid>'
})
```

`webhook_handlers` columns:

| Column | Purpose |
|---|---|
| `name` | Handler/integration name |
| `function_name` | Netlify function/script to load |
| `description` | Human-readable note |
| `events` | Event types the handler accepts |
| `account_id` | Optional account scope |
| `is_active` | Whether the handler is live |
| `is_deleted` | Soft-delete flag |

## Request / response shape

```
POST /api/integration-routes?slug=stripe-webhook
x-api-key: <key>
Content-Type: application/json

{ "id": "evt_123", "type": "charge.succeeded" }
```

The handler is invoked with `(sanitizedData, scriptContext, scriptEvent)`.

## Example usage

```ts
await registerWebhookHandler({
  name: 'my-webhook',
  functionName: 'custom_my-handler',
  events: ['event.created']
})
```
## Gotchas

- External callers must supply a valid API key and the integration must be configured and active.
- The body sanitizer strips hyphens from JSON keys unless configured otherwise.
- Handlers must be registered in `webhook_handlers` before `integration-routes` can load them.
- `deregisterWebhookHandler` soft-deletes the row (`is_active=false`, `is_deleted=true`).

## Related docs

- [Webhook handlers guide](../../developer-guide/add-a-webhook-handler.md)
- [api-keys](./api-keys.md)
