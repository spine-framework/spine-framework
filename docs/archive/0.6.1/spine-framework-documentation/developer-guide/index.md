---
title: Developer Guide
guide_type: how-to
audience: [developer]
prerequisites: []
layer: overview
status: stable
description: "Task-oriented how-to guides for building custom apps on top of Spine."
tags: [custom-apps, frontend, backend, functions]
related_primitives: [apps, types, roles, items]
related_functions: [admin-data]
related_guides: [create-an-app, create-a-type, create-a-function, create-a-component, add-a-webhook-handler, write-a-migration, test-your-code]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Developer Guide

Task-oriented, how-to guides for building custom apps on top of Spine. Each guide
walks through one concrete task end to end: scaffolding, code, commands to run,
and how to verify it worked.

> **Core philosophy:** Core provides mechanism, custom provides meaning. Core
> never imports from `custom/`. Custom code imports from core using the
> `@core` alias.

## Guides

| Guide | What it covers |
|-------|-----------------|
| [Create an App](./create-an-app.md) | Scaffold, configure, and register a new custom app |
| [Create a Type](./create-a-type.md) | Define a schema for a new kind of record |
| [Create a Function](./create-a-function.md) | Write a custom Netlify function using core utilities |
| [Create a Component](./create-a-component.md) | Build a React component inside a custom app |
| [Add a Webhook Handler](./add-a-webhook-handler.md) | React to integration events without touching core |
| [Write a Migration](./write-a-migration.md) | Add or change database schema safely |
| [Test Your Code](./test-your-code.md) | Test custom functions, components, and apps |

## Suggested order

If you are building a new app from scratch, work through the guides in this
order:

1. **Create a Type** — define the schema for the data your app will store.
2. **Create an App** — scaffold the app shell, manifest, and routes.
3. **Create a Function** — add backend endpoints for your app's data.
4. **Create a Component** — build the UI that calls those endpoints.
5. **Add a Webhook Handler** — wire up any integration events you need.
6. **Write a Migration** — add any raw SQL your type/schema needs beyond `design_schema`.
7. **Test Your Code** — cover your function, component, and role checks.

## Key paths

| Path | Purpose |
|------|---------|
| `custom/apps/{slug}/` | Your app lives here |
| `custom/apps/{slug}/manifest.json` | App metadata, routes, roles |
| `custom/apps/{slug}/index.tsx` | React entry point |
| `custom/apps/{slug}/components/` | App-specific components |
| `custom/apps/{slug}/seed/` | Seed files (types, roles) applied on install |
| `custom/functions/` | Custom Netlify functions (`custom_*.ts`) |
| `custom/migrations/` | Custom SQL migrations |
| `.framework/functions/_shared/` | Core utilities (import via `./_shared/*` after assembly, or `@shared/*` from source) |

## Gotchas

- Always import core code through the `@core/...` alias. Never use relative
  paths into `.framework/`. This is enforced by `npm run test:boundary`.
- Run `npm run assemble` after changing `manifest.json`, adding functions, or
  adding files that need to be copied into `.assembled/`.
- Custom apps read and write runtime records (`items`, `threads`, `messages`,
  etc.) through `/api/admin-data`, not through bespoke CRUD functions.
