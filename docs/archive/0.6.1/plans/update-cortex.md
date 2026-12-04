---
describes:
  commit: e271544
  version: "0.6.1"
  note: "point-in-time plan archived at 0.6.1; superseded by shipped work or the app sunset (0019)"
---

# Cortex Update Plan

## Purpose

Redesign Cortex so it becomes the operational cockpit for the customer lifecycle. The app should give account-facing roles (Sales, CSM, TAM, Support) a single place to understand a customer: who they are, what they have done, what is happening now, and what to do next.

The redesign keeps all changes in `custom/apps/cortex/`, follows the `/.framework` core vs custom boundary, and uses existing Spine runtime primitives (`/api/admin-data`, `design_schema`, `public.apps` registration, RLS, and migrations).

## Decisions made

1. **Cortex has five top-level sections:**
   - **CRM** (working name; may be `crm/` route) — marketing/top-of-funnel, opportunities, deals, health.
   - **Customer** (`customer/`) — accounts, contacts, account 360.
   - **Support** (`support/`) — tickets, kanban, queue.
   - **Knowledge** (`knowledge/`) — articles in progress, published KB, ingest.
   - **Team** (`team/`) — members, invites.

2. **CRM subsection renamed:** `crm/marketing` becomes the **Top of Funnel** subsection and includes both marketing traffic and install tracking.

3. **CIL UI is removed from Cortex.** CIL remains a backend data source for Support AI retrieval and KB search.

4. **SEV1 is a priority/impact, not a support ticket status.** The `support_ticket.priority` field (or a new `impact` field) should carry SEV1.

5. **Support ticket statuses are reduced and renamed:**
   - `open` is removed because AI always attempts first.
   - `ai_responding` is the first active state.
   - `human_assigned` → `pending_review`.
   - `to_customer` → `pending_customer`.
   - `in_progress` added.
   - `resolved` means completed and waiting postmortem.
   - `closed` means fully done.
   - `community_escalated` should also be removed or merged into `pending_review`.

6. **The account detail view is an Account 360 timeline.** It shows every significant event for the account and all its contacts, summarized by AI, with links to the real records.

7. **The timeline uses hierarchical, calendar-based collapsible buckets:**
   - Future actions (tasks due today or later).
   - Today.
   - Yesterday.
   - The five days before yesterday.
   - The four full calendar weeks before the current week.
   - The three full calendar months before the current month.
   - The two full calendar quarters before the current quarter.
   - Year-level summaries.

8. **Timelines are pre-summarized and stored.** A new `timeline_summary` runtime type holds bucket summaries. Each record type gets an `ai_summary` or uses a generated `title`/`summary`.

9. **Sales/CSM/TAM notes use `funnel_signal` with `source: 'manual'`.** Action types include `note`, `call`, `email`, `meeting`.

10. **Sales/CSM/TAM follow-ups use `task` with `task_type: 'follow_up'`.**

11. **New account-facing roles:** `sales`, `csm`, `tam` need read on customer records and create/update on `funnel_signal` (manual) and `task`.

## Scope

### In scope

- Sidebar and route restructure.
- New dashboard pages per section.
- Account 360 timeline page.
- Support kanban/list view and support status updates.
- KB kanban/list view with article status (`draft`, `in_review`, `published`).
- Top-of-funnel dashboard and list (marketing + install tracking).
- `timeline_summary` type and summary generation.
- AI summary fields on key types.
- New roles and permissions.
- Field-name alignment for install tracking (`serial`, `version`, etc.).
- Removal of CIL, Community, Courses, AI Dashboard, Intelligence, Operations, and Review Queue UI from Cortex.

### Out of scope

- Rewriting the funnel signal scoring pipeline.
- Changing the core `.framework/` routing or generic app shell.
- Building a brand-new CIL app.
- Rewriting portal KB (reuse it).

## Where it lives

