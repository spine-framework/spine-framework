---
title: install-app
description: Registers and seeds a custom app from its manifest and seed files.
cli: install-app
status: stable
layer: reference
audience: [developer]
tags: [cli, install-app, deployment, build, operations]
related_primitives: [apps, types, roles, link-types, api-keys, pipelines, triggers, ai-agents, embeddings, integrations, prompt-configs]
related_functions: []
related_guides: [create-an-app, quickstart]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# `install-app`

Registers a custom app from its `manifest.json` and seeds the configured `seed/*.json` files into the database.

## Command

```bash
npx tsx .framework/cli/index.ts install-app <app-slug>
```

or

```bash
npm run spine-framework install-app <app-slug>
```

## Options

| Option | Default | Description |
|---|---|---|
| `--no-seed` | `false` | Skip seeding types, roles, and other config into the database |

## What it does

1. Resolves the app package or local path for `<app-slug>`.
2. Reads `custom/apps/<app-slug>/manifest.json`.
3. Upserts a row into the `public.apps` table.
4. Applies every seed file declared in `manifest.seed`.
5. Auto-injects `type_permissions.json` as a patch seed if it is not declared.

## Default seed tables

| Seed file | Table |
|---|---|
| `seed/roles.json` | `roles` |
| `seed/types.json` | `types` |
| `seed/link-types.json` | `link_types` |

## Supported manifest seed tables

Any table listed in `manifest.seed` can be seeded, including:

- `pipelines`
- `triggers`
- `ai_agents`
- `embeddings`
- `integrations`
- `prompt_configs`
- `api_keys`

## Example

```bash
# Install and seed the workbench app
npm run spine-framework install-app workbench

# Register the app without running seeds
npm run spine-framework install-app workbench --no-seed
```

## Example manifest seed section

```json
{
  "seed": [
    { "file": "seed/roles.json", "table": "roles", "conflict": "app_id,slug" },
    { "file": "seed/types.json", "table": "types", "conflict": "kind,slug", "inject_app_id": false },
    { "file": "seed/link-types.json", "table": "link_types", "conflict": "app_id,slug" }
  ]
}
```

## Gotchas

- Types are globally unique by `kind,slug`. Always seed types with `conflict: "kind,slug"` and `inject_app_id: false`.
- If the `apps` row cannot be upserted, the entire install aborts before any seeds run.
- `type_permissions.json` is auto-injected as a patch seed when not declared explicitly.
- After changing `seed/types.json`, re-run `install-app` so the framework regenerates `validation_schema`.
- For local custom apps the slug usually matches the directory name under `custom/apps/`.
