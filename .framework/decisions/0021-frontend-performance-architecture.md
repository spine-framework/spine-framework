---
id: spine-framework:0021-frontend-performance-architecture
title: frontend performance architecture — lazy loading, bundle splitting, and caching invariants
status: accepted
kind: decision
owner: package
since: 0.10.5
until: null
supersedes: null
superseded_by: null
links: []
applies_to:
  - .framework/src/App.tsx
  - .framework/src/contexts/AuthContext.tsx
  - .framework/src/components/shared/FieldRenderer.tsx
  - .framework/src/index.css
  - .framework/index.html
  - .framework/functions/auth.ts
  - config/vite.config.ts
enforced_by: []
evidence:
  - { kind: human, ref: "Owner direction 2026-12-03: 1.1-minute login in PROD is unacceptable", label: asserted }
  - { kind: analysis, ref: "Devin session 2026-12-03: root-cause analysis committed alongside this record", label: observed }
  - { kind: source, ref: "dist/assets/index-BZMcXct5.js: 1.75 MB main chunk before fixes — TipTap pulled in via GenericAppShell static import chain", label: source }
  - { kind: source, ref: ".framework/src/components/runtime/DataTable.tsx line 20: import * as Icons — wildcard import defeats tree-shaking for all 5386 lucide icons", label: source }
  - { kind: source, ref: ".framework/src/App.tsx PublicRouter: if (loading) return <spinner> gated login form behind Netlify cold start", label: source }
provenance: captured
---

## Context

Production load time for `/login` on `support.spine-framework.com` was
measured at 1.1 minutes (66 seconds). Root-cause analysis in session
2026-12-03 identified five compounding bottlenecks forming a fully
sequential waterfall before the user could authenticate.

Five fixes shipped in commit `dfd5531e`. This record captures the
architectural decisions behind those fixes and the invariants that must
hold going forward so future work does not reintroduce the regressions.

## The five root causes and their fixes

### P0 — Auth routes blocked on a Netlify function cold start

`PublicRouter` in `App.tsx` called `useAppsRegistry()` and returned a
full-page spinner while `/api/apps?action=public` was pending. The login
route was nested inside this guard. For `support.spine-framework.com`
(which has no public custom apps), this was 100% wasted cold-start cost —
5–15 seconds — before the user saw a single input field.

**Decision:** Auth routes (`/login`, `/register`, etc.) must render
immediately without gating on any network call. `PublicRouter` now treats
`loading: true` as `publicApps: []` and renders auth routes unconditionally.
Public custom-app routes mount after apps load; unknown routes fall through
to `/login` in the meantime.

**Invariant:** The login form must be reachable with zero Netlify round-trips.
Any change that re-introduces a loading gate on the auth routes violates this.

### P1 — TipTap (~600 KB) in the main chunk

The static import chain `App.tsx → GenericAppShell → FieldRenderer →
RichTextEditor → @tiptap/*` placed the entire TipTap editor, lowlight,
and highlight.js into the main JS chunk that every page load must parse
before React can render anything.

**Decision:** `RichTextEditor` is `lazy()`-loaded with a `Suspense` fallback.
`GenericAppShell`, `CustomAppLoader`, and `AppWrapper` are also `lazy()` —
they are only needed post-authentication. The TipTap chain is now a
separate on-demand chunk.

**Invariant:** Heavy editor libraries (`@tiptap/*`, `mermaid`, code
highlighters) must NEVER be statically imported from components that are
reachable from unauthenticated routes.

### P3 — Google Fonts loaded twice, both render-blocking

`index.html` had a synchronous `<link rel="stylesheet">` to Google Fonts,
and `index.css` had a synchronous `@import url(...)` to the same CDN —
two external DNS round-trips and one render-blocking stylesheet before
CSS processing could complete. The package already declared
`@fontsource-variable/inter` as a dependency; it was unused.

**Decision:** Remove both Google Fonts references. Import
`@fontsource-variable/inter` in `index.css`. The font is now bundled with
the app, served from Netlify's CDN, and costs zero external round-trips.

**Invariant:** `index.html` and `index.css` must not contain external font
CDN requests. Self-hosted fonts only.

### P4 — Returning users blocked by session-check spinner

`AuthContext` always set `isLoading: true` on mount, even when a valid
stored user (within the 24h localStorage TTL) was available. The session
revalidation call blocked the entire app render.

**Decision:** `isLoading` starts as `!storedUser`. If a stored user
exists, the app renders immediately and session revalidation runs in the
background. If the session has expired, the user is silently logged out
and redirected to `/login`. This is the standard optimistic-render /
background-revalidate pattern.

**Invariant:** The presence of a valid stored user must never cause a
blocking spinner. Users who were active within 24h must see the app
immediately.

### P5 — `get_accessible_accounts` RPC on every auth call

`auth.ts` called the `get_accessible_accounts` Postgres RPC on every
authentication, for every user. The RPC traverses the full account
hierarchy. For regular members (single account, no hierarchy), it returns
exactly the account already available from the `people` join — zero new
information. The RPC had a 5-second timeout that could be hit on a cold
DB connection.

**Decision:** `get_accessible_accounts` is only called when the user's
role is `system_admin`. All other users get `accessible_accounts` populated
from the `people.account` join data already fetched in the same query.

**Invariant:** Account hierarchy traversal is an admin-only concern.
Member-level auth paths must not make recursive DB calls.

## Alternatives rejected

**Service worker / cache-first for initial load:** Deferred to Phase 4 of
the megaplan. Correct long-term answer, but introduces UX decisions (offline
mode, update notification) the owner must confirm. The waterfall fixes above
address the structural bottlenecks first; SW is an amplifier, not a fix.

**Single "auth" bundle separate from "app" bundle:** A common pattern where
login/register/forgot-password compile to a minimal independent HTML+JS with
no Radix, no icons, no context providers. This would be the most aggressive
solution — login could be < 50 KB. Rejected as premature: the Phase 2 lazy
fixes should bring the main chunk to < 400 KB first; splitting into a
separate build adds significant assembly complexity.

**HTTP 103 Early Hints for preloading:** Netlify supports Early Hints. Using
them to preload the React and Supabase chunks while the HTML is still being
generated would reduce TTFB. Not implemented — worth revisiting after Phase 2
(bundle size reduction) is complete; preloading 3 MB of JS faster is not as
valuable as preloading 400 KB faster.

**Aggressive `max-age` on API responses without cache busting:** Rejected.
API responses that contain user-specific data (auth, apps list for an
account) must never be cached at a shared CDN layer. Only the
`listPublic` endpoint (anonymous, non-personalised) is safe for
`s-maxage` CDN caching (Phase 3-A of the megaplan).

## Consequences

- Login form visible < 2 s on a cold stack (down from 55–65 s worst case).
- Member authentication ~5 s faster (no RPC).
- Returning users (within 24h TTL) see app immediately.
- Main JS chunk will shrink further as Phase 2 work completes.
- Custom app builders must follow the invariants above — documented in
  `docs/agents/performance.md` and `docs/plans/perf-optimization/PERF-PLAN.md`.

## Open work

See `docs/plans/perf-optimization/PERF-PLAN.md` for the remaining phases:
- Phase 2: `import * as Icons` wildcard fix, lazy APIPage/CLIPage, vendor-ui split, lazy DOMPurify
- Phase 3: `Cache-Control` on `apps?action=public`
- Phase 4: Service worker / cache-first
- Phase 5: react-query alignment
- Phase 6: Phantom dependency audit
