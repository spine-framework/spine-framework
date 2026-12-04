---
title: Architecture Overview
concept: architecture-overview
status: stable
layer: concept
description: "The three-layer stack (Supabase, Spine Framework, Custom Workspace) and how a request flows through them."
audience: [developer]
tags: [architecture, core, custom, security, apps]
related_primitives: [types, apps, roles, accounts, people, items, threads, messages, links, attachments, watchers, app-installations]
related_functions: [admin-data]
related_guides: [create-an-app, create-a-function]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Architecture Overview

## What it is

Spine Framework is a modular, multi-tenant application platform. The stack is:

- **Frontend:** React + TypeScript + Tailwind CSS
- **Backend:** Supabase (PostgreSQL + Auth + Realtime)
- **Edge:** Netlify/Vercel Edge Functions
- **Extension:** A custom workspace pattern that layers app-specific code on top of a shared core

The system is organized into three stacked layers:

```
CUSTOM WORKSPACE   (your code — apps, components, functions, migrations)
        |
SPINE FRAMEWORK    (React app, router, auth, API handlers — read-only)
        |
SUPABASE PLATFORM  (PostgreSQL, Auth, Realtime — RLS enforces security)
```

Each layer only depends on the layer below it. Custom code imports from the framework; the framework never imports from custom code.

## Why it matters

This layering is what lets Spine host many different apps (e.g. a support desk, a community portal, an engineering workbench) on one shared codebase without them stepping on each other, and without forking the framework itself. Framework upgrades stay safe because custom code cannot be reached from framework code, and multiple apps can be developed and deployed independently as long as they follow the same primitives.

## Key principles

1. **Framework-agnostic core.** The base platform knows nothing about any specific app's domain (deals, tickets, posts, etc.). All domain meaning comes from data — rows in `types`, `apps`, and `roles` — not from framework code.
2. **App-defined data.** Types, roles, and schemas are defined by apps (via seed files) and interpreted generically by the framework at runtime.
3. **Custom workspace.** Extensions live entirely in `custom/` and are copied alongside the framework at build/assembly time. See [Core vs. Custom Boundary](./core-vs-custom-boundary.md).
4. **RLS-first security.** Row Level Security policies in PostgreSQL are the last line of defense for every table, regardless of what the application layer does. See [Auth, Permissions & RLS](./auth-permissions-rls.md).

## How a request flows

**Write path:**
1. UI calls `apiFetch()` with record data.
2. An edge function (typically `admin-data.ts`) validates the payload against the record's type schema.
3. Supabase inserts/updates the row, and RLS checks the caller's account/role.
4. Realtime broadcasts the change to subscribed clients.
5. The UI updates via its realtime subscription.

**Read path:**
1. UI calls a data hook (e.g. `useItems(type)`).
2. The hook subscribes to realtime changes and performs an initial fetch scoped by `account_id`.
3. RLS ensures only accessible rows are returned, regardless of what the client requested.

## Database entities

Core runtime entities (defined by the framework, populated by apps):

| Entity | Purpose | Scope |
|---|---|---|
| `accounts` | Multi-tenant organizations | platform |
| `people` | Users across accounts | platform |
| `items` | Typed records (deals, tickets, posts) | account |
| `threads` | Conversation threads | account |
| `messages` | Individual messages | account |
| `links` | Relationships between items | account |
| `attachments` | File attachments | account |
| `watchers` | Subscription/notification | account |

Config/metadata entities that describe the system's own behavior:

| Entity | Purpose |
|---|---|
| `types` | Type definitions (item, account, link, etc.) |
| `apps` | Installed apps registry |
| `roles` | Role definitions and permissions |
| `app_installations` | Per-account app instances |

## Related docs / next steps

- [Core vs. Custom Boundary](./core-vs-custom-boundary.md) — what you can and cannot modify.
- [Design Schema](./design-schema.md) — how `types.design_schema` drives fields, views, and permissions.
- [Auth, Permissions & RLS](./auth-permissions-rls.md) — how requests are authorized end to end.
- [`./architecture-overview.md`](./architecture-overview.md) — the full architecture reference this page summarizes.
- [`../reference/primitives/index.md`](../reference/primitives/index.md) — field guide to every config and runtime primitive.
