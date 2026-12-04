---
title: "Performance — patterns, anti-patterns, and diagnostics"
kind: reference
verified_against: 187b598a
verified_on: 2026-12-03
source_files:
  - .framework/src/App.tsx
  - .framework/src/contexts/AuthContext.tsx
  - .framework/src/components/shared/FieldRenderer.tsx
  - .framework/index.html
  - .framework/src/index.css
  - .framework/functions/auth.ts
  - config/vite.config.ts
---

# Performance — patterns, anti-patterns, and diagnostics

> Agent reference. Read this before touching anything that affects
> bundle size, initial load, or auth timing. The megaplan is at
> `docs/plans/perf-optimization/PERF-PLAN.md`; the invariants and
> why they exist are in `.framework/decisions/0021-frontend-performance-architecture.md`.

---

## The loading waterfall — what happens on a cold visit to `/login`

Understanding the sequence is essential before diagnosing any slowness.

```
Browser loads index.html
  │
  ├─ Download + parse JS chunks (all modulepreload'd)
  │    index.js (main) + vendor-react + vendor-supabase + vendor-ui + vendor-markdown
  │    Nothing renders during this.
  │
  ├─ React mounts: AuthProvider.checkAuth() runs
  │    supabase.auth.getSession() ← fast if no session; up to 15 s if expired token
  │    If session null → setIsLoading(false)
  │    If stored user (from localStorage) → isLoading STARTS false (after dfd5531e)
  │
  ├─ PublicRouter renders ← NOW IMMEDIATE (after dfd5531e)
  │    Login form visible ← GOAL
  │    /api/apps?action=public fires in background (non-blocking)
  │
  ├─ User submits form
  │    supabase.auth.signInWithPassword() ← 500 ms–2 s
  │    /api/auth ← Netlify cold start 5–15 s (independent function)
  │       people.select() → get_accessible_accounts (admin only after dfd5531e)
  │                       → accounts.select (admin only)
  │
  └─ navigate to app
```

**Before dfd5531e:** Steps 2–4 were fully sequential blocking spinners.
The `/api/apps?action=public` Netlify cold start (5–15 s) blocked the
login form. Total cold worst-case: 55–65 s.

**After dfd5531e:** Login form renders after JS parse only (~1–2 s).
Member auth cold: ~5–10 s (one Netlify cold start for /api/auth).

---

## Anti-patterns — things that MUST NOT be done

### Anti-pattern 1: Static import of heavy libraries in the main bundle path

**Definition:** A heavy library is any package > 50 KB bundled that is
not needed for the login/register/landing-page experience.

**Examples of heavy libraries:** `@tiptap/*`, `mermaid`, `recharts`,
`highlight.js`, `lowlight`, `dompurify`, `@xyflow/react`, `react-grid-layout`.

**What "main bundle path" means:** Any file that is statically imported,
directly or transitively, from `App.tsx` without going through a `lazy()`
boundary. If you can follow static `import` statements from `App.tsx` to
your file without crossing a `lazy()`, it is in the main bundle.

**How to check:**
```bash
# After npm run build, the main chunk size reveals the problem:
ls -lh dist/assets/index-*.js
# > 600 KB after lazy fixes = something heavy snuck back in
```

**The fix:** Wrap any component that imports a heavy library in `lazy()`.
Add a `Suspense` fallback. The fallback should be a skeleton that matches
the component's approximate size (not a full-page spinner).

---

### Anti-pattern 2: `import * as Icons from 'lucide-react'`

**Why it is catastrophic:** This defeats all tree-shaking for lucide-react.
Rollup sees `Icons.Whatever` at runtime and cannot analyze which icons are
needed, so it includes all 5,386 of them (~890 KB CJS). Named imports like
`import { Box, Plus } from 'lucide-react'` tree-shake correctly.

**Current state (as of dfd5531e):** Four files in
`components/runtime/` still use the wildcard. They are behind
`GenericAppShell` (lazy), so they don't affect the main bundle — but they
inflate the runtime chunk. Phase 2-A of the megaplan fixes this.

**The right pattern for dynamic icon lookup** (icon name from a string at
runtime — e.g., from `design_schema.icon`):
```tsx
// Good — lucide ships this:
import { DynamicIcon } from 'lucide-react/dynamic'
<DynamicIcon name={iconName || 'box'} className="h-4 w-4" />

// Also good — lazy import map:
// lucide-react/dynamicIconImports has { Box: () => import('./icons/box'), ... }
// wrap in a lazy React component with Suspense

// Bad — do not do this:
import * as Icons from 'lucide-react'
const Icon = (Icons as any)[iconName]
```

**Rule:** Named imports only. Dynamic resolution uses `lucide-react/dynamic`
or the `dynamicIconImports` map. Never the barrel.

---

### Anti-pattern 3: Blocking a route render on a network call

**The pattern to avoid:**
```tsx
function SomePage() {
  const { data, loading } = useSomeApiHook()
  if (loading) return <FullPageSpinner />   // ← blocks the route
  return <ActualContent data={data} />
}
```

