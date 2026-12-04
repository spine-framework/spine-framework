---
title: Start Here
status: stable
layer: overview
audience: [developer, operator, ai]
description: "Decision-tree orientation page that routes readers to the right concept, reference, or guide for their task."
tags: [documentation, overview, guide, orientation]
related_primitives: []
related_functions: []
related_guides: [create-an-app, quickstart]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Start here

This documentation is designed so that both humans and AI assistants can quickly find the right information for a given task. Pick the path that matches what you are trying to do.

## I am new to Spine

1. Read [concepts/spine-way.md](./concepts/spine-way.md) for the ten fundamentals every extension must satisfy.
2. Read [concepts/architecture-overview.md](./concepts/architecture-overview.md) for the big picture.
3. Read [concepts/core-vs-custom-boundary.md](./concepts/core-vs-custom-boundary.md) to learn what you can and cannot change.
4. Follow [quickstart.md](./quickstart.md) to install and run your first app.

## I want to understand the data model

- [reference/primitives/index.md](./reference/primitives/index.md) lists every primitive.
- [reference/primitives/config/index.md](./reference/primitives/config/index.md) explains configuration primitives.
- [reference/primitives/runtime/index.md](./reference/primitives/runtime/index.md) explains runtime primitives.
- [concepts/design-schema.md](./concepts/design-schema.md) explains how types are defined.

## I want to build a custom app

- [developer-guide/create-an-app.md](./developer-guide/create-an-app.md)
- [developer-guide/create-a-type.md](./developer-guide/create-a-type.md)
- [developer-guide/create-a-function.md](./developer-guide/create-a-function.md)
- [task-guides/add-a-crud-type.md](./task-guides/add-a-crud-type.md)

## I want to add automation

- [reference/primitives/config/pipelines.md](./reference/primitives/config/pipelines.md) for workflows.
- [reference/primitives/config/triggers.md](./reference/primitives/config/triggers.md) for event-driven actions.
- [reference/primitives/config/timers.md](./reference/primitives/config/timers.md) for scheduled jobs.
- [task-guides/add-a-pipeline.md](./task-guides/add-a-pipeline.md)
- [task-guides/add-a-scheduled-job.md](./task-guides/add-a-scheduled-job.md)

## I want to add AI features

- [reference/primitives/config/ai-agents.md](./reference/primitives/config/ai-agents.md)
- [reference/primitives/config/embeddings.md](./reference/primitives/config/embeddings.md)
- [reference/functions/ai-agents.md](./reference/functions/ai-agents.md)
- [task-guides/add-an-ai-agent.md](./task-guides/add-an-ai-agent.md)

## I am debugging an issue

- [operations/troubleshooting.md](./operations/troubleshooting.md) for symptom/cause/fix tables.
- [operations/security-audit-checklist.md](./operations/security-audit-checklist.md) for RLS and permissions checks.
- [operations/environment-variables.md](./operations/environment-variables.md) for required env vars.

## I am operating / deploying Spine

- [operations/deployment.md](./operations/deployment.md)
- [operations/migrations.md](./operations/migrations.md)
- [reference/cli/index.md](./reference/cli/index.md)

## Core principles to remember

1. **Core provides mechanism; custom provides data.** Do not modify `.framework/`. Put your code in `custom/`.
2. **Use `/api/admin-data` for runtime CRUD.** Do not write custom wrappers for creating/listing/updating/deleting records.
3. **Define behavior in `design_schema`.** Types, fields, views, and permissions live in the database.
4. **RLS enforces security.** Every table should have RLS enabled with appropriate policies.
5. **Run migrations in alphanumeric order.** Use 3-digit prefixes and make every migration idempotent.

## Documentation conventions

- Every page has YAML frontmatter describing what it covers.
- Reference pages follow a consistent structure: Purpose, Problem, What it does, How it works, When to use, How to use, Gotchas.
- Guides are task-oriented and include copy-pasteable examples.
