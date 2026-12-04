---
title: API Reference
description: Overview of Spine's API surface: handlers, routes, calling conventions, and gotchas.
function: index
status: stable
layer: overview
audience: [developer]
tags: [functions, api, admin-data, crud, auth]
related_primitives: [items, accounts, people]
related_functions: [admin-data, types, auth, pipelines]
related_guides: [create-a-function, add-a-webhook-handler, add-a-crud-type]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# API Reference

Spine exposes Netlify function handlers under `/api/*` and, in a few cases, directly at `/.netlify/functions/*`. Custom apps should normally call `/api/admin-data` for runtime record CRUD and use dedicated endpoints only when managing config or invoking specialized services.

## Handler index

| Handler | Route | Key actions | Typical caller |
|---|---|---|---|
| `admin-data.ts` | `/api/admin-data` | `list`, `get`, `create`, `update`, `delete`, `stats` | All custom apps |
| `types.ts` | `/api/types` | `list`, `get`, `getBySlug`, `getSchema` | Workbench, admin UI |
| `triggers.ts` | `/api/triggers` | `create`, `update`, `delete`, `get`, `list`, `get_executions` | Admin UI |
| `pipelines.ts` | `/api/pipelines` | `list`, `get`, `create`, `update`, `delete`, `run` | Admin UI |
| `ai-agents.ts` | `/api/ai-agents` | `list`, `get`, `create`, `update`, `delete`, `run` | Cortex, Portal, Workbench |
| `embeddings.ts` | `/api/embeddings` | `search`, `generate`, `approve`, `revoke` | Portal, Cortex, Workbench |
| `observability.ts` | `/api/observability` | `event_volume`, `error_rate`, `latency_percentiles`, `pipeline_stats`, `top_actors`, `ai_support_metrics`, `cleanup` | Cortex |
| `item-progress.ts` | `/api/item-progress` | `list`, `get`, `transition`, `create`, `update` | Portal |
| `invites.ts` | `/api/invites` | `create`, `validate`, `accept`, `list`, `resend`, `cancel` | Admin provisioning |
| `logs.ts` | `/api/logs` | `listAccount`, `create` | Admin observability |
| `tests.ts` | `/api/tests` | `list`, `get`, `stats` | Admin testing |
| `pipeline-executions.ts` | `/api/pipeline-executions` | `list`, `get` | Admin observability |
| `eval-harness.ts` | `/api/eval-harness` | `create_test_case`, `list_test_cases`, `run_eval`, `get_results`, `get_coverage` | Cortex, Workbench |
| `account-nodes.ts` | `/api/account-nodes` | hierarchy queries | Custom org-tree apps |
| `auth.ts` | `/api/auth` | `login`, `logout`, `refresh`, `me`, `switch-account` | Framework auth flows |
| `system.ts` | `/api/system` | `health`, `manifest`, `function-discovery` | CLI, monitoring |
| `system-cron.ts` | `/api/system-cron` | scheduled run | Netlify scheduler only |

## Calling conventions

- Use `apiFetch` from `@core/hooks/useApi` in the browser. It attaches the auth token and account header automatically.
- Server-to-server callers should send a valid Supabase JWT or a machine API key in the `Authorization` / cookie headers.
- Some core functions are reached through `/api/*` proxies; `ai-interactions` and `system-cron` are reached directly at `/.netlify/functions/*`.

## Routing rules of thumb

1. **Runtime records** (`items`, `threads`, `messages`, `links`, etc.) go through `/api/admin-data`.
2. **Config primitives** (`types`, `apps`, `roles`, `pipelines`, `triggers`, etc.) use their dedicated `/api/<entity>` endpoints.
3. **Background tasks** (`pipelines`, `ai-agents`, `embeddings`) are usually invoked through their own handlers or triggers, not through `admin-data`.

## Gotchas

- `system-cron.ts` is invoked by the scheduler; do not call it from app code.
- Direct DB access from custom functions bypasses type stamping, validation, triggers, and audit logging. Route runtime record CRUD through `/api/admin-data` instead.
- Endpoints that proxy to Netlify functions share the same request context, so headers such as the account scope must be set consistently.