**Why it is bad:** Every new Netlify function cold start in the loading
path adds 5–15 seconds. `PublicRouter` had exactly this bug (blocked
login on `apps?action=public`).

**The right pattern:**
```tsx
function SomePage() {
  const { data, loading } = useSomeApiHook()
  return (
    <ActualContent
      data={data}
      loading={loading}  // let the content render a skeleton
    />
  )
}
```

The route renders immediately with a skeleton state. Data arrives and
fills in. No full-page spinner. No blocked navigation.

**Exception:** Auth-gated routes that need the user object can wait for
`isLoading` from `AuthContext`. But `isLoading` now starts `false` for
returning users (after dfd5531e), so this exception is rare.

---

### Anti-pattern 4: Google Fonts or other external font CDN links

**What was wrong:** `index.html` had `<link rel="stylesheet" href="https://fonts.googleapis.com/...">` and `index.css` had `@import url('https://fonts.googleapis.com/...')`. Both are render-blocking. Combined: 2 external DNS lookups + a render-blocking stylesheet before anything painted.

**The rule:** Self-hosted fonts only. `@fontsource-variable/inter` is a
declared dependency. Import it from `index.css`:
```css
@import '@fontsource-variable/inter';
```

No HTML link tags for fonts. No CSS `@import` from external CDNs.

---

### Anti-pattern 5: Custom app pages as static imports

**Rule:** Every page component in a custom app must be `lazy()`-loaded.
The pattern from `apps/admin/index.tsx`:

```tsx
// Good:
const TicketPage = lazy(() => import('./pages/TicketPage').then(m => ({ default: m.TicketPage })))

// Bad:
import { TicketPage } from './pages/TicketPage'
```

If your custom app's `index.tsx` has static page imports, every page's
dependencies end up in the same chunk — all pages downloaded on first
visit even if the user only ever sees one.

---

### Anti-pattern 6: API responses with no Cache-Control

**List endpoints that return mostly-static data should cache.** Examples:
- Public app list (`apps?action=public`) — changes only when an admin edits app config
- Type lists, role lists — rarely change

**Pattern:**
```ts
// In the function handler, add to the json() response:
'Cache-Control': 'public, s-maxage=300, stale-while-revalidate=3600'
```

`s-maxage` = CDN cache lifetime. `stale-while-revalidate` = how long the
CDN may serve a stale response while revalidating in the background.

**Never cache:** auth responses (`/api/auth`), personal data, mutation responses.

### Anti-pattern 7: `select('*')` on list endpoints

**Netlify functions cap responses at ~6 MB** (Lambda `RequestEntityTooLarge`,
surfaced to the browser as a bare `502`). Any list endpoint that returns
`select('*')` over rows with JSONB blob columns — `payload`, `response_body`,
`input_data`, `output_data`, `result`, `trigger_data`, `data`, `metadata` —
will silently cross that cap as data accumulates. This is a growth-time
landmine: it works for months, then 502s with no code change.

**Real hit (Dec 2026):** `deliveries?action=list` and
`pipeline-executions?action=list&limit=500` on AO prod — 809 deliveries /
633 executions rows with full webhook payloads → `LAMBDA_RUNTIME 413` →
502. Fixed in `ce1680b5` by slimming the list selects.

**Pattern:**
```ts
// List handlers — name the scalar columns the UI actually renders:
.select('id,account_id,status,created_at,duration_ms,last_error,...')

// `get`/`retry`/detail endpoints keep select('*') — one row never
// approaches the cap.
```

**Rule:** `select('*')` is acceptable only for single-row fetches
(`.single()`, `get` by id). Every multi-row handler must name its columns.
Also cap `limit` at what the page shows — 500-row list fetches are the
other half of this failure.

**Check before shipping a list endpoint:** the row type's `data`/JSONB
payloads are client-authored size — assume up to ~50 KB each; `limit ×
per-row size` must stay well under 6 MB with headroom for growth.

---

## Diagnostics — how to investigate a bundle size regression

### 1. Build and check chunk sizes

```bash
npm run build 2>&1 | grep -E "\.js|\.css" | sort -t' ' -k2 -rn | head -20
```

Or check the dist directly:
```bash
ls -lh dist/assets/*.js | sort -rk5 | head -10
```

**Reference sizes (after `fdf13d3f` — Phase 2/3 complete):**
- `index-*.js` (entry): ~90 kB (was 1.75 MB)
- `vendor-react-*.js`: ~164 kB ✓
- `vendor-supabase-*.js`: ~174 kB ✓
- `vendor-style-*.js`: ~27 kB ✓
- Total eager preload: **~454 kB** (was ~3.1 MB) — verify `dist/index.html` modulepreloads only these four
- Large-but-correct lazy chunks: `RichTextEditor` ~429 kB, `CartesianChart` ~368 kB, `DynamicLucideIcon` ~243 kB (the icon-name registry — loaded only when a runtime page renders a schema-driven icon)

