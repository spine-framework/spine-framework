---
title: tests
description: Returns test-run results and suite-level statistics for the admin Testing page.
function: tests
status: stable
layer: reference
audience: [operator]
tags: [functions, api, testing, observability]
related_primitives: [test-runs, test-results, test-cases]
related_functions: [logs, observability]
related_guides: [test-your-code]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# tests

## What it is

Returns test-run results and suite-level statistics. Used by the admin Testing page to show the health of unit, integration, API, and UI test runs.

## Route it handles

`/api/tests`

## Key actions / endpoints

| Action | Method | Purpose |
|---|---|---|
| `list` | GET | List recent test runs |
| `get` | GET | A single run with its results |
| `stats` | GET | Statistics per suite for the last 30 days |

## Request / response shape

```
GET /api/tests?action=stats
GET /api/tests?action=get&id=<uuid>
GET /api/tests?suite=unit&limit=20
```

Stats response:

```json
[
  {
    "suite": "unit",
    "total_runs": 12,
    "last_status": "passed",
    "last_run_at": "2024-01-15T10:00:00Z"
  }
]
```

Get response:

```json
{
  "data": { "id": "...", "suite": "unit", "status": "passed", "results": [...] }
}
```

## Example usage

```tsx
const res = await apiFetch('/api/tests?action=stats')
const stats = await res.json()
```

## Gotchas

- Requires system context; normal members cannot query test runs.
- Stats cover the last 30 days only.
- Suite names are normalized to `unit`, `integration`, `api`, and `ui`.

## Related docs

- [logs](./logs.md)
- [observability](./observability.md)
