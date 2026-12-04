---
title: Functions overview
description: Overview of Spine Netlify function handlers and their route-to-action mapping.
function: index
status: stable
layer: overview
audience: [developer]
tags: [functions, api, crud, runtime]
related_primitives: [items, accounts, people, pipelines, triggers]
related_functions: [admin-data, types, pipelines, triggers, auth]
related_guides: [create-a-function, add-a-webhook-handler]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Functions overview

Spine exposes its backend behavior through Netlify function handlers. Each handler maps to a route under `/api/*` (or directly under `/.netlify/functions/*`) and implements a small set of actions.

## Route-to-handler map

| Route | Handler | Key actions | Typical caller |
|---|---|---|---|
| `/api/admin-data` | `admin-data.ts` | `list`, `get`, `create`, `update`, `delete`, `stats` | All custom apps |
| `/api/types` | `types.ts` | `list`, `get`, `getBySlug`, `schema`, `create`, `update`, `remove` | Admin config UI |
| `/api/triggers` | `triggers.ts` | `list`, `get`, `create`, `update`, `delete`, `get_executions` | Admin config UI |
| `/api/pipelines` | `pipelines.ts` | `list`, `get`, `create`, `update`, `delete`, `toggle`, `by-trigger`, `executions` | Admin config UI |
| `/api/ai-agents` | `ai-agents.ts` | `list`, `get`, `create`, `update`, `delete`, `run` | Cortex / Portal / Workbench |
| `/api/embeddings` | `embeddings.ts` | `list`, `get`, `create`, `update`, `generate`, `approve`, `revoke`, `search-similar`, `search-semantic`, `batch-create`, `delete-document`, `cleanup`, `stats` | Cortex / Portal / Workbench |
| `/api/observability` | `observability.ts` | `event_volume`, `error_rate`, `latency_percentiles`, `pipeline_stats`, `top_actors`, `ai_support_metrics`, `cleanup` | Operations dashboards |
| `/api/item-progress` | `item-progress.ts` | `list`, `get`, `upsert`/`create`, `update`, `transition` | Course / progress apps |
| `/api/invites` | `invites.ts` | `check-first-user`, `check-domain`, `validate-token`, `complete-registration`, `create-invite`, `list-invites`, `revoke-invite`, `reinvite`, `block-invite`, `approve`, `deny` | Admin / provisioning flows |
| `/api/logs` | `logs.ts` | `account`, `target`, `person`, `stats`, `search`, `cleanup`, `create` | Admin observability |
| `/api/tests` | `tests.ts` | `list`, `get`, `stats` | Admin testing |
| `/api/pipeline-executions` | `pipeline-executions.ts` | `list`, `get`, `create`, `running`, `stats`, `cleanup`, `start`, `complete`, `cancel` | Admin observability |
| `/api/account-nodes` | `account-nodes.ts` | hierarchy read | Custom org-tree apps |
| `/api/auth` | `auth.ts` | `context`, `health` | Framework auth flows |
| `/.netlify/functions/ai-interactions` | `ai-interactions.ts` | `list`, `submit_feedback`, `create_interaction`, `update_interaction`, `create_cil_proposal` | Cortex |
| `/api/api-keys` | `api-keys.ts` | `list`, `get`, `create`, `validate`, `revoke`, `usage-logs` | Admin / machine auth |
| `/api/system-cron` | `system-cron.ts` | scheduled run | Netlify scheduler |
| `/api/integration-routes` | `integration-routes.ts` | receive external webhooks | External services |

## How to read these pages

Each function page documents what the handler does, the route it serves, the actions it supports, the request/response shape, an example call, and common gotchas.

Most handlers are reached through the app's `/api/*` proxy. A few (noted above) are called directly at the Netlify function path.

## Related docs

- [Primitives reference](../primitives/index.md)
- [Creating a function](../../developer-guide/create-a-function.md)
- [Webhook handlers](../../developer-guide/add-a-webhook-handler.md)
