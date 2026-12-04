---
title: Primitives Reference
status: stable
layer: overview
audience: [developer, ai]
tags: [documentation, reference, primitives, index]
related_primitives: []
related_functions: []
description: "Reference guide to Spine primitives: config, runtime, and internal tables."
related_guides: [create-an-app, create-a-type, write-a-migration]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Primitives reference

A **primitive** is a core abstraction in Spine: usually a database table, but sometimes a registry or closure table. They are divided into three categories:

| Category | Description |
|---|---|
| [Config primitives](./config/index.md) | Definitions that shape behavior: types, apps, roles, pipelines, triggers, timers, AI agents, embeddings, integrations, prompt configs, API keys, and not-surfaced registries like link types and actions. |
| [Runtime primitives](./runtime/index.md) | Data created and mutated by apps and users: accounts, people, items, threads, messages, links, attachments, watchers, logs, executions, tests, observability metrics. |
| [Internal primitives](./internal/index.md) | Framework bookkeeping and derived tables: migrations, account hierarchy paths. |

## Surface coverage

Some primitives have dedicated admin UI pages; others are only used by code. See the per-category index pages for tables that include:

- Admin UI surfaced status
- Row count (as of the last audit)
- RLS enabled/disabled status
- Where the primitive is referenced in code

## Security advisory

Six tables currently have RLS disabled:

- `_spine_migrations`
- `test_runs`
- `test_results`
- `account_paths`
- `observability`
- `test_cases`

Before enabling RLS, define policies. See [operations/security-audit-checklist.md](../operations/security-audit-checklist.md).

## Related

- [concepts/design-schema.md](../../concepts/design-schema.md) explains how config primitives like `types` work.
- [reference/functions/index.md](../functions/index.md) shows which function handlers read/write each primitive.
