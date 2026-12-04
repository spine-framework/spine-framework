---
title: embeddings
description: Manages embedding models and runs semantic or similarity search over stored vectors.
function: embeddings
status: stable
layer: reference
audience: [developer]
tags: [functions, api, embeddings, ai-agents]
related_primitives: [embeddings]
related_functions: [ai-agents, ai-interactions]
related_guides: []
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# embeddings

## What it is

Manages vector embedding models, generates embeddings, and runs semantic/similarity search over stored vectors using Postgres `pgvector`.

## Route it handles

`/api/embeddings`

## Key actions / endpoints

| Action | Method | Purpose |
|---|---|---|
| `list` | GET | List embedding configs |
| `get` | GET | Config by `id` |
| `create` | POST | New embedding config |
| `update` | PATCH | Update config |
| `generate` | POST | Generate a new embedding |
| `approve` | POST | Approve an embedding |
| `revoke` | POST | Revoke an embedding |
| `search-similar` | POST | Similarity search |
| `search-semantic` | POST | Semantic search |
| `batch-create` | POST | Create many embeddings |
| `delete-document` | POST | Delete all embeddings for a document |
| `cleanup` | POST | Cleanup stale embeddings |
| `stats` | GET | Embedding usage stats |

## Request / response shape

Generate/search body:

```json
{
  "text": "How do I reset my password?",
  "model": "text-embedding-3-small",
  "limit": 10
}
```

Response contains matched records with similarity scores.

## Example usage

```tsx
const res = await apiFetch('/api/embeddings?action=search-semantic', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({ text: 'password reset', limit: 5 })
})
const { data } = await res.json()
```

## Gotchas

- Requires `OPENAI_API_KEY` or another configured LLM provider key.
- Uses `pgvector` extension and the `match_embeddings` RPC.
- Generate/approve/revoke are usually called from triggers or pipelines, not directly from the UI.

## Related docs

- [ai-agents](./ai-agents.md)
- [ai-interactions](./ai-interactions.md)
