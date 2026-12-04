---
title: Watchers
primitive: watchers
kind: runtime
surfaced_in_admin_ui: true
rls_enabled: true
status: stable
layer: reference
audience: [developer]
tags: [runtime, watchers, items, people]
related_primitives: [items, people]
related_functions: [admin-data]
description: "Subscriptions to records for notifications and activity feeds."
related_guides: [add-a-crud-type]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Watchers

## Purpose

Subscriptions to records for notifications and activity feeds.

## Problem it solves

You need to know who cares about a record change without embedding a watchers list in every type.

**Why it exists (5-whys):**

1. "Someone cares about changes to this record" is universal — per-type subscriber lists are per-type plumbing and can't drive generic notification logic.
2. Polymorphic `target_type`/`target_id` lets any record be watched — same reason threads and links are polymorphic.
3. `watch_type` + `notification_level` capture that watching isn't binary — all changes vs status only vs mentions; the preference must live on the subscription or notification routing can't be generic.
4. `UNIQUE(target_type, target_id, person_id)` means one subscription per person per thing — duplicate watchers mean duplicate notifications.
5. **Root:** notification routing needs a single place to answer "who cares about this?" — `watchers` makes interest queryable data so any record type is subscribable and any notifier (including pipelines, which resolve `watchers` as recipients, and agents, which can add them) can find its audience. *(confirmed 2026-11-13)*

See the long-form article: [Why watchers exists](../../../../articles/watchers.md).

## What it stores / does

- Stores `target_type`, `target_id`, `person_id`, and notification preferences.

## How it works

**Backend:** `.framework/functions/admin-data.ts` serves the `watchers` entity for generic CRUD.

**Frontend:** Usually rendered as a "watch/unwatch" toggle in custom detail pages.

## When to use it in a custom app

Use watchers for:

- Ticket followers.
- Deal followers.
- Work item subscribers who want change notifications.

## How to use it

```tsx
await apiFetch('/api/admin-data?entity=watchers', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({
    entity: 'watchers',
    target_type: 'items',
    target_id: ticketId,
    person_id: user.id
  })
})
```

## Gotchas / rules

- Watchers are a generic subscription table; actual notification delivery must be implemented by your own triggers/pipelines — adding a watcher row does not send anything by itself.
- Adoption varies by app: some domains use watchers on tickets heavily; others do not use them at all. Check whether your app actually reads this table before building on it.

## Related docs

- [Runtime primitives index](index.md)
- [Items](items.md)
- [People](people.md)
