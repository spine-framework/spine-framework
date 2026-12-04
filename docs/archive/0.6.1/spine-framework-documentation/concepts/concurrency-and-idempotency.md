---
title: Concurrency & Idempotency
concept: concurrency-and-idempotency
status: stable
layer: concept
description: "How Spine coordinates single-flight work across serverless invocations and clients: atomic DB leases, token fencing, durable state, and supervising by watching persisted records instead of trusting HTTP responses."
audience: [ai, developer]
tags: [concurrency, idempotency, leases, single-flight, episodes, serverless, retries]
related_primitives: [threads, messages, triggers, pipeline_executions]
related_functions: [ai-agents, admin-data, acquire_episode_lease, release_episode_lease, merge_thread_data, acquire_document_lease, release_document_lease]
related_guides: [write-a-migration, add-an-ai-agent, test-your-code]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Concurrency & Idempotency

Spine runs on serverless functions: an invocation can die at response flush, a client can mount twice, a fetch can time out while the work continues. Every long-running or side-effecting workflow must therefore answer two questions correctly:

1. **Who is allowed to drive this work right now?** — decided atomically by a database lease, never by reading state and deciding in memory.
2. **What happens when the same effect is attempted twice?** — nothing visible, because writes are idempotent or fenced.

This page is the "Spine way" for that class of problem. It generalizes the fix for a real incident — the guided-demo duplication, where two concurrent drivers produced two questions, two plans, two escalations, two answers, and a runaway supervision loop.

## The primitives

### `episode_leases` — single-flight for agent episodes

Migration `064_episode_leases.sql` provides the coordination primitive every agent entry path shares:

- `acquire_episode_lease(thread_id, account_id, driver_id, ttl_seconds, steal_detached, stale_seconds)` — atomic claim via `INSERT ... ON CONFLICT DO NOTHING` plus a `FOR UPDATE` conflict path. Returns `claimed` + a `lease_token`, or `held` + the live holder's `driver_id`. The same driver re-acquiring renews; an expired lease is taken over with a fresh token; and when `steal_detached` is set, a `detached:`-prefixed holder yields **only if its heartbeat is stale** (migration `067_episode_lease_stale_steal.sql` — the holder's `updated_at`, renewed by `heartbeat_episode_lease`, must exceed `stale_seconds`, default 30).
- `heartbeat_episode_lease(thread_id, lease_token, ttl_seconds)` — token-gated TTL extension. Returning `false` is the **write fence**: a displaced driver must stop persisting immediately.
- `release_episode_lease(thread_id, lease_token)` — token-gated release on terminal state. A `false` return is warn-only (the takeover owner controls the lease).
- `merge_thread_data(thread_id, patch, lease_token)` (migration `066_episode_steal_thread_merge.sql`) — atomic `jsonb` shallow-merge into `threads.data` with an optional lease-token fence. This is the only way `research_state` / `owner` checkpoints are written: a whole-blob read-modify-write can resurrect stale keys over a concurrent writer's terminal checkpoint.

Table and RPCs are **service-role only** — same convention as `document_leases` (migration 054), which applies the identical pattern to kb ingest.

### Detached drivers yield to request drivers

Serverless platforms CPU-throttle detached work after the response flush — a spawned `void runAgent` can sit in a dead window for tens of seconds before its first persisted write. Detached drivers therefore exist only as a **liveness fallback** (the client died; something must still drive), never as an owner that blocks a live request:

- `kickAgentEpisode` claims with a `detached:`-prefixed `driver_id` and writes the intake narration **synchronously in the request**, so the UI has progress even while the background driver is throttled.
- Request-bound callers (`mode: 'episode' | 'step' | 'complete'`) claim with `steal_detached: true`. The steal is **stale-gated** (`EPISODE_DETACHED_STALE_SECONDS = 30s`): a detached holder whose heartbeat is fresh is refused `held` exactly like a request driver — the caller watches, it does not displace healthy mid-turn work. Steal is a recovery path for *stalled* background work, not a preemptive takeover; an unconditional steal guaranteed a mid-turn displacement on every guided run and left `research_state` mid-flight — the residual duplicate-narration class.
- `mode: 'episode'` runs the first turns **inline** under a wall-clock budget (`EPISODE_INLINE_BUDGET_MS`), returning partial progress instead of a fire-and-forget `running` — the client continues via its step loop under the same token, so every unit of work executes at full request CPU.
- Live non-detached holders are never preempted — only TTL expiry displaces them.
- The detached holder heartbeats per turn boundary **and after `buildContext`** (which can take tens of seconds), so a healthy long-build driver stays unstealable through inference.

