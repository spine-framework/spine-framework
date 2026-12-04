---
title: Messages
primitive: messages
kind: runtime
surfaced_in_admin_ui: true
rls_enabled: true
status: stable
layer: reference
audience: [developer]
tags: [runtime, messages, threads, crud]
related_primitives: [threads, items]
related_functions: [admin-data]
description: "Individual conversation units inside a thread with sender and visibility metadata."
related_guides: [create-a-type, add-a-crud-type]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Messages

## Purpose

Individual units of conversation inside a thread.

## Problem it solves

You need ordered, typed messages with metadata (direction, visibility, sender) attached to threads.

**Why it exists (5-whys):**

1. A thread is a context; messages are its ordered content — different cardinality, lifecycle, and permissions (a message can be internal-only inside a public thread).
2. `sequence` + `UNIQUE(thread_id, sequence)` gives deterministic ordering that survives clock skew and concurrent writers — sequence is a contract, timestamps are a hint.
3. `direction` + `visibility` + `person_id` per row captures flow direction (inbound/outbound), audience, and authorship for audit and attribution — per message, not per thread.
4. `type_id` on messages lets apps declare *kinds* of message (note vs email vs system event) with their own schema — types-as-data at message granularity.
5. **Root:** conversation content needs structure the container can't provide — ordering, direction, audience, authorship per entry — so messages are their own typed, sequenced primitive rather than text blobs on the thread. *(confirmed 2026-11-13)*

See the long-form article: [Why messages exists](../../../../articles/messages.md).

## What it stores / does

- Stores `thread_id`, `type_id`, `content`, `direction`, `visibility`, `sequence`, and sender metadata.
- Fires triggers on create/update, just like items.

## How it works

**Backend:** `.framework/functions/admin-data.ts` serves the `messages` entity for generic CRUD.

**Frontend:** Rendered inline in thread components (e.g. a ticket conversation view or comment feed).

## When to use it in a custom app

Use messages for any threaded conversation: support replies, community comments, internal notes, or AI assistant exchanges.

## How to use it

```tsx
await apiFetch('/api/admin-data?entity=messages', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({
    entity: 'messages',
    type_slug: 'support_reply',
    thread_id: threadId,
    content: 'Thanks for reaching out.',
    direction: 'outbound',
    visibility: 'public'
  })
})
```

## Gotchas / rules

- `sequence` is typically calculated client-side by counting existing messages. This is race-prone under high concurrency; consider backend-side sequencing for critical flows.
- `direction` (`inbound`/`outbound`) and `visibility` (`public`/`internal`) are conventions, not enforced enum types — validate them in your type's `design_schema`.

## Related docs

- [Runtime primitives index](index.md)
- [Threads](threads.md)
- [Items](items.md)
