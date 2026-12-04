---
title: logs
description: Queries and creates operational and audit logs for observability dashboards.
function: logs
status: stable
layer: reference
audience: [operator]
tags: [functions, api, observability, admin-data]
related_primitives: [logs]
related_functions: [observability, admin-data]
related_guides: []
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# logs

## What it is

Query and create operational/audit logs. Used by the admin observability pages and by custom functions that need to emit structured events.

## Route it handles

`/api/logs`

## Key actions / endpoints

| Action | Method | Purpose |
|---|---|---|
| `account` | GET | Logs for the current account |
| `target` | GET | Logs for a specific target record |
| `person` | GET | Logs for a person |
| `stats` | GET | Log statistics |
| `search` | GET | Full-text search over logs |
| `cleanup` | POST | Purge old logs |
| (default) | POST | Create a new log |

## Request / response shape

```
GET /api/logs?action=account&limit=50
```

Create body:

```json
{
  "level": "info",
  "message": "Pipeline started",
  "source": "pipelines",
  "source_type": "pipeline",
  "source_id": "<uuid>",
  "context": { "pipeline_id": "<uuid>" }
}
```

## Example usage

```tsx
const res = await apiFetch('/api/logs?action=account&limit=20')
const { data } = await res.json()
```

## Gotchas

- Creating a log requires `level` and `message`.
- Logs are one of the raw entities handled by `/api/admin-data`, but this endpoint adds richer querying.
- Cleanup is usually restricted to system roles.

## Related docs

- [observability](./observability.md)
- [admin-data](./admin-data.md)
