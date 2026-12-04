---
describes:
  commit: e271544
  version: "0.6.1"
  note: "point-in-time plan archived at 0.6.1; superseded by shipped work or the app sunset (0019)"
---

# Workbench MVP + Core Alignment Plan

## Purpose

Close out Workbench to a trustworthy MVP and bring it into 100% Spine Way compliance, based on the live audit of `custom/apps/workbench/` (UI walkthrough + code review, logged in as `support@spine-framework.com` against `localhost:8888/workbench`) and the design decisions made in response to it. Two problems drove this plan:

1. Workbench's data model and IA had accumulated primitives (`workbench_incident`, an "Operations" pillar) that don't match how the app is actually meant to work, plus several stub pages and nav/manifest drift that misrepresent what's built.
2. Workbench's custom functions and its `spine-workbench` MCP server write runtime records directly via `adminDb` instead of `/api/admin-data`, and — separately — reimplement Knowledge/CIL/Logging/Observability instead of calling the core (`spine-framework` MCP + `.framework/functions/*`) implementations that already exist for exactly this purpose.

This plan is scoped to `custom/apps/workbench/` only. It does not modify `.framework/` (core is already built for the capabilities this plan needs) or `custom/apps/cortex/`.

## Related plans

- [`core-spine-framework-mcp.md`](./core-spine-framework-mcp.md) — moved CIL/architect/KB tooling into `.framework/` and the `spine-framework` MCP. States as an explicit open item (line 96): *"`custom/apps/workbench/functions/custom_workbench-cil-*` become thin HTTP wrappers around `.framework/functions/_shared/cil.ts` after `spine-framework` is live."* `spine-framework` is live; this plan is the follow-through on that item.
- [`kb-ingestion-observability-mcp.md`](./kb-ingestion-observability-mcp.md) — built `spine_observability_*`/`spine_logs_*` MCP tools and KB ingestion, explicitly listing as a **non-goal**: *"No change to `custom/apps/workbench/functions/custom_workbench-cil-*` ... a separate audit should confirm those already proxy `.framework/functions/_shared/cil.ts`."* That audit is done (see Findings below) — they do not proxy core; this plan fixes that.
- [`spine-workbench-mcp-and-skills.md`](./spine-workbench-mcp-and-skills.md) — describes the intended `spine-workbench` MCP design (delegate CIL/reasoning to `spine-framework`, keep only Workbench-lifecycle side effects). The as-built server (`custom/apps/workbench/mcp/`) does not match this design yet; this plan brings it in line, and corrects the file-layout drift between that doc (`mcp/shared/db.ts`, `mcp/tools/docs.ts`/`test.ts`/`code-links.ts`) and what's on disk (`mcp/db.ts`, `mcp/tools/lifecycle.ts`/`sdlc.ts`/`agent.ts`).

## Audit findings this plan is based on

