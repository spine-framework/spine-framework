---
title: Core vs. Custom Boundary
concept: core-vs-custom-boundary
status: stable
layer: concept
description: "What belongs in .framework/ versus custom/, why the boundary exists, and the rules for extending Spine safely."
audience: [developer, ai]
tags: [boundary, core, custom, architecture, apps]
related_primitives: [apps, types, roles, items, threads, messages]
related_functions: [admin-data]
related_guides: [create-an-app, create-a-function]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Core vs. Custom Boundary

## What it is

Spine draws a hard line between two workspaces on disk:

- **`.framework/`** — the core platform: React app shell, router, auth, shared UI library, API handlers, migrations, and the CLI. This is **read-only** from an app-development perspective — you never edit it.
- **`custom/`** — your project's workspace: custom apps, custom Netlify functions, and custom database migrations. This is where all app-specific code lives.

```
custom/
├── apps/<slug>/       # Custom apps (React entry, pages, components, hooks)
├── functions/         # Custom Netlify functions
└── migrations/        # App-specific migrations

.framework/
├── src/               # React app, contexts, hooks, UI library
├── functions/         # Netlify function handlers + shared utilities
├── migrations/        # Database schema / RPCs / RLS policies
├── cli/               # CLI commands (migrate, install-app, ...)
└── docs/              # Framework-internal docs
```

At build time, `.framework/` and `custom/` are both copied into `build/` and assembled together, but they are never merged in source.

## Why it matters

This boundary is what makes Spine upgradeable and safe to extend:

- Framework updates can be pulled in without touching (or being blocked by) app-specific code.
- Multiple custom apps can be developed against the same framework version without interfering with each other.
- It is always unambiguous where a bug or behavior originates: if it's in `.framework/`, it's a platform concern; if it's in `custom/`, it's an app concern.

## Key principles

1. **Core never imports from custom.** Dependencies flow one direction only: custom code imports core via `@core/*` aliases; core code has no knowledge of `custom/`.
2. **Custom apps register themselves through data, not code changes to core.** A custom app declares itself in `apps` (via `manifest.json` + `install-app`), not by editing framework routing.
3. **Two renderer modes.** An app's `manifest.json` sets `renderer: "custom"` (you own all UI/routing) or `renderer: "generic"` (Spine renders list/detail pages from `nav_items` and type schemas).
4. **Extension points are explicit.** Custom apps (`custom/apps/<slug>/`), custom functions (`custom/functions/`), and custom migrations (`custom/migrations/`) are the only sanctioned ways to extend behavior.
5. **Custom functions still route runtime writes through the framework.** Custom backend code should call `/api/admin-data` for `items`, `threads`, `messages`, etc. rather than writing directly to those tables, so validation, permissions, audit, and triggers stay consistent. Direct DB access (`adminDb`) is only for cases that must bypass RLS deliberately.
6. **Two-level `.devin` directories exist for the same reason.** The root `.devin/` covers framework usage (CLI, setup, troubleshooting); the custom `.devin/` covers extension workflows (app install, custom functions). This keeps framework concerns distinct from extension concerns.

## What a custom app looks like

```
custom/apps/my-app/
├── index.tsx        # Entry point
├── manifest.json     # Slug, route_prefix, renderer, required_roles, nav_items, seed
├── seed/             # types.json, roles.json, link-types.json, etc.
├── pages/
├── components/
└── hooks/
```

`manifest.json` declares seed files that `install-app` applies on install (types, roles, link types, and anything else listed in `manifest.seed`).

## Gotchas / rules

- Never hand-edit anything under `.framework/`; treat it as vendored code.
- Routes declared in a custom app's `index.tsx` are relative to its `route_prefix`.
- `required_roles` on an app is an OR list — any one matching role grants access.
- Migration numbers in `custom/migrations/` continue from the framework's numbering; don't reuse framework migration numbers.

## Related docs / next steps

- [App Lifecycle](./app-lifecycle.md) — how a custom app goes from scaffold to installed and running.
- [Architecture Overview](./architecture-overview.md) — where this boundary sits in the overall system layering.
- [`../reference/primitives/index.md`](../reference/primitives/index.md) — "Apps" primitive and "Builder's cheat sheet" sections.