### How the runner uses it

Every entry path goes through one claim:

- Ticket-creation kicks (`custom_*-triage` `handleNewTicket`) → `kickAgentEpisode` → `claimAgentEpisode` with `driverPrefix: 'detached:'`.
- `POST /api/ai-agents?action=run {mode: 'episode'}` → `claimAgentEpisode` with `stealDetached: true`, then an inline deadline-bounded run.
- `POST ... {mode: 'step' | 'complete'}` → `acquire_episode_lease` directly with `steal_detached`; `held` returns `{status: 'running'}`.

The holder then:

- **Heartbeats once per turn** inside `runAgentStep` and once at `runAgent` start (so a throttled prelude cannot outlive the TTL). A false heartbeat throws `EpisodeLeaseLost` — a quiet abort, not an inference failure, because the takeover owner produces the terminal message.
- **Keeps the lease across HTTP requests** on nonterminal returns (step mode and deadline-bounded inline runs) so the same driver's next call renews it.
- **Releases on terminal state** (`complete`, `awaiting_input`, `failed`) and on error — after the terminal checkpoint lands, not before. The checkpoint stamps `completed_at` so later claims can reason about finality.
- Writes `research_state` and `owner` via `merge_thread_data` — atomically, and fenced by `lease_token` so a displaced driver's late checkpoint is dropped instead of resurrecting a stale `planning` state over the winner's `complete`.
- **Rejects replays** via `isAnsweredQuestionReplay`: a claim or `runAgent` invocation carrying the *same* `user_question` text the episode already answered (terminal state + the latest inbound row predates `completed_at`) is a re-delivery — typically a queued kick claiming the just-released lease — not a re-ask. `claimAgentEpisode` releases and returns `already_done` (the endpoint returns the existing final); `runAgent` no-ops to the existing terminal state. A same-text message posted *after* completion is a genuine re-ask and starts a fresh episode.
- Mirrors `driver_id` + `driver_heartbeat_at` into `threads.data.research_state` so **clients can watch state** — observability, not authority. The lease row is authority.

### `threads.data.owner` — the human/agent semantic gate

The lease answers "who may write right now?" It does not answer "should an agent act at all?" A frozen serverless invocation can resume *after* the legitimate episode finished, find the lease free, claim a new episode, and re-search/re-escalate a thread that is already waiting on a human (observed in production: a 52-second freeze produced a full duplicate escalation).

`threads.data.owner === 'human'` is the semantic gate, checked by `isHumanOwned` in `agent-runner.ts` at **three** enforcement points:

1. **`claimAgentEpisode`** — fresh-reads the thread *before* any lease claim, research_state stamp, or intake narration. Human-owned → `{ claimed: false, already_done: true }`. Always reads fresh — the caller's `threadData` snapshot may predate the handoff.
2. **`runAgent` turn-zero** — a driver that claimed *before* the handoff but resumes *after* it re-validates before narrating or running turns. The inbound message still persists (the human sees it); the agent returns the prior outbound message and stays out.
3. **`escalate_to_human`** — returns `already_escalated: true` on a human-owned thread, and the runner suppresses the duplicate customer-facing escalation final.

Writers: `handleEscalation` (the `escalate_to_human` tool) stamps `owner: 'human'` via the fenced merge. **Apps** stamp it themselves when their workflow hands a thread to a person outside the tool path (e.g. a human reply or assign-to-me — see `useSupportThreads` in answer-once). Core never inspects app-level item statuses (`human_assigned`, `pending_resolution`, …) — apps translate domain state into this framework signal. The flag is never auto-cleared: human-owned means human-to-human; a new conversation means a new thread.

