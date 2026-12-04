---
title: System Settings
primitive: system-settings
kind: config
surfaced_in_admin_ui: false
rls_enabled: true
status: stable
layer: reference
audience: [developer]
tags: [system-settings, config, apps]
related_primitives: [apps, actions]
related_functions: [logging]
description: "Global and scoped key/value store for framework-level toggles."
related_guides: []
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

## Purpose

Global and scoped configuration key/value store for framework-level toggles.

## Problem it solves

Some behavior (log levels, feature flags, tool defaults) should be configurable at runtime without redeploying code.

**Why it exists (5-whys):**

1. Environment variables require a redeploy to change, and scoped overrides (one account with louder logging, one tool's default) can't exist in env at all.
2. These toggles don't belong in `apps.config` — they're cross-app, platform-owned, runtime-scoped. (`apps.config.analytics` was deliberately chosen over `system_settings` *for app-shipped config* — the distinction is ownership.)
3. The store is scoped (`global` / `app` / `account` / `source` / `principal` / `tool`), not a flat map, because operability means "turn debug logging on for *this* account" — a flat toggle is all-or-nothing.
4. It's lightly used today — `logging.ts` is the only live reader — because most app config legitimately lives in types, apps, and seed files.
5. **Root:** a platform needs a narrow, scoped channel for behavior that changes at runtime without code deploys; everything else belongs in schema or app config. *(confirmed 2026-11-13)*

See the long-form article: [Why system-settings exists](../../../../articles/system-settings.md).

## What it stores / does

- `key`, `value` (JSONB), and `scope`/`scope_id` pairs (`global`, `app`, `account`, `source`, `principal`, `tool`).

## How it works

- **Backend:** `.framework/functions/_shared/logging.ts` reads `system_settings` with `key = 'logging'` to resolve effective log levels per scope.
- **Frontend:** None.

## When to use it in a custom app

Rare. Use it when you need a framework-wide toggle that is read at runtime, such as changing log verbosity for a source or tool.

## How to use it

```ts
const { data } = await adminDb
  .from('system_settings')
  .select('*')
  .eq('key', 'logging')
  .eq('scope', 'global')
  .single()
```

## Gotchas / rules

- Currently only logging reads this table; most app config lives in `types`, `apps`, or seed files.
- Unique index is on `(key, scope, scope_id)` with a partial index for non-null `scope_id`.

## Related docs

- [Apps](apps.md)
- [Actions](actions.md)
