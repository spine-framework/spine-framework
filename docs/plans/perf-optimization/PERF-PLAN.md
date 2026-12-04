---
title: "Performance optimization megaplan — frontend load time & runtime speed"
status: active
kind: plan
verified_against: dfd5531e
verified_on: 2026-12-03
describes:
  npm_version: "0.10.5"
  commit: "dfd5531e"
provenance:
  - { kind: human, ref: "Owner direction, 2026-12-03: login took 1.1 minutes in PROD; horrific; analyse and fix", label: asserted }
  - { kind: analysis, ref: "Devin session 2026-12-03: root-cause waterfall documented across P0–P5; initial fixes shipped in dfd5531e", label: observed }
related:
  - { ref: ".framework/decisions/0021-frontend-performance-architecture.md", label: "decision record — invariants & rejected alternatives" }
  - { ref: "docs/agents/performance.md", label: "agent reference — patterns & anti-patterns" }
---

# Performance optimization megaplan

> Two sessions diagnosed a 1.1-minute login wall time and established the
> root causes. This document is the standing work order for a future agent
> (or the same agent in a fresh session) to continue the work. Each phase
> is independently executable. Read the decision record and agent guide
> linked above **before** writing any code.

---

## Already shipped — `dfd5531e`

These five fixes landed together and do not need to be redone:

| ID | What | Files changed |
|----|------|---------------|
| P0 | Login form renders immediately — `PublicRouter` no longer gates on `apps?action=public` cold start | `App.tsx` |
| P1a | TipTap (~600 KB) removed from main chunk — `RichTextEditor` lazy with `Suspense` | `FieldRenderer.tsx` |
| P1b | `GenericAppShell`, `CustomAppLoader`, `AppWrapper` lazy — not in main chunk | `App.tsx` |
| P3 | Google Fonts removed — self-hosted `@fontsource-variable/inter`, 2 fewer DNS round-trips | `index.html`, `index.css` |
| P4 | Returning users skip spinner — `isLoading` starts `false` when stored user valid | `AuthContext.tsx` |
| P5 | `get_accessible_accounts` RPC skipped for non-admins — 0–5 s DB round-trip removed from every member login | `auth.ts` |

**Measured effect — verified on staging `spine-framework-dev` (deploy `eaee6f37`, 2026-12-03):** `/login` DOMContentLoaded **590 ms** with ~130 kB JS over the wire; `apps?action=public` served from CDN edge (`age: 39`, zero function invoke); `/assets/*` immutable headers live; zero failed resources on render. Owner manual test: "amazingly better." Remaining unmeasured: authenticated cold-auth path (P4/P5) — needs a real login to instrument.

---

## Already shipped — `623fedb5` (Phase 2A/2B/2C + 3A)

| Item | What landed | Note |
|------|-------------|------|
| 2-A | `DynamicLucideIcon.tsx` wraps `lucide-react/dynamic` — PascalCase→kebab-case name conversion, `Box` fallback; replaced `import * as Icons` in DataTable/DataHeader/DataDetailHeader/DataStats | The `dynamicIconImports` registry itself is a 242 kB lazy chunk (55 kB gzip) — loaded only when a runtime page renders a dynamic icon. Acceptable: it keeps the "any lucide name works" contract. |
| 2-B | `APIPage`, `CLIPage` → `lazy()` in `App.tsx` | Severed AppShell→sidebar→Radix from the entry bundle |
| 2-C | `manualChunks` — kept vendor-react/vendor-supabase/vendor-style only | **Lesson:** a named `vendor-icons` chunk pulled every dynamic icon module into a 990 kB eager preload — *worse* than the vendor-ui it replaced. Keep lucide OUT of manualChunks; let Rollup place icons in the chunk that imports them. |
| 3-A | `Cache-Control` injected on `action=public` responses in `functions/apps.ts` dispatch | Edge-cached at Netlify CDN |

**Result:** eager preload = index 90 kB + vendor-react 164 + vendor-supabase 173 + vendor-style 27 ≈ **454 kB** (was ~3.1 MB before round 1; ~1.4 MB after round 1). `dist/index.html` preloads only those four assets.

