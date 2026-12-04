---
title: pipeline-executions
description: Records and queries pipeline execution runs and lifecycle transitions.
function: pipeline-executions
status: stable
layer: reference
audience: [operator]
tags: [functions, api, pipelines, observability]
related_primitives: [pipeline-executions]
related_functions: [pipelines, observability]
related_guides: [add-a-pipeline]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# pipeline-executions

## What it is

Records and queries pipeline runs. Lets the observability UI inspect which pipelines ran, their status, stage outputs, and lifecycle transitions.

## Route it handles

`/api/pipeline-executions`

## Key actions / endpoints

| Action | Method | Purpose |
|---|---|---|
| `list` | GET | List executions |
| `get` | GET | Execution by `id` |
| `create` | POST | Create a new execution record |
| `running` | GET | Currently running executions |
| `stats` | GET | Execution statistics |
| `cleanup` | POST | Delete stale executions |
| `start` | PATCH | Mark execution as started |
| `complete` | PATCH | Mark execution as completed |
| `cancel` | PATCH | Mark execution as cancelled |

## Request / response shape

```
GET /api/pipeline-executions?action=stats&pipeline_id=<uuid>
```

```json
{
  "data": {
    "total": 100,
    "succeeded": 92,
    "failed": 8
  }
}
```

## Example usage

```tsx
const res = await apiFetch('/api/pipeline-executions?action=list&limit=20')
const { data } = await res.json()
```

## Gotchas

- Lifecycle actions (`start`, `complete`, `cancel`) are PATCH requests with `action` in the query string.
- Executions are usually created and advanced by the pipeline runner or triggers, not by app code.

## Related docs

- [pipelines](./pipelines.md)
- [observability](./observability.md)
