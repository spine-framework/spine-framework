---
title: "Answer Once — app notes"
kind: reference
verified_against: d3dd0efc
verified_on: 2026-12-03
source_files:
  - custom/apps/answer-once/
---

# Answer Once — app notes

> Depth doc — loaded when working in `custom/apps/answer-once/` (directives,
> KB, journeys, Make.com). Index: `AGENTS.md` → "Path triggers".
> Also read `custom/apps/answer-once/decisions/` before touching directive code.


- **Separate gates**: `config.knowledge.platform.sources` controls which platform item types agents may *read*; `platform.actions` controls which platform item types may *execute* actions in-account. Never add a type to `actions` when you only want it readable. AO sets `sources=[ao_kb_shared, ao_triage_directive]`, `actions=[ao_triage_directive]`.
- **Tenant opt-in**: platform-authored (spine-system) directives above the `annotate` tier require an active tenant `ao_directive_subscription` item with `max_tier` ≥ the directive's required tier. Tier derives from `actions`/`mode`: `annotate < respond < mutate < orchestrate`. Tenant-authored directives bypass opt-in; annotate-tier shared directives run zero-config.
- **Article→directive links**: the `ao_article_directive` link type (source=article item, target=directive item) is the steady-state path for surfacing actions through retrieved articles — this is how shared articles carry tenant-executable actions without per-account KB copies. Standalone recall (`promptConfig.metadata.directive_recall`) is the bootstrap path; disable it with `directive_recall.enabled=false` once links cover common cases. Only `status=active` directives surface. Coverage is measured per ticket: `apply_directive` stamps `directive_provenance` (`recall` | `linked` | `both`) alongside `matched_directive_*` — the flip gate is `linked`/`both` on ~90%+ of matches. Staff link/unlink either side of the pair via `/api/admin-data` `links`: the directive's expanded row in `DirectivesPage` ("Linked articles"), or the article's own page ("Linked directives" card — picker of existing directives plus create-and-link; cards attach links to `data.shared_article_id || id` because retrieval returns the shared artifact for shared articles); `finalizeAnalysis` auto-links resolutions that yield both a KB and a directive candidate. Action requests with no natural article ("have sales contact me") are covered by **carrier articles** — KB articles authored to match the intent class ("How do I contact sales or request a demo?"), whose linked directive rides along when the article retrieves. Full migration plan: `docs/plans/answer-once-directive-links.md`.
- **`actions` shape**: `record_ops.tags[]`, `record_ops.watchers[]` (`role:<slug>` or `person:<uuid>`), `record_ops.set_fields` (design-schema non-system fields + `status`/`priority` allowlist — other keys rejected), `record_ops.escalate`, `run_pipelines[]` (slugs or ids), `continue`. `reply_template` interpolates `{{record.<path>}}` / `{{ticket.<path>}}`.
- **Requester/origin fields**: `createTicket` stamps `requester_name`, `requester_email` (from `ctx.principal`), `account_name` (accounts lookup), and `referring_site` on `ao_support_ticket` at creation so pipeline bodies read `{{record.*}}` without joins. `referring_site` is the brand's canonical `site_url` when the request host is registered in the brands map (`by_host` → `definitions.slug.site_url` via `_shared/site-brand.getBrandsConfig`), else the raw normalized host — an unmapped host is the true origin, so the config's `default` brand is deliberately not used. Declared in the seed's `design_schema.fields` + detail view; migration `072` restamps existing installs' type rows and item schema copies so plain re-seeds stay idempotent (the owned-type drift guard otherwise refuses — the 068 pattern for owned-type schema evolution).
- **Detached triage episodes**: `createTicket` fires `kickAgentEpisode` detached (fire-and-forget inside the request) and returns while the ticket is still `ai_responding`. The portal is the driver — `useTickets`' step loop watches persisted messages and POSTs follow-up steps once the detached lease releases, resuming work if the detached lambda died mid-flight. Tickets created over the bare API (curl, integrations) have no such driver and can sit at `ai_responding` — drive them with `ai-agents?action=run` + `mode:'complete'` (request-bound, stealable, resumable) before treating detached kick as a bug.

## answer-once seed drift (dev DB)

`custom/apps/answer-once/seed/types.json` intentionally lags the dev DB on two owned types, so `seed-app --reconcile-owned-types` will keep flagging them:

- `ao_ticket_message`: DB has `injection_pattern`/`injection_detected` fields the seed lacks (merge preserves them — Update is safe, or add them to the seed to silence the prompt).
- `ao_change_marker`: DB `record_permissions` are deliberately tighter (member/member_admin read-only, support_admin gets delete). Choose **Keep** — applying the seed would loosen permissions. To silence permanently, copy the DB permissions into the seed.

## Make.com integration

Bidirectional bridge: inbound `/.netlify/functions/integration-routes?slug=make` (`make-inbound` handler); outbound `adapters/make-outbound` (statically registered in `builtInOutboundAdapters`), fired from pipeline stages through `integration-outbound`. The outbound envelope is `{event, occurred_at, account_id, app_id, scenario, record}`.

