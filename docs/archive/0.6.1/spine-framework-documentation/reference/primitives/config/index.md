---
title: Config primitives
primitive: config
kind: config
surfaced_in_admin_ui: null
rls_enabled: null
status: stable
layer: overview
audience: [developer]
tags: [config, types, apps, roles, pipelines]
related_primitives: [actions, ai-agents, api-keys, apps, embeddings, integrations, link-types, pipelines, prompt-configs, roles, schedules, system-settings, test-cases, timers, triggers, types, webhook-handlers]
related_functions: []
description: "Reference index for Spine config primitives that define behavior, schemas, roles, and apps."
related_guides: [create-a-type, create-an-app, add-a-pipeline, add-a-scheduled-job, add-an-ai-agent, add-a-webhook-handler]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Config primitives

Config primitives define what the framework is allowed to do and how it behaves. They live in tables under the `public` schema and are mostly edited through `/spine-framework/admin/configs/*` and gated to `system_admin`.

## Quick reference

| Primitive | Admin UI surfaced | Rows (audit) | RLS enabled | Notes |
|---|---|---:|---|---|
| [Types](types.md) | yes | 65 | yes | schema registry |
| [Apps](apps.md) | yes | 7 | yes | app registry |
| [Roles](roles.md) | yes | 7 | yes | role/permission definitions |
| [Pipelines](pipelines.md) | yes | 5 | yes | workflow definitions |
| [Triggers](triggers.md) | yes | 3 | yes | event bindings |
| [Timers](timers.md) | yes | 0 | yes | scheduled jobs |
| [AI Agents](ai-agents.md) | yes | 9 | yes | agent configs |
| [Embeddings](embeddings.md) | yes | 9,860 | yes | embedding model/vector configs |
| [Integrations](integrations.md) | yes | 0 | yes | external service configs |
| [Prompt Configs](prompt-configs.md) | yes | 9 | yes | prompt templates |
| [API Keys](api-keys.md) | yes | 0 | yes | machine credentials |
| [Link Types](link-types.md) | no | 39 | yes | relationship-type registry |
| [System Settings](system-settings.md) | no | 1 | yes | framework toggles |
| [Actions](actions.md) | no | 0 | yes | executable action registry |
| [Schedules](schedules.md) | no | 0 | yes | cron schedules bound to actions |
| [Test Cases](test-cases.md) | no | 0 | no | eval test-case definitions |
| [Webhook Handlers](webhook-handlers.md) | no | 0 | yes | dynamic webhook registry |

Of the 17 config primitives, 11 are surfaced in the admin UI and 6 are not. Only `test_cases` currently has RLS disabled.

## Related docs

- [Runtime primitives](../runtime/index.md)
- [Internal primitives](../internal/index.md)
- [Design schema spec](../../design-schema/spec.md)
