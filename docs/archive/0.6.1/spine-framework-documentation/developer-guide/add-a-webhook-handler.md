---
title: Add a Webhook Handler
guide_type: how-to
audience: [developer]
prerequisites: []
layer: guide
status: stable
description: "Register a custom webhook handler that reacts to integration events without modifying core."
tags: [custom-apps, functions, webhooks, backend]
related_primitives: [webhook-handlers, integrations, items]
related_functions: [webhooks]
related_guides: [create-a-function, test-your-code]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Add a Webhook Handler

How to register a custom webhook handler that reacts to integration events
without modifying core.

## How it works

Core's `integration-routes.ts` resolves webhook handlers dynamically from the
`webhook_handlers` database table at runtime. Custom handlers self-register
into that table — core never imports them directly.

```
Integration event arrives
  -> core looks up handler name in webhook_handlers table
  -> calls the registered Netlify function
  -> your custom function runs
```

## 1. Create the handler function

```typescript
// custom/functions/custom_my-handler.ts
import { createHandler } from './_shared/middleware'
import { registerWebhookHandler } from './_shared/webhook-registration'

// Self-register on cold start
registerWebhookHandler({
  name: 'my-handler',
  functionName: 'custom_my-handler',
  description: 'Handles item.created events from my integration',
  events: ['item.created', 'item.updated'],
})

export const handler = createHandler(async (event, ctx) => {
  const payload = ctx.body

  // payload.event   — event name e.g. 'item.created'
  // payload.data    — the item/record that triggered the event
  // ctx.principal   — the system or user that triggered it
  // ctx.db          — RLS-scoped database client

  const { error } = await ctx.db
    .from('items')
    .insert({
      type_slug: 'my_log',
      data: { source_event: payload.event, source_id: payload.data?.id },
      account_id: ctx.principal.account_id,
    })

  if (error) throw error
  return { received: true }
})
```

## 2. registerWebhookHandler options

```typescript
registerWebhookHandler({
  name: string,           // Unique handler name — used to look it up
  functionName: string,   // Netlify function name (must match file prefix)
  description?: string,
  events?: string[],      // Event names this handler responds to (informational)
})
```

Registration is idempotent — safe to call on every cold start. It upserts by
`name`.

You can also seed it manually:

```sql
INSERT INTO webhook_handlers (name, function_name, description, events, is_active)
VALUES (
  'my-handler',
  'custom_my-handler',
  'Handles item.created events',
  '["item.created", "item.updated"]',
  true
)
ON CONFLICT (name) DO UPDATE
  SET function_name = EXCLUDED.function_name,
      is_active = EXCLUDED.is_active;
```

## 3. Route events to your handler

Integration routes look up the handler by name. To send an incoming webhook
to your handler, the integration config should reference `"my-handler"` as
the handler name. This is typically set in the `integrations` table or the
integration's config payload.

## 4. Assemble and test

```bash
npm run assemble:functions

curl -X POST http://localhost:8888/api/integration-routes \
  -H "Content-Type: application/json" \
  -d '{"handler": "my-handler", "event": "item.created", "data": {"id": "123"}}'
```

## 5. Verify registration

```sql
SELECT name, function_name, events, is_active
FROM webhook_handlers
WHERE name = 'my-handler';
```

## Next steps

- [Test Your Code](./test-your-code.md) — test your handler with the core test harness

## Gotchas

- `functionName` must match the actual file/function name exactly, including
  the `custom_` prefix, or the lookup will fail at dispatch time.
- Registration runs on cold start — if your handler is not showing up, hit
  the function once (even with a bad payload) to trigger registration, then
  re-check `webhook_handlers`.
- `events` is informational only; it does not filter which events reach your
  handler. Filtering/dispatch is controlled by the `name` referenced in the
  integration config.
- Treat `payload.data` as untrusted input from an external system — validate
  before writing to the database.
