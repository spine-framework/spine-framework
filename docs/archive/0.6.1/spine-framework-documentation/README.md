---
title: Spine Framework Documentation
status: stable
layer: overview
audience: [developer, operator, ai]
description: "Entry point and navigation map for the Spine framework documentation tree."
tags: [documentation, overview, index]
related_primitives: []
related_functions: []
related_guides: [quickstart, create-an-app]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Spine Framework Documentation

This is the human-facing documentation tree for the Spine framework. It is organized for both reading and AI retrieval.

## How to use this documentation

- **New to Spine?** Start with [start-here.md](./start-here.md) and [quickstart.md](./quickstart.md).
- **Want to understand the data model?** Read the [primitives reference](./reference/primitives/index.md).
- **Want to build a custom app?** Follow the [developer guides](./developer-guide/index.md) and [task guides](./task-guides/index.md).
- **Debugging a problem?** Check [operations/troubleshooting.md](./operations/troubleshooting.md).

## Structure

| Section | Purpose |
|---|---|
| [concepts/](./concepts/index.md) | Foundational ideas: architecture, auth, tenancy, design schemas, app lifecycle |
| [reference/primitives/](./reference/primitives/index.md) | Database primitives: config, runtime, and internal tables |
| [reference/functions/](./reference/functions/index.md) | Netlify function handlers and API surface |
| [reference/cli/](./reference/cli/index.md) | CLI commands |
| [developer-guide/](./developer-guide/index.md) | Step-by-step how-to guides |
| [design-schema/](./design-schema/index.md) | Schema specification and examples |
| [operations/](./operations/index.md) | Env vars, deployment, migrations, troubleshooting, security |
| [task-guides/](./task-guides/index.md) | End-to-end recipes for common outcomes |

## For AI / RAG consumers

Every page includes YAML frontmatter with `title`, `status`, and related primitives/functions/guides. A machine-readable manifest is in [manifest.json](./manifest.json).