| Item | What landed | Commit |
|------|-------------|--------|
| 2-D | `SafeHtml.tsx` owns `toSafeHtml` (marked + DOMPurify), lazy-imported by `FieldRenderer` rich_text read view — shared 70 kB async chunk, off every form render path | `f96c1686` |
| 3-B | Authenticated app list sends `Cache-Control: private, max-age=60, stale-while-revalidate=300` — browser-only caching for per-user data | `f96c1686` |
| — | `PageInstructions` eager glob inlined ~800 KB of book markdown — now lazy glob, per-doc async chunks, prefetch on mount: **857 kB → 17 kB** | `fdf13d3f` |

**Still open:** Phase 4 service-worker decision (needs owner input on offline behavior); Phase 5 react-query direction; Phase 6 phantom dep audit (`mermaid`, `framer-motion`, `@xyflow/react`, `react-grid-layout` — zero imports in framework src); ~1,900 deploy asset files (per-icon + per-doc chunks — harmless but noisy).

---

## Phase 2 — Bundle surgery (high impact, 1–2 days)

### 2-A  Kill the `import * as Icons` wildcard — SHIPPED `623fedb5`

**Problem:** Four files in `components/runtime/` do `import * as Icons from 'lucide-react'`. This barrel import defeats all tree-shaking — every one of the 5,386 Lucide icons ships in the bundle (~890 KB CJS). The named imports in the other 54 files work correctly and tree-shake to ~50–80 KB. The wildcard undoes all of that.

**Files to change:**
```
.framework/src/components/runtime/DataDetailHeader.tsx
.framework/src/components/runtime/DataHeader.tsx
.framework/src/components/runtime/DataStats.tsx
.framework/src/components/runtime/DataTable.tsx
```

**How they use it:** Dynamic lookup — icon name comes from `design_schema.icon` (a string like `"Box"`) and is resolved at runtime via `Icons[iconName] || Icons.Box`.

**The fix:** Lucide ships `dynamic.mjs` and a `dynamicIconImports` map (`{ Box: () => import('./icons/box') }`). Replace the barrel with either:

Option A — Lucide's built-in `DynamicIcon` component:
```tsx
// Before:
import * as Icons from 'lucide-react'
const IconComponent = (Icons as any)[icon] || Icons.Box
return <IconComponent className="h-4 w-4" />

// After:
import { DynamicIcon } from 'lucide-react/dynamic'
return <DynamicIcon name={(icon as any) || 'box'} className="h-4 w-4" />
```

Option B — Lazy import map (if DynamicIcon is not available in v1.14.0):
```tsx
import dynamicIconImports from 'lucide-react/dynamicIconImports'
// dynamicIconImports.Box => () => import('./icons/box')
// Wrap in a lazy React component with Suspense fallback
```

Check `node_modules/lucide-react/dynamic.mjs` for exact export shape before committing. The `DynamicIcon` component is in the `dynamic.mjs` file; the import path is `lucide-react/dynamic`.

**Expected gain:** `vendor-ui` shrinks from 925 KB to roughly 50–80 KB.

**Verification:** `npm run build` → check `dist/assets/vendor-ui-*.js` size. Should be < 100 KB.

---

### 2-B  Make `APIPage` and `CLIPage` lazy — SHIPPED `623fedb5`

**Problem:** Both pages are static imports in `App.tsx`. They are only reachable by authenticated framework-internal users (`/spine-framework/api` and `/spine-framework/cli`). But their static import chain pulls `Layout → AppShell → sidebar.tsx → Radix Tooltip + Sheet + Separator + Skeleton + Input` into the main bundle for every visitor, including unauthenticated login-page users.

**File to change:** `.framework/src/App.tsx`

```tsx
// Before (static):
import { APIPage } from './pages/spine-framework/APIPage'
import { CLIPage } from './pages/spine-framework/CLIPage'

// After (lazy):
const APIPage = lazy(() => import('./pages/spine-framework/APIPage').then(m => ({ default: m.APIPage })))
const CLIPage = lazy(() => import('./pages/spine-framework/CLIPage').then(m => ({ default: m.CLIPage })))
```

**Expected gain:** Removes Radix Sheet, Tooltip, Separator, Skeleton, Input from the main chunk.

---

### 2-C  Split the `vendor-ui` chunk — SHIPPED `623fedb5` (see lesson above)

**Problem:** The current `vite.config.ts` groups `lucide-react`, `clsx`, `tailwind-merge`, and `class-variance-authority` into a single `vendor-ui` chunk that is `modulepreload`-ed unconditionally on every page load. After fix 2-A, lucide-react will be small. But the chunk design itself is wrong — it bundles animation utilities with class utilities and forces them onto the login page.

