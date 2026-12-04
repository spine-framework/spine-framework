---
title: Security Blocklist
primitive: security-blocklist
kind: runtime
surfaced_in_admin_ui: false
rls_enabled: true
status: stable
layer: reference
audience: [developer, ai]
tags: [security, blocklist, abuse, registration]
related_primitives: [rate-limits, people]
related_functions: [invites, security]
description: "Typed, severitied, expirable denylist — IPs, emails, domains, people, accounts — checked at system entry points."
related_guides: []
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Security Blocklist

## Purpose

The runtime-editable denylist. Block an IP, an email, a whole domain, a person, or an account — with severity and expiry — checked at the system's entry points (registration, invite placement, IP checks on authenticated requests).

## Problem it solves

Abuse defense must be runtime-editable data at the system's entry points — a middleware constant can't be updated without a deploy and can't carry the decision's lifecycle.

**Why it exists (5-whys):**

1. Blocks must be data — added at runtime when abuse is discovered, applied across functions, not just registration.
2. `type` + `value` with a CHECK constraint makes the denylist polymorphic — IP vs email vs domain vs person vs account are different lookups; typed values make the check dispatchable.
3. `severity` (`soft`/`hard`) + `expires_at`/`revoked_at` carry the decision lifecycle — temporary vs permanent, revocable vs committed. (Current checks filter `severity = 'hard'` + active rules; soft is reserved flagging.)
4. Checks live at chokepoints because that's where abuse enters — `checkRegistrationBlocklist` screens email/domain/IP before placement work (`invites.ts`, part of the 049 hardening); `checkIpBlocklist` runs per authenticated request with a decision cache.
5. **Root:** abuse defense must be runtime-editable data at entry points — `security_blocklist` gives operators a typed, severitied, expirable denylist without a deploy. *(confirmed 2026-11-13)*

See the long-form article: [Why security-blocklist exists](../../../../articles/security-blocklist.md).

## What it stores / does

- `type` (`ip`/`email`/`email_domain`/`person_id`/`account_id`), `value`, `severity`, `reason`, `banned_by`, `expires_at`, `revoked_at` — `UNIQUE(type, value)`.
- Defined in `.framework/migrations/049_security_blocklist.sql`.

## How it works

- `_shared/security.ts`: `lookupBlocklist` queries `severity='hard'` + active rows (filters `revoked_at`/expired client-side), cached per warm instance; `checkRegistrationBlocklist` composes checks for email + domain + client IP and throws 403 on hit; `checkIpBlocklist` for the IP-only path.
- Emits `security.registration_blocked` audit events on deny.

## Gotchas / rules

- Only `hard` severity currently denies — `soft` rows are stored but not enforced.
- `isActiveRule` treats `expires_at`/`revoked_at` as deactivation — blocks can lapse or be undone without deleting the record.

## Related docs

- [Rate Limits](rate-limits.md)
- [People](people.md)
