---
describes:
  commit: e271544
  version: "0.6.1"
  note: "one-off 2026-10-25 admin-surface audit; point-in-time, kept for findings context"
kind: audit
---

# Spine Framework Admin Audit (Phase 1 capture complete; Phase 2 fixes in progress)

- Audit date: 2026-10-25
- Scope: `http://localhost:8888/spine-framework/admin`, backing Netlify functions, and Supabase project `jyanuujwuuxhklpusssy` (schema `public`)
- Method: Puppeteer drive of the live UI (as `kpettit851@gmail.com`, system admin) with fetch timing + console capture, Supabase MCP (schema, row counts, Postgres logs, performance advisors), and direct code reading
- Excluded by request: CIL as a source of documentation. CIL UIs are still audited as UIs.
- Status: Phase 1 (capture) made no changes. Phase 2 (fixes) started 2026-10-25: source files changed and migration 069 applied, all uncommitted (see section 10). Phase 3 = documentation.
- Last re-verified in the browser: 2026-10-26 (Types, Security, Executions, Timers, Integrations, sidebar, runtime deep link, Logs, Observability dashboard, API Keys list/create/detail).
- Tracking: every finding has an ID. Update the `Status` column as work lands (`open` / `in-progress` / `fixed` / `parked` / `wontfix`). `parked` = deliberately deferred until after launch, with the reason recorded in section 11.

Evidence confidence labels used below:
- **Verified** = reproduced in UI/API/DB, or confirmed directly in code
- **Hypothesis** = plausible cause, not yet proven; check named in the item

---

## 0. Executive summary

| Goal | Verdict |
|---|---|
| Do all current UIs work (list/detail/create/edit)? | **Phase 1 baseline: No.** After Phase 2: Timers, Integrations, Security blocklist, Pipeline Executions and the Types list now show data. Runtime UIs (Items, Messages and the rest) are hidden from nav and parked. Phase 1 baseline: Two core runtime entities (Items, Messages) cannot be opened or created. Timers is fully broken (HTTP 500). Integrations, Security blocklist, Pipeline Executions list show empty while data exists. Several stat cards are wrong. |
| Is it performant (no "looks stuck")? | **No.** 14 screens measured in 1.3 take >3s to settle; worst are CIL graph 24s, Logs 17.7s, Observability dashboard 13s, CIL dashboard (cold) 11s. Some screens show a blank or "No data" state during multi-second loads. Postgres is throwing a repeated error on nearly every request. |
| Is there proper documentation? | **Partially.** A large, well-structured tree exists under `docs/spine-framework-documentation` (~3.3k lines), but: nothing documents the admin UI itself, 30 of 47 functions have no reference page, in-UI "Page instructions" are generic boilerplate, and quickstart/README/env docs contradict each other (one recommends putting the service role key in a `VITE_` variable). |
| Can a new dev/Devin self-serve on a virgin install? | **Not reliably.** Install paths conflict, login is blocked for automation by enforced Turnstile, several config primitives needed by custom apps have no admin surface, and the admin UI misleads (empty states that hide errors). |

