---
title: Internal Primitives
primitive: internal
kind: internal
surfaced_in_admin_ui: false
rls_enabled: false
status: stable
layer: overview
audience: [operator]
tags: [internal]
related_primitives: [_spine-migrations, account-paths]
related_functions: []
description: "Reference index for Spine internal primitives: migrations and account hierarchy bookkeeping."
related_guides: [write-a-migration]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Internal primitives

Internal primitives are framework bookkeeping and derived tables that support Spine config and runtime primitives. They are not exposed in the admin UI and are managed by framework code, triggers, or CLI commands rather than user actions.

## Coverage

| Primitive | Purpose |
|---|---|
| [_spine-migrations](_spine-migrations.md) | Tracks which SQL migration files have already been applied. |
| [account-paths](account-paths.md) | Closure table for fast account hierarchy traversal. |

## Security notes

Both internal primitives have RLS disabled. They contain no tenant data and are accessed only through framework code. See the per-primitive pages for details.

## Related docs

- [Primitives reference index](../index.md)
- [Config primitives](../config/index.md)
- [Runtime primitives](../runtime/index.md)