**File to change:** `config/vite.config.ts`

Restructure to three tiers:

```ts
manualChunks: {
  // Always needed: React + router
  'vendor-react': ['react', 'react-dom', 'react-router-dom'],
  // Always needed: data layer
  'vendor-supabase': ['@supabase/supabase-js'],
  // Class/style utilities — tiny, always needed
  'vendor-style': ['clsx', 'tailwind-merge', 'class-variance-authority'],
  // Icons — after fixing wildcard imports, this will be small
  'vendor-icons': ['lucide-react'],
  // Markdown — only needed on KB/article pages
  'vendor-markdown': ['marked'],
},
```

Remove `vendor-markdown` from any explicit `modulepreload` hints. Vite only adds `modulepreload` for chunks reachable from the entry point — if markdown is behind a lazy boundary it will not be preloaded automatically.

---

### 2-D  Lazy-load `DOMPurify` in `FieldRenderer` — SHIPPED `f96c1686`

**Problem:** `DOMPurify` (119 KB) is statically imported in `FieldRenderer.tsx` for the rich_text read view. This runs even on pages that have no rich_text fields.

**File to change:** `.framework/src/components/shared/FieldRenderer.tsx`

```tsx
// Before:
import DOMPurify from 'dompurify'

// After — inline lazy import inside the render function:
const toSafeHtml = async (raw: string | undefined): Promise<string> => {
  const { default: DOMPurify } = await import('dompurify')
  // ... same logic
}
```

This requires making `FieldRenderer`'s rich_text read branch async (or using a `useEffect` to resolve the sanitized HTML into state). A simple approach: add a `useSafeHtml(value)` hook that caches the sanitized result.

---

## Phase 3 — Backend caching (high impact, low effort)

### 3-A  `Cache-Control` on `/api/apps?action=public` — SHIPPED `623fedb5`

**Problem:** Every page load by an anonymous visitor calls `/api/apps?action=public`. The response is a list of public custom apps — it changes at most when an admin edits app config (maybe once a month). With no cache headers, every hit wakes a Netlify function.

**File to change:** `.framework/functions/apps.ts` — `listPublic` handler

```ts
const listPublic = createPublicHandler(async (ctx) => {
  const { data, error: err } = await adminDb
    .from('apps')
    .select('id, slug, name, ...')
    .eq('is_active', true)
    .eq('is_public', true)
    .eq('renderer', 'custom')
  if (err) throw err
  return data || []
}, {
  // Add this — 5-minute browser cache, 10-minute CDN edge cache.
  // The CDN cache is invalidated by any new Netlify deploy automatically.
  cacheControl: 'public, max-age=300, s-maxage=600, stale-while-revalidate=3600'
})
```

The `createPublicHandler` wrapper needs to accept and forward an optional `cacheControl` option into the `json()` response headers. See `middleware.ts` → `json()` for where to add the header.

**Expected gain:** Repeat visitors and all CDN-edge hits get sub-10 ms response with zero cold starts.

---

### 3-B  `Cache-Control` on `/api/apps?action=list` (authenticated) — SHIPPED `f96c1686`

Same pattern but shorter TTL and `private` scope:

```
Cache-Control: private, max-age=60, stale-while-revalidate=300
```

This lets the browser cache the app list for 60 seconds — covers rapid navigation between pages in a session.

---

## Phase 4 — Service worker / cache-first repeat visits — RESOLVED `66ac1b57`

**Decision (owner, 2026-12-03):** No offline requirement → **no service worker**. The SW's marginal value over correct HTTP headers is ~zero while adding Workbox machinery, update-UX complexity, and the stale-index footgun.

