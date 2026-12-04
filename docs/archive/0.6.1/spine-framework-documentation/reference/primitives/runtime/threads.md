---
title: Threads
primitive: threads
kind: runtime
surfaced_in_admin_ui: true
rls_enabled: true
status: stable
layer: reference
audience: [developer]
tags: [runtime, threads, messages, items]
related_primitives: [items, messages]
related_functions: [admin-data]
description: "Conversation containers that group related messages around a target record."
related_guides: [create-a-type, add-a-crud-type]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Threads

## Purpose

Conversation containers. Threads group related messages around a target record.

## Problem it solves

You need a consistent way to add comments, chat history, or audit trails to any record without adding comment fields to every type.

**Why it exists (5-whys):**

1. A comment field per type means per-type plumbing for a capability every record can need.
2. Polymorphic `target_type`/`target_id` attaches a thread to any record — item, account, another app's record — without schema changes per attachable thing.
3. A thread is a container separate from its messages: it has its own lifecycle (open/closed, visibility, participants) independent of the content inside.
4. `UNIQUE(target_type, target_id, visibility)` enforces one conversation context per thing per audience — internal and public threads on the same record are separate contexts, not filtered views of one pile.
5. **Root:** conversation is a capability, not a property of one entity — the platform provides it once, polymorphically, so every type gets threads without shipping a comments feature. *(confirmed 2026-11-13)*

See the long-form article: [Why threads exists](../../../../articles/threads.md).

## What it stores / does

- Stores `type_id`, `target_type`, `target_id`, `title`, `status`, and metadata.
- Typically targeted at `items`, but can target any entity.

## How it works

**Backend:** `.framework/functions/admin-data.ts` serves the `threads` entity for generic CRUD.

**Frontend:** Custom apps render threads inline (e.g. a ticket's conversation panel). Admin Runtime → Threads is available for debugging.

## When to use it in a custom app

Use threads for:

- Support ticket conversations.
- Community post replies.
- Engineering work-item comments.

## How to use it

Find-or-create pattern:
```tsx
const threadRes = await apiFetch('/api/admin-data?entity=threads', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({
    entity: 'threads',
    type_slug: 'support_thread',
    target_type: 'items',
    target_id: ticketId,
    title: 'Ticket discussion'
  })
})
const thread = (await threadRes.json()).data
```

## Gotchas / rules

- Threads are created through `admin-data` just like items — no special endpoint.
- You usually fetch messages for a thread with `entity=messages&thread_id=<id>`.
- Some apps store a `thread_purpose` field inside the thread `data` to filter threads by role or context.

## Related docs

- [Runtime primitives index](index.md)
- [Items](items.md)
- [Messages](messages.md)