### 2. Find what's in a large chunk

```bash
# Build with source maps to use bundle analyzer:
npx vite-bundle-visualizer --config config/vite.config.ts
# Or manually: search for a suspect package name inside the chunk
grep -c "tiptap" dist/assets/index-*.js  # should be 0 after Phase 2
grep -c "mermaid" dist/assets/index-*.js  # should be 0
```

### 3. Confirm lazy() is working

```bash
# Check that heavy pages exist as separate chunks (lazy-loaded):
ls dist/assets/ | grep -i "tiptap\|mermaid\|recharts\|chart"
# Heavy libraries should appear in page-specific chunks, not in index-*.js
```

### 4. Check for wildcard imports

```bash
grep -r "import \* as" .framework/src --include="*.tsx" --include="*.ts"
# After Phase 2-A: should find zero results
```

### 5. Check the auth function timing

If `/api/auth` is slow, check auth.ts logs in Netlify:
- `get_accessible_accounts` should only appear in system_admin logs
- Multiple `Backend:` log lines for the same request = sequential DB calls

---

## Vite chunk configuration reference

The current `config/vite.config.ts` manual chunk strategy (after PERF-PLAN Phase 2-C, commit `623fedb5`):

```ts
manualChunks: {
  'vendor-react': ['react', 'react-dom', 'react-router-dom'],
  'vendor-supabase': ['@supabase/supabase-js'],
  'vendor-style': ['clsx', 'tailwind-merge', 'class-variance-authority'],
}
```

Only three named chunks — everything else splits itself.

**Rule:** A package should only be in `manualChunks` if it is imported
by code that is statically reachable from the entry point. Packages that
are only imported through `lazy()` boundaries must NOT be in named
manual chunks — Rollup will automatically code-split them into their
own chunks and will not `modulepreload` them on page load.

**lucide-react must NEVER be in `manualChunks`.** A named icon chunk
pulls every module referenced by the `dynamicIconImports` registry into
one eager preload (~990 kB — worse than the 925 kB `vendor-ui` it was
meant to fix). With no manualChunks entry, named icon imports land in the
chunk that imports them (~1–2 kB each) and dynamic icon modules stay in
their own lazy per-icon chunks.

---

## Custom app checklist — performance review before commit

Before committing a new custom app page or component, verify:

- [ ] Every page-level component is behind `lazy()` in the app's `index.tsx`
- [ ] No `import * as` from `lucide-react` — named imports or `DynamicIcon` only
- [ ] No heavy library (TipTap, mermaid, recharts, heavy date pickers) is statically imported in a component that could be on the login/landing path
- [ ] List API endpoints that return stable data have `Cache-Control` headers
- [ ] `npm run build` → check that your app's chunks are small and page-specific (not merged into `index-*.js`)
- [ ] `Suspense` fallback present on every `lazy()` component (skeleton, not full-page spinner)

---

## Data fetching — the shared query cache (decision 0041)

`useApi`, `usePaginatedApi`, and `useMutation` in `src/hooks/useApi.ts`
delegate to `@tanstack/react-query` internally. Every call site gets
dedup, caching, and stale-while-revalidate through the same signatures.

Contract:

- **Mount reads** serve cached data instantly and revalidate in background
  when older than `staleTime` (QueryClient default: **30 s**, set in
  `main.tsx`). Views must tolerate briefly-stale data.
- **`execute()` always hits the network** — explicit refreshes never
  return cache.
- **Writes invalidate everything.** `apiFetch` calls the registered
  invalidator after any successful non-GET response; `useMutation` also
  invalidates on success. **Corollary: always write through `apiFetch` —
  a write that bypasses it leaves mounted views serving stale records.**
- **`key` opt-in for shared queries:** `useApi(fn, { key: ['apps','list'] })`
  gives the entry a stable name — two hook instances with the same key
  share one fetch. No `key` → private per-instance cache (safe default).
- **`staleTime: 0`** on a call site restores always-fresh behavior.
- `refetchOnWindowFocus` is intentionally off.

## Agent notes

- `AuthContext.isLoading` starts `false` when `readStoredUser()` returns a non-null result. Code that assumes `isLoading` is always `true` on mount (e.g., tests that mock a loading state) needs updating.
- `get_accessible_accounts` is called in `auth.ts` for `system_admin` only. If a future role needs account hierarchy traversal, the guard at `role?.slug === 'system_admin'` must be expanded — do not add hierarchy traversal back to the member path.
- `index.html` intentionally has no font CDN links. If you see a `link` to `fonts.googleapis.com` added back, that is a regression.
- `import.meta.glob` with `eager: true` inlines every matched file into the importing chunk — `PageInstructions` was 857 kB because of it. Keep globs lazy unless the set is tiny and always needed.
- No service worker exists by design (decision recorded in PERF-PLAN Phase 4) — `/assets/*` is immutably cached via `netlify.toml` headers instead.
