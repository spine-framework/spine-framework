---
title: Embeddings
primitive: embeddings
kind: config
surfaced_in_admin_ui: true
rls_enabled: true
status: stable
layer: reference
audience: [developer]
tags: [embeddings, ai-agents, prompt-configs]
related_primitives: [ai-agents, prompt-configs]
related_functions: [embeddings]
description: "Vector embedding models and generated vectors for semantic search over dynamic content."
related_guides: []
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

## Purpose

Vector embedding models and their generated vectors. Spine stores embeddings in Postgres with `pgvector` and supports auto-generation on publish.

## Problem it solves

Semantic search over dynamic content (KB articles, support tickets) without an external vector store.

**Why it exists (5-whys):**

1. Retrieval must scope to `account_id` and join to governed records — an external vector store re-implements tenant isolation and can't RLS.
2. `approved_at`/`revoked_at` soft states beat deletion: embedding lifecycle is content lifecycle — unpublish an article and its embeddings stop matching *without* erasing the history of what was indexed.
3. `content_hash` is the dedup key — re-ingesting unchanged content shouldn't re-embed (`kbIngest` skips unchanged documents).
4. `document_id` + `chunk_index` store content as chunks — retrieval returns the relevant fragment with provenance back to the source record.
5. **Root:** retrieval is a platform capability like files or notifications — `embeddings` is the governed vector index where searchable content lives account-scoped, lifecycle-managed, and provider-swappable. *(confirmed 2026-11-13)*

See the long-form article: [Why embeddings exists](../../../../articles/embeddings.md).

## What it stores / does

- Embedding model configuration and metadata in `public.embeddings`.
- Actual vectors in a separate embeddings table indexed by `pgvector`.
- Supports `generate`, `search`, `approve`, and `revoke` actions.

## How it works

- **Backend:** `.framework/functions/embeddings.ts` calls an LLM API to generate vectors and uses `pgvector`/`match_embeddings` RPC for similarity search.
- **Frontend:** `EmbeddingsPage.tsx` and `EmbeddingDetailPage.tsx`.

## When to use it in a custom app

Use embeddings for semantic search inside your app:

- KB article search.
- CIL codebase search.
- Self-service search.

## How to use it

```tsx
const res = await apiFetch('/api/embeddings?action=search', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({ query: 'how do I reset my password?', limit: 10 })
})
```

## Gotchas / rules

- Requires `OPENAI_API_KEY` or `LLM_API_KEY`.
- Custom apps often implement their own embedding functions for domain-specific chunking and filtering.
- The generic `embeddings.ts` endpoint is functional, but most apps wrap it.

## Related docs

- [AI Agents](ai-agents.md)
- [Prompt Configs](prompt-configs.md)
