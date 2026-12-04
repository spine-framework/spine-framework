---
title: App Lifecycle
concept: app-lifecycle
status: stable
layer: concept
description: "The stages a custom app moves through — scaffold, configure, seed, install, assemble, and run."
audience: [developer, ai]
tags: [apps, lifecycle, core, custom, architecture]
related_primitives: [apps, types, roles, link-types, app-installations]
related_functions: [admin-data]
related_guides: [create-an-app, write-a-migration]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# App Lifecycle

## What it is

The app lifecycle is the path a custom app takes from files on disk to a running, installed feature: scaffold, define config (types/roles/link-types), install into the database, assemble, and run. Every installable unit of functionality — including every custom app — is represented by a row in the `apps` table, which stores its `slug`, `name`, `route_prefix`, `renderer` (`custom` or `generic`), `required_roles`, `nav_items`, `dependencies`, and `config`.

## Why it matters

Apps in Spine are runtime-loaded and data-driven rather than hard-wired into the framework's routing. This is what lets the platform host several independent apps side by side, load only what a given user can access, and let an app introduce new record types, roles, and automation purely through seed data — without editing framework code. Understanding the lifecycle is what lets you go from "I have an idea for an app" to "it's installed and users can see it" without fighting the framework.

## Lifecycle stages

1. **Scaffold.** Create the app's directory and starter files:
   ```bash
   npm run spine-framework create-app my-app -- --name "My App" --role member
   ```
2. **Configure the manifest.** Edit `custom/apps/my-app/manifest.json`: `slug`, `route_prefix`, `renderer`, `required_roles`, `nav_items`, `dependencies`, and the `seed` list of files to install.
3. **Author seed data.** Define the app's config primitives under `custom/apps/my-app/seed/`: `types.json`, `roles.json`, `link-types.json`, and optionally `pipelines.json`, `triggers.json`, `ai_agents.json`, etc. Seed files are the source of truth for anything the app owns in the config tables.
4. **Implement pages.** Build UI in `custom/apps/my-app/pages/`, wire routes in `index.tsx`, and import framework building blocks (`AppShell`, `useAuth`, `useCurrentApp`, `useAppPath`, `apiFetch`, `@core/components/ui/*`).
5. **Install.** Run the installer, which registers the app from its manifest and seeds the configured tables:
   ```bash
   npx tsx .framework/cli/index.ts install-app my-app
   ```
   By default this seeds `roles` from `seed/roles.json`, `types` from `seed/types.json`, and `link_types` from `seed/link-types.json`; anything else listed in `manifest.seed` (pipelines, triggers, ai_agents, embeddings, integrations, prompt_configs, api_keys) is also applied.
6. **Assemble and run.**
   ```bash
   npm run assemble && netlify dev
   ```
   Assembly copies `.framework/` and `custom/` into `build/`, merges app routes, generates type definitions, and bundles with Vite.

## How the framework loads an app at runtime

1. The framework queries the `apps` table on boot to build the authenticated route tree.
2. For `renderer: "custom"` apps, `CustomAppLoader.tsx` dynamically imports the app's entry point.
3. For `renderer: "generic"` apps, `GenericAppShell.tsx` renders list/detail pages directly from `nav_items` and the relevant type schemas.
4. The first installed app becomes the default redirect target (`/` routes to it).

## Key principles

1. **Types are global by kind+slug.** The `types` seed step uses `conflict: "kind,slug"` with `inject_app_id: false` and `ignoreDuplicates: true`, so a type slug must be unique across the whole system, not just within one app, and later app installs won't duplicate or overwrite existing types.
2. **If the app row can't be upserted, install aborts before seeding** — the app registration is the gate for everything else.
3. **`type_permissions.json` is auto-injected as a patch seed** if not explicitly declared in the manifest.
4. **Some things are bootstrapped by framework migrations, not app install:** system roles (`system_admin`, `system_operator`, `support_operator`), the `spine-system` platform account, and core RPCs (`get_accessible_accounts`, `update_account_paths`, `get_due_schedules`, etc.).
5. **Migrations are separate from seeding.** `migrate` runs SQL migrations (schema, RPCs, RLS policies) from `.framework/migrations/` and `custom/migrations/`, recording applied files in `_spine_migrations`. `install-app` only seeds data into already-migrated tables.
6. **Runtime record writes always go through `/api/admin-data`**, never direct table writes from custom functions, so validation, permissions, audit, and triggers stay consistent for every app.

## Gotchas / rules

- Choose `renderer: "custom"` if you control all UI and routing; choose `"generic"` if you want Spine to render list/detail pages from `nav_items` and type schemas.
- `required_roles` on an app is an OR list — any one matching role is sufficient for access.
- Migration numbers in `custom/migrations/` continue from the framework's numbering.
- `--framework-only` on `migrate` skips custom app migrations if your repo separates them.

## Related docs / next steps

- [Core vs. Custom Boundary](./core-vs-custom-boundary.md) — why apps live in `custom/` and never modify the framework.
- [Design Schema](./design-schema.md) — how `seed/types.json` becomes a working type.
- [Auth, Permissions & RLS](./auth-permissions-rls.md) — how `required_roles` and `record_permissions` interact once the app is running.
- [`../reference/primitives/index.md`](../reference/primitives/index.md) — "Apps" primitive, "CLI / installer surface", and "How to add a custom app" sections.
