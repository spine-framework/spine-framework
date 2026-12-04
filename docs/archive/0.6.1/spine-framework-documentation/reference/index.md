---
title: Reference
status: stable
layer: overview
audience: [developer, ai]
description: "Overview of look-up documentation for primitives, functions, CLI commands, and API contracts."
tags: [documentation, reference, index]
related_primitives: []
related_functions: []
related_guides: []
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Reference

The reference section contains detailed, look-up-oriented documentation.

## Sections

| Section | What's inside |
|---|---|
| [primitives/](./primitives/index.md) | Every database table/primitive Spine uses: config, runtime, and internal |
| [functions/](./functions/index.md) | Netlify function handlers and the API surface they expose |
| [cli/](./cli/index.md) | CLI commands for installing apps, running migrations, etc. |
| [api/](./api/index.md) | HTTP endpoint contracts (query params, actions, examples) |

## When to use reference docs

- You know what you are looking for and need the contract.
- You are debugging why a primitive/function behaves a certain way.
- You are writing a custom app and need to know which hook, endpoint, or table to use.

For step-by-step instructions, use the [developer-guide/](../developer-guide/index.md) or [task-guides/](../task-guides/index.md).