- **Dead type**: `workbench_incident` is seeded but nothing creates one. The actual escalation path (`escalateItem` in `mcp/tools/sdlc.ts`, `useActiveSev1` hook) treats an incident as a `workbench_work_item` with `data.work_type: 'bug'`/`data.severity: 'sev1'`. Decision: incidents are escalated bugs, not a separate primitive.
- **Wrong mental model for "Operations"**: bugs (including SEV1 bugs) are not an SDLC phase, they're a class of work competing for the same backlog/prioritization as planned work. This kills the case for a dedicated "Operations = incident response" pillar. What legitimately remains as "Operations" (monitoring, smoke tests, E2E deployment validation via runbooks) is a real, distinct, *unbuilt* capability — parked, not part of this MVP.
- **Rule #4 violations (runtime CRUD bypassing `/api/admin-data`)**: `custom_workbench-create-test-plan.ts`, `custom_workbench-create-docs-ticket.ts`, `custom_workbench-intake.ts`, `custom_workbench-cil-projects.ts`, and every tool in `mcp/tools/lifecycle.ts` + `mcp/tools/sdlc.ts` + `mcp/tools/agent.ts` write to `items`/`threads`/`messages`/`links` via `adminDb` with a synthetic principal, bypassing validation, permissions, triggers, and audit.
- **Duplicated business logic**: "create test plan," "create docs ticket," and "escalate" each exist twice — once as a Netlify function (used by the web UI's Actions panel) and once as an MCP tool (used by Devin) — independently implemented, both bypassing admin-data.
- **CIL/KB/Logging duplication, not a Core gap**: Core already has this fully built — `.framework/functions/cil-agent.ts`, `cil-agent-ingest.ts`, `cil-callmap.ts`, `cil-config.ts`, `cil-context.ts`, `cil-doc.ts`, `cil-embeddings.ts`, `cil-graph.ts`, `cil-ingest.ts`, `cil-pipeline.ts`, `cil-project.ts`, `cil-validate.ts`, `kb.ts`, `logs.ts`, `observability.ts`, plus the matching `spine_cil_*`/`spine_kb_*`/`spine_logs_*`/`spine_observability_*` tools on the `spine-framework` MCP. `custom_workbench-cil-{search,ingest,graph,agent,health,proposals,projects}.ts` reimplement this from scratch (their own `match_embeddings` calls, their own file-scanning ingestion, their own `adminDb` writes) instead of calling it — one file's own doc comment says this was a deliberate fork ("keep CIL in Workbench"), not an oversight.
- **CIL is wired up but disabled**: the Intake and Research agents (`mcp/tools/agent.ts`) pass `cilConfig = { enabled: true, ..., use_cil_tools: false }` to `runAgent()` — CIL is scoped to the item's project but tool calls are explicitly turned off, so the agents don't actually retrieve code context at run time despite the UI showing a "Relevant Artifacts" section.
- **Logging duplication causes a visible bug**: `custom_workbench-observability.ts`'s `getLogStats` and the Logs page report different numbers than the DevOps Dashboard for the same underlying `logs` table/time window (observed live: Logs page showed 0 events/0 errors, DevOps Dashboard showed 1,990/4) — two independent query implementations of the same data.
- **Declared-but-missing capability**: `manifest.json.config.agents.devin_can_claim: true` and `production_action_requires_approval: true` are asserted, but no claim/assignment primitive exists anywhere (`assignee` is a free-text field on a form, no atomic claim, no approval gate before any action).
- **Nav/manifest drift**: `manifest.json.nav_items` lists Delivery/Quality/Observe/Operations/CIL as top-level nav; the real `WorkbenchSidebar.tsx` doesn't expose most of them (DevOps Dashboard and CIL are real but only reachable via typed URL or a Command Center card). `Command Center`'s 7 of 8 stat cards are hardcoded `"—"`. `operations/sev1` and `incident/board` routes redirect to a stub page instead of the working `IncidentDashboard`. Several list views (Discovery Board, Initiatives, Epics) render blank title/status on some rows (data-quality bug, not scoped to a page). `DevOps Dashboard`'s "Avg Trace Duration" tile reads `0 ms` despite non-zero traces.
- **Unbuilt-but-declared pillars**: Delivery (`PipelineRunsPage`, `DeploymentsPage`, `EnvironmentsPage`, `ReleasesPage`) and Quality (`UnitTestsPage`, `IntegrationTestsPage`, `E2ETestsPage`, `TestRunsPage`) are all literal "Coming Soon" stubs, despite their types being seeded and despite the exact generic-list pattern that makes every other working page in this app free (`RecordListPage`/`RecordDetailPage` + `design_schema`) being available to them at no extra cost.

## Non-goals

- No changes to `.framework/` (core is already correct here).
- No changes to `custom/apps/cortex/` (out of scope; Cortex's own CIL duplication is a separate cleanup, not blocking this plan).
- No build-out of the "Operations" pillar as newly defined (monitoring, smoke tests, E2E deployment validation via runbooks) — explicitly parked. `workbench_runbook`/`workbench_postmortem` types stay seeded but dormant; no pages.
- No new database tables/columns/migrations. Everything below is achievable with existing `items`/`threads`/`messages`/`links` primitives and existing seeded types.
- No rebuild of the CIL/KB/Logging *service layer* — it already exists in `.framework/`. This plan only changes what Workbench calls.

## Where it lives (after this plan)

```text
custom/apps/workbench/
  functions/
    custom_workbench-create-docs-ticket.ts   → calls /api/admin-data (was: adminDb)
    custom_workbench-create-test-plan.ts     → calls /api/admin-data (was: adminDb)
    custom_workbench-escalate.ts             → calls /api/admin-data (was: adminDb)
    custom_workbench-intake.ts               → calls /api/admin-data (was: adminDb)
    custom_workbench-add-comment.ts          → calls /api/admin-data (was: adminDb, verify)
    custom_workbench-observability.ts        → calls .framework logs.ts/observability.ts logic (was: bespoke log query)
    custom_workbench-cil-*.ts                → DELETED; CIL calls go through .framework/functions/cil-*.ts or spine_cil_* directly
  mcp/
    tools/lifecycle.ts, sdlc.ts, agent.ts    → call /api/admin-data via machine (X-Api-Key) auth (was: adminDb)
    tools/lifecycle.ts, sdlc.ts              → dedupe with the Netlify functions above (one implementation, two callers)
  pages/
    delivery/{PipelineRunsPage,DeploymentsPage,EnvironmentsPage,ReleasesPage}.tsx → generic RecordListPage/RecordDetailPage
    quality/{UnitTestsPage,IntegrationTestsPage,E2ETestsPage,TestRunsPage}.tsx    → generic RecordListPage/RecordDetailPage
    WorkbenchDashboard.tsx                   → real admin-data counts instead of "—"
    kb/KBPage.tsx                            → verified to call .framework/functions/kb.ts
  components/
    WorkbenchSidebar.tsx                     → adds DevOps Dashboard + CIL; Operations removed
  seed/types.json                            → workbench_incident removed; workbench_runbook/postmortem left dormant
  manifest.json                              → nav_items matches sidebar; Delivery/Quality kept, Operations removed
  index.tsx                                  → operations/* redirects point at incident/dashboard; devops/dashboard + cil/* reachable from nav
```

## Implementation phases

### Phase 1 — Data model: collapse Incident into Work Item

- [ ] Remove `workbench_incident` from `seed/types.json` (confirm nothing else references it — the audit found no creator of this type).
- [ ] Confirm `workbench_work_item.design_schema` has first-class `severity` and `incident_status` fields (currently read/written via `data.severity`/`data.incident_status` — promote to documented fields if not already, no migration needed since these are `items.data` keys).
- [ ] Make `IncidentDashboard.tsx` the single source of truth for incident views (it already queries `workbench_work_item` correctly).
- [ ] Repoint `operations/sev1` and `incident/board` routes in `index.tsx` at `IncidentDashboard` instead of the stub `SEV1Page`; remove `SEV1Page.tsx`.
- [ ] Remove the Incident-specific stub from `WorkbenchPlaceholderPage` routing if any remain after the redirect fix.

**Definition of done:** there is exactly one incident-tracking surface (`IncidentDashboard`, backed by `workbench_work_item`), reachable from every route that currently claims to be about incidents/SEV1.

### Phase 2 — Park Operations (as newly scoped: monitoring/smoke-test/E2E-deployment-validation)

- [ ] Remove Operations from `manifest.json.nav_items` and from `WorkbenchSidebar.tsx` (it's already absent from the sidebar; make the manifest match).
- [ ] Remove `RunbooksPage.tsx`/`PostmortemsPage.tsx` stub pages and their routes from `index.tsx`, or leave the routes pointing at `WorkbenchPlaceholderPage` with an explicit "parked" description — pick whichever keeps `index.tsx` simplest; do not build real pages.
- [ ] Leave `workbench_runbook`/`workbench_postmortem` types seeded (dormant, no page) for future use.
- [ ] Add a one-line design note (in this doc or a follow-up ticket) that when Operations is unparked, it should likely be a sub-view of Delivery (deployment → smoke test/E2E run), not a fifth top-level pillar.

**Definition of done:** nothing in the nav or manifest implies Operations exists as a working feature.

### Phase 3 — Spine Way compliance: MCP tooling and custom functions through `/api/admin-data`

This is the non-negotiable part of the plan — it does not wait on Phase 5.

- [ ] Give the `spine-workbench` MCP server a scoped machine principal: create an `api_keys` row (see `.framework/functions/_shared/principal.ts` → `resolveMachinePrincipal`) with the minimum scopes needed (`items:write`, `links:write`, `threads:write`, `messages:write`, or whatever granularity admin-data's permission model supports), instead of the current raw Supabase service-role client in `mcp/db.ts`.
- [ ] Replace every `adminDb.from(...).insert/update/select` call in `mcp/tools/lifecycle.ts`, `mcp/tools/sdlc.ts`, and `mcp/tools/agent.ts`'s thread/message helpers with HTTP calls to `/api/admin-data`, authenticated via `X-Api-Key`.
- [ ] Do the same for the Netlify functions with direct `adminDb` writes: `custom_workbench-create-test-plan.ts`, `custom_workbench-create-docs-ticket.ts`, `custom_workbench-intake.ts`, `custom_workbench-escalate.ts` (verify `custom_workbench-add-comment.ts` too).
- [ ] **Deduplicate**: since "create test plan," "create docs ticket," and "escalate" exist once as a Netlify function and once as an MCP tool with identical business rules, consolidate into one implementation. Recommended shape: keep the logic in the Netlify functions (already the pattern other admin-data-backed logic follows), and have the MCP tools call those functions' HTTP endpoints rather than reimplementing the logic inline.
- [ ] Verify `resolveMachinePrincipal`'s existing `api_key_usage_logs` write + admin-data's own audit emission now gives real attribution for every Devin-initiated action — this was a flagged concern (no audit trail on the agent-facing write path) and should be resolved as a side effect, not a separate task.

**Definition of done:** `grep -r "adminDb" custom/apps/workbench/mcp/ custom/apps/workbench/functions/custom_workbench-{create-test-plan,create-docs-ticket,intake,escalate,add-comment}.ts` returns nothing for `items`/`threads`/`messages`/`links` writes (reads of `types`/`apps`/lookup tables that don't go through admin-data's entity model are acceptable, matching Rule #7's "use `adminDb` only when bypassing RLS is necessary" — id/type resolution lookups are the accepted case).

### Phase 4 — Claim/assignment primitive

- [ ] Design a minimal atomic claim: a `PATCH` through `/api/admin-data` with an optimistic precondition (e.g., only succeed if `data.assignee_id IS NULL` or matches the current value), so two callers can't both "win" a claim on the same item. Confirm whether `/api/admin-data` already supports conditional updates; if not, this needs a small, explicitly-scoped admin-data enhancement (core-side, out of this plan's normal scope — flag to framework owner rather than working around it in Workbench).
- [ ] Add `spine_workbench_claim_item` (and `spine_workbench_release_item`) MCP tools, routed through admin-data per Phase 3's pattern.
- [ ] Enforce `production_action_requires_approval` (currently declared, unenforced): define which actions count as "production" for Workbench (likely: escalate, any status transition to `done`/`released`) and require an explicit approval step (a human-set field or a second confirmation call) before those complete.
- [ ] Surface claimed/unclaimed state in `WorkBoardPage`/`WorkItemDetailPage` so humans can see what an agent has claimed.

**Definition of done:** two concurrent `spine_workbench_claim_item` calls on the same work item — one succeeds, one gets a clear "already claimed" error.

### Phase 5 — Route Workbench's Knowledge/CIL/Logging usage through Core

- [ ] Delete `custom_workbench-cil-search.ts`, `custom_workbench-cil-ingest.ts`, `custom_workbench-cil-graph.ts`, `custom_workbench-cil-agent.ts`, `custom_workbench-cil-health.ts`, `custom_workbench-cil-proposals.ts`, `custom_workbench-cil-projects.ts`.
- [ ] Repoint every page that called those functions (`pages/cil/*.tsx`) at `.framework/functions/cil-*.ts` equivalents, or — since these are AI-facing operations more than end-user CRUD — evaluate whether some of these pages should simply go away in favor of using `spine_cil_*` MCP tools directly (no Workbench-specific UI needed for e.g. `cil-health`/`cil-proposals` if Devin is the actual consumer).
- [ ] Flip `use_cil_tools: false` → `true` in `mcp/tools/agent.ts`'s `runIntakeAgent`/`runResearchAgent` `cilConfig`, so the agents that are supposed to surface "Relevant Artifacts" actually call CIL at run time.
- [ ] Replace `custom_workbench-observability.ts`'s bespoke `getLogStats` (and any other duplicated query logic) with calls into `.framework/functions/logs.ts`/`observability.ts` (or the underlying shared modules, per whatever `kb-ingestion-observability-mcp.md` Phase 2 factored out) — this is expected to resolve the Logs-page-vs-DevOps-Dashboard number mismatch as a side effect, not a separate fix.
- [ ] Verify `pages/kb/KBPage.tsx` and `KBArticleEditorPage.tsx` call `.framework/functions/kb.ts` (via whatever the standard app-facing KB API is) rather than a Workbench-local reimplementation; fix if not.
- [ ] Scope the `spine-workbench` MCP server down to Workbench-lifecycle tools only (track_idea, start/approve discovery, convert/reject/park idea, add_thread_message, create_docs_ticket, create_test_plan, link_code, escalate, claim/release once Phase 4 lands) — no `spine_workbench_cil_*` or `spine_workbench_kb_*` tools; Devin should call `spine-framework`'s `spine_cil_*`/`spine_kb_*`/`spine_logs_*`/`spine_observability_*` directly for those.
- [ ] Reconcile `mcp/db.ts` / `mcp/tools/*.ts` file layout against `spine-workbench-mcp-and-skills.md`'s documented layout (`mcp/shared/db.ts`, `mcp/tools/docs.ts`, `mcp/tools/test.ts`, `mcp/tools/code-links.ts`) — either update the doc to match reality or rename to match the doc; pick one and stop the drift.

**Definition of done:** no file under `custom/apps/workbench/` calls `match_embeddings`, `callOpenAIEmbeddings`, or scans the filesystem for CIL ingestion. All CIL/KB/Logging access goes through `.framework/functions/*` or `spine-framework` MCP tools.

### Phase 6 — MVP completion: nav truth, generic views, and known bugs

- [ ] Add DevOps Dashboard and CIL Projects to `WorkbenchSidebar.tsx`; align `manifest.json.nav_items` to match the real sidebar (Command Center, Intake, Planning, Work, DevOps, CIL, Cross-Role — no Delivery/Quality/Operations top-level entries unless Phase 6's generic views make them real, see below).
- [ ] Wire `pages/delivery/{PipelineRunsPage,DeploymentsPage,EnvironmentsPage,ReleasesPage}.tsx` and `pages/quality/{UnitTestsPage,IntegrationTestsPage,E2ETestsPage,TestRunsPage}.tsx` to the generic `RecordListPage`/`RecordDetailPage` components against their already-seeded types (`workbench_pipeline_run`, `workbench_deployment`, `workbench_release`, `workbench_test_case`, `test_runs`), the same pattern already used by `TestPlansPage`/`DocsTicketsPage`. Add them back to nav once real.
- [ ] Delete the orphaned `pages/work/WorkTestPlansPage.tsx` stub (duplicate of the real `TestPlansPage`).
- [ ] Replace `WorkbenchDashboard.tsx`'s hardcoded `"—"` stat cards with real `admin-data` `meta.total_count` calls (same pattern as the existing `useCount` hook used elsewhere in this codebase).
- [ ] Fix the blank title/status rendering on some Discovery Board/Initiatives/Epics list rows (root-cause: likely records created without `title`/`status` system fields set — fix at the creation path, not just the list view).
- [ ] Fix `DevOps Dashboard`'s "Avg Trace Duration" tile reading `0 ms` (aggregation bug in the trace summary rollup).

**Definition of done:** every nav item leads to a page with real data or is absent from nav; Command Center's cards reflect actual counts; the two known data bugs no longer reproduce.

## Sequencing

Phases 1–3 have no dependency on each other and can proceed in parallel. Phase 4 depends on Phase 3 (claim must go through admin-data from day one, not be built on `adminDb` and migrated later). Phase 5 depends on nothing outside this plan (Core's side is already done) but should land before or alongside Phase 3's dedup step, since the functions being deduplicated in Phase 3 are also the ones with CIL touches in Phase 5. Phase 6 is independent and can proceed at any point; it's the most divisible if this needs to ship incrementally.

## Verification

- Manual walkthrough (as done for the audit): log in as `support@spine-framework.com`, hit every nav item, confirm no "Coming Soon" pages remain under Delivery/Quality, confirm Operations is absent from nav, confirm Incident Dashboard is the only incident surface.
- `grep -r "workbench_incident"` returns no hits outside historical/archived seed files.
- `grep -r "adminDb"` in `mcp/` and the functions listed in Phase 3 returns no runtime-entity writes.
- `grep -r "match_embeddings\|callOpenAIEmbeddings"` in `custom/apps/workbench/` returns no hits.
- Two concurrent claim calls on one work item: one succeeds, one fails clearly.
- Logs page and DevOps Dashboard report the same event/error counts for the same time window.
- `spine_workbench_run_intake_agent` on a work item with a linked CIL project returns non-empty `retrieved_sources`.

## Open items

- Whether `/api/admin-data` supports the conditional/optimistic update Phase 4's claim needs, or whether that's a small core-side addition to request from the framework owner.
- Final call on deleting vs. redirecting the Operations stub pages (Phase 2) — either is acceptable, just pick one.
- Whether any `pages/cil/*.tsx` pages should be deleted outright (Devin-only tools with no human UI need) rather than repointed at core (Phase 5) — needs a per-page call once repointing starts.
- Whether Delivery/Quality should reappear as top-level nav items (Phase 6) or live under a consolidated "Delivery & Quality" group — cosmetic, decide during implementation.