- **Tenant row required per account**: the global `make` integration (`account_id IS NULL`) ships `config.scenarios = {}` — it is a registry stub, not a working config. Outbound needs a tenant `make` row for the calling `ctx.accountId` carrying `config.scenarios.<key>.url` and `credentials.api_token` (sent as `x-make-apikey`). Resolution is tenant-first then global fallback, so a missing tenant row surfaces as `make-outbound: no scenarios.<key>` at delivery time — not `Integration not found`.
- **AO pipelines run under the ticket's account** (e.g. `spine-system`), not wherever the integration was first tested. Clone the tenant `make` row (config + credentials) into each account that sends to Make.
- **Triage order**: `webhook_deliveries` (`status`, `last_error`, `integration_id`, `account_id`) → `logs` events `integration.outbound.started|succeeded|error|failed_http` keyed by `delivery_id`. `integration_id` tells you which row resolved.
- **Error signatures**: `no scenarios.<key>` = resolved an integration without per-account scenario config (usually the global stub). `Outbound adapter not found` for a registered name = the executing bundle predates the registration — functions are bundled independently into `.netlify/functions-serve` (reassemble + restart `netlify dev`), or another deployment sharing the DB ran the attempt.
- **Retry sweep caveat**: `system-cron`'s `retryPendingDeliveries` picks up `pending` rows with `next_attempt_at` due **or null** — fresh deliveries are immediately eligible, so a stale deployed site pointed at the same Supabase project can consume/poison them with old code. If deliveries fail with errors impossible against current source, check for a second environment running `trigger-scheduler`.

## Enable sales-escalation → Make handoff on a live install

Config/data only — migrations 065–070 already ship the mechanism (`ao_triage_directive` type, `ao_sales_handoff` pipeline, embed/revoke triggers, `make` integration stub, `make-inbound` handlers). Applies to any inbound intent, not just sales. The established model (dev) is **platform-authored**: one directive in `spine-system` serves every account via the envelope + per-tenant opt-in.

1. **App knowledge envelope** — `apps.config.knowledge` for `answer-once` must grant both:
   - `platform.sources` including `ao_triage_directive` (cross-account *retrieval* of platform directives), and
   - `platform.actions` including `ao_triage_directive` (cross-account *execution*).
   Installs made before the envelope expansion ship `platform.sources: [ao_kb_shared]` only — check and patch `apps.config` first, or nothing downstream works.
2. **`ao_directive_subscription` type** — seed-only, no migration creates it; older installs lack it. Insert the seed definition into `types` (app-scoped to `answer-once`), then an active subscription item per tenant with `max_tier: orchestrate` (`run_pipelines` ⇒ orchestrate tier) pointing at the directive.
3. **Directive item in `spine-system`** (Directives page, or `POST /api/admin-data?entity=items` with the `ao_triage_directive` `type_id`):
   ```json
   {
     "title": "Sales contact request",
     "status": "active",
     "data": {
       "status": "active",
       "match_description": "Customer asks for sales contact, pricing, a demo, a quote, or a callback",
       "reply_template": "Thanks — I've passed this to our sales team and someone will reach out shortly.",
       "mode": "auto_reply",
       "match_scope": "every_inbound",
       "priority": 100,
       "actions": {
         "record_ops": {
           "tags": ["sales_contact"],
           "watchers": ["role:support_admin"],
           "set_fields": { "status": "pending_resolution", "priority": "medium" },
           "escalate": true
         },
         "run_pipelines": ["ao_sales_handoff"],
         "continue": false
       }
     }
   }
   ```
   `match_description` is what gets embedded and semantically matched — write it to cover paraphrases, not just one phrasing. In `spine-system`'s own tickets the directive fires own-account (no subscription needed); in tenants it fires via the envelope + subscription.
4. **Tenant `make` row per ticket-owning account** (see "Tenant row required" above) — including `spine-system` itself if platform tickets should deliver: `config.scenarios.sales_handoff.url = https://hook.<region>.make.com/<key>` and `credentials.api_token = <token>` (sent as `x-make-apikey`).
5. **`role:support_admin` person per account** — the pipeline notifies it and the directive's watchers resolve it; an account with no `support_admin` person silently notifies nobody.
6. **Tenant-authored alternative**: a directive created inside a tenant account bypasses the envelope/subscription entirely but only covers that account — dev's platform model (steps 1–3) is the reference.
7. **Verify**: `embeddings` rows for the directive `document_id` with `revoked_at IS NULL`; `pipeline_executions` for `ao_auto_embed_on_publish` completed; test ticket in each covered account → `matched_directive_*` + `directive_provenance` stamps → `webhook_deliveries`. A real test ticket fires the real Make scenario.

**Trigger pitfalls** — platform event triggers, not Postgres: a raw SQL `INSERT INTO items` emits no event and the directive never embeds. Check `triggers.event_type` on the install: migration 065 shipped `ao_directive_active_auto_embed_create` as `item_updated` while `seed/triggers.json` says `item_created`, so migration-installed DBs won't embed create-active directives until the row is corrected. Workaround on an affected install: save the directive as `draft`, then activate — the `item_updated` transition trigger fires the embed.

**Linked-path pitfalls** — a carrier/KB article inserted by raw SQL never retrieves either (same class of bug: no event, no ingest, no `embeddings` rows — there is no pending-embedding sweep). After a hand-insert, run `custom_answeronce-journey?action=reembed_article` (support role) or republish via the article page. Separately, `resolveLinkedDirectives` returns `[]` silently when the `ao_article_directive` link type is absent (`resolveLinkTypeId().catch(() => null)`) — prod installs that predate `seed/link-types.json` need the row inserted by hand; the symptom is linked directives never surfacing with zero errors.

