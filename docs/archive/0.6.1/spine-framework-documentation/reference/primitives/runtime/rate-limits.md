---
title: Rate Limits
primitive: rate-limits
kind: runtime
surfaced_in_admin_ui: false
rls_enabled: true
status: stable
layer: reference
audience: [developer, ai]
tags: [rate-limits, security, throttling, concurrency]
related_primitives: [security-blocklist, api-keys]
related_functions: []
description: "Atomic per-key counter windows — the spend ledger behind checkRateLimit; policies live in account/app config, not here."
related_guides: []
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Rate Limits

## Purpose

The shared spend ledger behind `checkRateLimit`. A `(key, window_start)` counter incremented atomically — policies (who may do how much) live in account/app config; this table only records the spend.

## Problem it solves

Serverless functions share no memory — a limit check must be database state all invocations can see, and concurrent invocations must not double-spend a window.

**Why it exists (5-whys):**

1. In-memory limits don't work serverlessly — instances share nothing; the counter must be durable state.
2. `(key, window_start)` composite PK + `rate_limit_hit` RPC (`INSERT ON CONFLICT ... count + 1`) makes the spend one atomic statement — same lesson as the lease tables: atomic claims, not read-then-write.
3. The table holds counters only because policies belong to governance — `resolveRateLimitPolicies` reads `account.data.rate_limits` and app `config.rate_limits`; the ledger stays policy-agnostic.
4. RLS is enabled with *no policies* — tenants never read others' counters; all access flows through the SECURITY DEFINER RPC or service role.
5. **Root:** rate limiting is a shared-resource problem — `rate_limits` makes spend atomic, tenant-isolated, and policy-agnostic so any endpoint can opt into throttling without owning the mechanism. *(confirmed 2026-11-13)*

See the long-form article: [Why rate-limits exists](../../../../articles/rate-limits.md).

## What it stores / does

- `key`, `window_start`, `count`, `updated_at` — composite PK `(key, window_start)`.
- `rate_limit_hit` RPC increments atomically; windows roll by keying on `window_start`.
- Defined in `.framework/migrations/035_rate_limits.sql`.

## How it works

- `_shared/rate-limit.ts` `checkRateLimit(ctx, action)`: resolves policies (account data → app config, with profile support) then calls `rate_limit_hit` — throws `RateLimitError` when the window is spent.
- Callers include `ai-agents.ts` (`agent_step`), `invites.ts` (`invite_create`), `_shared/security.ts`.

## Gotchas / rules

- Never decrement or reset counters outside the RPC — the window is the audit trail.
- Policy config lives in `accounts.data`/`apps.config` (`rate_limits.<action>`), not in this table.

## Related docs

- [Security Blocklist](security-blocklist.md)
- [API Keys](../config/api-keys.md)
