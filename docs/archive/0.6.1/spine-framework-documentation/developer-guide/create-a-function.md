---
title: Create a Function
guide_type: how-to
audience: [developer]
prerequisites: []
layer: guide
status: stable
description: "Write a custom Netlify function using core authentication and database utilities."
tags: [functions, backend, custom-apps]
related_primitives: [items, accounts, apps, roles]
related_functions: [admin-data, auth]
related_guides: [create-an-app, create-a-component, add-a-webhook-handler, test-your-code]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Create a Function

How to write a custom Netlify function that uses core authentication, database
access, and middleware.

## Naming convention

Custom functions live in `custom/functions/` and must be prefixed `custom_`:

```
custom/functions/custom_my-feature.ts
```

After assembly this becomes `.netlify/functions/custom_my-feature`, callable at:

```
GET /api/custom_my-feature?action=list
```

## 1. Create the function file

```typescript
// custom/functions/custom_my-feature.ts
import { createHandler } from './_shared/middleware'

export const handler = createHandler(async (event, ctx) => {
  const action = ctx.query?.action || 'list'

  switch (action) {
    case 'list': {
      const { data, error } = await ctx.db
        .from('items')
        .select('*')
        .eq('type_slug', 'my_type')

      if (error) throw error
      return { data }
    }

    case 'get': {
      const id = ctx.query?.id
      if (!id) throw new Error('id is required')

      const { data, error } = await ctx.db
        .from('items')
        .select('*')
        .eq('id', id)
        .single()

      if (error) throw error
      return { data }
    }

    default:
      throw new Error(`Unknown action: ${action}`)
  }
})
```

## 2. Use ctx: what createHandler gives you

`createHandler` wraps your function with authentication, authorization,
database access, logging, and error handling:

```typescript
interface CoreContext {
  db: SupabaseClient        // RLS-scoped to authenticated user's account
  principal: Principal      // { id, account_id, roles, permissions }
  query: Record<string, string>
  body: any
  logger: Logger
}
```

```typescript
export const handler = createHandler(async (event, ctx) => {
  const { principal } = ctx
  if (!principal.roles.includes('support')) {
    throw new Error('Support role required')
  }
  return { data: 'ok' }
})
```

For admin operations that must bypass RLS, use `adminDb`:

```typescript
import { createHandler } from './_shared/middleware'
import { adminDb } from './_shared/db'

export const handler = createHandler(async (event, ctx) => {
  const { data } = await adminDb.from('accounts').select('*')
  return { data }
})
```

## 3. Handle POST requests

```typescript
export const handler = createHandler(async (event, ctx) => {
  if (event.httpMethod !== 'POST') throw new Error('Method not allowed')
  const payload = ctx.body

  const { data, error } = await ctx.db
    .from('items')
    .insert({ ...payload, account_id: ctx.principal.account_id })
    .select()
    .single()

  if (error) throw error
  return { data }
})
```

## 4. Assemble and test

```bash
npm run assemble:functions
# Functions reload automatically in netlify dev

curl http://localhost:8888/api/custom_my-feature?action=list \
  -H "Authorization: Bearer <your-jwt>"
```

Re-run `npm run assemble:functions` after every edit under `.framework/functions` or `custom/**/functions` — `netlify dev` serves the assembled copy in `.assembled/netlify/functions`, not your source files, so saving a source file alone changes nothing on the running server.

## 5. Call it from the frontend

```typescript
import { apiFetch } from '@core/lib/api'

const response = await apiFetch('/api/custom_my-feature?action=list')
const { data } = await response.json()
```

## Next steps

- [Create a Component](./create-a-component.md) — build UI for your app
- [Add a Webhook Handler](./add-a-webhook-handler.md) — react to system events
- [Test Your Code](./test-your-code.md) — cover your function with tests

## Gotchas

- Runtime record CRUD (`items`, `threads`, `messages`, `links`, `attachments`,
  `watchers`) should go through `/api/admin-data`, not a bespoke custom
  function — that endpoint already handles type resolution, permissions,
  audit, and triggers.
- `adminDb` bypasses RLS. Use it only for platform/admin logic, never to serve
  arbitrary user-facing data.
- Uncaught errors thrown inside the handler become safe 500 responses — throw
  descriptive `Error` messages so callers and tests can assert on them.
- Function file names and the `functionName` used elsewhere (e.g. webhook
  registration) must match exactly, including the `custom_` prefix.
