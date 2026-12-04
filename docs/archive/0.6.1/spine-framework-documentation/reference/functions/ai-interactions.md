---
title: ai-interactions
description: Captures AI interaction feedback and CIL learning proposals for agent evaluation.
function: ai-interactions
status: stable
layer: reference
audience: [developer]
tags: [functions, api, ai-agents, observability]
related_primitives: [ai-agents]
related_functions: [ai-agents, embeddings]
related_guides: []
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# ai-interactions

## What it is

Captures AI interactions and feedback, such as thumbs-up/down ratings and CIL learning proposals. Used by Cortex and other apps to build an evaluation dataset from agent runs.

## Route it handles

`/.netlify/functions/ai-interactions`

This handler is called at the direct Netlify function path, not through `/api/*`.

## Key actions / endpoints

| Action | Method | Purpose |
|---|---|---|
| `list` | GET | List interactions |
| `submit_feedback` | POST | Submit user feedback |
| `create_interaction` | POST | Create a new interaction |
| `update_interaction` | PATCH/POST | Update an interaction |
| `create_cil_proposal` | POST | Propose a CIL learning entry |

## Request / response shape

```
GET /.netlify/functions/ai-interactions?action=list
```

```
POST /.netlify/functions/ai-interactions?action=submit_feedback
```

```json
{
  "interaction_id": "<uuid>",
  "rating": 1,
  "comment": "Helpful response"
}
```

## Example usage

```tsx
const res = await apiFetch('/.netlify/functions/ai-interactions?action=submit_feedback', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({ interaction_id, rating: 1 })
})
```

## Gotchas

- Use the direct `/.netlify/functions/ai-interactions` path, not `/api/ai-interactions`.
- Requires an authenticated session.
- Actions are dispatched from the `action` query parameter.

## Related docs

- [ai-agents](./ai-agents.md)
- [embeddings](./embeddings.md)
