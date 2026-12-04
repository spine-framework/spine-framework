---
title: Link Types
primitive: link-types
kind: config
surfaced_in_admin_ui: false
rls_enabled: true
status: stable
layer: reference
audience: [developer]
tags: [link-types, types]
related_primitives: [types, links]
related_functions: [resolve-ids]
description: "Relationship-type registry giving names and semantics to links between records."
related_guides: [create-a-type]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

## Purpose

The relationship-type registry. `links` records connect a source record to a target record; `link_types` defines what that connection means (`parent`, `depends_on`, `blocks`, `verified_by`, etc.).

## Problem it solves

Without typed links, a row in `links` is just two IDs. Link types give the relationship a name, icon, color, and app-specific semantics.

**Why it exists (5-whys):**

1. Free-text relationship names can't be queried, validated, displayed consistently, or reasoned about by shared code — `links.link_type_id` is required, and `resolveLinkTypeIds` throws on unregistered slugs.
2. A hardcoded enum of relationship kinds would freeze domain semantics into core — every new relationship would need a platform change.
3. A registry gives relationships identity: a slug to resolve, a name/icon/color to render, and a constraint that stops typos becoming data.
4. The schema permits app-scoped vocabularies (`UNIQUE(app_id, slug)`), but the shared resolver looks up slugs globally — app-scoped slugs that collide across apps will mis-resolve. Treat slugs as platform-global today.
5. **Root:** relationships are part of the domain, so their vocabulary must be app-definable — but they're queried by platform code, so that vocabulary must be registered data, not per-app convention. *(confirmed 2026-11-13)*

See the long-form article: [Why link-types exists](../../../../articles/link-types.md).

## What it stores / does

- `slug`, `name`, `description`, `icon`, `color`, and app-specific `config`.
- Resolved by slug when a `link` is created.

## How it works

- **Backend:** `link_types` is seeded on app install and resolved at runtime by `resolveLinkTypeIds()` / `resolveLinkTypeId()` in `.framework/functions/_shared/resolve-ids.ts`. It is also referenced by `permissions.ts` and `agent-runner.ts`.
- **Frontend:** No admin page. Link types are either hardcoded in custom components or seeded per app.

## When to use it in a custom app

Every custom app that uses `links` seeds one or more link types in `seed/link-types.json`:

- `workbench_parent`, `workbench_depends_on`, `workbench_blocks`.
- `tagged_with`, `analyzed_by`.

## How to use it

```json
// seed/link-types.json
[
  { "slug": "depends_on", "name": "Depends on", "icon": "ArrowRight", "color": "#888" }
]
```

```ts
import { resolveLinkTypeIds } from './_shared/resolve-ids'
const linkTypeIds = await resolveLinkTypeIds(['depends_on', 'blocks'])
```

## Gotchas / rules

- No admin UI exists for editing link types; seeding is the only supported workflow today.
- `slug` is resolved per app context; conflicting slugs across apps will collide because the resolver does not scope by `app_id`.

## Related docs

- [Types](types.md)
- [Runtime primitives](../runtime/index.md)
