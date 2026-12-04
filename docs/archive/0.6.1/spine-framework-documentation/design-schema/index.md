---
title: Design Schema
description: "Overview of the Spine design_schema: the JSONB contract that defines a type's fields, views, permissions, and automation bindings."
example_type: design-schema
status: stable
layer: overview
audience: [developer]
tags: [design-schema, types, examples, custom-apps]
related_primitives: [types]
related_functions: []
related_guides: [create-a-type]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Design Schema

A Spine `design_schema` is the JSONB contract stored on a `public.types` row. It defines a type's fields, views, record-level permissions, and future automation bindings.

Every runtime record is stamped with its type's `design_schema` at creation. This means the schema must stay valid and complete, even for custom apps that render their own UI.

## What is covered here

- [Spec summary](./spec.md) — a concise overview of the top-level shape, with a pointer to the full specification.
- [Examples](./examples/index.md) — copy-pasteable schemas for common situations.

## When to use these examples

Use them as starting points for `seed/types.json` in a custom app, or when editing a type through the Spine Configs admin UI. Each example is self-contained and can be pasted directly into the `design_schema` editor after updating slugs and role names to match your app.

## Source of truth

The full specification lives in [`design-schema-spec.md`](./spec.md). If a field or value in these examples conflicts with the spec, the spec wins.
