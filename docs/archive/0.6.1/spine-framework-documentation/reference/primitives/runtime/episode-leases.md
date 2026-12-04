---
title: Episode Leases
primitive: episode-leases
kind: runtime
surfaced_in_admin_ui: false
rls_enabled: false
status: stable
layer: reference
audience: [developer, ai]
tags: [leases, concurrency, agents, single-flight]
related_primitives: [threads, ai-agents, document-leases]
related_functions: []
description: "Single-driver claims on agent episodes — one row per thread, fenced by lease token, bounded by expiry."
related_guides: []
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Episode Leases

## Purpose

The atomic claim that makes an agent episode single-driver. One row per `thread_id`: whoever holds the lease is the only writer for that episode — takeover writes are fenced by `lease_token`, and a crashed driver's lease expires instead of deadlocking.

## Problem it solves

An agent episode is long-running, side-effecting work: it appends messages, merges thread state, checkpoints research. Two concurrent drivers double-write and contradict each other mid-conversation — and read-then-write "is anyone running?" checks race under concurrency.

**Why it exists (5-whys):**

1. Long-running, side-effecting work must have exactly one driver — two concurrent agents on one thread double-write messages and merge conflicting state.
2. Read-then-write coordination races — the claim must be a single atomic statement (`INSERT ... ON CONFLICT` / conditional `UPDATE`).
3. `lease_token` fences writes — a stale holder's write fails the token check (a fence, not an error); `expires_at` means a crashed driver's lease lapses instead of deadlocking the episode.
4. The holder heartbeats — `agent-runner` refreshes `expires_at` per turn (`leaseToken` threaded through `mergeThreadData` and escalation paths), so liveness is proved by renewing the claim, not by a process being alive.
5. **Root:** exactly-once semantics can't come from coordination logic alone — the claim lives in the database itself, fenced by tokens and bounded by expiry, so supervisors recover by watching persisted state rather than trusting responses. *(confirmed 2026-11-13)*

Sibling primitive: [document leases](document-leases.md) — same pattern for ingest. See also Spine Way rule 11 in `concepts/spine-way.md` and the long-form article: [Why leases exist](../../../../articles/leases.md).

## What it stores / does

- `thread_id` (PK — one claim per episode), `account_id`, `driver_id`, `lease_token`, `expires_at`.
- Acquire via `acquire_episode_lease` RPC; heartbeats extend `expires_at`; release deletes the row.
- Defined in `.framework/migrations/064_episode_leases.sql`.

## How it works

- `agent-runner.ts` acquires the lease before driving an episode, stamps `leaseToken` into research state on every checkpoint, and passes it to lease-fenced writes (`mergeThreadData`, escalation).
- A second driver arriving while a lease is held defers; a *stale* driver's writes fail the token fence.

## Gotchas / rules

- Never replace the atomic claim with read-then-write — that is the race the table exists to prevent.
- A failed token check is a write fence, not an error — handle it as "someone else is driving."
- Supervisors should watch persisted state and bound retries, not trust HTTP responses.

## Related docs

- [Document Leases](document-leases.md)
- [Threads](threads.md)
