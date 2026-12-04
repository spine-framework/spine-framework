---
title: Test Your Code
guide_type: how-to
audience: [developer]
prerequisites: []
layer: guide
status: stable
description: "Test custom functions, components, and apps with the Spine test harness and boundary checks."
tags: [testing, functions, components, backend]
related_primitives: [items, apps, types]
related_functions: [admin-data, tests]
related_guides: [create-a-function, create-a-component, write-a-migration]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Test Your Code

How to test custom functions, components, and apps using the Spine test
harness.

## Test commands

```bash
npm run test               # All tests
npm run test:unit          # Unit tests only (.framework/tests/unit/)
npm run test:core          # Core isolation test (no custom code required)
npm run test:integration   # Integration tests (requires running Supabase)
npm run test:boundary      # Architectural boundary check
```

## 1. Test a custom function

Use `makeTestContext` to create a mock `CoreContext`:

```typescript
// custom/tests/my-feature.test.ts
import { describe, it, expect } from 'vitest'
import { makeTestContext, mockPrincipal } from '@shared/testing'

// Import your handler's logic (not the Netlify wrapper)
import { handler } from '../functions/custom_my-feature'

describe('custom_my-feature', () => {
  it('returns items for list action', async () => {
    const ctx = makeTestContext({
      principal: mockPrincipal({ roles: ['member'] }),
      query: { action: 'list' },
    })

    const result = await handler({} as any, ctx)
    expect(result.data).toBeDefined()
    expect(Array.isArray(result.data)).toBe(true)
  })

  it('rejects unauthenticated requests', async () => {
    const ctx = makeTestContext({ principal: null })
    await expect(handler({} as any, ctx)).rejects.toThrow()
  })
})
```

`makeTestContext` options:

```typescript
makeTestContext({
  principal?: Principal | null,   // defaults to a mock member principal
  query?: Record<string, string>,
  body?: any,
  db?: SupabaseClient,             // override with a real or mock DB client
})
```

`mockPrincipal` options:

```typescript
mockPrincipal({
  id?: string,
  account_id?: string,
  roles?: string[],       // defaults to ['member']
  permissions?: string[],
})
```

## 2. Test role-based access

```typescript
it('denies member role from restricted endpoint', async () => {
  const ctx = makeTestContext({
    principal: mockPrincipal({ roles: ['member'] }),
    query: { action: 'admin_list' },
  })
  await expect(handler({} as any, ctx)).rejects.toThrow('required')
})
```

## 3. Run the boundary check

Verifies core never imports from custom, and custom apps use `@core` aliases:

```bash
npm run test:boundary
# or
bash scripts/boundary-check.sh
```

What it checks:

1. No `from 'custom/'` or `import @custom` in `.framework/`.
2. No `from 'custom_'` module imports in `.framework/`.
3. No relative paths to `.framework/` from `custom/` (must use `@core`).
4. No app-specific slugs hardcoded in `.framework/src/`.

Run this before any PR — CI runs it automatically too.

## 4. Run core tests in isolation

```bash
npm run test:core
```

Core tests must pass with no custom code present. If they fail, core has
leaked a dependency on custom code.

## 5. Run integration tests

Requires a running Supabase instance:

```bash
# .env
SUPABASE_URL=http://localhost:54321
SUPABASE_SERVICE_ROLE_KEY=your-service-role-key

npm run test:integration
```

## File locations

```
.framework/tests/unit/        core-isolation.test.ts, permissions.test.ts, ...
.framework/tests/integration/ admin-data-accounts.test.ts, isolation.test.ts
.framework/tests/fixtures/    seed.ts, teardown.ts
custom/tests/                 your custom tests go here (create this dir)
```

## Gotchas

- Import your handler's exported logic directly in tests; do not invoke it
  through an HTTP call in unit tests.
- `mockPrincipal` defaults to `roles: ['member']` — explicitly set `roles`
  when testing role-restricted paths.
- Integration tests require real environment variables and a reachable
  Supabase instance; they will silently no-op or fail fast without them.
- `test:boundary` is not optional — a passing PR must not introduce relative
  imports from `custom/` into `.framework/`.