Top items to fix first (all Verified). Done in Phase 2: F-003, F-004, F-005, F-006, F-007, F-008, F-009, F-010, F-035, F-036, F-038, F-039, F-040, F-041, F-042, P-015, S-001, S-003, plus the 2026-11 UI pass (F-011, F-012, F-013, F-015, F-016, F-018, F-019, F-020, F-022–F-025, F-029, F-032). Parked: F-001, F-002 (and F-014, F-027, F-031, F-033, F-034). Still open: F-045 (CIL tooling), P-001, P-003 to P-014 (plus the migrate dry-run bug and Demo's ledger drift noted inside F-035). F-047 and F-048 were found during the 2026-11 browser sweep and fixed the same day (verified live via session PATCHes). F-049 (dead `view_config` column breaking every Types save/create) was found on the follow-up form-click pass and fixed the same day — after which every mutating config screen was verified end-to-end with real Save/Create clicks (all 200s). F-046 (CIL markers rendered inside JSX on 9 admin pages) fixed 2026-11 — markers relocated to after each component's closing brace; verified live with zero DOM leaks and no `validateDOMNesting` warnings. F-043 (the chunker defects behind F-046) and F-050 (blocking `alert()` validation UX) fixed 2026-10-30 — see register rows for root-cause and verification detail.

---

## 1. Findings register

Severity: **Critical** = core function unusable or secret exposure; **High** = wrong data / major UX trap; **Medium** = degraded/inconsistent; **Low** = polish.

### 1.1 Functional defects

| ID | Sev | Area | Finding | Evidence | Status |
|---|---|---|---|---|---|
| F-001 | Critical | Runtime > Items | Item detail and Item create show "Error: Failed to load record or schema". Items cannot be viewed, edited or created from admin. | Reproduced via `/runtime/items/:id` and `/runtime/items/new` | open; **parked: hidden from nav, revisit post-launch** (detail fallback was built then reverted; see 10 and 11) |
| F-002 | Critical | Runtime > Messages | Same failure as F-001 for Messages. | Reproduced | open; **parked: hidden from nav, revisit post-launch** (detail fallback was built then reverted; see 10 and 11) |
| F-003 | Critical | Configs > Timers | Timers list returns 500; UI shows "No timers found / 0 / 0%" (error swallowed, looks like empty state). Server error: `lambdaFunc[lambdaHandler] is not a function`. Root cause (Verified in code): `.framework/functions/timers.ts` exports `list/get/create/update/remove` but has no `export const handler` (triggers.ts and pipelines.ts do). Entire Timers function is unreachable, so Timers detail/create/edit are also non-functional. | `GET /api/timers?action=list` -> 500; grep for `export const handler` | fixed (handler added) |
| F-004 | High | Root cause for F-001/F-002 | `useListSchema` calls `/api/types?kind=${kind}&limit=1` with no `action=list`; server defaults to `get` and returns 500 `"Type ID is required"` (Verified for kind=item/message/thread). `useSchemaRecord` correctly uses `action=list`. Items list page fires this failing call on every load. Hypothesis (not yet proven): this is why detail/create schema load fails for Items and Messages, while Accounts/People/Threads/Watchers/Links work. Check: fix the call and re-test F-001/F-002. | `src/hooks/useListSchema.ts:152`; API replies | fixed (hook call), reclassified: not the root cause of F-001/F-002 |
| F-005 | High | Configs > Integrations | List shows 0 integrations; DB has 2 active rows; API `integrations?action=list` also returns 0. Stat cards 0/0/0/0. | DB `integrations` count=2 active=2, API n=0 | fixed (list/get use adminDb for system admin) |
| F-006 | High | Security | "Active blocklist" shows "No active blocklist entries" while DB has 12 active (not revoked/expired) `security_blocklist` rows. Two calls take 2.9s and 4.9s. | DB count vs UI | fixed (UI envelope unwrap) |
| F-007 | High | Observability > Executions | Stats card says 635 total / 635 completed, but the list shows "No executions found". | UI | fixed (UI filter) |
| F-008 | High | Observability > Logs | `get_log_stats` fails with `canceling statement due to statement timeout` (9.6s, 500). Summary cards then show Event Types 0 / Errors 0 / User Actions 0 though 147,968 events exist. Stats and list calls are each issued twice. | `GET /api/logs?action=stats` Root cause VERIFIED 2026-10-26 (EXPLAIN ANALYZE against the system account: 92,853 of 148,658 log rows): `get_log_stats` runs two unbounded scans of the whole account history on every call. Statement 1 (counts) takes 10.5s; statement 2 (`array_agg(DISTINCT level/source/source_type)` with no date filter at all) takes 16.3s; total about 27s, above the request statement timeout, hence the 500. The planner reads `idx_logs_level` and filters by account. Adding a 24h date window to statement 1 drops it to 18ms, but statement 2 ignores the date range, so a UI-only default date range is not enough. Not a missing-index problem alone: both statements are O(rows in account) by design. | `get_log_stats` function body; EXPLAIN | fixed 2026-10-26. DB: migration `069_log_stats_window.sql` replaces `get_log_stats` (same signature; both statements honor the date window; default window 7 days when no `p_date_from`): 24h window 169 ms, default 7d 1.8s, down from about 27s. UI: `LogsPage` defaults From to the last day and fetches once per change instead of twice. Browser result: settle 17.7s -> 5.1s, stats 200, cards populated (908 events, 2 event types). Retention purge (option C) done 2026-10-26 after your exact confirmation, see F-036 and 13. After the purge the default-window `get_log_stats` call takes 0.32s |
| F-009 | High | Observability dashboard | `GET /api/logs?action=account&event=threshold.breached&limit=5` -> 500 after 11.9s. "Active Pipelines 0" while 10 pipelines are active. | UI/network; `logs.ts:75-103`; EXPLAIN | fixed 2026-10-26 (UI only, option A of 14): `ObservabilityDashboard` now passes the selected date range on the `threshold.breached` request, so the query is bounded by `created_at` and stays fast as `logs` grows; card renamed per F-038. Optional DB index (option B) NOT added; not needed with the date filter. Root cause as verified: two separate causes. (1) 500 / 11.9s: the `threshold.breached` branch of `listAccount` filters `span_name = 'threshold.breached'` with `count: 'exact'`, no account filter for system admins and no date filter (the dashboard sends none). `logs` has no index on `span_name`, and no such rows exist (0 of them), so Postgres walks `idx_logs_created` backwards and discards every row: O(table). At 148k rows that took about 11.9s; after the purge (12,465 rows) the same query is 70 ms, so it will return as `logs` grows. (2) "Active Pipelines 0" is a mislabel: the card shows `pipelineStats.length`, the number of pipelines that had executions in the selected window (`ObservabilityDashboard.tsx:366-367`). Last execution was 2026-10-23, so a 24h window has none. It is not a count of active pipelines (10 are active) |
| F-010 | High | Configs > Types list | Total shows 50; DB has 88 (86 active). List is truncated at 50 with no pagination, so 38 types cannot be reached. "Fields" column and "Total Fields" card show 0 for every type, but the detail page of the Account type shows 14 fields. | DB `types`=88; UI | fixed (limit=500, design_schema field count); inactive types still hidden by server |
| F-011 | Medium | Configs > Apps | "Total Items" and "Total Users" cards show 0. Resource chips ("items", "users") are static. | UI | fixed 2026-11: verified `get_account_apps` returns no item/user counts; cards replaced with real stats (Total/Active/System/Custom Apps) and dead slug column replaced with `source` |
| F-012 | Medium | Configs > Pipelines / Triggers | "Last Run" is "Never" on all rows while the header says "Runs Today 32" (pipelines) / "Executions Today 47" (triggers). Duplicate pipeline names (`auto_embed_on_publish` twice, for different apps) with no app column to disambiguate. | UI | fixed 2026-11: PipelinesPage rewritten — real last-run via `/api/pipeline-executions`, App column added for duplicate names, real "Runs Today" via stats `date_from`, console.log dumps removed. TriggersPage same treatment |
| F-013 | Medium | Configs > Prompts | "Default 0" card though 13 prompts exist (column `is_default` does not exist in table; card may be dead). | DB columns | fixed 2026-11: verified `prompt_configs` has no `is_default`/`prompt_type`/`category` columns; dead card/badge/column/filter replaced with real `is_system` and `output_mode` |
| F-014 | Medium | Runtime lists | Items list shows only `id` and `created_at` (no title/type/status). Threads list "Title" is blank/"-" for all rows. Links list is dominated by 6.7k `cil_chunk` links. Titles read "New Peopl", "New Item_progres", "Item_progress" (broken singularize/humanize). Each runtime list also issues a redundant `limit=1` call. | UI | **parked: hidden from nav, revisit post-launch** |
| F-015 | Medium | List -> detail navigation | 11 places use `window.location.href` instead of the router, causing a full page reload (re-boot of auth + app registry) on every row click: Types, Roles, Prompts, Integrations, API Keys, Pipeline Executions lists; runtime DataDetailPage (after save/delete); `DataHeader` "New"; `AdminListPage` "New". | grep | fixed 2026-11: all nine call sites switched to `useNavigate` (Types/Roles/Prompts/Integrations/APIKeys/PipelineExecutions pages, DataDetailPage save+delete, DataHeader New, AdminListPage New with `onNewClick` preserved). `ProtectedRoute`'s redirect left as-is (cross-app) |
| F-016 | Medium | Quick Create | Sidebar "Quick Create" button has no handler (Verified: only occurrence is the JSX in `AdminSidebar.tsx`). | code | fixed 2026-11: inert button removed from `AdminSidebar` rather than shipping a dead control |
| F-017 | Medium | Detail/edit consistency | Pattern differs by entity: Types/Apps/Pipelines/Triggers/AI Agents = read view + Edit button; Roles and Prompts open directly into an edit form (Update/Cancel); API Keys detail is read-only with no edit or revoke control. Pipelines has Pause; others do not. | UI | partial 2026-11: API Keys detail gained a working Revoke control (POST `action=revoke`, confirm dialog, navigates back). Roles/Prompts still open directly into the edit form — left as-is since it is functional; normalizing read+edit-toggle across all entities deferred |
| F-018 | Medium | Create forms | Pipelines, Triggers, AI Agents, Timers, Prompts, API Keys require pasting a raw "app UUID" (no app picker). Triggers/Timers ask for "Pipeline to invoke" as free text (no pipeline picker). Roles `record_permissions` and Types `design_schema` are raw JSON textareas with no field builder or validation preview. Types "Create" page heading reads "Create New Item". | UI | fixed 2026-11: new shared `EntitySelect`/`AppSelect`/`PipelineSelect` (`components/admin/EntitySelect.tsx`, wraps NativeSelect, fetches `/api/apps` / `/api/pipelines`, keeps unknown values selectable); swapped in on Pipeline/Trigger/Timer/AIAgent/PromptConfig/APIKey detail forms. Live invalid-JSON indicators added under Roles permissions and Types design_schema/view_config textareas. "Create New Item" heading already reads "Create Type" |
| F-019 | Medium | Types edit | Edit form exposes `design_schema` and `view_config` only; `validation_schema` is neither shown nor visibly regenerated, although AGENTS.md requires it be generated from `design_schema`. Hypothesis: server regenerates on save. Check: edit a throwaway type and read the row. | UI + AGENTS.md | fixed 2026-11: hypothesis CONFIRMED in code — `types.ts` update regenerates `validation_schema = generateValidationSchema(design_schema)` whenever design_schema changes (same in create). UI now requests `include_schema=true` and displays the generated schema read-only on the detail view |
| F-020 | Medium | Error handling | No React error boundary in the admin app (only `CustomAppLoader` has one). An exception on CIL ingest page (`FlexiblePipelinePage`, `Cannot read properties of undefined (reading 'map')`, triggered with an invalid project id) unmounted the whole app to a blank page until reload. | observed + grep | fixed 2026-11: new `components/ErrorBoundary.tsx` (class boundary with recoverable fallback) wraps the admin route tree inside `AppShell` in `apps/admin/index.tsx` — a page error now shows the fallback instead of blanking the app. NOTE: pass2 inserted a stray CIL[END] marker inside the file's JSX; corrected manually, verified chunk markers pair correctly |
| F-021 | Medium | Testing | Testing dashboard is read-only with copy "Trigger a test suite from the IDE". No way to run or define tests (`test_cases` has no UI). | UI | **parked: Testing nav group hidden from `AdminSidebar` 2026-11 (route stays mounted, deep links work); test-running UI is backlog for the next release** |
| F-022 | Low | 404 | Unknown admin route shows "Go to sign in" while authenticated. | UI | fixed 2026-11: shared `NotFoundPage` now links "Go home" to `/` — signed-out users still reach login via redirect |
| F-023 | Low | Console noise | Pages emit verbose `console.log` on every load (`PipelinesPage`, `TriggersPage`, `AIAgentsPage` dump arrays; Pipelines logs session/token existence and token length). Recharts width(-1) warning on Observability. React ref warning on `CILAgentPage` Textarea. Radix `DialogContent` missing Description (Create Alert). | console | fixed 2026-11: console.log dumps removed from Pipelines/Triggers/AIAgents/Timers pages; `debounce={50}` added to Observability ResponsiveContainers (suppresses the width(-1) mount warning); `Textarea` converted to `forwardRef` (kills the CILAgentPage ref warning); `DialogDescription` added to both CILProjectsPage dialogs. `FlexiblePipelinePage` debug logs left (orphan-adjacent dev page) |
| F-024 | Low | Dead/test routes | Nine test/demo pages are routed in the production admin app: `test/ui, minimal, incremental, extended, select, designed, properly-designed, integrated, simple`. `CILIngestionPage.tsx` (1,449 lines) is not routed (orphan). | `apps/admin/index.tsx` | fixed 2026-11: all nine lazy imports + `test/*` routes removed from `apps/admin/index.tsx` (page files remain on disk, unreferenced). `CILIngestionPage.tsx` still orphaned — separate cleanup decision |
| F-025 | Low | CIL | Files list capped at 500 of 1,313 files; "Project ID" is a free-text field on CIL Search. | UI | fixed 2026-11: `CILFileListPage` now pages `admin-data` (limit=500 + offset loop) until the full set is fetched; `CILSearchPage` free-text project field replaced with a Select populated from `/api/cil-project?action=list` |

### 1.2 Security / data exposure

| ID | Sev | Finding | Evidence | Status |
|---|---|---|---|---|
| S-001 | High | Traced 2026-10-26 (values not printed). The create path (`api-keys.ts:179-217`) stores only `key_prefix` and `key_hash`; it does NOT write `key_value`, and the raw key is returned once. The legacy `key_value text` column was added by migration 020 and no `_shared` code reads it. Rows that still have it: (a) `devin embed regen (temp)`: 52 chars starting `spk_`, matches its `key_prefix` `spk_a19f`: a PLAINTEXT SECRET, active, rate limit 100000/min, inserted outside the app path; (b) `spine-workbench-mcp`: 80 chars starting `pbkd`, looks like a PBKDF2 hash string, not a raw key (not verified further); (c) `Spine Framework MCP`: null. Exposure: `list` and `get` use `select('*')` and return `key_value`; `APIKeyDetailPage.tsx:276` renders it. Severity lowered from Critical: one live plaintext secret, readable by anyone allowed to read `api_keys` (system admins always). Fix options need approval, see 14. | `api-keys.ts`; migration 020; DB (lengths and prefixes only) | fixed 2026-10-26 (approved options 1-4, see 14 Outcome). Code: `omitSecretFields` strips `key_value` in `list`, `get`, `revoke` (1 unit test file, 4 tests). UI: Key Value block removed from `APIKeyDetailPage`. Data: `key_value` set to NULL on the 2 rows that had it; `devin embed regen (temp)` deactivated (not deleted). Verified after the change: API list returns no `key_value`; `key_hash` of both active MCP keys is well-formed `pbkdf2$100000$...` and matches the raw keys in the local MCP config; the `spine-framework` MCP authenticates through `localhost:8888` (`spine_cil_test_auth`, `list_projects` OK). The `pbkd...` value in `spine-workbench-mcp.key_value` was a stray copy of its `key_hash`. The exposed `spk_a19f` secret should be treated as burned (rotate if it was used anywhere). Follow-up F-040 (`key_hash` also stripped) |
| S-002 | High | Login for automation: Turnstile is enforced twice (button disabled without token, and Supabase Auth rejects password grants without a captcha token). Real site key in `.env`. Good for security; but it means no agent or CI can use the form. A documented, supported test-login path is missing. | UI + auth endpoint | fixed — `npx spine-framework bootstrap` (`.framework/cli/commands/bootstrap.ts`) now provisions the first `system_admin` (same columns `handle_new_auth_user` writes) and mints a `sk_` key entirely CLI-side; `--email`/`--password` additionally creates a confirmed auth user via `auth.admin.createUser` for UI login, idempotent skip when an admin already exists, `--scope` narrows the key (default `*:*`). Raw key printed once, PBKDF2 hash stored. Docs+engineering resolved: documented in `guide/01-install-and-first-run.md` + `reference/cli.md`; 9 tests in `tests/unit/bootstrap.test.ts`. Turnstile still guards browser auth pages as designed |
| S-003 | Medium | A stale key named "devin embed regen (temp)" is active with 100000/min rate limit. | UI | fixed 2026-10-26 (key `devin embed regen (temp)` deactivated via approved data change; row kept, reversible. Any script still using `spk_a19f...` will now fail auth; issue a new key if one is needed) |
| S-004 | Medium | Docs recommend `VITE_SUPABASE_SERVICE_ROLE_KEY` (quickstart.md:48, environment-variables.md:34,77, security-audit-checklist.md:22). Any `VITE_` variable is bundled to the browser. | docs | open |

### 1.3 Performance (screen settle time, localhost, warm unless noted)

"Settle" = time until network idle and DOM stable. Anything over ~3s with no skeleton reads as "stuck".

**Decision 2026-11: all remaining P-xxx items go to the performance backlog — not launch-blocking.** P-002, P-003 and P-012 were already improved indirectly (F-008, F-009, F-007); the rest need triaged core-fn/DB work (query optimization, pagination, the 23 unindexed FKs and 87 unused indexes flagged by the Supabase advisor — including a `logs.span_name` index that would finish F-030).

| ID | Screen | Settle | Slowest call | Notes |
|---|---|---|---|---|
| P-001 | CIL project graph | 24.2s | `cil-graph get_project_graph` 10.5s | |
| P-002 | Observability > Logs | 17.7s | `logs?action=account` 7.4s, `logs?action=stats` 17.3s (500) | 148k rows in `logs`; duplicate calls |
| P-003 | Observability dashboard | 13.0s | `logs ... threshold.breached` 11.9s (500) | five metric calls 3.7-4.0s each; P95 latency card shows 4908ms |
| P-004 | CIL project dashboard (cold) | ~11s | `cil-embeddings status` 10.6s | |
| P-005 | CIL files | 9.8s | `cil-project get` 8.3s | |
| P-006 | KB > Embeddings | 6.8s | `embeddings list` 6.3s | shows 100 of 21,816 |
| P-007 | Runtime > Links | 5.6s | 5.5s x2 | 6.7k rows | **Parked: runtime UIs hidden from nav; revisit post-launch.**
| P-008 | Security | 5.2s | 4.9s | |
| P-009 | Configs > Deliveries | 5.0s | 4.5s | 100 of 15,330 |
| P-010 | Runtime > Items | 5.3s | 3.1s | plus failing call (F-004) | **Parked: runtime UIs hidden from nav; revisit post-launch.**
| P-011 | AI Agents list | 4.4s | 3.8s | 13 rows |
| P-012 | Pipeline executions | 3.8s | 3.4s | returns nothing (F-007) |
| P-013 | Types list | 3.2s | 3.0s | 50 rows only |
| P-014 | Integrations list | 2.8s | 2.6s | returns nothing (F-005) |

Other timing notes:
- Lists of 9-22 rows from config tables take 0.7-3.8s with high variance (first-hit cold start vs warm).
- Postgres log: repeated `ERROR: invalid input syntax for type uuid: "spine-framework"` (and `"workbench"` from a prior session), about 20 times in ~15 seconds of navigation. Verified: client sends `x-app-id: <route-segment>` (a slug) in `src/lib/api.ts:351-359`; server passes it raw as `ctx.appId` (`middleware.ts:431`), and `logging.ts:513` plus `middleware.ts:531/690` write it into an `app_id` field. Hypothesis (not proven): one of these hits a uuid-typed column/filter. Check: trace which statement produces the error. Impact: every admin request produces a DB error and logs have `app_id` NULL for all 74 rows in the last two hours.
- Performance advisor (Supabase): 23 unindexed foreign keys (including `logs.fk_logs_app`, `logs.fk_logs_person_id`, `logs.fk_logs_created_by`, `logs.fk_logs_type`), 87 unused indexes. Relevant to the `logs` timeouts (F-008).

### 1.4 Documentation findings

| ID | Sev | Finding | Status |
|---|---|---|---|
| D-001 | High | No documentation of the admin UI: no page-by-page guide, no mapping of screens to functions and tables. `docs/spine-framework-documentation` has no "admin" section. The only admin inventory (`.framework/docs/admin-routes.md`) is stale: uses `/admin/data/*` and `/admin/configs/*` paths, lists components that do not exist (`AccountsPage`, `PeoplePage`, `ItemsPage`, `AccountTypesPage`, ...) and omits Observability, CIL, KB, Security, Invites, Testing. | open |
| D-002 | High | 30 of 47 Netlify functions have no reference page under `reference/functions/` (verified by file count 2026-10-26): admin-funnel, admin-install-funnel, admin-signals, apps, cil-agent-ingest, cil-agent, cil-callmap, cil-config, cil-context, cil-doc, cil-embeddings, cil-graph, cil-ingest, cil-pipeline, cil-project, cil-validate, debug-auth, deliveries, eval-harness, integration-outbound, integration-routes, integrations, kb, pipeline-runner-background, prompt-configs, roles, security, system, timers, trigger-scheduler. Only 17 functions are documented; `reference/functions/` has 19 files because it also holds `index.md` and a `webhooks.md` with no matching function. | open |
| D-003 | High | Install instructions conflict: root README (`npx spine-framework init`, `.env.example`, `SUPABASE_ANON_KEY`), quickstart.md (`npm install spine-framework@next`, manual `cp -r`, `.framework/.xenv.example`, `VITE_SUPABASE_*`). A new dev cannot tell which is canonical. | open |
| D-004 | High | `VITE_SUPABASE_SERVICE_ROLE_KEY` recommended in docs (see S-004). | open |
| D-005 | Medium | In-UI "Page instructions" are generic boilerplate. Types, Triggers and Logs share identical text ("shows all records... create new records"), including for read-only Logs. | in-progress 2026-10-29: built per section 15 — `PageInstructions` rewritten as `Sheet` slide-out loading `.framework/src/instructions/<entity>.md` via Vite `?raw` glob; `AdminListPage` gained `pageKey`; 42 call sites migrated, 11 config md files authored; boilerplate deleted. Unit tests pass; browser verification pending |
| D-006 | Medium | `custom/README.md` documents directories that do not exist (`components/`, `functions/`, `.devin/`); actual: `apps, migrations, npm, tests`. | open |
| D-007 | Medium | Migrations: filenames jump 021 -> 032, 038 -> 042, 062 -> 064 with `archive/`; docs on migration ordering do not explain the gaps. Verify whether intentional. | open |
| D-008 | Medium | No documented way to log in for tooling (S-002), nor a documented "admin account creation / first system admin" flow beyond `VITE_SETUP_MODE` hint in code. Hypothesis: `SetupPage` covers it; not exercised. | open |
| D-009 | Low | Strengths worth keeping: consistent frontmatter on all pages; primitives reference exists for 38 primitives (config/runtime/internal) with a standard structure; task guides for CRUD type, pipeline, scheduled job, webhook, AI agent, dashboard; `AGENTS.md` design-schema checklist is thorough. | n/a |

### 1.5 Findings added during Phase 2

| ID | Sev | Area | Finding | Evidence | Status |
|---|---|---|---|---|---|
| F-026 | Medium | Types API | `types` list always applies `is_active = true`, so inactive types (2 of 88) can never be listed in admin, and the page's "Active Only" filter and "Active Types" card are meaningless. Server default `limit` is 50 (the UI now asks for 500). | `functions/types.ts` list handler; DB 88 vs 86 | fixed 2026-11 (approved): `list` gained an `active` param (`all` = no filter, `false` = inactive only, default keeps active-only for existing callers); `get` and `update` no longer gate on `is_active` (the update gate also made inactive types un-reactivatable — real bug; `getBySlug`/`create`/`remove` kept active-only for runtime resolution + soft-delete semantics). TypesPage fetches `active=all`, so the filter, badge and card are now real. Verified live: `active=false` returns the 2 inactive types; PATCH on an inactive type succeeds |
| F-027 | High | Runtime > create (all entities) | `/runtime/:entity/new` shows "Error: Failed to load record or schema" for every entity on a clean load. With no record loaded `DataDetailPage` has no schema to build a form from. Corrects earlier "Create OK" results (test artifact: SPA state reused from a previous detail page). | clean load of `/runtime/accounts/new` | parked (see 11) |
| F-028 | Medium | Integrations | Only `list` and `get` were switched to the system-admin client. `create`, `update`, `remove` still use the RLS-scoped client, which hides rows with `account_id` NULL. Hypothesis: admin cannot edit or delete the 2 system integrations. Check: attempt an update on one (needs approval, it writes shared data). | `integrations.ts`; RLS policy `integrations_access` | fixed 2026-11 (approved): `create`/`update`/`remove` now use `adminDb` for system admins (same pattern as `list`/`get`). Verified live: PATCH on `generic-http` (account_id NULL) returned 200 — previously invisible to `ctx.db` under RLS |
| F-029 | Low | Pipeline Executions | List API returns no pipeline join or name, so the Pipeline column shows the first 8 characters of `pipeline_id`. | API payload keys | fixed 2026-11 (UI-side): verified the API returns `select('*')` with no join; page now fetches `/api/pipelines?action=list` and resolves names client-side via an id->name map (search uses the resolved name too). Server-side join left for a future core-fn change |
| F-030 | Medium | Security | `flagged_accounts` takes about 11s (was 4.9s in Phase 1). The page shows "No security signals yet"; not verified against `logs` whether that is accurate. | timing; UI | fixed 2026-11 (approved): empty state VERIFIED accurate — zero `security.rate_limit_exceeded`/`injection_detected`/`registration_blocked` rows in `logs` (emitters exist in rate-limit.ts, security.ts, ai-agents.ts; none fired; only `security.blocklist_revoked` x12, a different event). Root cause of 11s: no `span_name` index, so zero-match scans walk the whole table. Added a 30-day `started_at` bound (matches retention) — 11s to 7.6s live. Residual: ~4s is middleware/audit overhead on every call (a trivial `blocklist` call takes 3.9s) plus the still-unindexed span_name scan over the 30d slice; a partial index `logs(started_at) WHERE span_name LIKE 'security.%'` would take it to ms — parked with the performance backlog |
| F-031 | Medium | `marketplace` app | `marketplace_app` type has no `default_list` or `default_detail` view, so the generic renderer has nothing to render. App removal is parked (see 11). | DB | parked (removal decision in 11) |
| F-032 | Low | Dead code | `components/layout/Sidebar.tsx` lists runtime links including `/runtime/person-types`, which is not a route or entity. The admin app uses `AdminSidebar`; not verified whether `Sidebar.tsx` is used anywhere. | grep | fixed 2026-11: dead `person-types` nav entry removed from `Sidebar.tsx` |
| F-033 | Medium | Tests | No automated test covers any admin page, `useListSchema`, or the `timers`/`integrations` handlers changed in Phase 2. | grep of `.framework/tests` | parked 2026-10-27: will become a test-suite sprint of its own |
| F-034 | Low | Untested writes | Timers create/update/toggle/remove (handler now live) and Integrations detail were not exercised. | n/a | parked 2026-10-27: folds into the test-suite sprint (F-033) |
| P-015 | High | admin-data log write / `x-app-id` | Root cause VERIFIED 2026-10-26 by controlled probe (unique slugs in the header, then Postgres log): only `/api/admin-data` with an `x-app-id` header produced `invalid input syntax for type uuid: "<slug>"` (1 error for 1 call). The same header on `/api/roles` and `/api/types` produced no error; `/api/admin-data` without the header produced none. Cause: `logAdminDataOperation` (`_shared/logging.ts:513`) inserts `app_id: ctx.appId` into `public.logs.app_id` (uuid, FK to apps), but `ctx.appId` is the raw slug from the header (`middleware.ts:431`; the browser sends the first URL path segment, `src/lib/api.ts:351-359`). The insert is wrapped in try/catch (`console.error`), so the admin-data operation log row is silently dropped. Consequence: no `logs` row has ever had `app_id` set (0 of all rows), and for every browser request carrying the header (admin, and custom apps such as `demo`, `answer-once`, `workbench`) the `admin-data.*` timing logs are lost. Rows with source `admin-data` exist only for calls without the header (23 in 10 days). Fix options need your approval, see section 13. | Postgres log probe; `logging.ts:513`; DB counts | fixed 2026-10-26 (option B: `resolveAppUuid`, 5 min cache). Verified: admin-data calls with `x-app-id` of `spine-framework`, an unknown slug and `demo` all now write a log row; `demo` resolves to the demo app uuid; the other two store null (no app row with that slug). 5 unit tests added. Side effect as predicted: with global log levels `timing,errors`, every admin-data call now writes a row, so `logs` will grow faster (F-036) |
| F-035 | High | Migrations / CLI | The `_spine_migrations` ledger is out of sync with the files: 7 migrations in `.framework/migrations` are NOT recorded (`062_send_email_action`, `063_answeronce_transactional_email`, `064_episode_leases`, `065_execution_tables_updated_at`, `066_episode_steal_thread_merge`, `067_episode_lease_stale_steal`, `068_cron_schedule_timer_rpcs`). At least some of their objects already exist in the DB (for example `episode_leases`), so they were applied by another route. `migrate` (non-dry-run) would try to apply all 7 to the shared DB. Also `migrate --dry-run` prints ALL 66 files, not only pending ones, although the docs say it shows pending migrations. Because of this, migration 069 was applied via SQL plus a ledger row instead of the CLI. UPDATE 2026-10-26, re-checked read-only against the DB and the repo. `migrate` reads BOTH `.framework/migrations` and `custom/migrations`, so the seven unrecorded files are right as listed: framework `062_send_email_action`, `064` to `068`, plus custom `063_answeronce_transactional_email` (an earlier correction of mine that dropped 063 was wrong: it lives in `custom/migrations`). The ledger tail is `060`, `061`, `062_answeronce_record_permissions.sql` (a real file in `custom/migrations`, recorded), `069`. Two files share the prefix 062 (framework send_email, custom answeronce); the unique key is the filename, so they do not collide. Effects present in the DB: `064` (episode lease functions), `065` (`updated_at` on `logs`, `observability`, `pipeline_executions`), `066`/`067` (`acquire_episode_lease`, `merge_thread_data`). Effects ABSENT: `062_send_email_action` (no `actions` row with slug `send_email`), custom `063_answeronce_transactional_email` (no `transactional-email` row in `integrations`; only `generic-http` and `openai` exist) and ALL nine functions of `068_cron_schedule_timer_rpcs` (`get_due_schedules`, `get_due_timers`, `update_schedule_after_run`, `update_timer_after_run`, `validate_schedule_creator`, `get_error_rate`, `get_latency_percentiles`, `get_pipeline_stats`, `cleanup_old_logs`). Consequence: `system-cron.ts`, which `trigger-scheduler` runs every minute when deployed, calls those RPCs, so scheduled actions, timers, threshold metrics and the daily log cleanup cannot work against this database (not executed; verified only that the functions do not exist in schema `public` of this project). | `migrate.ts` (dry-run path never reads the ledger); ledger and `pg_proc` queries | fixed 2026-10-26: three-way DB comparison done (Demo `mgkurpvwupxvwkujqjqc`, Answer Once `civwbyzxmnxxtaokxzxq`, dev `jyanuujwuuxhklpusssy`). Both working projects carry ALL the missing objects; AO's ledger is the clean reference (Demo's ledger has the same drift — its 068 functions exist but the row is missing, and it records two 063 files). Dev's `acquire_episode_lease`/`heartbeat`/`release`/`record_trigger_fire`/`merge_thread_data` are byte-identical to AO's (same md5 of `pg_get_functiondef`). `pg_cron` is not installed on any project; the only scheduler is Netlify `trigger-scheduler` -> `system-cron.ts` -> these RPCs. APPLIED to dev via `docs/audit/f-035-reconcile.sql` (all three parts, one transaction each): framework 062 verbatim, custom 063 verbatim, 068 verbatim, plus ledger rows for `062_send_email_action`, `063_answeronce_transactional_email`, `064`-`068`. Post-checks all passed: 9 cron functions present, `send_email` action = 1, `transactional-email` integration = 1, ledger tail = `062_answeronce`, `062_send_email`, `063_answeronce`, `064`-`068`, `069`. Demo and AO were NOT touched. Still open inside this finding: `migrate --dry-run` lists all files instead of pending ones (CLI bug), and Demo's ledger drift (its missing 068 row) — separate fixes, do not edit Demo without a fresh decision |
| F-036 | Medium | logs volume | Now that admin-data operation logs are no longer dropped (P-015 fix), every admin-data call writes one `logs` row at the current global levels (`timing`, `errors`). `logs` is already 148,803 rows / 206 MB in 6 weeks (peak about 5.8k rows per day). Needs a retention decision. Today: 47,361 rows older than 30 days, 118,423 older than 14, 136,338 older than 7. `logs?action=cleanup` defaults to 90 days (would delete nothing now), uses the caller-scoped client (RLS) and returns every deleted id. | DB counts; `logs.ts:389-404` | fixed 2026-10-26: standing retention is 30 days, now enforced at all four call sites — `system-cron.ts` cleanupOldLogs `p_retention_days: 30` (daily 00:00 UTC via `cleanup_old_logs` RPC, which exists after the F-035 apply), `logs.ts` cleanup `days_to_keep = 30`, `observability.ts` cleanup `days = 30` plus `|| 30` fallback. CIL doc tags updated in the same edit; chunks re-synced, embeddings regenerated, docs valid. Takes effect on next server pick-up of assembled functions (deployed `trigger-scheduler` ticks get it immediately). The RPC default itself stays 90 on all three projects by design — callers pass 30; changing the DB default would drift from Demo/AO. One-time purge done 2026-10-26 (keep 7 days, batched SQL delete, all accounts, cutoff `2026-10-19 20:09:52+00`): 136,338 rows deleted in 14 batches of up to 10k, 12,465 remain, 0 older than the cutoff, no foreign keys point at `logs`. Irreversible; no export was taken. Disk size still reads 206 MB until autovacuum reuses the space (about 50k dead tuples; no VACUUM FULL run). Log LEVELS sub-decision: **deferred 2026-11** — global levels stay `timing,errors`; monitor volume next release and revisit if the post-P-015 write rate outpaces the 30-day purge |
| F-037 | Low | `get_log_stats` default window | The function now defaults to the last 7 days when no `p_date_from` is given. Callers: Logs page (always sends a date now), workbench observability (always sends a range), and the framework MCP observability tool (date optional, so its unbounded all-time stats become 7-day stats). The Logs page default is the UTC date of now minus 24h (date inputs have no time), so the effective window is 24 to 48 hours. | `logs.ts`, `custom_workbench-observability.ts`, `mcp/tools/observability.ts`, `LogsPage.tsx` | open (accepted behavior change; document in Phase 3) |
| F-038 | Low | Observability dashboard | "Active Pipelines" card counts pipelines with executions in the selected time window, not active pipelines (see F-009). Label is wrong or the data source is. | `ObservabilityDashboard.tsx:366-367`; DB | fixed 2026-10-26 (card renamed "Pipelines with runs", matches what is counted; a true active-pipeline count (option B) was not built) |
| F-039 | High | Configs > API Keys > Create | Creating a key from the admin UI never worked, for two reasons. (1) Server: `api-keys.ts` `create` inserted `app_id: app_id \|\| ctx.appId`, and `ctx.appId` is the route slug (`spine-framework`), so the insert failed with `invalid input syntax for type uuid` (HTTP 500, UI "Failed to create API key"). Same root cause as P-015. (2) UI: `APIKeyDetailPage` read `result.key_value` for the one-time key, but the server returns `raw_key` (`data.raw_key` in the envelope), so the key was never shown, and it auto-redirected after 3s. Found while verifying S-001 in the browser. | Browser repro: POST `/api/api-keys` -> 500; code | fixed 2026-10-26. Server: `app_id` now goes through `resolveAppUuid` (slug or uuid -> uuid or null). UI: reads `data.raw_key ?? raw_key`; "Save this key now" screen stays until the user clicks Done, which opens the new key's detail page. Verified in the browser: create returned 200 with `raw_key`, screen showed the key, Done opened the detail page with no Key Value row. The test key `zz-test-delete-me` was created for this check and deleted afterwards by id after your confirmation. Not covered by a unit test (F-033) |
| F-041 | Medium | Dev tooling | `netlify dev` serves functions from `.assembled/netlify/functions` (`netlify.toml [functions] directory`), a snapshot built by `scripts/assemble-functions.sh` (`npm run assemble:functions`), not from `.framework/functions`. Edits to `.framework/functions` do not take effect until the snapshot is rebuilt (a restart does it). This made the F-039 fix look ineffective on first retry. Second time this has caused confusion (see P-015). `.assembled` is git-ignored. | `netlify.toml`; stale `.assembled/.../api-keys.ts:184` still had the old line | fixed 2026-10-26 (decided: document only, no tooling change). Docs updated: troubleshooting.md (new row), quickstart.md and create-a-function.md notes: run `npm run assemble:functions` after editing functions while `netlify dev` runs. Update 2026-10-27: `.assembled` was observed containing the new 30-day constants immediately after a user restart of `netlify dev`, so a restart does rebuild the snapshot; the docs still only prescribe the explicit assemble step, which always works |
| F-042 | Medium | CLI | `buildCliContext` (`.framework/cli/context.ts:130-137`) authenticates `SPINE_CLI_API_KEY` with `.eq('key_hash', apiKey)`, i.e. it compares the raw key to the stored hash. Keys are stored as `pbkdf2$100000$salt$hash`, so a raw key can never match and CLI API-key login should always fail with "Invalid or inactive SPINE_CLI_API_KEY". Looks like a leftover from before keys were hashed. Found while checking whether the CLI needed `key_hash` from the API (it does not; it queries the DB directly). Hypothesis from reading the code: not executed. Check: run a CLI command with a valid key. | code | fixed 2026-10-26 (approved, implemented): `cli/context.ts` now looks the key up by `key_prefix`, selects `key_hash`/expiry, skips expired records, verifies with `verifyApiKey` (same path as `principal.ts`) and uses the key row id as the principal id (the old code also selected a nonexistent `principal_id` column). 4 unit tests (valid, wrong, expired, no rows) pass; `tsc` clean; CIL re-synced. Not yet exercised live against the shared DB |
| F-040 | Medium | API keys API | `list`, `get` (and now `revoke`) still return `key_hash` (the salted PBKDF2 hash) to the browser. It is not the secret, but it is offline-crackable material and the UI does not use it. Not changed: needs your decision. | `api-keys.ts` response shape; API payload keys include `key_hash` | fixed in code 2026-10-26 (approved): `omitSecretFields` now strips `key_hash` as well as `key_value` from `list`, `get` and `revoke`. Checked first: the admin UI never reads `key_hash`; the CLI (`cli/context.ts`) and `principal.ts`/`validate` read it straight from the DB, so no consumer needs it from the API; `validate` already returns only explicit fields. Unit tests: 5. Verified live 2026-10-26 after a restart (F-041): `GET /api/api-keys?action=list` (3 rows) and `action=get` return neither `key_hash` nor `key_value` |
|| F-043 | High | CIL tooling | `pass2` / `force_reprocess` mis-chunks TSX files. Observed 2026-11 across ~10 admin pages: (a) bogus chunks created from JSX text words (e.g. a chunk typed `type` named `and`), (b) `CIL[END]` markers dropped or placed inside JSX children (would render as literal text), (c) a reprocess STRIPS existing `CIL[DOC-*]` tags (`hash-api-key.ts` lost 79 doc lines, `timers.ts` 92). Deterministic — force-reprocessing a hand-fixed file re-mangles it the same way. Workaround used: fix markers by hand, then hash-sync without re-chunking. Root cause is in the ingest chunker's boundary detection; not fixed. | `cil-ingest.ts` / `cil-agent-ingest.ts` chunker; diffs on `TypeDetailPage.tsx`, `ErrorBoundary.tsx` | **fixed 2026-10-30**: three compounding defects in `cil-ingest.ts` pass2 — (1) `LANGUAGE_MAP` mapped `.tsx`→`typescript`/`.jsx`→`javascript`, so `ts.createSourceFile` ran with `ScriptKind.TS` and the TS parser mis-read JSX (component `line_end` landed inside markup); (2) marker insertion indexed the *mutating* `resultLines` with original line numbers while nested inner chunks (every `const` inside a component) were spliced first, shifting the parent's real `}` down — END markers landed mid-JSX (reproduced verbatim); (3) the force-reprocess blanking regex matched **all** `CIL[` lines, wiping `DOC-*` tags. Fixes: `.tsx`→`typescriptreact`, `.jsx`→`javascriptreact`; pass2 language gate widened + language now derived from file extension (stale stored `typescript` can't re-poison); insertion indexes computed once against pre-insertion lines and applied bottom-up (BEGIN applied first on index ties); blanking restricted to `CIL[BEGIN|END]` only, preserving `DOC-*`; blanked marker slots removed post-insertion (eliminates a +1-line-per-pass ratchet seen with stacked declarator chunks like `let jsDocStart, jsDocEnd`). Verified with a harness mirroring the real functions: 4 admin TSX pages + `cil-ingest.ts` — **0 markers inside JSX children (AST-verified), 0 bogus chunks, 535 DOC lines preserved, fully idempotent across 2+ reprocesses**. |
|| F-044 | High | CIL tooling | `cil_store_markers` (MCP path) WIPES generated doc fields for chunks whose docs are JSDoc rather than parsed inline `DOC-*` tags: the MCP's `mapAgentDocsToChunkData` in `mcp/tools/cil/pipeline.ts` emitted empty strings for absent tags, overwriting `macro`/`micro`/`vector_content` etc. The function-side copy in `cil-agent-ingest.ts` had already been fixed to only emit fields for parsed tags — the two copies had diverged. | `mcp/tools/cil/pipeline.ts` vs `functions/cil-agent-ingest.ts` | fixed in code 2026-10-28: MCP `mapAgentDocsToChunkData` aligned to the preservation semantics (only emit parsed fields); not yet re-exercised — the doc-wipe was worked around with a field-preserving REST sync rather than another store_markers pass |
|| F-045 | Medium | CIL tooling | Two look-ok-but-noop tool behaviors: (a) `cil_generate_mappings` returns ok with 0 links for files still at pipeline step `2-chunked` (status-gated; `run_step 5` per file is the working path and created ~2,600 call/import links), (b) `cil_detect_changes` only covers the project's `selected_paths` (5 files) and silently reports nothing about everything else. Both report success while doing nothing, which is how drift went unnoticed. | tool outputs; `cil-ingest.ts` step gating | **parked 2026-11: documented as a known limitation.** Scope is larger than "2 files" — detect_changes covers only the 5 selected_paths files, so all drift outside them is invisible; noted here so it is not silently relied on |
|| F-046 | Medium | Admin UI ↔ CIL | `CIL[END]` component markers render inside JSX children as literal text. During the 2026-11 browser sweep (Puppeteer) a `// CIL[END stable_id="..."]` line was found inside `<tbody>` on `RolesPage` — it renders as a text node inside the table body and triggers React `validateDOMNesting` warnings ("Text nodes cannot appear as a child of <tbody>") on every list render. The same pattern exists on 8 other admin pages: `TypesPage:356`, `PromptConfigsPage:361`, `TimersPage:420`, `IntegrationsPage:363`, `AppsPage:430`, `AIAgentsPage:381` (inside `<tbody>`/`<TableBody>` after the row `.map()`), `PipelinesPage:452` (inside a `<td>` — renders inside cells), `PipelineExecutionsPage:343` (inside a `<div>`). `AdminSidebar` had the identical leak (marker inside a `.map()` expression, rendered in the nav) and was fixed 2026-11 by moving the END marker to after the component's closing brace. Root cause is F-043 — the chunker places END markers inside JSX children on reprocess; each affected page needs its marker relocated to component end (proven safe on AdminSidebar, `cilLeak:false` verified). Pages still function; severity is rendered-marker text + console warnings + invalid DOM. | grep scan of `pages/admin/*.tsx` + `components/admin/*.tsx`; React console warning on `RolesPage`; browser evidence from AdminSidebar fix | **fixed 2026-11**: all 9 component END markers relocated to after the component's closing brace (TypesPage, PromptConfigsPage, TimersPage, IntegrationsPage, AppsPage, AIAgentsPage, PipelinesPage — was inside a `<td>`, PipelineExecutionsPage — was inside a `<div>`, RolesPage). Verified live: no `CIL[END]` text in DOM, no `validateDOMNesting` console warnings on AIAgentsPage + PipelinesPage re-render. CIL: all 9 files re-stored (no bogus chunks), embeddings regenerated, validate 100% trust. Note: F-043 (the chunker that puts markers inside JSX on reprocess) remains the root cause — a future full re-chunk could re-mangle these |
|| F-047 | High | Functions — mutating ops | Mutating handlers still use `ctx.db` (RLS), so **session-authenticated system admins cannot edit system rows** (`account_id IS NULL`). Confirmed live via browser session PATCHes 2026-11: pipelines `update` → 500 "Pipeline not found" (the `ctx.db` pre-fetch at `pipelines.ts:231` returns nothing under RLS); ai-agents, prompt-configs, triggers `update` → 500 "Cannot coerce the result to a single JSON object" (`update().select().single()` matches 0 rows under RLS). System-row counts in dev DB: pipelines 10/10, ai_agents 13/13, prompt_configs 13/13, roles 16/16, triggers 8/22 all `account_id NULL`. Roles PATCH returns 200 anyway — its RLS policy permits global rows — so the defect is table-RLS-dependent. Timers `ctx.db` has the same pattern but there are currently 0 system timer rows, which is why the browser create/edit test passed (the test row was account-scoped). `types` uses `adminDb` for its writes (fixed F-026 pass); `integrations` was fixed in F-028. The same `ctx.db` mutations remain at `pipelines.ts:179,231,251,293,303,341,377,385`, `triggers.ts:251,308,362,400,410,449,461`, `ai-agents.ts:247,328,386,394,452`, `prompt-configs.ts:134,204,242,250`, `roles.ts:116,191,237,258,300,310`, `timers.ts:179,244,293,303,350,362`. API-key principals succeed where sessions fail (different RLS outcome), which masked this in earlier curl verification. Prescribed fix: apply the F-028 pattern — `isSystemAdmin(ctx.principal) ? adminDb : ctx.db` — to every mutating op AND its pre-fetch `current`/`existing` lookups. | Live browser-session PATCHes (pipelines "Pipeline not found"; ai-agents/prompt-configs/triggers "Cannot coerce"; roles 200); `ctx.db` grep per function; system-row counts via SQL | **fixed 2026-11 (Option A, approved)**: `const db = isSystemAdmin(ctx.principal) ? adminDb : ctx.db` applied to all mutating ops + pre-fetch lookups + executions reads in `pipelines.ts` (5 sites), `triggers.ts` (5), `ai-agents.ts` (4 incl. `run`'s thread fetch), `prompt-configs.ts` (3), `timers.ts` (4); `roles.ts` uses the `permissions.isSystemAdmin(ctx)` variant (3 sites). Non-admin sessions keep `ctx.db` (RLS account-scope); machine principals unaffected (`getPrincipalDb` already returns adminDb). **Verified live 2026-11**: same-value session PATCHes return 200 on pipelines, ai-agents, prompt-configs, triggers, roles (all previously 500 except roles). CIL: all 7 files re-synced, embeddings + step-5 callmaps regenerated, validate 100% |
|| F-048 | Medium | Functions — update handlers | **No-op save → 500.** `types.update` whitelists fields into `updates`; when the body carries no whitelisted field (no-change save, or a payload of only unknown keys) the handler runs `adminDb.update({}).select().single()` and PostgREST returns "Cannot coerce the result to a single JSON object" → HTTP 500 instead of a 200 no-op or a 400. Confirmed live: `{}` PATCH → 500 on both session and API-key principals; real-field PATCH → 200. This is the likely cause of the user-observed types 500 during the 2026-11 sweep (the other was F-047). Any handler that builds a whitelisted `updates` object and can produce `{}` has the same latent bug. Prescribed fix: early-return the current row (or 400 "no updatable fields") when `updates` is empty, in `types.ts` and whichever sibling handlers share the pattern. | `{}` PATCH repro on `/api/types?action=update` (500) vs `{"name":...}` PATCH (200), both principals | **fixed 2026-11 (approved)**: `types.ts` `update` returns the existing row when the whitelisted `updates` object is empty (no-op save → 200, still emits no audit row). Siblings audited: `triggers.ts`, `ai-agents.ts`, `prompt-configs.ts`, `timers.ts` all seed `updateData` with `updated_at`, so they can never produce an empty update — only `types.ts` needed the guard. **Verified live 2026-11**: `{}` PATCH on `/api/types?action=update` returns 200 with the row (was 500) |
|| F-049 | High | Types function + TypeDetailPage | **Dead `view_config` column broke every Types save and create.** `TypeDetailPage.handleSave` always sent `view_config` in the payload, `types.create` inserted it and `types.update` whitelisted it — but `public.types` has no `view_config` column (no migration ever created it, and nothing in the codebase reads it — a fully dead field). Every Types save/create → PostgREST schema-cache error "Could not find the 'view_config' column of 'types'" → HTTP 500, surfaced as a black failure modal and a runaway `Failed to update type` console loop. Confirmed live 2026-11 via browser Save click + payload replay. Same latent class as the `created_by`/`updated_by` schema-cache bug in AGENTS.md: a whitelisted handler writes to a column that does not exist. Prescribed fix: drop `view_config` from the insert, the update whitelist, the form (field, state, payload key), the local `Type` interface, and the page help text — do not add a migration for a field nothing reads. | Live browser save → 500; payload replay → schema-cache error; `view_config` grep shows zero readers; `types` table column list | **fixed 2026-11**: `view_config` removed from `types.ts` create insert + update whitelist and from `TypeDetailPage` (state, form section, saveData key, interface, help text). **Verified live via real form clicks**: Types edit save → 200; Types create → 200 (`zz_validation_type` created through the UI, then removed; system-owned types cannot be deleted via API — removed via service-role REST). Side note: create-form validation failures use a blocking native `alert()` (tracked separately — F-050) |
|| F-050 | Low | Admin forms — validation UX | **Client-side validation failures surface as blocking native `alert()` dialogs.** `TypeDetailPage` create shows `alert("App selection is required when ownership is not \"System\"")` — a synchronous alert that freezes the page (and froze the Puppeteer test session until dismissed). Should render as inline form error / toast like the rest of the UI. Not a functional defect — validation itself works — but poor UX and hostile to automation/testing. Worth an audit pass over other admin forms for the same pattern. | observed live 2026-11 during Types create testing | **fixed 2026-10-30**: all 6 `alert()`/`window.alert()` call sites replaced with inline error UI — `TypeDetailPage` (new `formError` state + inline error by the save controls), `PromptConfigDetailPage` (error state + inline display), `APIKeyDetailPage` (reuses existing `error` state + destructive `Alert` for revoke failures), `AlertsConfigPage` (error state covering save/delete/toggle). No blocking dialogs remain; `confirm()` for destructive actions intentionally kept. CIL: all 4 files re-stored, validate 100% trust. |

---

## 2. UI inventory (purpose, importance, usage, code, tables)

Legend for Result: OK = list/detail/create/edit work; PARTIAL = works with defects; BROKEN = core path fails; RO = read-only by design.
All page components are under `.framework/src/pages/admin/` unless noted. Server functions under `.framework/functions/`.

### 2.1 Configs

| UI (route) | Purpose and fit in Spine | Why it matters / how it is used | Core code | DB tables | List / Detail / Create / Edit |
|---|---|---|---|---|---|
| Types (`configs/types`) | Registry of every type (kind = item, thread, message, account, person, link, etc.) and its `design_schema` (fields, views, permissions). Spine stamps this schema into every runtime record. | Foundation of the platform: a custom app is largely "a set of types". Used to create/edit schemas and inspect what an app owns. | `TypesPage`, `TypeDetailPage`, `functions/types.ts` | `types` | List OK after Phase 2 (86 types, real field counts; F-010 fixed, F-026 fixed: inactive types listable via active=all) / Detail OK / Create form renders (F-018; save untested) / Edit OK (JSON only, F-019) |
| Apps (`configs/apps`) | Registry of installed apps (renderer generic or custom, route prefix, required roles, nav items, config). | How the shell decides what to route and who may enter. Created by `install-app` CLI; UI is for inspection and tweaks. | `AppsPage`, `AppDetailPage`, `functions/apps.ts`, `contexts/AppContext`, `App.tsx` | `apps` | List PARTIAL (F-011) / Detail OK / Create OK / Edit OK (not saved in audit) |
| Pipelines (`configs/pipelines`) | Ordered stage workflows run by triggers/timers/manual. Stages call `actions`. | Core automation primitive. | `PipelinesPage`, `PipelineDetailPage`, `functions/pipelines.ts`, `pipeline-runner-background.ts` | `pipelines`, (`actions` referenced by stage_type) | List PARTIAL (F-012) / Detail OK / Create PARTIAL (raw UUIDs, JSON stages) / Edit OK |
| Triggers (`configs/triggers`) | Event -> pipeline bindings with filters. | Event-driven automation (e.g. message_created -> capture feedback). | `TriggersPage`, `TriggerDetailPage`, `functions/triggers.ts`, `trigger-scheduler.ts` | `triggers`, `trigger_executions` | List PARTIAL (1.9s, F-012) / Detail OK / Create PARTIAL (F-018) / Edit OK |
| AI Agents (`configs/ai-agents`) | Agent definitions (type, model, tokens, temperature, prompts). | Drives AI features in apps (reply, triage, analysis). | `AIAgentsPage`, `AIAgentDetailPage`, `functions/ai-agents.ts` | `ai_agents` | List OK (3.8s) / Detail OK / Create PARTIAL / Edit OK |
| Timers (`configs/timers`) | Interval/cron style jobs that start a pipeline. | Scheduled automation. | `TimersPage`, `TimerDetailPage`, `functions/timers.ts` | `timers` | List OK after Phase 2 (F-003 fixed; table empty); detail/create/edit/toggle untested (F-034) |
| Integrations (`configs/integrations`) | External service connections (provider, type, config, credentials). | Needed for inbound/outbound webhooks and API keys. | `IntegrationsPage`, `IntegrationDetailPage`, `functions/integrations.ts` | `integrations` | List OK after Phase 2 (2 system integrations; F-005 fixed) / Detail untested / Create form renders / Edit OK — system integrations writable via adminDb (F-028 fixed 2026-11) |
| API Keys (`configs/api-keys`) | Issue and view inbound/outbound keys with scopes and rate limits. | Machine access to the framework (MCP, CI, partners). | `APIKeysPage`, `APIKeyDetailPage`, `functions/api-keys.ts` | `api_keys`, `api_key_usage_logs` (no UI) | List OK / Detail RO and exposes key (S-001) / Create OK / Edit none (F-017) |
| Deliveries (`configs/deliveries`) | Inbound and outbound webhook delivery attempts. | Debug integrations; retries. | `DeliveriesPage`, `functions/deliveries.ts` | `webhook_deliveries` | List PARTIAL (5s, 100 of 15,330) / no detail / RO |
| Roles (`configs/roles`) | Role definitions and base permissions JSON. | Permission model for all apps. | `RolesPage`, `RoleDetailPage`, `functions/roles.ts` | `roles` | List OK / Detail opens as edit form (F-017) / Create PARTIAL (raw JSON) / Edit OK |
| Prompts (`configs/prompts`) | Prompt templates: system prompt, context, model settings, thresholds, tools, escalation. | Governs agent behavior; reusable across agents. | `PromptConfigsPage`, `PromptConfigDetailPage`, `functions/prompt-configs.ts` | `prompt_configs` | List OK (F-013) / Detail opens as edit / Create OK (22 fields) / Edit OK |

### 2.2 Access, Security

| UI | Purpose | Importance / usage | Code | Tables | Result |
|---|---|---|---|---|---|
| Invites (`access/invites`) | Generate invite links for system admins (account scoped). | Controlled onboarding. | `InvitesPage`, `functions/invites.ts` | `invites` | PARTIAL: only "Generate Link"; empty (0 rows in DB); name/email columns; copy says system admin only, so no invite UI for non-admin roles. Untested: generate. |
| Flagged Actors (`security`) | Rate-limit/prompt-injection/blocked-registration signals plus blocklist (internal, Auth ban, edge IP deny). | Abuse response. | `SecurityPage`, `functions/security.ts`, `_shared/security.ts` | `security_blocklist` (+ `rate_limits`, `logs`) | Blocklist OK after Phase 2 (12 rows, F-006 fixed); flagged-actors call 7.6s (was 11s; empty result verified accurate — no signal events fired; residual = unindexed span_name, F-030) |

### 2.3 Runtime (generic schema-driven pages) - PARKED, hidden from nav (see 11)

Correction (2026-10-25): the "Create" results originally recorded for accounts, people, threads, watchers and links were wrong. They came from SPA state reused from a preceding detail page. Create is broken for every runtime entity on a clean load (F-027). Read the Create column below as "broken" for all rows.

All use `components/runtime/DataListPage` and `DataDetailPage`, `functions/admin-data.ts`, schema from `types.design_schema`.

| Entity | Purpose in model | Table | List / Detail / Create / Edit |
|---|---|---|---|
| Items | The universal record (tickets, articles, work items, CIL chunks...). | `items` (8,619) | List PARTIAL (F-014, 5s) / **Detail BROKEN** for most records (F-001) / **Create BROKEN** (F-027) |
| Accounts | Tenant/organization records. | `accounts` (10) | List OK / Detail OK / **Create BROKEN** (F-027) / Edit not exercised |
| People | Users bound to an account and a role. | `people` (11) | List OK / Detail OK / **Create BROKEN** (F-027) / Edit not exercised (title "New Peopl") |
| Threads | Conversation container attached to a target (item). | `threads` (277) | List OK (blank titles) / Detail OK / **Create BROKEN** (F-027) |
| Messages | Entries in a thread (human/agent/system). | `messages` (1,386) | List OK / **Detail BROKEN** for most records (F-002) / **Create BROKEN** (F-027) |
| Attachments | Files bound to a record. | `attachments` (0) | List OK (empty) / **Create BROKEN** (F-027) |
| Watchers | Subscriptions of a person to a target with notification level. | `watchers` (28) | List OK / Detail OK / **Create BROKEN** (F-027) |
| Links | Typed edges between records. | `links` (6,759) | List OK (5.6s) / Detail OK / **Create BROKEN** (F-027) |
| Progress | Per-item step/progress tracking. | `item_progress` (0) | List OK (empty; title "New Item_progres") / **Create BROKEN** (F-027) |


### 2.4 Observability, Testing

| UI | Purpose | Code | Tables | Result |
|---|---|---|---|---|
| Dashboard (`observability`) | System health: volume, error rate, latency percentiles, top actors, pipeline stats. | `ObservabilityDashboard`, `functions/observability.ts` | `logs`, `pipeline_executions`, `observability` (0 rows) | PARTIAL (13s; F-009) |
| Alerts (`observability/alerts`) | Threshold alerts bound to pipelines. | `AlertsConfigPage`, admin-data items of type `threshold_alert` | `items` (not the `alerts` table, which has 0 rows and no UI) | OK (empty); create opens dialog; untested save |
| Executions (`observability/executions`) | Pipeline run history. | `PipelineExecutionsPage`, `functions/pipeline-executions.ts` | `pipeline_executions` (635) | List OK after Phase 2 (100 rows, F-007 fixed); pipeline column shows 8-char id because the API has no join (F-029) |
| Logs (`observability/logs`) | Audit/event trail with filters. | `LogsPage`, `functions/logs.ts` | `logs` (147,968) | OK after Phase 2 (settle 5.1s, was 17.7s; stats works; F-008 fixed, 30-day retention enforced, F-036) |
| Test Runs (`testing`) | Results of test suites. | `TestingDashboard`, `TestRunDetailPage`, `functions/tests.ts` | `test_runs`, `test_results` (0) | RO, empty (F-021) |

### 2.5 KB Engine and CIL

| UI | Purpose | Code | Tables | Result |
|---|---|---|---|---|
| Knowledge Base (`kb/:typeSlug`) | Authoring of KB articles by scope (public/internal/admin/account). Article type -> embeddings via `auto_embed_on_publish` pipeline. | `kb/KBAdminPage`, `functions/kb.ts`, admin-data | `items` (kb types), `embeddings`, `document_leases` | List OK (5.5s, shows all articles under every scope tab label "kb-spine-public"; breadcrumb reads "Kb") / Create form OK (32 fields) / edit and view routes exist, untested |
| Embeddings (`kb/embeddings`) | Inspect vector records. | `EmbeddingsPage`, `EmbeddingDetailPage`, `functions/embeddings.ts` | `embeddings` (21,816) | PARTIAL: 6.8s; first 100 only; cards count the page not the table; most documents are CIL chunks, not KB |
| CIL Projects, Dashboard, Files, Select, Graph, Agent, Search, Versions, Suggestions (`cil/*`) | Code-intelligence index of this repo (ingest, graph, search, chat). | `pages/admin/cil/*`, `functions/cil-*.ts` | CIL data stored as `items`/`links` of cil_* types (CIL project/chunk tables are not separate in `public`) | Mostly OK; slow (F-025, P-001/4/5); ingest page crash (F-020) |

---

## 3. Gap analysis: tables without an admin surface

Surface key: Full = list+detail+create+edit; View = list/detail only; Indirect = reachable only inside another screen; None = no UI.

| Table (rows) | Purpose and role in the model | Surface | Needed for custom apps? |
|---|---|---|---|
| `types` (88) | Schema registry for every record kind | Full | Yes |
| `apps` (9) | App registry | Full | Yes |
| `accounts` (10) / `people` (11) / `roles` (16) | Tenancy, users, permissions | Full | Yes |
| `account_paths` (9) | Closure table for account hierarchy (ancestor/descendant/depth) | **None** | Yes, for parent/child tenants; no hierarchy view or move/re-parent |
| `items`, `threads`, `messages`, `attachments`, `watchers`, `links`, `item_progress` | Runtime primitives | Full on paper; runtime UIs parked and hidden from nav (create broken for all, detail broken for most items/messages) | Yes |
| `link_types` (48) | Registry of allowed link relationships | **None** | Yes: custom apps define link types; only creatable via seed/CLI |
| `actions` (13) | Registered executable handlers used by pipeline stages and schedules (handler, scopes, timeout, retry, machine principal) | **None** | Yes: custom automation needs to know available actions |
| `pipelines` / `triggers` / `timers` | Automation | Full (timers broken) | Yes |
| `schedules` (0) / `schedule_executions` (0) | Cron-style action scheduler (action_id, cron_expression, next_run) driven by `trigger-scheduler`/`system-cron`; distinct from `timers` | **None** | Yes; two parallel scheduling systems with only one UI (confusing) |
| `trigger_executions` (0) / `pipeline_executions` (635) | Run history | Executions: broken list; trigger executions: none | Debugging |
| `ai_agents` (13) / `prompt_configs` (13) | AI configuration | Full | Yes |
| `embeddings` (21,816) | Vector store | View | Yes (KB/RAG) |
| `document_leases` (17) / `episode_leases` (0) | Concurrency leases for KB ingest and episode processing | **None** | No (operational); needs a stuck-lease view |
| `integrations` (2) | External service config | Full (list broken) | Yes |
| `integration_routes` (0) | Inbound webhook route definitions | **Indirect** (only referenced from API Keys page) | Yes |
| `webhook_handlers` (2) | Registry of custom handler functions for inbound webhooks | **None** | Yes: custom apps register handlers here |
| `webhook_deliveries` (15,330) | Delivery attempts | View (100 cap) | Debugging |
| `api_keys` (3) | Machine credentials | View/Create | Yes |
| `api_key_usage_logs` (113,824) | Per-request key usage | **None** (list shows "usage" label only) | Auditing |
| `invites` (0) | Invitation links | Partial | Yes for onboarding |
| `notifications` (10) | In-app notifications per person | **None** | Yes: custom apps send notifications (migration 050) |
| `alerts` (0) | Threshold alerts table | **None** (Alerts UI uses `items` of type `threshold_alert` instead) | Unclear; two competing models |
| `observability` (0) | Metric rows | Indirect (dashboard) | No |
| `logs` (147,958) | Audit/event log | View (slow/broken stats) | Debugging |
| `system_settings` (1) | Scoped key/value settings (scope, scope_id, key, value) | **None** | Yes: central place for config; no editor |
| `security_blocklist` (12) | Blocked actors | View (broken) | Ops |
| `rate_limits` (744) | Sliding-window counters (RLS on, no policies; service-role only) | **None** | No (internal) |
| `test_cases` (0) | Test definitions | **None** | Yes if tests are first-class |
| `test_runs` / `test_results` (0) | Test results | View | |
| `_spine_migrations` (99) | Applied-migration ledger | **None** | Ops (no "migration status" screen) |

Tables in `auth`/`storage`/`supabase_migrations` are out of scope.

## 4. Gap analysis: framework capabilities with no admin surface

Verified by grepping `src/` for each API (no UI callers) and reading function headers.

| Capability (function) | What it does | Custom-app impact |
|---|---|---|
| App install/registration policy (CLI `install-app`, `spine.config.json` `registration`) | Per-app registration paths, default app by role, role allowlists | Only configurable by CLI/JSON; no UI to view or edit registration policy |
| Type permissions (`record_permissions`, field overrides) | Per-role base grants and field overrides | Raw JSON only; no matrix editor |
| Seed/migration management (`migrate`, `_spine_migrations`) | Apply and track schema changes | No status/health view in admin |
| `account-nodes` | Account hierarchy retrieval/traversal | No UI |
| `system`, `system-cron`, `trigger-scheduler` | Scheduled dispatch of due actions | No UI to see scheduler health, last tick, due items |
| `admin-funnel`, `admin-install-funnel`, `admin-signals` | Funnel/install metrics and export, signals | No UI callers found |
| `ai-interactions` | AI feedback and learning proposals | No UI (Hypothesis: used by custom apps only) |
| `eval-harness` | Evaluate AI agents | No UI |
| `item-progress` | Step tracking | Generic runtime page only |
| Branding (`useBranding`) | Logo/app name/title | Source of branding config not located; no admin editor found. Needs verification |
| `debug-auth` | Debug token resolution | No UI (should likely be disabled in production; verify) |
| MCP (`.framework/mcp`) | Framework MCP server | Admin lists the "Spine Framework MCP" API key only |
| Roles to app mapping (`apps.required_roles`, `min_role`) | Gate apps by role | Editable only as JSON in app detail |

## 5. Table purposes (data model map)

Framework model: `types` define the shape; `apps` own types and routes; `accounts`/`people`/`roles` define tenancy and authority; **items** are the universal record, with **threads -> messages** for conversation, **links** for relationships (typed by `link_types`), **attachments** for files, **watchers** and **notifications** for attention, **item_progress** for step state. Automation = **triggers** (events) and **timers/schedules** (time) start **pipelines** whose stages invoke **actions**; **pipeline/trigger/schedule_executions** record outcomes. AI = **ai_agents** + **prompt_configs** + **embeddings** (+ `document_leases` to serialize ingestion). External = **integrations**, **integration_routes**, **webhook_handlers**, **webhook_deliveries**, **api_keys** (+ usage logs). Safety/ops = **logs**, **observability**, **alerts**, **rate_limits**, **security_blocklist**, **invites**, **system_settings**, **test_*** and the **_spine_migrations** ledger. Purposes above are derived from column names, row content, function headers and the primitives reference docs; they were not independently exercised unless noted in section 2.

## 6. Documentation assessment against the virgin-install test

| Step a new dev/Devin must take | Doc coverage | Gap |
|---|---|---|
| Choose install path | README vs quickstart disagree | D-003 |
| Configure env vars | `environment-variables.md` exists | Recommends `VITE_` service role key (D-004); `.env.example` vs `.xenv.example` |
| Run migrations | `operations/migrations.md`, CLI reference | Numbering gaps unexplained (D-007) |
| Log in / create first admin | Not documented; captcha blocks automation | S-002, D-008 |
| Understand the admin console | None | D-001 |
| Learn what a primitive is | Primitives reference is good | Missing pages for `link_types` UI, `notifications`, `alerts`, `rate_limits`, `document_leases`, `episode_leases`, `webhook_deliveries`, `account_paths` as admin concepts |
| Build a type | `create-a-type.md`, AGENTS.md checklist | Good; no mention that admin Types edit is JSON-only |
| Build an app | `create-an-app.md`, `install-app` reference | Good; verify against `install-app.ts` in phase 3 |
| Call functions | Reference exists for 17 of 47 | D-002 |
| Debug when UI shows nothing | `troubleshooting.md` | UI hides server errors (F-003/F-005/F-006) so docs cannot help |

## 7. Not tested in this pass (carry into Phase 2 verification)

- Saving: no create/update/delete was performed (avoids mutating shared data). Save paths for all create/edit forms remain unverified beyond rendering, including the Phase 2 handlers (F-034).
- Integrations detail/edit, Invites "Generate Link", Alerts save, KB article edit/view/publish, CIL ingest run (`FlexiblePipelinePage` with a valid id), Test run detail, Embedding detail.
- Non-admin roles: all runs used a system admin; permission-filtered views were not exercised.
- Production build performance (all timings are local dev with Vite; DB is the hosted project). Cold-start and bundle size effects are mixed into first-hit numbers.
- Customs apps (`answer-once`, `cortex`, `demo`, `portal`, `workbench`) were not audited as UIs.

## 8. Suggested Phase 2 ordering

1. Unblock core (DONE 2026-10-25/26, uncommitted): F-003, F-004, F-005, F-006, F-007, F-010. Parked: F-001, F-002. Still open: S-001.
2. Performance: F-008/P-002 (log stats timeout and indexes), P-003, DB uuid error (section 1.3), pagination for Types/Deliveries/Embeddings/CIL files, skeleton states so waits do not look stuck.
3. Consistency: router navigation (F-015), detail/edit pattern (F-017), pickers for app/pipeline/person/type (F-018), error boundary (F-020), surface errors instead of "empty" states.
4. Missing admin surfaces (section 3/4), prioritized for custom-app authors: `link_types`, `actions`, `system_settings`, `webhook_handlers`/`integration_routes`, `schedules`, `notifications`, permissions matrix, registration policy, migration status.
5. Phase 3 docs: admin guide, function reference gaps, install-path reconciliation, env doc correction, real in-UI instructions.

## 9. Method notes and reproducibility

- Login: the form is gated by Cloudflare Turnstile; a session was injected into `localStorage` via the Supabase admin `generate_link` + `verify` flow (service role key from local `.env`, used from the shell, not the browser).
- Timing harness: wrapped `window.fetch`, drove SPA navigation with `history.pushState`, and waited for no pending requests + stable DOM for 1s. "Settle" excludes that 1s.
- Phase 1 created, updated and deleted no data; the only writes were a client-side session in the test browser. Phase 2 writes, each approved: migration 069 (function `get_log_stats`), the one-time `logs` purge (F-036), `key_value` nulled on 2 `api_keys` rows and one key deactivated (S-001, S-003), one throwaway API key created and then deleted by id (F-039), and the F-035 reconcile (framework 062, custom 063, migration 068, six ledger rows; dev project only). Code changes are described in section 10.
- Login for the later Phase 2 checks used the same `generate_link` + `verify` flow (S-002).
- Phase 2 verification: after code changes, re-ran the same timing harness. The Puppeteer browser lost its session twice and was re-logged in with the same `generate_link` + `verify` flow.


## 10. Phase 2 progress and corrections (2026-10-25 / 2026-10-26)

### Changes made (uncommitted; 13 modified source files, 3 new files, 1 DB function change already applied; `git diff --stat` 2026-10-26: 99 insertions, 52 deletions)

| File | Change | Class |
|---|---|---|
| `.framework/functions/timers.ts` | Added `export const handler` dispatching list/get/create/update/remove/toggle (mirrors `triggers.ts`) | core fn, additive, approved |
| `.framework/functions/integrations.ts` | `list` and `get` only: `isSystemAdmin(ctx.principal) ? adminDb : ctx.db` (system rows have `account_id` NULL and are hidden by RLS) | core fn, approved. No custom app calls this handler; runtime paths (pipeline send_email, outbound delivery, inbound routes, invites) use `adminDb` directly |
| `.framework/src/hooks/useListSchema.ts` | Fallback now `/api/types?action=list&kind=...` and used only when exactly one type matches | UI. Consumers: `DataListPage` (admin runtime, now hidden) and `GenericListPage` (generic-renderer apps). `demo`, `answer-once`, `cortex`, `crm`, `portal`, `workbench` all use `renderer = custom`; only `marketplace` is generic and it is not affected (0 items; many item types) |
| `.framework/src/pages/admin/SecurityPage.tsx` | Unwrap `{data}` envelope in `callSecurity` | UI |
| `.framework/src/pages/admin/PipelineExecutionsPage.tsx` | Empty search matches all rows; pipeline column falls back to pipeline_id | UI |
| `.framework/src/pages/admin/TypesPage.tsx` | `limit=500`; field counts from `design_schema.fields` | UI |
| `.framework/src/components/admin/AdminSidebar.tsx` | Runtime group removed from `navigationSections`; three now-unused icon imports removed | UI, per the parking-lot decision |
| `.framework/functions/_shared/logging.ts` | New exported `resolveAppUuid` (uuid passthrough; slug lookup via `adminDb` with 5 min cache incl. misses; fail-open). `logAdminDataOperation` uses it for `app_id` (P-015) | core fn, approved (option B) |
| `.framework/src/pages/admin/LogsPage.tsx` | Default From = last day; Clear restores it; list and stats fetch once instead of twice (F-008) | UI |
| `.framework/tests/unit/logging-app-id.test.ts` | New: 5 unit tests for `resolveAppUuid` (also first test coverage for these files; see F-033) | test |
| `.framework/migrations/069_log_stats_window.sql` | New migration, APPLIED to the shared DB on 2026-10-26 via SQL plus a `_spine_migrations` row (not via the CLI, see F-035). Replaces function `get_log_stats` only; no table changes. Rollback: re-apply the previous definition from `.framework/migrations/archive/consolidated-previous/038_log_stats_function.sql` and delete the ledger row | DB function, approved (F-008 option A) |
| `.framework/src/pages/admin/ObservabilityDashboard.tsx` | `threshold.breached` request now sends `date_from`/`date_to` and re-fetches on range change (F-009); "Active Pipelines" card and help text renamed "Pipelines with runs" (F-038) | UI |
| `.framework/functions/_shared/hash-api-key.ts` | New exported `omitSecretFields(row)`: shallow copy without `key_value` and `key_hash`, null/undefined pass through (S-001, F-040) | core fn, approved |
| `.framework/functions/api-keys.ts` | `list`, `get`, `revoke` return rows through `omitSecretFields` (S-001); `create` resolves `app_id` with `resolveAppUuid` (F-039) | core fn, approved (S-001); F-039 is a bug fix of the same class as P-015 |
| `.framework/src/pages/admin/APIKeyDetailPage.tsx` | Removed `key_value` from the type and the Key Value block (S-001); create flow reads `raw_key`, keeps the one-time key on screen until Done, Done opens the new key's detail page (F-039) | UI |
| `.framework/tests/unit/api-keys-omit-secret-fields.test.ts` | New: 5 unit tests for `omitSecretFields` | test |
| `docs/audit/`, `security-audit.md` | New untracked files (this audit; a separate security audit note) | docs |

### CIL sync (2026-10-26, project `0753f9a2-...`, comment/DOC-tag edits only, `strip_comments=false`)

| File | Before | After | Notes |
|---|---|---|---|
| `functions/api-keys.ts` | 3/8 current | 8/8 | DOC-MICRO updated for list/get/create/revoke |
| `functions/_shared/hash-api-key.ts` | 1/6 (+ `omitSecretFields` unchunked) | 7/7 | new `omitSecretFields` chunk |
| `functions/_shared/logging.ts` | 17/17 (`resolveAppUuid` unchunked) | 19/19 | new `appUuidCache` and `resolveAppUuid` chunks |
| `functions/timers.ts` | 7/7 (`handler` unchunked) | 8/8 | new `handler` chunk |
| `src/pages/admin/APIKeyDetailPage.tsx` | 1/4 | 4/4 | stale DOC-MICRO ("key value masked") replaced |
| `src/pages/admin/ObservabilityDashboard.tsx` | 1/9 | 9/9 | |
| `integrations.ts`, `LogsPage`, `PipelineExecutionsPage`, `SecurityPage`, `TypesPage`, `AdminSidebar`, `useListSchema` | current | unchanged | |

Chunk and doc validation clean; embeddings regenerated (service was up); pipeline status `7-embedded-mapped` for the 6 changed files. Caveat: single-file `generate_mappings` returned ok but created 0 links, so call edges for `resolveAppUuid` and `omitSecretFields` may be missing until a project-wide mapping run. Migration 069 and the unit tests are not chunked by CIL. Checks: 9/9 unit tests pass; `tsc -b` has 246 existing errors, none in touched files.

`DataDetailPage.tsx` was changed during Phase 2 (column fallback with a custom save path) and then reverted to its committed state; it has no diff.

### CIL sync (2026-11, 45 files touched by the UI pass + function edits)

- All 45 touched files re-chunked; marker corruption from F-043 repaired by hand (bogus chunks removed, `CIL[END]` markers re-anchored outside JSX); pairing + JSX-leak checks clean.
- `document` action run on all 45 files: JSDoc `/** @cil-generated */` blocks written into source; chunk doc fields populated in DB.
- Doc fields wiped once by the F-044 bug; restored and hashes re-synced via a field-preserving direct update (309 chunks) instead of another `store_markers` pass.
- Dead chunks retired by exact stable-ID match: `normaliseAgentChunkContent`, `computeAgentChunkHash` (pipeline.ts — functions no longer exist). One cleanup script bug (anchored regex, no `re.MULTILINE`) deactivated all 311 live chunks; all restored by `updated_at`-window match, 2 verified-dead rows re-deactivated. Recovery verified.
- Embeddings regenerated; ~2,600 call/import links via `run_step 5` per file (see F-045 for why `generate_mappings` was a no-op).
- Validation: `cil_validate_file` all `current`, trust 100 — ErrorBoundary 4/4, api-keys 8/8, system-cron 8/8, cli/context 8/8, hash-api-key 7/7, CILSearchPage 8/8; earlier spot-checks AdminListPage 3/3, pipeline.ts 10/10 (post-retirement).
- 627 unit tests pass (`npm run test:unit`); `tsc` errors in touched files: none new (14 baseline errors pre-exist).
- Known doc gap: `AdminListPage` main component chunk — the `document` LLM validator repeatedly rejects its generated macro (13-prop inputSpec); chunk itself is `current`, doc field may lag.

DB changes in Phase 2 (all approved, see section 9): migration 069 (function only), the one-time `logs` purge, `key_value` nulled on 2 `api_keys` rows, one key deactivated, one throwaway key created and deleted, the F-035 reconcile (062/063/068 + ledger rows, dev only). No table structure changed.

### Verified in the browser (2026-10-26, after the revert and nav change)

Types list shows 86 rows with real field counts; Security shows 12 blocklist rows with Revoke buttons; Executions shows 100 rows; Timers returns 200 (table is genuinely empty); Integrations shows 2; sidebar has no Runtime group; `/runtime/items/:id` is still routed and shows the original "Failed to load record or schema" error.

### Corrections to earlier findings

- Runtime create is broken for every entity (F-027). Earlier "Create OK" results were a test artifact.
- Root cause of the F-001/F-002 detail failure: most stamped `design_schema` values have no `views.default_detail` (only 379 of 8,619 items and 329 of 1,386 messages do). It was not the `/api/types` call (F-004), which was a separate defect.
- D-002 and section 6 undercounted missing function docs (now 30 of 47; 17 documented).

### Admin UI sweep (2026-11, Puppeteer, authenticated browser against `netlify dev` + assembled `.assembled/src`)

Request: verify list / detail / new / edit for every exposed admin config. Result — **all exposed screens pass**; one new finding (F-046) and one fix made during the sweep (AdminSidebar marker leak, same class).

| Screen | List | Detail | New | Edit | Notes |
|---|---|---|---|---|---|
| Types | PASS (88 rows — inactive included, F-026) | PASS | **PASS — real create through the UI, 200** (temp `zz_validation_type`, removed after) | **PASS — real form Save click, 200** | Save + create were 500 pre-F-049 (dead `view_config` column); both verified live post-fix |
| Pipelines | PASS (10 rows, App column populated) | PASS | PASS (app picker populated) | **PASS — real form Save click, 200** (system row, `account_id NULL`) | |
| Triggers | PASS (22 rows) | PASS | PASS (pipeline picker populated) | **PASS — real form Save click, 200** | |
| AI Agents | PASS (13 rows) | PASS | PASS | **PASS — real form Save click, 200** (system row) | |
| Timers | PASS (empty state, clean) | PASS | **PASS — real create through the UI, 200** (`zz-validation-timer`, removed after) | **PASS — real save, 200**; delete via API remove → 200 | No delete control in UI (API only) |
| Integrations | PASS (3 rows incl. system rows) | PASS | PASS | **PASS — real form Save click, 200** (system `generic-http` row) | |
| API Keys | PASS (3 rows, no `key_value`/`key_hash` in any response) | PASS (Revoke control on active key only; no secrets rendered) | PASS (F-039 one-time key screen verified earlier) | n/a — revoke is the only mutating op | |
| Deliveries | PASS (100 rows shown) | n/a — read-only event log, no detail view by design | n/a | n/a | 100-row cap vs 15,330 rows is the parked perf item (P-009); stat card flashes 0 while loading |
| Roles | PASS (16 rows) | PASS (opens edit form, JSON indicator present, F-018) | PASS | **PASS — real form "Update Role" click, 200** | Console warning found here → F-046 |
| Prompts | PASS (13 rows) | PASS (edit form, Update + 21 fields) | PASS | **PASS — real form Save click, 200** (system row) | |

**Save-path verification method (2026-11, second pass):** real Save/Create button clicks inside the browser forms (Puppeteer, injected `kpettit851@gmail.com` `system_admin` session), with `fetch` response capture — not curl and not API-key principals. Every mutating screen returned HTTP 200 on its PATCH/POST, including `account_id NULL` system rows on pipelines/ai-agents/prompts/integrations. Earlier API-key curl checks are noted where they apply; API-key PATCHes succeed where session PATCHes used to fail, which is why F-047 was invisible to earlier verification.

Caveats: (1) `Apps` was skipped per instruction — it is being hidden. (2) No UI delete exists for timers or system-owned types (API/service-role only). (3) ~~F-046: 9 pages still carry `CIL[END]` markers inside JSX~~ — **fixed 2026-11**: all 9 markers relocated to after each component's closing brace; verified live with zero DOM leaks and no `validateDOMNesting` warnings. (4) Deliveries stat cards flash 0 before the (slow, ~4s) list request resolves. (5) ~~Types create shows a blocking native `alert()` on client-side validation failure~~ — **fixed 2026-10-30** (F-050): all 6 `alert()` call sites across 4 admin pages replaced with inline error UI.

### Not done

- Changes are uncommitted; no PR.
- CIL: re-synced 2026-10-26 (see "CIL sync" above; call-edge mapping caveat). `spine_cil_detect_changes` only covers the 5 files in the project's `selected_paths`, none of which we touched, so it cannot be used to check this work; `spine_cil_validate_file` per file is the check.
- Tests: 10 unit tests added (5 for `resolveAppUuid`, 5 for `omitSecretFields`). Still no coverage for admin pages, `useListSchema`, the `timers`/`integrations` handlers, or `api-keys` create (F-033).
- API-key create flow (F-039) was exercised end to end in the browser once; `key_hash` stripping (F-040) was verified live (list and get) after a restart.

## 11. Parking lot (decided 2026-10-25)

Decision: runtime UIs under admin (`/spine-framework/admin/runtime/*`) are hidden from the admin nav and parked until after launch.

Rationale:
- Only developers see these screens.
- Accounts, people and runtime records are owned by custom apps, which read and write them through `/api/admin-data`, so admin is not the system of record for them.
- Runtime records are polymorphic: behavior comes from the type's `design_schema`, which a generic table-level form cannot know. Generic create is broken for every entity and a generic edit path would bypass that logic.

What changed:
- Runtime group removed from `AdminSidebar` nav only. Routes (`runtime/:entity`, `/new`, `/:id`) stay mounted, so deep links still work and un-hiding is one entry in `navigationSections`.
- The Phase 2 `DataDetailPage` column-fallback and its unverified save path were reverted (file back to its committed state). Detail pages for records without a `default_detail` view will again show "Failed to load record or schema" if reached by URL.
- The `useListSchema` fix (`action=list`, use result only when exactly one type matches the kind) is kept: it stops a 500 on every runtime list load and is shared with `GenericListPage`.

Parked findings: F-001, F-002, F-014, F-027, P-007, P-010 (and F-031 with the marketplace removal below). Related but not parked: F-015 (full-page reloads on row click) remains open for the non-runtime lists.

Revisit questions for post-launch:
- Read-only inspector for Items/Threads/Messages/Links/Watchers/Attachments/Progress (columns shown, jsonb as raw JSON), no create/edit/delete in admin.
- Browse items by type from the Types detail page ("Items using this type").
- Whether Accounts and People need an admin lifecycle surface (deactivate, role change). Not checked: whether admin-created accounts/people would bypass registration/placement flows and the `account_paths` hierarchy.
- Paginate or filter high-volume lists (Links 6.7k, Items 8.6k).

### Parking lot: remove `marketplace` (db, docs, code)

Decision (2026-10-25): remove the `marketplace` app. Nothing has been removed yet. This entry scopes it from what was verified on this date.
**Update 2026-11: deferred — skip for this release.** The 4 open questions below still need answers before removal; the app stays as-is.

What `marketplace` is: an `apps` row (slug `marketplace`, name "Spine Marketplace", description "Public feed of Spine apps — official and community-submitted", `renderer = generic`, `route_prefix = /marketplace`, `required_roles = [member]`, created 2026-07-19). Nav is "Browse Apps" and "My Submissions", both on type `marketplace_app`. There is no `marketplace` folder under `custom/apps`.

DB footprint (project `jyanuujwuuxhklpusssy`, checked by count):
- `apps`: 1 row (`marketplace`)
- `types`: 1 row (`marketplace_app`, kind `item`, 9 fields: category, git_url, npm_package, rating, install_count, screenshots, spine_version_min, install_instructions, status; no `default_list`/`default_detail` views)
- `items` owned by the app: 0. `link_types`, `pipelines`, `triggers`, `ai_agents`, `prompt_configs`, `api_keys` owned by the app or named marketplace: 0. `roles` named marketplace: 0.
- Not checked: other tables that could reference the app id indirectly (for example `logs`, `watchers`, `integrations`), and `account`/`people` records that hold the app in `data` or in registration policy.

Code and docs references (grep of `.framework`, `custom`, `docs`, `scripts`, `config`, `templates`, `public`, plus root files; 57 matches in 11 files). These are NOT all the same thing and need separate decisions:
- The `marketplace` app itself: no code in this repo, DB rows only.
- `custom/apps/portal` (a live custom app, `renderer = custom`) has its own marketplace feature: `manifest.json` (lines 16, 26, 30: route, nav entry, `features`), `index.tsx` (lazy `MarketplacePage` and the `marketplace` route), `README.md`, `docs/discovery.md`, `LICENSE.md`. Not verified whether the portal page reads the `marketplace_app` type or the `marketplace` app. Removing the app must not break portal; confirm before touching.
- `custom/apps/cortex`: `LICENSE.md` and one event badge color for `marketplace_app_installed` in `IntelligencePage.tsx` (line 219). Confirm whether any code still emits that event.
- Admin Apps UI (`AppsPage.tsx` lines 113 and 130, `AppDetailPage.tsx` lines 360, 361, 376, 457, 475): `marketplace` is a valid value for app `app_type` and `source` (meaning "installed from marketplace"). This is a platform concept, not the app. Decide separately whether to keep it.
- `.framework/migrations/archive/consolidated-previous/010_dogfood_apps.sql`: archived seed that mentions marketplace (17 matches). Not verified whether anything still runs it on a virgin install.
- `docs/archive/2026-07-28/APPS.md` (archived doc, 1 mention).

Open questions before removal:
1. Is the portal marketplace feature being removed too, or only the `marketplace` app and its type?
2. Delete the DB rows, or set `is_active = false` first (reversible)? DB structure is treated as set, so this is data removal only, but it is still a write to the shared project and needs your explicit go.
3. Keep `marketplace` as an allowed `app_type`/`source` value in the admin Apps UI?
4. Is the archived seed referenced by any install path (virgin install would re-create the app)?

## 12. Tracking

### Status roll-up (register rows with a Status column: F, S, D; 63 rows, recounted 2026-10-30 after F-043/F-050 fixes)

| Status | Count | IDs |
|---|---|---|
| fixed | 41 | F-003, F-004, F-005, F-006, F-007, F-008, F-009, F-010, F-011, F-012, F-013, F-015, F-016, F-018, F-019, F-020, F-022, F-023, F-024, F-025, F-026, F-028, F-029, F-030, F-032, F-035, F-036, F-038, F-039, F-040, F-041, F-042, F-043, F-044, F-046, F-047, F-048, F-049, F-050, S-001, S-003 |
| partial | 1 | F-017 (API-key revoke added; read-vs-edit pattern still differs by entity) |
| parked | 9 | F-001, F-002, F-014, F-021 (nav hidden, backlog), F-027, F-031, F-033, F-034 (test-suite sprint), F-045 (CIL tool limitation, documented; new instance 2026-10-29: `reindex_chunk` and `validate_file` compute different hashes for identical content on 2 PageInstructions chunks — stable, non-oscillating) |
| open | 11 | all other F, S and D rows (the migrate dry-run listing bug and Demo's ledger drift are tracked inside F-035's row, which is resolved for dev) |
| n/a (strengths) | 1 | D-009 |

P-001 to P-014 are performance observations with no status column; none are fixed individually (P-002, P-003 and P-012 are indirectly improved by F-008, F-009 and F-007). P-015 (uuid log error) is fixed.

### Class and approval map for open and parked items

Rule agreed 2026-10-25: a finding is a UI issue if the API returns correct data and the screen is wrong; it is a functionality issue if the API itself is wrong. Core function changes need a strong argument and your approval. Database structure is treated as fixed; any DB write needs explicit approval.

| IDs | Class | Needs your approval before change? | Note |
|---|---|---|---|
| F-035 | done (DB reconcile) | n/a | Applied to dev 2026-10-26, all post-checks passed. Do NOT run `migrate` on the shared DB anyway: its dry-run listing bug and Demo's own ledger drift remain (noted in the F-035 row) |
| F-036 (enforcement), F-037 | done | n/a | 30-day retention enforced in code 2026-10-26 at all four call sites; `cleanup_old_logs` RPC now exists on dev (F-035). Remaining sub-decision: log levels |
| F-009, F-038 | done (UI) | n/a | Fixed 2026-10-26; the optional DB index was not added and is not needed |
| F-040 | done | n/a | Approved, implemented, verified live 2026-10-26 |
| F-042 | done (core fn / CLI) | n/a | Approved and fixed 2026-10-26: `key_prefix` lookup + `verifyApiKey`; 4 unit tests; not yet exercised live |
| P-001 to P-014 | core fn and/or DB | Deferred | **2026-11 decision: performance backlog, not launch-blocking**; triage post-launch |
| S-001, S-003, F-039 | done | n/a | Fixed 2026-10-26 (see the rows and section 14 Outcome) |
| S-002, S-004, D-001 to D-008 | docs and tooling | No (Phase 3) | |
| F-011, F-012, F-013, F-015, F-016, F-018, F-019, F-020, F-022, F-023, F-024, F-025, F-029, F-032 | done (UI) | n/a | Fixed 2026-11 after verifying API payloads; F-017 partial (revoke control added, edit-pattern difference remains) |
| F-021 | done (nav hidden) | n/a | Testing group removed from AdminSidebar 2026-11; test-running UI is backlog |
| F-026, F-028, F-030 | done (core fn) | n/a | Approved and fixed 2026-11, verified live (see rows) |
| F-033, F-034 | tests | No | |
| F-001, F-002, F-014, F-027, P-007, P-010 | UI, parked | n/a | Revisit post-launch (section 11) |
| F-031 and the `marketplace` removal | DB, code, docs | Yes | Open questions in section 11 |

### Pending steps

1. Review and commit the Phase 2 files (nothing is committed): the 13 modified source files in section 10, the new unit test files (`api-keys-omit-secret-fields`, `logging-app-id`), migration 069, and decide whether `docs/audit/` and `security-audit.md` belong in the commit.
2. CIL: synced (section 10); optionally run a project-wide mapping to add call edges for `resolveAppUuid` and `omitSecretFields`.
3. F-036: done — 30-day retention enforced in `system-cron.ts`, `logs.ts`, `observability.ts` (RPC exists after F-035). F-042 (CLI API-key auth): fixed in `cli/context.ts` + 4 unit tests.
4. F-035: resolved for dev 2026-10-26 (see the row). Still do not run `migrate` against the shared DB — the dry-run listing bug is unfixed and Demo's own ledger drift is untouched.
5. Decide the open questions in section 11 (marketplace; runtime UI revisit), post-launch.
6. Phase 2 continuation: all actionable findings resolved or parked as of 2026-10-30 — F-043 (CIL chunker TSX defects) and F-050 (blocking alert UX) were the last open code-level findings and are now fixed. Remaining open work: Phase 3 docs (step 7), performance backlog (deferred), marketplace removal questions (deferred), log-levels monitoring (deferred).
7. Phase 3: documentation (D-001 to D-008, S-002, S-004, F-037). Decisions captured in section 15 (2026-10-29). Build order agreed: D-005 in-UI instructions first (configs batch), then S-002/D-008 scriptable login + first-admin, then D-003/D-004/S-004 install/env docs, then D-001/D-002 reference docs.

## 13. Decisions needed: P-015 and F-008 (traced read-only 2026-10-26)

No code or DB was changed for these. Both fixes are core/DB, so they need your approval.

### P-015: admin-data operation logs silently dropped (slug written to a uuid column)

Impact: the `admin-data.*` timing/error logs are lost for every browser request that carries `x-app-id`, including your custom apps (`demo`, `answer-once`, `workbench`, ...). `logs.app_id` has never been populated.

Options:
- A. Minimal: in `logging.ts`, write `app_id` only when `ctx.appId` is a uuid, otherwise null, and put the slug in `metadata` (`buildMetadata`). Logs start being written again, `app_id` stays null.
- B. Correct: resolve the slug to the app uuid (apps has 9 rows; there is already a cached slug lookup pattern in `_shared/security.ts` `getAppConfig`) and store that uuid in `app_id`. Logs written and attributed to the app. Slightly more code in the log path.
- C. Do nothing: keep the silent loss. Not recommended.

Side effect to accept for A or B: admin-data log rows will start appearing for `demo`/`answer-once` traffic, so `logs` grows faster and the effective volume of log writes rises (log levels from `system_settings` still gate what is written). No DB structure change in either option.

My recommendation: B. If you want the smallest possible change first, A, then B later.

### F-008: Logs page stats time out (about 27s of scans)

Options:
- A. DB function change (new migration replacing `get_log_stats`): bound both statements by the date window, with a default recent window (for example 7 days) for the distinct level/source lists. Fixes the root cause. This is a function change, not a table change, but it is a DB write and needs your explicit go.
- B. UI-only: default From/To to the last 24h and stop the duplicate calls. Speeds the list and the first statement, but does NOT fix the stats call because statement 2 ignores the date range.
- C. Retention: purge old rows with the existing `logs?action=cleanup`. Deletes data; 148k rows today, up to about 5.8k per day. Only a stopgap.
- D. Add an index. Would not remove the full-account scan of statement 2, so not sufficient alone.

My recommendation: A plus B together. Without A the page still times out.

### Outcome (2026-10-26)

- P-015: option B implemented and verified (see the P-015 row).
- F-008: options A and B implemented and verified (see the F-008 row). Option C (purge) was run after you confirmed the exact action (keep 7 days, batched SQL delete, all accounts). Details and results are in F-036.

## 14. Decisions needed: F-009 and S-001 (traced read-only 2026-10-26)

No code or DB was changed for these.

### F-009: dashboard `threshold.breached` query and "Active Pipelines"

Options for the slow query:
- A. UI only: the dashboard (and any caller) passes a `date_from` for the `threshold.breached` request (for example the same window the page is showing). The query then uses the `created_at` range and stays fast as `logs` grows. No server or DB change.
- B. Add a partial index on `logs(created_at) WHERE span_name = 'threshold.breached'` (new migration). DB change; needs your explicit approval. Not needed if A is done.
- C. Do nothing: 70 ms today after the purge, but it returns as `logs` grows.

Options for "Active Pipelines" (F-038):
- A. UI label: rename to "Pipelines with runs" (matches what is counted). UI only.
- B. Make it a real count of active pipelines (needs a call to `/api/pipelines`, 10 active today). UI only, one extra request.

My recommendation: A for the query and A (rename) for the card.

### S-001: plaintext API key

- 1. Code (core fn): in `api-keys.ts` `list` and `get`, stop returning `key_value` (explicit column list or strip it). The create path already does not write it.
- 2. UI: remove the "Key Value" block from `APIKeyDetailPage.tsx:276`.
- 3. Data (write to shared DB): set `key_value = NULL` on the 2 rows that have it. This destroys the stored plaintext copy; the key itself still works through `key_hash`.
- 4. Data: deactivate the stale `devin embed regen (temp)` key (S-003). Because its plaintext was visible to admins, I'd treat it as exposed and rotate or retire it. Deactivate is reversible; delete is not.
- 5. Not recommended: dropping the `key_value` column. DB structure is treated as fixed, and a legacy column that nothing reads is harmless once it is empty and not returned.

My recommendation: 1, 2, 3 and 4 (deactivate, not delete).

### Outcome (2026-10-26)

- F-009: options A (query date window) and A (rename card) implemented; no index added.
- S-001: options 1, 2, 3 and 4 implemented as recommended (deactivate, not delete). Option 5 (drop the column) was not done.
- Verification: API list no longer contains `key_value`; both active MCP keys still authenticate (hashes verified against the local MCP config, and the `spine-framework` MCP works through `localhost:8888`).
- Found while verifying: API-key creation was broken independently (F-039); fixed and verified. `key_hash` was also stripped from API responses after checking that no UI, CLI or server path needs it from the API (F-040; verified live after a restart).

## 15. Phase 3 decisions (2026-10-29)

Product and repo decisions made with the maintainer before documentation work began.

### Product framing

- Spine Framework is marketed as a **development accelerator for agentic IDEs**: it provides "the boring 80%" (auth, RBAC, pipelines, multi-tenancy, observability) so builders focus on the 20% that makes their app unique.
- Distribution is **npm-first**, not GitHub-first: `npm i spine-framework` + `npx spine-framework init` is the canonical install path. The buyer is the developer inside an agentic IDE; the agent does the work.
- Answer Once is the proof-of-framework app and a sellable service: `@spine-framework/answer-once` + `@spine-framework/create-answer-once` (both published).
- CIL is the differentiator to surface in docs: the framework ships a machine-readable memory of itself.

### Repo topology (decided)

- **All development happens in the private monorepo forever** (`spine-framework/spine`, transferred from `art-mojo-admin/spine`). Framework and all custom apps stay co-located so core changes break app code early. Name `spine` kept; `core` rejected (repo is framework + apps, not engine only).
- GitHub repos are landing pages, not sources of truth:
  - `spine-framework/spine` — PRIVATE dev monorepo (do not rename; never reuse the name or redirects die)
  - `spine-framework/spine-framework` — PUBLIC product front door (canonical README, issues); currently a LICENSE-only stub to be filled
  - `spine-framework/answer-once`, `spine-framework/demo` (rename from `spine-framework-demo`), `spine-framework/portal` — public app landing pages as needed
- `package.json` `repository`/`bugs` fields and README GitHub links still point at `spine-framework/spine-framework`; correct when the public repo's role is final.
- Open check: Netlify sites git-linked to `spine` — verify linkage after any repo change.

### D-005 replacement design (in-UI instructions)

- `PageInstructions` changes from an inline Collapsible/Card accordion to a **right slide-out** (`components/ui/sheet.tsx`, already in the UI kit) triggered by an "Instructions" button.
- Content is **source-authored markdown** bundled at build time via Vite `import.meta.glob(..., { query: '?raw' })` — no runtime fetch, no DB storage, ships in the npm tarball.
- File layout: `.framework/src/instructions/<entity>.md` — **one file per config entity covering list + detail + create/edit**, loaded by page key on both list and detail pages.
- Pages with no md file: **button hidden** (return null).
- Markdown template (fixed sections):
  - `## What this is for` — brief explanation of the config
  - `## Fields and settings` — allowed values per field + downstream effects of each setting
  - `## Minimal config` / `## Full config`
  - `## Example` — drawn from a real custom app (Answer Once), written generically
  - `## Core files` — curated list of connected source files
  - `## Agent notes` — guidance useful to an agent WITHOUT CIL access (the npm-install case)
- First batch = all 11 config entities: types, apps, pipelines, triggers, ai-agents, timers, integrations, roles, prompts, api-keys, deliveries. Later: runtime-list/runtime-detail (generic app renderer + admin runtime), then security/observability/access/cil/kb.
- Existing hand-authored detail-page instructions (Prompts, Roles, Pipelines, API Keys fields) get **ported into the md files**, not lost. Non-config pages lose their boilerplate accordion until their batch is written — acceptable, it was D-005 boilerplate anyway.
- Docs are lintable later via the fixed section headings; md files are also CIL-chunkable for agent retrieval.

### Devin/agent documentation model

Three layers, all source-authored in the monorepo:
- `AGENTS.md` — rules (curated; the rulebook)
- `.devin/skills/` — procedures
- `instructions/*.md` — per-surface reference docs consumed by humans (Sheet) AND agents (file reads; shipped in the npm package for non-CIL environments)

### Priorities

- S-002/D-008 elevated: **scriptable first-admin + agent login is the top strategic gap** — Turnstile blocks password grants, so an agent cannot authenticate. For a product sold to agentic workflows the setup path must be scriptable (`VITE_SETUP_MODE`/`SetupPage` needs to become a documented flow or CLI command).
- D-003/D-004/S-004 next: one canonical install path; remove `VITE_SUPABASE_SERVICE_ROLE_KEY` recommendations (ships a service key to the browser — undermines the security story).
- D-002 narrowed: document the **public API surface custom apps actually call** — `admin-data`, `types`, `apps`, auth — not all 47 internal functions.
- Version discipline: published app packages must pin/peer-depend on the framework version they were last validated against.

---

## 16. Findings discovered during instruction-book verification (2026-10-30)

Writing the shipped instruction book required verifying every claim against source (`docs/audit/docs-verification.md`, ~300 evidence rows). That pass surfaced the defects below — previously undocumented. IDs continue the F/S numbering.

### Security

| ID | Sev | Finding | Evidence |
|---|---|---|---|
| S-005 | High | **FIXED 2026-10-30**: update now audits `credentials` as `{__redacted: true}`; DB write untouched. 3/3 tests. | `integrations.ts`, `tests/unit/integrations-audit-redaction.test.ts` |
| S-006 | Med | **FIXED 2026-10-30**: handler now throws `statusCode: 403` unless `isSystemAdmin(ctx.principal)` (`_shared/principal`). 4/4 tests. | `debug-auth.ts`, `tests/unit/debug-auth.test.ts` |
| S-007 | High | **FIXED 2026-10-30**: all five surfaces gated — system-only for global ops (logs cleanup), account-scoped for the rest; `delivery_id`/retry/`account_id_override` verified against ctx.accountId for non-system principals; internal SYSTEM_PRINCIPAL paths preserved. 31 tests. | logs/api-keys/deliveries/embeddings/integration-outbound + `account-scoping-gates.test.ts`, `deliveries-account-scoping.test.ts` |
| S-008 | Med | `invites` public handler: anonymous callers on gated actions get HTTP 500 (not 401); `list-invites` accepts arbitrary `account_id` with no membership check | `functions/invites.ts` |
| S-009 | Low | `ban_user`/`unban_user` asymmetry — ban can write an account-wide blocklist row; unban only revokes person/email/ip rows | `functions/security.ts` |
| S-010 | Med | `admin-funnel`, `admin-install-funnel`, `admin-signals` export no `handler` — currently uninvocable; if ever wired: `adminDb` + no role checks + cross-account PII | the three function files; `security-audit.md` premise stale |

### Additional findings from fix verification (2026-10-30)

| ID | Sev | Finding | Evidence |
|---|---|---|---|
| S-011 | High | **FIXED 2026-10-30**: create gates `scopes`/`is_internal` behind `isSystemPrincipal` — non-system callers get `statusCode: 403` on `*:*` or `is_internal`, other requested scopes are clipped to the caller's own, omitted scopes inherit. 5/5 tests. | `api-keys.ts` create, `tests/unit/api-keys-create-scope-gate.test.ts` |
| F-074 | Low | `config/tsconfig.cli.json` include paths resolve under `config/` and match zero files — CLI source is never typechecked. Open. | `config/tsconfig.cli.json` |

### Functional

| ID | Sev | Finding | Evidence |
|---|---|---|---|
| F-051 | Med | `requireSystemContextWithAudit` denials return `{data:{statusCode:403}}` inside HTTP 200 (security.ts, tests.ts) | **FIXED**: ctx overload now throws `Object.assign(new Error(...), {statusCode:401|403})`; `createHandler`'s catch maps `err.statusCode` to a real HTTP status via `structuredError`. Call sites simplified to bare gate calls (throw propagates). 6 tests in `tests/unit/system-context-denial.test.ts` assert real 403/401 |
| F-052 | High | **FIXED 2026-10-30**: early return removed; quiet ticks run timers/thresholds/cleanup/retries; retry block got missing try/catch; `schedules_due` in response. 4/4 tests. | `system-cron.ts`, `tests/unit/system-cron.test.ts` |
| F-053 | Med | `system.ts` scans dead `v2-core/` paths and queries `schema_migrations` while the CLI writes `_spine_migrations` — manifest/health partially hollow | `functions/system.ts` |
| F-054 | Med | `migrations` CLI `status`/`list` reads `supabase_migrations.schema_migrations` (wrong ledger) — everything reports pending | `.framework/cli/commands/migrations.ts` |
| F-055 | High | **FIXED 2026-10-30**: `dev` runs real flow (assemble → verify → vite, `--netlify` for functions loop, `custom/` watcher); `generate` is a deprecation stub pointing at create-app/validate-schema. Verified with real vite spawn. | `dev.ts`, `generate.ts` |
| F-056 | High | **FIXED 2026-10-30**: create/update/toggle arm `next_execution` (explicit or computed from interval/run_at); `interval_minutes` canonical + `interval_seconds` fallback in migration 071 (incl. backfill); UI seeds `interval_minutes`; `is_active` now honored on create. 12/12 tests. | `timers.ts`, `071_timer_interval_keys.sql`, `TimerDetailPage.tsx`, `tests/unit/timers.test.ts` |
| F-057 | High | **FIXED 2026-10-30**: migration `070_app_type_schema_rpcs.sql` restores all four (ported from original v2 definitions, SECURITY INVOKER, verified in PGlite). Apply to live DBs. | `migrations/070_app_type_schema_rpcs.sql` |
| F-058 | Med | `fireDeleteTriggers` imported but never called in `admin-data` remove — `item_deleted` triggers can never fire | `admin-data.ts` |
| F-059 | Med | Pipeline `agent_inference` stage returns a mock response unless `config.webhook_url` is set — does not invoke `ai_agents` directly | `_shared/pipeline-runner.ts`, `integration-outbound.ts` |
| F-060 | Low | Inbound webhook retry unimplemented; `integration-routes` catch re-marks all post-insert errors `pending` — inbound deliveries can never fail terminally | `integration-routes.ts`, `retry-deliveries.ts` |
| F-061 | Low | `pipelines.list` destructures `include_inactive` but never applies it | `pipelines.ts:92` |
| F-062 | Med | `apps.update`/`roles.update` have no field allowlist — every body key is written (other entities allowlist) | `apps.ts`, `roles.ts` |
| F-063 | Low | `uninstall-app --keep-data` is parsed but never read (no-op); `update-app` skips migrations AND seeds | `cli/commands/` install-app/update-app |
| F-064 | Med | `TestRunDetailPage` calls `/api/test-runs` (nonexistent — real endpoint is `tests`) so the detail route is broken; `executions/:id` renders the list, no detail view | `pages/admin/` test/executions pages |
| F-065 | Med | **FIXED 2026-10-30**: absent/empty `api_token` on `generic-http` = unauthenticated call (adapter decides auth). Strict providers still fail closed; unset env_var still throws. 5 tests. | `integration-outbound.ts`, `integration-outbound-credentials.test.ts` | fixed: `execute` in `integration-outbound.ts` now treats an absent or empty-literal credential as "no auth" — resolution is skipped (still audited as `credential_missing`/`credential_empty` with `skipped: true`) and the adapter decides whether a key is required (`generic-webhook-outbound` only sends Bearer when one resolved; openai/resend still throw). `env_var`-missing remains fatal. Covered by `.framework/tests/unit/integration-outbound-credentials.test.ts` |
| F-066 | Med | **FIXED 2026-10-30**: migration `073_seed_member_roles.sql` seeds both with `is_system:false` (invites.ts rejects system roles); ON CONFLICT no-op where apps already claimed slugs. | `073_seed_member_roles.sql` |
| F-067 | Low | `'own'` record_permissions evaluation reads `record.type_schema` (a key records don't carry) — dead code; `min_role` on apps is a role slug, not a level enum | `permissions.ts:641-648`, `AppWrapper.tsx:58-64` |
| F-068 | Med | Credential redaction over-broad: pluralization bug means non-admin second-surface config reads collapse to `{id}` — secrets never leak but nothing else is returned either | `SECOND_SURFACE_TABLES` lookup |
| F-069 | Low | Auth rate-limit failures lack `statusCode` — surface as HTTP 500 not 429/401 | auth rate-limit path |
| F-070 | Low | `test_runs` vitest reporter exists but isn't registered (`reporters: ['default']`) | `vitest.config.ts` |
| F-071 | Low | `scripts/app-install-cli.ts` is orphaned (references nonexistent `docs/app-installation/`) | script header |
| F-073 | High | **FIXED 2026-10-30**: `slug text NOT NULL` in fresh-install schema (001) but create handlers for triggers/timers/pipelines/ai_agents/test_runs/item_progress/invites never write `slug` — inserts fail on fresh-chain DBs. Migration `072_slug_autofill.sql` adds a `spine_fill_slug()` BEFORE-INSERT trigger deriving `slug` from `name` (unique per `app_id`, suffixed on collision); no-op when caller supplies slug. |
| F-072 | Med | `npm run typecheck` does not cover functions — `tsconfig.functions.json` typechecks `.assembled/` output, not source; custom functions import `./_shared` which only resolves post-assembly | `config/tsconfig.functions.json` |

### Documentation/environment notes surfaced

- `INTERNAL_INVOKE_SECRET` is a hard requirement for trigger→pipeline dispatch (`trigger-engine.ts:223-252`) — was undocumented; now in `reference/env-vars.md` + `operations/troubleshooting.md`.
- `system-admin` is a **dead role key** — only `system_admin` matches (verbatim string match); the repo's own AGENTS.md and several UI placeholders use the hyphenated form. Fixed in shipped docs; monorepo AGENTS.md still has it.
- Trigger event names are `item_created`/`item_updated` (snake_case); the admin trigger form's own placeholder `item.created` is stale.
- Real table name is `webhook_deliveries`, not `public.deliveries`.

### Audit rows closed by the instruction book

| Row | Resolution |
|---|---|
| D-001 | closed — `instructions/guide/` + per-page docs replace the stale `admin-routes.md` (now excluded from the package) |
| D-002 | closed — all 47 functions documented (`reference/functions/`: 35 full pages + 12 `cil-*` internal one-liners + index) |
| D-003 | in-progress — `guide/01-install-and-first-run.md` is canonical in-package; npm README rewrite is Phase 6 |
| D-004/S-004 | in-progress — `reference/env-vars.md` + `operations/security-checklist.md` flag `VITE_SUPABASE_SERVICE_ROLE_KEY` as unsafe; stale guidance may remain in shipped `.framework/docs/guides/*` (recheck) |
| D-005 | closed — Sheet-based `PageInstructions`, route-derived `pageKey`, 11 entity docs + 10 admin-page docs, all verified |
| D-006 | in-progress — task/ops docs now describe the custom-app model; `custom/README.md` itself still stale (unshipped) |
| D-007 | closed — `reference/database.md` + `tasks/write-a-migration.md` document gaps 22–31, 39–41, 63 |
| D-008/S-002 | closed — docs + engineering resolved: `npx spine-framework bootstrap` (`.framework/cli/commands/bootstrap.ts`) is the scriptable first-admin + first-key path (idempotent, `--email`/`--password` for a confirmed auth user, `--scope` for narrower keys); documented in `guide/01-install-and-first-run.md` + `reference/cli.md`; browser path (register → Admin → Configs → API Keys → `x-api-key`) still documented alongside. `tests/unit/bootstrap.test.ts` (9 tests). Supabase email-confirm remains an operator setting for the browser path only |
| F-037 | closed — `get_log_stats` 7-day default documented in `reference/functions/logs.md` + `concepts/observability.md` |
