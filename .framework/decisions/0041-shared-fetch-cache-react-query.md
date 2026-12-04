---
id: spine-framework:0041-shared-fetch-cache-react-query
title: shared fetch cache — useApi delegates to @tanstack/react-query
status: accepted
kind: decision
owner: package
since: 0.10.5
until: null
supersedes: null
superseded_by: null
links:
  - spine-framework:0021-frontend-performance-architecture
applies_to:
  - .framework/src/hooks/useApi.ts
  - .framework/src/lib/api.ts
  - .framework/src/main.tsx
enforced_by: []
evidence:
  - { kind: human, ref: "Owner direction 2026-12-03: go with lean-in (Option A) over removing react-query", label: asserted }
  - { kind: analysis, ref: "Devin session 2026-12-03: QueryClientProvider mounted in main.tsx with zero useQuery call sites — dead weight OR dormant engine", label: observed }
  - { kind: source, ref: ".framework/src/hooks/useApi.ts before rewrite: hand-rolled useState/useEffect fetch, no dedup, refetched on every location.pathname change", label: source }
provenance: captured
---

## Context

`@tanstack/react-query` was installed and `QueryClientProvider` mounted
around the entire app in `main.tsx`, but **zero** components called
`useQuery`. All data fetching went through the hand-rolled `useApi` /
`usePaginatedApi` / `useMutation` hooks (~26 call-site files), which
refetched on every mount and every `location.pathname` change — no dedup,
no cache, no stale-while-revalidate. The app paid the bundle cost of
react-query and got none of its value.

## Decision

`useApi` and its siblings now delegate to react-query internally while
keeping their exact exported signatures. Call sites — framework and
custom apps — gain caching, dedup, and background revalidation with zero
call-site changes. This is the Spine Way resolution: the machinery was
already installed; making the one shared hook use it is the smallest
change that satisfies the performance constraint, and it rolls down to
every custom app through `@core` imports automatically.

## The staleness contract (invariants)

1. **Mount reads serve cache, revalidate in background.** Data younger
   than `staleTime` (QueryClient default: 30 s) mounts instantly with no
   network call; older data renders the cached copy and refreshes behind
   the scenes. Views must tolerate briefly-stale data by default.
2. **`execute()` is always a real refresh.** It forces the network
   (`staleTime: 0` on `fetchQuery`) so Refresh buttons and explicit
   reloads can never silently return cache.
3. **Writes invalidate everything.** Any successful non-GET request
   through `apiFetch` calls the registered invalidator
   (`registerApiInvalidator`, wired in `main.tsx`), marking all cached
   queries stale. A support tool must never show an agent stale records
   after a mutation. `useMutation` additionally invalidates on success —
   covering writes that bypass `apiFetch` (e.g. direct Supabase calls).
4. **Shared keys opt in to cross-component dedup.** Passing `key` to
   `useApi` names the cache entry; two hooks with the same key share one
   fetch and one cache entry. Without `key`, each hook instance gets a
   private key — no accidental sharing.
5. **`refetchOnWindowFocus` stays off.** Focus-triggered refetches are a
   surprise source of load; write-invalidation + 30 s staleness covers
   freshness adequately.

## Alternatives rejected

- **Remove react-query (pull back).** Strictly simpler and saves ~13 kB
  gzip, but abandons the last big perceived-performance lever: every
  mount would refetch forever. Chosen against on owner direction.
- **Migrate call sites to `useQuery` directly.** 26 files of churn for
  the same outcome, and it forks the fetching pattern — some sites on
  `useApi`, some on `useQuery`. One engine, one surface.

## Consequences

- `useApi`'s prod `console.log` request spam is gone (it was debug
  leftovers).
- The `location.pathname` refetch kludge in old `useApi` is gone —
  remounts now serve cache + background revalidate instead of an
  empty-state refetch.
- `usePaginatedApi` uses `keepPreviousData` so page changes don't flash
  empty states.
- Callers needing always-live data can pass `staleTime: 0` — the query
  refetches on every mount (old behavior).