**What shipped instead:** `[[headers]]` in `netlify.toml` — `Cache-Control: public, max-age=31536000, immutable` on `/assets/*`. Vite output is content-hashed so immutable caching is safe by construction; repeat visits no longer do a conditional-request round-trip per chunk (Netlify's default was `max-age=0, must-revalidate`). `index.html` keeps default revalidation so deploys propagate immediately.

---

## Phase 5 — `@tanstack/react-query` alignment — SHIPPED (Option A)

**Decision (owner, 2026-12-03):** Lean in — rebuild `useApi`/`usePaginatedApi`/`useMutation` internals on `useQuery`/`useMutation`, signatures unchanged. Decision record: `.framework/decisions/0041-shared-fetch-cache-react-query.md`.

What landed:

| Change | Files |
|--------|-------|
| `useApi`/`usePaginatedApi`/`useMutation` delegate to react-query — dedup, cache, SWR for all call sites | `.framework/src/hooks/useApi.ts` |
| Write → invalidate: any successful non-GET `apiFetch` invalidates all queries via `registerApiInvalidator` | `.framework/src/lib/api.ts`, `main.tsx` |
| `staleTime: 30_000` QueryClient default | `main.tsx` |
| Stable shared keys on the two `useApi` call sites | `TestingDashboard.tsx` |

**Corrected numbers from the plan:** actual usage was 0 `useQuery` call sites (the provider was pure dead weight) and ~26 `useApi` files — not "5 vs 40+".

---

## Phase 6 — Dependency audit: phantom packages — SHIPPED `1eb20646`

`mermaid`, `@xyflow/react`, `react-grid-layout`, `framer-motion` (and `@types/react-grid-layout`) removed — zero imports anywhere in `.framework/`, `custom/`, `config/`, or `scripts/`. 102 packages out of the install tree.

**Files to check:** `custom/apps/*/src/**/*.{ts,tsx}` for any import of these packages.

---

## Phase 7 — Custom app performance contract (rolling)

Custom apps inherit all the framework's lazy-loading infrastructure and can break it. These rules apply to every new custom app page or component:

### Rules that MUST be followed (invariants — see decision 0021)

1. **Never `import * as Icons from 'lucide-react'`** — use named imports or `DynamicIcon`. See §2-A. This single mistake inflates the entire app's icon bundle.

2. **Never statically import heavy libraries in a component that is reachable from an unauthenticated route.** The login/register/public pages must remain lightweight. If a component needs TipTap, recharts, mermaid, or a heavy date picker, it must be behind `lazy()` with a `Suspense` fallback.

3. **Route components in custom apps must use `lazy()` for every page-level component.** The pattern is in `apps/admin/index.tsx` — every page is `const X = lazy(() => import(...))`. Do not static-import page components.

4. **API endpoints that return mostly-static list data must set `Cache-Control`.** See §3-A for the pattern. At minimum: `s-maxage=300` for public endpoints.

5. **Never add a new entry to `vendor-*` manualChunks without evaluating its preload impact.** Every named chunk in `manualChunks` becomes a `modulepreload` on every page load. Libraries that are only needed post-interaction (editors, charts, diagrams) must NOT be in a named manual chunk — they should be in automatically-split lazy chunks.

### How to verify your custom app is not regressing the bundle

After `npm run build`:
```bash
# Check that the main chunk is not growing unreasonably:
ls -la dist/assets/index-*.js | awk '{print $5, $9}'

# Check for unexpected large chunks:
ls -la dist/assets/*.js | awk '{print $5, $9}' | sort -rn | head -10

# Spot-check: nothing from your app should appear in the top-5 largest chunks
# unless it is behind a lazy() boundary.
```

---

## Verification steps for each phase

After completing any phase, run the full gate before committing:

```bash
npm run assemble:functions    # assembles functions
npm run typecheck:functions   # compile-checks functions
npm run assemble:frontend     # assembles frontend
npm run typecheck             # compile-checks frontend
npx vitest run .framework/tests/unit  # unit tests
npm run build                 # Vite build — check chunk sizes in output
```

For bundle-size phases (2-A, 2-C), also run:
```bash
# After build, check vendor-ui size:
ls -lh dist/assets/vendor-*.js
# Target after 2-A: vendor-icons < 100 KB (down from 925 KB)
# Target after 2-B + 2-C: main chunk < 400 KB (down from 1.75 MB)
```

---

## Open questions for the owner

1. **Service worker (Phase 4)** — Do we want full offline mode or just pre-cached assets? Answer determines Workbox strategy.
2. **react-query (Phase 5)** — Lean in or pull back? Either is valid; mixed state is not.
3. **Phantom deps (Phase 6)** — Are `mermaid`, `@xyflow/react`, `react-grid-layout`, `framer-motion` deliberately available for custom app builders, or dead weight?

---

## Reading order for a cold agent picking this up

1. This document (you are here)
2. `.framework/decisions/0021-frontend-performance-architecture.md` — the invariants and why
3. `docs/agents/performance.md` — anti-patterns and quick-reference diagnostics
4. `git log --oneline -5` — see what has already shipped
5. Start from Phase 2-A (the highest remaining impact item)
