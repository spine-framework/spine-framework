---
title: Integrations
primitive: integrations
kind: config
surfaced_in_admin_ui: true
rls_enabled: true
status: stable
layer: reference
audience: [developer]
tags: [integrations, webhook-handlers, api-keys]
related_primitives: [webhook-handlers, api-keys]
related_functions: [integrations, integration-routes]
description: "External service connection definitions for webhooks, OAuth, and provider settings."
related_guides: []
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

## Purpose

External service connection definitions: webhook endpoints, OAuth configs, and provider settings.

## Problem it solves

You need a central place to manage third-party connections and route incoming webhooks without hardcoding URLs in every function.

**Why it exists (5-whys):**

1. Connections (provider endpoints, tokens, feature flags) are per-app per-account — hardcoded means redeploys and secrets in code.
2. `config`/`metadata` JSONB absorbs provider variance — every service's shape differs; a document per integration beats a column per possible field.
3. `UNIQUE(app_id, slug)` + `type_id` make integrations domain vocabulary — apps declare which services they connect; accounts bind instances.
4. Typed integrations mean a "Slack" connection and a "webhook" connection carry different schemas — same types-as-data pattern.
5. **Root:** external connectivity is configuration the platform must govern — `integrations` makes third-party connections declarable, scoped, and swappable instead of code-bound. *(confirmed 2026-11-13)*

See the long-form article: [Why integrations exists](../../../../articles/integrations.md).

## What it stores / does

- `name`, `provider`, `integration_type`, `config`, and webhook settings.
- Works with `integration-routes.ts` to dispatch incoming webhooks to the right handler.

## How it works

- **Backend:** `.framework/functions/integrations.ts` for CRUD; `.framework/functions/integration-routes.ts` for webhook routing.
- **Frontend:** `IntegrationsPage.tsx` and `IntegrationDetailPage.tsx`.

## When to use it in a custom app

Use integrations when your app accepts webhooks from external services (Stripe, GitHub, Slack, etc.) or needs stored credentials for outbound APIs.

## How to use it

```tsx
// In a custom function, look up an integration
const { data } = await adminDb.from('integrations')
  .select('*').eq('slug', 'stripe').single()
```

```ts
// custom/apps/my-app/functions/my-handler.ts
export default async (req, context) => {
  // validate signature, process event
}
```

## Gotchas / rules

- `integration-routes.ts` routes by URL path; each integration typically has its own handler file.
- Credentials belong in integration `config`, never in source code.

## Related docs

- [Webhook Handlers](webhook-handlers.md)
- [API Keys](api-keys.md)