```text
custom/apps/cortex/
  manifest.json                  # nav, routes, roles, triggers
  seed/
    types.json                   # type design_schema updates + new timeline_summary
    roles.json                   # sales, csm, tam roles
  index.tsx                      # route table
  components/
    CortexSidebar.tsx            # new section nav
    AccountTimeline.tsx          # bucketed timeline
    SupportKanban.tsx            # kanban view
    KBKanban.tsx                 # kanban view for articles
    ...
  pages/
    crm/
      Dashboard.tsx              # CRM roll-up
      TopOfFunnelDashboard.tsx
      TopOfFunnelList.tsx
      TopOfFunnelDetail.tsx
      OpportunitiesDashboard.tsx
      OpportunitiesList.tsx
      OpportunitiesDetail.tsx
      DealsDashboard.tsx
      DealsList.tsx
      DealsDetail.tsx
      HealthDashboard.tsx
      HealthList.tsx
      HealthDetail.tsx
    customer/
      CustomerDashboard.tsx
      AccountsList.tsx
      AccountDetail.tsx          # 360 timeline
      AccountEdit.tsx
      AccountNew.tsx
      ContactsList.tsx
      ContactDetail.tsx
      ContactEdit.tsx
      ContactNew.tsx
    support/
      SupportDashboard.tsx
      SupportList.tsx            # list + kanban toggle
      SupportNew.tsx
      TicketDetail.tsx
    knowledge/
      KnowledgeDashboard.tsx
      ArticleList.tsx            # list + kanban toggle
      ArticleDetail.tsx
      ArticleEdit.tsx
      ArticleNew.tsx
      KBLibrary.tsx              # public-facing searchable KB
      KBArticleView.tsx
    team/
      TeamDashboard.tsx
      TeamList.tsx
      TeamInvite.tsx

# Backend / integration
.custom/apps/portal/functions/custom_funnel-signal.ts  # payload field alignment
.custom/npm/spine-framework/scripts/postinstall.js    # payload field alignment
```

All runtime record CRUD goes through `/api/admin-data` except aggregations and summaries, which may use direct `adminDb` reads.

## Proposed routes

| Section | Route | Purpose |
|---|---|---|
| CRM | `/cortex/crm` | Section dashboard (marketing, opportunities, deals, health, support, knowledge roll-up). |
| CRM | `/cortex/crm/top-of-funnel` | Marketing + install signal dashboard and top list. |
| CRM | `/cortex/crm/top-of-funnel/:id` | Signal detail. |
| CRM | `/cortex/crm/opportunities` | Opportunity queue dashboard and top list. |
| CRM | `/cortex/crm/opportunities/:id` | Opportunity detail. |
| CRM | `/cortex/crm/opportunities/new` | New opportunity. |
| CRM | `/cortex/crm/deals` | Deal pipeline dashboard and top list. |
| CRM | `/cortex/crm/deals/:id` | Deal detail. |
| CRM | `/cortex/crm/deals/new` | New deal. |
| CRM | `/cortex/crm/health` | Account health dashboard and top list. |
| CRM | `/cortex/crm/health/:id` | Health detail (an account or health record). |
| Customer | `/cortex/customer` | Customer section exec dashboard. |
| Customer | `/cortex/customer/accounts` | Account list. |
| Customer | `/cortex/customer/accounts/:id` | Account 360 timeline. |
| Customer | `/cortex/customer/accounts/new` | New account. |
| Customer | `/cortex/customer/accounts/:id/edit` | Edit account. |
| Customer | `/cortex/customer/contacts` | Contact list. |
| Customer | `/cortex/customer/contacts/:id` | Contact 360. |
| Customer | `/cortex/customer/contacts/new` | New contact. |
| Customer | `/cortex/customer/contacts/:id/edit` | Edit contact. |
| Support | `/cortex/support` | Support dashboard. |
| Support | `/cortex/support/list` | Ticket kanban/list. |
| Support | `/cortex/support/list/:id` | Ticket detail. |
| Support | `/cortex/support/list/new` | New ticket. |
| Knowledge | `/cortex/knowledge` | Knowledge dashboard. |
| Knowledge | `/cortex/knowledge/list` | Article kanban/list. |
| Knowledge | `/cortex/knowledge/list/:id` | Article detail/edit. |
| Knowledge | `/cortex/knowledge/list/new` | New article. |
| Knowledge | `/cortex/knowledge/kb` | Customer-facing searchable KB. |
| Knowledge | `/cortex/knowledge/kb/:id` | Public article view. |
| Team | `/cortex/team` | Team dashboard. |
| Team | `/cortex/team/list` | Team member list. |
| Team | `/cortex/team/list/:id` | Member detail. |
| Team | `/cortex/team/invite` | Invite new member. |

