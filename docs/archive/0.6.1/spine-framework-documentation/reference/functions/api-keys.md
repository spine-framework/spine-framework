---
title: api-keys
description: Manages machine API keys for CLI and external integrations, including validation and revocation.
function: api-keys
status: stable
layer: reference
audience: [developer]
tags: [functions, api, auth, admin-data]
related_primitives: [api-keys, api-key-usage-logs]
related_functions: [auth, invites]
related_guides: []
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# api-keys

## What it is

Manages machine API keys for CLI and external integrations. Allows creating, validating, revoking keys, and inspecting usage logs.

## Route it handles

`/api/api-keys`

## Key actions / endpoints

| Action | Method | Purpose |
|---|---|---|
| `list` | GET | List keys |
| `get` | GET | Key by `id` |
| `create` | POST | Generate a new key |
| `validate` | POST | Check whether a key is valid |
| `revoke` | POST | Revoke a key |
| `usage-logs` | GET | Fetch usage logs for a key |

## Request / response shape

Create body:

```json
{
  "name": "CLI production key",
  "scopes": ["read", "write"],
  "account_id": "<uuid>",
  "app_id": "<uuid>"
}
```

Validate body:

```json
{ "api_key": "spine_..." }
```

Create usually returns the plaintext key once, so store it immediately.

## Example usage

```tsx
const res = await apiFetch('/api/api-keys?action=create', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({ name: 'CLI key', scopes: ['read'] })
})
const { api_key } = await res.json()
```

## Gotchas

- Treat created keys like passwords; the full value may only be returned on creation.
- Validation is used by the `resolvePrincipal` middleware to authenticate machine clients.
- Revoked keys are rejected by the auth layer but may remain in usage logs.

## Related docs

- [auth](./auth.md)
- [invites](./invites.md)
