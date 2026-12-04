---
title: auth
description: Returns the current user's context and a health check for authenticated Spine sessions.
function: auth
status: stable
layer: reference
audience: [developer]
tags: [functions, api, auth]
related_primitives: [accounts, people]
related_functions: [api-keys, account-nodes]
related_guides: [create-an-app]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# auth

## What it is

Returns the current authenticated user's context and a health check. Login, logout, refresh, and account switching are handled by the Supabase client on the frontend; this endpoint only provides the enriched Spine profile.

## Route it handles

`/api/auth`

## Key actions / endpoints

| Action | Method | Purpose |
|---|---|---|
| `context` | GET | Return current user, account, roles, and permissions |
| `health` | HEALTH | Service health heartbeat |

## Request / response shape

```
GET /api/auth
```

```json
{
  "id": "<uuid>",
  "email": "user@example.com",
  "full_name": "Ada Lovelace",
  "account_id": "<uuid>",
  "account": { "id": "...", "slug": "...", "display_name": "..." },
  "roles": ["member"],
  "permissions": ["read", "write"],
  "is_system_admin": false,
  "status": "active",
  "accessible_accounts": [...]
}
```

## Example usage

```tsx
const res = await apiFetch('/api/auth')
const user = await res.json()
```

## Gotchas

- Supabase joins may return `role`/`account` as an object or an array; the handler normalizes them.
- `isSystemAdmin()` must receive the full `RequestContext`, not just `ctx.principal`.
- Session expiry and 401 handling are managed by the frontend `apiFetch` wrapper.

## Related docs

- [Primitives reference § Auth & account scoping](../primitives/index.md)
- [api-keys](./api-keys.md)
- [account-nodes](./account-nodes.md)
