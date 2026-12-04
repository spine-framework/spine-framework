---
title: "Debugging notes"
kind: reference
verified_against: 187b598a
verified_on: 2026-12-03
source_files:
  - .framework/functions/_shared/
  - .framework/functions/auth.ts
  - .framework/functions/admin-funnel.ts
---

# Debugging notes

> Depth doc — recurring pitfalls seen while debugging this repo.
> Index: `AGENTS.md` → "Path triggers".

- `permissions.isSystemAdmin` expects a `RequestContext` and reads `ctx.principal.roles`. Passing `ctx.principal` (the `Principal` object) makes `ctx.principal` undefined inside the method, so it always returns `false`.
- `auth.ts` loads `people` + `role:roles(...)` with `getUserDb(token)` and `.single()`. `principal.ts` should use the same pattern; `adminDb` and `.maybeSingle()` may silently return an empty role or produce a "Cannot coerce the result to a single JSON object" error with the join.
- Supabase returns `person.role` as either an object or an array; normalize it with `Array.isArray(person.role) ? person.role[0] : person.role` before reading `.slug`.
- The `public.types` table currently has no `created_by` or `updated_by` columns. Handlers that write those columns will fail with schema-cache errors until the columns are added or the writes are removed.
- After editing, run the unit tests covering the touched area and `npm run verify` before committing.
- Manifest + verify both filter to `git ls-files`: regenerating `.spine-manifest.json` while new files are still **untracked** produces a manifest that passes `npm run gate` locally but fails on every fresh clone (the files appear as EXTRA). Always `git add` new files *before* `npm run manifest`. Hit 2026-11-12 on deploy e9628d2 (build exit 2 in ~20s).
- spine-dev can drift from the migration files: `public.embeddings` was missing `updated_at` + `set_embeddings_updated_at` (both defined in `001`) while the other projects had them. When a migration fails on a column that "should exist," diff the live `information_schema` against the defining migration before editing the file — repair the DB, not the migration. Found 2026-11-13 applying `079`.
- `npx tsx scripts/db-fixtures.ts` has no `--help`; any unrecognized flag still boots the Supabase stack and runs every fixture. Use `--only F1,F2,...` to scope and `--keep-stack` to leave the stack up between runs.
- A `?v=` query on a dynamic `import()` only busts the cache for that entry module — nested relative imports still resolve to the cached copies. To force a fresh module graph (e.g. re-importing a tarball's CLI over the baseline's), import from a distinct filesystem path. Used in `scripts/db-fixtures.ts` `upgradeFramework`.
- `npm run typecheck` is not a clean gate: ~208 pre-existing errors (mostly `.assembled/` sunset-app code) fail it identically on unmodified `main`. Verify a clean baseline count before treating output as your regression.
- `npm publish` succeeding does not mean `npm view` shows the version — registry/`dist-tags` propagation lags by minutes (observed ~5–15 min for the 0.6.0 batch). Poll `npm view <pkg> dist-tags.latest` before writing provenance or declaring a release done.
- A step-mode client watching `research_state` can supervise **its own** lease marker: `useTickets` saw its checkpoint's `driver_id` + fresh heartbeat, inferred a live detached driver, and burned ~68s of dead watch polls between step POSTs (92s episode vs ~27s after). When a supervision branch reads a driver marker, require `rs.driver_id !== driverToken` — the same driver's next step POST renews the lease; the watch path is only for *other* drivers. Fixed `6c7c0b4`.

- `admin-data` list/get applies an explicit `account_id IN <accessible>` filter *before* RLS — it is the only tenancy guard for machine principals on `adminDb`, but it can also hide rows RLS would have returned. Symptom seen on AO prod: a member's KB list was empty because the 42 `ao_kb_shared` artifacts live on `spine-system` (platform scope) and the filter excluded that account outright. The fix mirrors the `items_access` platform branch inside `applyAccountScope`/`assertRecordAccess` (items only, reads only — writes stay account-confined). When "RLS says they should see it but they don't," check the explicit filter, not just the policy. Fixed `53b6df1`.

- PostgREST `data->>field` extractions land as **top-level columns** named `field`, not nested under `data`. `.select('data->>stage, account_id')` then reading `row.data?.stage` silently yields `undefined` — the admin-funnel/admin-signals/admin-install-funnel dashboards rendered `unknown`/`NaN` for every extracted field until fixed in `5abdcbd`. Read `row.stage` (or alias `stage:data->>stage`). Same class: nested joins (`accounts`, `people`, `role`) arrive as **arrays** in generated types — normalize with `Array.isArray(x) ? x[0] : x`.
- `admin-signals`, `admin-funnel`, `admin-install-funnel` export `metrics`/`audit`/`exportData` but **no `handler`** — they are dormant modules, not live endpoints, and 502 `Runtime.HandlerNotFound` on a direct `/api/<name>` hit. Their reference pages say the same; don't treat the 502 as a regression.
- Unverified report (never reproduced, environment deleted): `netlify dev` proxy allegedly dropped `Authorization` headers on `/api/*` requests — from the Jason's Hikes exercise on a nonstandard port setup. `_redirects` shouldn't be in the dev path at all per the install guide. If an authed request loses its token only under `netlify dev`, check the rewrite layer before blaming middleware. (Closed 2026-11-23: never reappeared on a clean 0.9.0 install.)
- `import.meta.glob` in `CustomAppLoader` snapshots `custom/apps/*/index.tsx` at dev-server start — an app created while `dev:netlify` runs stays invisible ("App not found") until the dev server restarts. Hit twice in the Jason's Hikes exercises; documented in `tasks/serve-public-content.md`.
- The dev SPA catch-all only bypasses **exact file paths** — `/welcome/` serves the SPA (and its login redirect), `/welcome.html` serves the static file. Public pages must live at real file paths in project-root `public/`. Hit in Jason's Hikes; documented in `tasks/serve-public-content.md`.
- `notifications` RLS is **account-wide for reads**: `notifications_account_read` (migration 050) grants every member `account_id IN get_accessible_accounts(...)` alongside the person-scoped `notifications_recipient_read`. A notification UI that doesn't filter `person_id = <caller>` shows the whole account's inbox — the data crosses the wire; a render-side filter is cosmetic. Jason's Hikes hit this; docs corrected in `notifications.md`, dedicated admin/audit policy is an open follow-up.
- An app `route_prefix`/`routes` entry claiming `/admin` (or `/login`, `/register`, `/forgot-password`, `/auth/*`, `/api`, `/spine-framework/*`) silently loses to core — the seeded `admin` app owns `/admin` and the sealed router claims the rest before app prefixes. `validate-app` now rejects/warns on these; Jason's Hikes hit `/admin` before the check existed (`/community-admin` was the workaround).
- A bare **502 with "no response" on an API call is usually the ~6 MB response cap, not a crash.** Netlify logs show `LAMBDA_RUNTIME Failed to post handler success response. Http response code: 413` — `select('*')` list handlers returning JSONB blob columns (`payload`, `response_body`, `input_data`, `output_data`, `result`, `trigger_data`) cross it silently as data grows. Hit on `deliveries` + `pipeline-executions` on AO prod (Dec 2026); fixed `ce1680b5` — list endpoints select slim columns, `get` keeps `*`. Rule captured in `docs/agents/performance.md` anti-pattern 7.
