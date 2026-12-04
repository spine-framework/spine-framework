---
title: Document Leases
primitive: document-leases
kind: runtime
surfaced_in_admin_ui: false
rls_enabled: false
status: stable
layer: reference
audience: [developer, ai]
tags: [leases, concurrency, kb, ingest, single-flight]
related_primitives: [embeddings, episode-leases]
related_functions: []
description: "Content-hash leases on document ingest — one row per document fences concurrent workers and dedups unchanged content."
related_guides: []
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Document Leases

## Purpose

The atomic claim that makes KB ingest single-driver *and* idempotent. One row per `document_id`, keyed by `content_hash`: the same lease row answers "already processing" and "already processed, unchanged" — so re-ingest is a no-op and concurrent workers fence each other.

## Problem it solves

Ingesting a document means chunking, embedding, and writing — expensive, side-effecting work that must not run twice at once and shouldn't run at all when nothing changed.

**Why it exists (5-whys):**

1. Ingest is long-running side-effecting work — two concurrent workers on one document double-embed and double-write.
2. The claim must be atomic — read-then-write "is it ingesting?" races; `INSERT ... ON CONFLICT` on `document_id` is one statement.
3. `content_hash` (sha256 over the document) makes the lease double as dedup — same content means no work to do, so "in progress" and "unchanged" share one atomic row (`kb.ts` ~line 432).
4. `lease_id` + `expires_at` fence and bound: a crashed worker's lease lapses; a stale holder's write fails its token.
5. **Root:** exactly-once and skip-if-unchanged are the same atomic claim — the lease persists it in the database, fenced by token and bounded by expiry. *(confirmed 2026-11-13)*

Sibling primitive: [episode leases](episode-leases.md) — same pattern for agent episodes. See the long-form article: [Why leases exist](../../../../articles/leases.md).

## What it stores / does

- `document_id` (PK), `account_id`, `content_hash`, `lease_id`, `status` (`processing`…), `expires_at`.
- `kbIngest` acquires it before embedding; `kbRevoke` clears it so revoked documents can be re-ingested.
- Defined in `.framework/migrations/054_kb_ingest_lease.sql`.

## How it works

- `kb.ts` `kbIngest`: computes the hash → claims the lease (skip if unchanged, defer if in progress) → embeds → clears.
- The `status` column gives supervisors observable progress without trusting the HTTP response.

## Gotchas / rules

- The lease is keyed on *content*, not just identity — a changed document is new work even for the same `document_id`.
- Don't read `status` as completion authority for other operations; it's the ingest pipeline's state.

## Related docs

- [Episode Leases](episode-leases.md)
- [Embeddings](../config/embeddings.md)
