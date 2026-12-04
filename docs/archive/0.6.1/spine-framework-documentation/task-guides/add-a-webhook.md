---
title: Add a Webhook
description: "Guide to registering a webhook integration, validating payloads, and writing runtime records from a handler function."
guide_type: task
status: stable
layer: guide
audience: [developer]
tags: [webhooks, custom-apps, crud]
related_primitives: [integrations]
related_functions: [webhooks]
related_guides: [add-a-webhook-handler, create-a-function]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Add a Webhook

This guide receives external events in a Spine app and turns them into runtime records.

## 1. Register the integration

Create or edit `custom/apps/<app>/seed/integrations.json`:

```json
[
  {
    "name": "Stripe Billing",
    "slug": "stripe",
    "provider": "stripe",
    "integration_type": "webhook",
    "config": { "events": ["invoice.payment_succeeded"] }
  }
]
```

Reference it in `manifest.json`:

```json
{
  "seed": [
    { "file": "seed/integrations.json", "table": "integrations", "conflict": "slug", "inject_app_id": true }
  ]
}
```

## 2. Create a handler function

Add `custom/apps/<app>/functions/custom_stripe-handler.ts`:

```ts
export default async (req, context) => {
  const signature = req.headers.get('stripe-signature')
  const payload = await req.text()

  // Validate signature against integration config or environment secret
  // const secret = context.env.STRIPE_WEBHOOK_SECRET

  const event = JSON.parse(payload)

  if (event.type === 'invoice.payment_succeeded') {
    await createPaymentRecord(event.data.object)
  }

  return new Response(JSON.stringify({ received: true }))
}

async function createPaymentRecord (invoice) {
  await fetch(`${process.env.URL}/api/admin-data?entity=items`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      entity: 'items',
      type_slug: 'payment',
      title: `Payment ${invoice.id}`,
      data: { amount: invoice.amount_due, status: 'succeeded' }
    })
  })
}
```

## 3. Wire the route

`integration-routes.ts` dispatches incoming requests based on URL path. The framework maps `/.netlify/functions/integration-routes/<slug>` to your handler. Confirm the path convention in `.framework/functions/integration-routes.ts`.

Provide the external service with the webhook URL:

```
https://<site>/.netlify/functions/integration-routes/stripe
```

## Common pitfalls

- Never store credentials in source code. Put secrets in integration `config` or environment variables.
- Validate webhook signatures before processing the payload.
- Always write runtime records through `/api/admin-data`, even from a backend handler, so permissions, triggers, and audit logging apply.
- Return a `200` quickly for webhook endpoints; defer heavy work to a pipeline or timer if needed.
