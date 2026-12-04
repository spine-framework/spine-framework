---
title: Design Schema Examples
description: "Index of copy-pasteable design_schema examples for common permission, field, and view patterns."
example_type: design-schema
status: stable
layer: overview
audience: [developer]
tags: [design-schema, examples, types, permissions]
related_primitives: [types]
related_functions: []
related_guides: [create-a-type]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Design Schema Examples

Each page in this section contains a complete, copy-pasteable `design_schema` example and a short explanation.

## Available examples

- [Simple item](./simple-item.md) — a minimal generic type with one system field and one custom field.
- [Status select](./status-select.md) — a task-like type with status options, list filters, and stats cards.
- [Multi-role permissions](./multi-role-permissions.md) — a record-level permission model for admin, member, and guest roles.
- [Field-level permissions](./field-level-permissions.md) — using field overrides to hide or lock specific fields per role.

Use these as starting points for `seed/types.json` or for editing types in the Configs admin UI.
