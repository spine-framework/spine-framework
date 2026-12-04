---
title: observability
description: Returns operational metrics and cleanup actions for monitoring dashboards.
function: observability
status: stable
layer: reference
audience: [operator]
tags: [functions, api, observability, pipelines]
related_primitives: [observability, pipeline-executions]
related_functions: [logs, pipeline-executions]
related_guides: []
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# observability

## What it is

Returns operational metrics for dashboards: event volume, error rates, latency percentiles, pipeline stats, top actors, and AI support metrics. Also provides a cleanup action for old observability data.

## Route it handles

`/api/observability`

## Key actions / endpoints

| Action | Purpose |
|---|---|
| `event_volume` | Count events over time |
| `error_rate` | Error ratio |
| `latency_percentiles` | p50/p95/p99 latency |
| `pipeline_stats` | Pipeline success/failure stats |
| `top_actors` | Most active users/services |
| `ai_support_metrics` | AI-specific support metrics |
| `cleanup` | Remove old observability rows |

## Request / response shape

```
GET /api/observability?action=event_volume&since=2024-01-01T00:00:00Z
```

```json
{
  "data": [
    { "bucket": "2024-01-01T00:00:00Z", "count": 42 }
  ]
}
```

## Example usage

```tsx
const res = await apiFetch('/api/observability?action=ai_support_metrics')
const { data } = await res.json()
```

## Gotchas

- Most metrics are backed by the `observability` table and RPCs such as `get_error_rate` and `get_latency_percentiles`.
- `cleanup` requires system privileges.
- Query parameters vary by metric; check the handler for supported filters.

## Related docs

- [logs](./logs.md)
- [pipeline-executions](./pipeline-executions.md)