`escalation_status: 'pending'` is the pre-rename key — reads still accept it so rows written before the rename gate correctly. New writes only set `owner`. Client-side, waiting on a human means **zero** agent supervision polling — no drive attempts, no step loops.

## The anti-pattern

```ts
// WRONG — the bug this page exists to prevent:
const state = thread.data.research_state          // read
if (!leaseLive(state, me)) {                       // check in memory
  await update(thread, { research_state: { driver_id: me } })  // write
  void runAgent(...)                               // two callers can BOTH get here
}
```

A read-then-write lease is not a lease. Two callers in the same window both see "no live driver" and both proceed. Every variant of this — in-memory lease objects, `driving.current` flags, check-then-insert dedupe — has the same failure mode. The claim must be one atomic statement against a unique key (`INSERT ON CONFLICT`, a `FOR UPDATE` row lock, or a conditional `UPDATE ... WHERE`).

The same defect applies at every write boundary, not just episode claims:

- **Inbound messages**: "select latest, insert if different" duplicates within a ~40ms window. Persist the opening message synchronously at creation time, or use a unique key / idempotency token.
- **Terminal messages**: a driver whose lease expired mid-inference can still write a `final` row unless its writes are fenced by a token check.
- **Read-modify-write state blobs**: `data = {...staleSnapshot, key: value}` resurrects every sibling key as of read time — a terminal `research_state` can be overwritten by a concurrent `planning` blob. Use the atomic merge RPC (`merge_thread_data`) for per-key writes, and pass the lease token so a displaced driver's checkpoint is dropped.
- **Trigger-time conditions on queued work**: `auto_revoke_on_unpublish` fired while a publish pipeline was mid-flight, then executed ~46s later against a now-published article and deleted its fresh embeddings. Validate preconditions **at execution time** (`kbRevoke` re-reads the document's current status and skips when it is published) — the trigger evaluation is always stale by the time the work runs.
- **Bookkeeping**: an unchecked `UPDATE` result leaves `pipeline_executions` stuck `running` while the audit span claims `completed`. Check, retry once, log loudly — and because a dead runner can never write its own terminal status, `runPipeline` also sweeps `running`/`pending` executions stale past 15 minutes into `failed`.

## Rules of thumb for custom apps

1. **Durable work must not depend on the response.** A detached server driver or a frozen Lambda leaves no response — supervisors recover from persisted state (`research_state`, message rows, item status), never from "the POST returned X".
2. **Persist inputs synchronously before kicking.** The customer's opening message lands with ticket creation so every later path dedupes against a committed row.
3. **Detached work is a fallback, not a driver.** Anything spawned with `void` after the response can be CPU-throttled into tens of seconds of silence. Claim it as `detached:*`, write a visible progress marker synchronously, and let request-bound callers steal it — do not make users wait on background work.
4. **Send a stable `driver_token` for the whole session.** Step loops that present a fresh identity per request refuse each other once the lease is held — generate one UUID per loop and reuse it.
5. **Cap resumption attempts.** A stale-episode supervisor that re-kicks forever is a runaway loop. Bound attempts (see `EPISODE_MAX_RESUME_ATTEMPTS`, `ANALYSIS_MAX_KICK_ATTEMPTS` in the demo app), then mark the state `failed` so the finalize path escalates instead of polling a wedged state.
6. **Stale margins are advisory, not authority.** The client guesses "driver probably dead" after N seconds quiet — the DB lease decides for real. A false-positive resume is harmless (the claim is refused), so prefer margins over precision.
7. **Fail open on missing coordination primitives.** Code that calls the lease RPCs must degrade to the legacy behavior when the RPC is absent, so code can deploy before its migration.
8. **Fix races in core, not per app.** If two sanctioned callers can race a core path, the bug is in core — app-side guards are belt-and-suspenders, not the fix.

## Related docs

- [Spine Way](./spine-way.md) — rule 11 covers single-flight work
- [Core vs Custom Boundary](./core-vs-custom-boundary.md)
- [Auth, Permissions & RLS](./auth-permissions-rls.md)
- [Write a Migration](../developer-guide/write-a-migration.md)