## Type and schema changes

### `support_ticket`

- Update `status` options to: `ai_responding`, `pending_review`, `pending_customer`, `in_progress`, `resolved`, `closed`.
- Remove `open` and `community_escalated`.
- Add or clarify `priority`/`impact` field to include `sev1`.
- Add `ai_summary` field (or reuse `title` if it is generated by AI).
- Update list and detail `views` to support kanban and badges.

### `kb_article`

- Add `status` field with options: `draft`, `in_review`, `published`, `archived`.
- Add `ai_summary` or summary helper.
- Update list view for kanban and status filters.

### `funnel_signal`

- Align `design_schema.source` options with the handler validator: `mar`, `port`, `inst`, `manual`.
- Add `install_id` if needed for explicit install tracking.
- Add `ai_summary` field for manual notes and significant signals.
- Ensure `record_permissions` includes `sales`, `csm`, `tam` for `create`/`read`/`update`.

### `timeline_summary` (new)

A new `item` type to store pre-generated account activity summaries:

- `account_id` (required)
- `period` (`future` | `day` | `week` | `month` | `quarter` | `year`)
- `start_date`
- `end_date`
- `summary` (AI-generated text)
- `item_ids` (array of included item IDs, or a join table)
- `source_record_ids` (ids of the records summarized, for drill-down)

Scope: `account`. Permissions: `system-admin`, `support-admin`, `support`, `sales`, `csm`, `tam` read; `system-admin` create/update/delete.

### `opportunity_queue`, `deal`, `csm_health`

- Add `ai_summary` or summary helper where it does not already exist.
- `opportunity_queue` should have a clear `status` for `pending`, `accepted`, `rejected`, `converted`.
- `deal` should have stage and value.
- `csm_health` should have score and risk.

### `task`

- Add `sales`, `csm`, `tam` to `record_permissions`.
- Ensure `task_type` supports `follow_up` and the assignment fields include `account_id` and `person_id`.

### Roles

Add to `seed/roles.json`:

- `sales` — read accounts, contacts, opportunities, deals, signals; create manual funnel signals and tasks.
- `csm` — read accounts, contacts, health, support; create manual funnel signals and tasks.
- `tam` — similar to CSM with more technical access.

If role proliferation is a concern, start with a single `account_manager` role that covers all three.

## AI and summarization pipeline

### Item-level summary

When a record is created or significantly updated, generate a short `ai_summary` or update `title`:

- `funnel_signal`: rule-based for most; AI only when `action_description` is free text.
- `support_ticket`: AI summary of the issue and current status.
- `opportunity_queue`: AI summary of why it was generated and confidence.
- `deal`: rule-based stage/value/close date.
- `csm_health`: rule-based score/risk.
- `funnel_signal` (`source: 'manual'`): use `action_description` as the summary.

### Bucket-level summary

Generate `timeline_summary` records:

- **Day summaries** — generated at end of day or on every change for the current day.
- **Week summaries** — generated at end of week from the last 7 day summaries.
- **Month summaries** — generated at end of month from the 4-5 week summaries.
- **Quarter summaries** — generated at end of quarter from month summaries.
- **Year summaries** — generated at end of year from quarter summaries.
- **Future bucket** — not pre-summarized; it is a list of upcoming `task` records.

The summaries at month/quarter/year can be shorter and more rule-based. Day and week summaries benefit most from AI.

### Manual note and follow-up creation

Sales/CSM/TAM create records via `/api/admin-data`:

