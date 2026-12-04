---
title: invites
description: Public-facing endpoint for invitation, registration, and first-user setup flows.
function: invites
status: stable
layer: reference
audience: [developer]
tags: [functions, api, auth, admin-data]
related_primitives: [people, accounts]
related_functions: [auth, api-keys]
related_guides: []
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# invites

## What it is

Public-facing endpoint for invitation and registration flows. Handles first-user setup, domain checks, invite creation, acceptance, revocation, and approvals.

## Route it handles

`/api/invites`

This is a public handler; some actions still require an authenticated session or admin role.

## Key actions / endpoints

| Action | Purpose |
|---|---|
| `check-first-user` | Determine if setup mode is needed |
| `check-domain` | Verify whether a domain is allowed |
| `validate-token` | Validate an invite token |
| `complete-registration` | Accept an invite and create a user |
| `create-invite` | Send a new invite |
| `list-invites` | List invites |
| `revoke-invite` | Cancel an invite |
| `reinvite` | Resend an invite |
| `block-invite` | Block an invite/email |
| `approve` | Approve a pending invite |
| `deny` | Deny a pending invite |

## Request / response shape

```
POST /api/invites?action=create-invite
```

```json
{
  "email": "new@example.com",
  "role": "member",
  "account_id": "<uuid>"
}
```

## Example usage

```tsx
const res = await apiFetch('/api/invites?action=create-invite', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({ email: 'new@example.com', role: 'member' })
})
```

## Gotchas

- `APP_BASE_URL` is required for invite links.
- Public actions are rate-limited by the `createPublicHandler` wrapper.
- Some flows (approve/deny/block) require admin or system role context.

## Related docs

- [auth](./auth.md)
- [api-keys](./api-keys.md)
