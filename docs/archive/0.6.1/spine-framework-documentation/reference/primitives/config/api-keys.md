---
title: API Keys
primitive: api-keys
kind: config
surfaced_in_admin_ui: true
rls_enabled: true
status: stable
layer: reference
audience: [developer]
tags: [api-keys, integrations, schedules, security]
related_primitives: [integrations, schedules]
related_functions: [api-keys]
description: "Machine-principal credentials for service-to-service calls and external integrations."
related_guides: []
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

## Purpose

Machine-principal credentials for service-to-service calls and external integrations.

## Problem it solves

Users authenticate with Supabase Auth, but background jobs, external services, and CLI tools need their own scoped credentials.

**Why it exists (5-whys):**

1. Background jobs, external services, and CLIs aren't people — they need scoped credentials that don't die with a session.
2. `key_hash` (salted slow hash, added in `004`) stores a verifier, not the secret — a leaked database must not leak usable credentials.
3. The config-table shape (`UNIQUE(app_id, slug)`, `config`) carries scope/limit config and app/account scoping — `principal.ts` resolves keys into machine principals like any other governed identity.
4. `api_key_usage_logs` is a separate table because machine traffic differs from human logs — method/path/IP/status/duration per call for billing, abuse detection, and forensics without polluting `logs`.
5. **Root:** non-human actors are principals too — `api_keys` gives machines scoped, revocable identity, and `api_key_usage_logs` makes their activity as auditable as a person's. *(confirmed 2026-11-13)*

Companion ledger: [api-key-usage-logs](../runtime/api-key-usage-logs.md). See the long-form article: [Why api-keys exists](../../../../articles/api-keys.md).

## What it stores / does

- Key metadata, prefix, hashed secret, permissions JSON, and expiration.
- Supports rotation.

## How it works

- **Backend:** `.framework/functions/api-keys.ts` exposes CRUD and `rotate`.
- **Frontend:** `APIKeysPage.tsx` and `APIKeyDetailPage.tsx`.

## When to use it in a custom app

Use API keys for:

- CLI tooling that talks to Spine functions.
- External webhook callers that need a shared secret.
- Background jobs that do not run in a user session.

## How to use it

```bash
curl -X POST /.netlify/functions/api-keys \
  -H "Cookie: sb-access-token=..." \
  -H "Content-Type: application/json" \
  -d '{"name":"CLI Key","permissions":{"resources":["read"]}}'
```

## Gotchas / rules

- The actual secret is returned only once on creation; store it securely.
- Key permissions are stored in JSON and must be enforced by your custom functions; the framework does not automatically enforce the `permissions` blob.

## Related docs

- [Integrations](integrations.md)
- [Schedules](schedules.md)
