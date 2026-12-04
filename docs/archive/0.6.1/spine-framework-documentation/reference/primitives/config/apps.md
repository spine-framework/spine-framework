---
title: Apps
primitive: apps
kind: config
surfaced_in_admin_ui: true
rls_enabled: true
status: stable
layer: reference
audience: [developer, ai]
tags: [apps, types, roles]
related_primitives: [types, roles]
related_functions: [apps, auth]
description: "The app registry. Defines routes, roles, dependencies, and seed files for installable units."
related_guides: [create-an-app]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

## Purpose

The app registry. Every installable unit of functionality, including custom apps, is represented by a row in the `apps` table.

## Problem it solves

Apps need to declare routes, navigation, required roles, dependencies, and seed files so the framework can load them, render their shell, and enforce access control.

**Why it exists (5-whys):**

1. Hardcoding each app into core makes core depend on custom code — violating the boundary that makes upgrades safe.
2. Apps can't just be folders of files: a folder has no runtime identity — nothing to check roles against, no route prefix to mount, no dependency list to validate, no seed to replay.
3. The app must exist as *both* a `manifest.json` (install-time declaration) and an `apps` row (runtime truth): install binds the two, and the platform queries the row at boot and per-request (`get_account_apps`, `required_roles` envelopes) — a file on disk can't participate in RLS, joins, or account-scoped checks.
4. Registration happens via install, not migrations alone, because install binds code (manifest) to data (app row + seeded types/roles/pipelines) — the app only exists once both halves are in place.
5. **Root:** apps must be data, not just code, because access control, routing, and lifecycle are platform responsibilities — a platform can't govern what it can't query. *(confirmed 2026-11-13)*

See the long-form article: [Why apps exists](../../../../articles/apps.md).

## What it stores / does

- `slug`, `name`, `route_prefix`, `renderer` (`custom` or `generic`), `required_roles`, `nav_items`, `dependencies`, and `config`.
- Seed files declared in `manifest.json` are applied on install.

## How it works

- **Backend:** `.framework/functions/apps.ts` exposes CRUD. The framework queries this table at boot to build the authenticated route tree.
- **Frontend:** `AuthenticatedRouter.tsx` loads each app; `CustomAppLoader.tsx` for `renderer: "custom"`, `GenericAppShell.tsx` for `renderer: "generic"`.

## When to use it in a custom app

Every custom app has a `manifest.json`. The CLI writes an `apps` row on install. App code reads it through `useCurrentApp()` or `useAppsRegistry()`.

## How to use it

```json
// custom/apps/my-app/manifest.json
{
  "slug": "my-app",
  "name": "My App",
  "route_prefix": "/my-app",
  "renderer": "custom",
  "required_roles": ["member"],
  "nav_items": [
    { "title": "Dashboard", "path": "/my-app/dashboard", "icon": "LayoutDashboard", "order": 1 }
  ],
  "dependencies": ["items", "threads"],
  "seed": [
    { "file": "seed/types.json", "table": "types", "conflict": "kind,slug", "inject_app_id": false }
  ],
  "entry_point": "./index.tsx"
}
```

```tsx
import { useCurrentApp } from '@core/contexts/AppContext'
const app = useCurrentApp()
```

## Gotchas / rules

- Choose `renderer: "custom"` when you control all UI and routing; choose `"generic"` to render list/detail pages from `nav_items` and type schemas.
- Routes in `index.tsx` are relative to `route_prefix`.
- `required_roles` is an OR list — any matching role grants access.

## Related docs

- [Types](types.md)
- [Roles](roles.md)
- [Reference: functions](../../functions/index.md)