- Note/call/email/meeting → `funnel_signal` with `source: 'manual'`, `action_type`, `action_description`, `account_id`, optional `person_id`.
- Follow-up → `task` with `task_type: 'follow_up'`, `title`, `description`, `due_date`, `account_id`, optional `person_id`.

## Install tracking alignment

Before the Top-of-Funnel dashboard is accurate, align the install signal payload:

- `postinstall.js` should send `serial`, `version`, and `environment` (not `anonymous_id: config.serial` and `app_version`).
- `custom_funnel-signal.ts` already accepts `serial`, `version`, `environment`, `claimed_by_person_id`, `claimed_at`.
- `admin-install-funnel.ts` should query `install_serial` / `install_version` or the handler should store the data at the path it expects.
- The `claim` CLI flow should send a `funnel_signal` or `funnel-signal` payload with `claimed_by_person_id` and `claimed_at` so the server learns the install is claimed.

This is a contract fix, not a new feature.

## Build / tweak / move summary

| Work | Build | Tweak | Move |
|---|---|---|---|
| Account 360 timeline page | X |  |  |
| `timeline_summary` type | X |  |  |
| AI summary pipeline | X |  |  |
| Section dashboards (CRM, Customer, Support, Knowledge, Team) | X |  |  |
| Top-of-funnel dashboard and list | X |  |  |
| Support kanban / list |  | X |  |
| KB kanban / list |  | X |  |
| Account and contact detail with top lists | X |  |  |
| Account/contact forms (new/edit) | X or tweak |  |  |
| `CortexSidebar.tsx` |  | X |  |
| `manifest.json` nav and routes |  | X |  |
| `index.tsx` route map |  | X |  |
| Support status schema |  | X |  |
| KB status schema |  | X |  |
| `funnel_signal` source/field alignment |  | X |  |
| Install payload fix |  | X |  |
| New roles and permissions |  | X |  |
| Move `crm/accounts` → `customer/accounts` |  |  | X |
| Move `crm/contacts` → `customer/contacts` |  |  | X |
| Move `kb/*` → `knowledge/*` |  |  | X |
| Remove CIL, Community, Courses, AI Dashboard, Intelligence, Operations, Review Queue nav |  | X |  |

## Migrations and seed updates

1. **Custom migration** to update existing `support_ticket` records if any have the old `open` or `community_escalated` status.
2. **Custom migration** to add `kb_article.status` and default existing articles to `published`.
3. **Seed update** for `types.json` (support status, KB status, funnel source alignment, new `timeline_summary` type, `ai_summary` fields).
4. **Seed update** for `roles.json` (new `sales`, `csm`, `tam` or `account_manager`).
5. **No migration needed for CIL removal** from the nav; that is a UI change.

## Verification

- [ ] `install-app` for Cortex succeeds with the updated seed.
- [ ] `support` and `sales` roles can log into Cortex and reach the expected sections.
- [ ] Support ticket list shows the new statuses and kanban toggles.
- [ ] KB list shows article statuses and kanban toggles.
- [ ] Account detail page shows a timeline with Today, Yesterday, and collapsible older buckets.
- [ ] A manual note created by a sales user appears in the account timeline.
- [ ] A follow-up task appears in the account "Future actions" widget and in the timeline on its due date.
- [ ] Top-of-funnel dashboard shows marketing and install signals.
- [ ] Install metrics show real data after the payload contract is aligned.

## Suggested execution order

1. Define final type changes (`support_ticket`, `kb_article`, `funnel_signal`, `timeline_summary`, `task`, roles).
2. Implement support status and kanban.
3. Implement KB status and kanban.
4. Reorganize routes and sidebar.
5. Build the Customer section (accounts list, account 360 timeline).
6. Build the CRM dashboards and top-of-funnel views.
7. Implement AI summary pipeline and `timeline_summary` generation.
8. Add manual note and follow-up actions.
9. Add new roles and permissions.
10. Fix install tracking payload contract.
11. Verify with `install-app` and end-to-end walkthrough.
