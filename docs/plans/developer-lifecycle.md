---
title: "Plan — developer lifecycle coverage (Devin and developer/team)"
status: proposed
kind: plan
class: point-in-time
describes:
  npm_version: "0.7.0-rc.1"
  commit: "9f9099934a353eee1895db9fb3151dce0fea9706"
provenance:
  - { kind: human, ref: "Owner direction, 2026-11-16 session: lifecycle stages Discovery → Install → Orient → Build → Verify → Ship → Operate → Evolve (+ Troubleshoot cross-cutting); Package & Share deferred", label: asserted }
  - { kind: human, ref: "Owner direction, 2026-11-16: two audiences — what Devin needs to know | what a developer/team needs to know; unverified content is not published", label: asserted }
  - { kind: human, ref: "Owner direction, 2026-11-16: Discovery surfaces are the Spine Framework marketing site, GitHub, npm", label: asserted }
  - { kind: human, ref: "Owner direction, 2026-11-16: Supabase changes only via migrations/seeding (local Docker testing excepted); environment ladder recorded in the customer-owned AGENTS.md region; staging GREEN → developer instructs Devin to release; backups deferred to Supabase + Spine runbook; api-keys rotation is a system_admin action", label: asserted }
  - { kind: human, ref: "Owner direction, 2026-11-16: marketing-site Devin retrieves and uses spine-ia content (copy, not link); support channel support.spine-framework.com; release notes on GitHub (release skill) and the marketing site (its Devin); consumer CI template ships", label: asserted }
  - { kind: human, ref: "Owner direction, 2026-11-16: api-keys code behavior is intended ('trust the code') — account-scoped self-service; S3 updated", label: asserted }
  - { kind: audit, ref: "2026-11-16 Phase 0 sweep: docs:lint over 540 files; per-doc source drift vs verified_against; api-keys.ts / principal.ts / migration 042 read; agent-files.test.ts upgrade-merge test added", label: observed }
  - { kind: audit, ref: "2026-11-16 headings-level survey of .framework/src/instructions/**, .framework/templates/agent/skills/*, reference/cli.md, README.md, docs/articles/spine-framework.md, .devin/skills/release", label: observed }
supersedes_when: "Phase 7 complete — archive to docs/archive/<release>/ with its final state"
---

# Plan — developer lifecycle coverage

## 0. How to read this plan

- This plan **builds on** the steady-state docs contract that came out of the
  realignment (`docs/archive/0.7.0/docs-skills-realignment.md`,
  `internal/docs-contract.md`, `docs:lint`, `docs:release-check`, the
  `docs-sync` skill). It adds no new enforcement machinery.
- **Publication rule (owner):** if it isn't verified, it isn't published.
  *Verified* means it passes the existing contract: `verified_against` plus
  `source_files`/`asserted_by` for docs, `depends_on` for skills, and green in
  `docs:lint` and `docs:release-check`. A cell is not done because the asset
  exists.
- **Sophisticated simplicity** (decision `spine-framework:0017`): new skills
  compose existing CLI and API surfaces. A capability gap is solved with a
  doc that points at what already exists before anything new is built.
- Every phase lists **Work**, **Done when**, and **Verify**.

## 1. Model

### 1.1 Stages

| # | Stage | Question | Exit signal |
|---|---|---|---|
| 0 | Discovery | What is Spine; is it right for my problem? | Can state fit and non-goals; decides to try it |
| 1 | Install | How do I get it running? | `doctor` green, admin login, first account |
| 2 | Orient | What did I get; where do things go? | Can explain core/custom, domain model, project map |
| 3 | Build | How do I make my thing? | First app registered, records render |
| 4 | Verify | How do I know it's right? | `typecheck`, `test`, `verify`, `validate-*` pass |
| 5 | Ship | How do I deploy it? | Declared ladder walked to its last pre-release rung, GREEN |
| 6 | Operate | It's live; how do I run it? | Health, access, recovery runbooks exist and work |
| 7 | Evolve | How do I change it safely? | Clean `upgrade`, integrity check passes |
| — | Troubleshoot | (every stage) | A "when it goes wrong" path exists per stage |

Package & Share is **out of scope** (later exercise).

### 1.2 Audiences (columns)

- **What Devin needs to know.** Rules, triggers, skills, checkable commands.
- **What a developer / team needs to know.** Narrative, decisions,
  runbooks, including team and agency concerns (several developers, several
  clients, several environments).

### 1.3 Standing decisions from the session

| # | Decision | Consequence |
|---|---|---|
| S1 | Supabase changes go through migrations and seeding only (local Docker testing excepted) | Ship never touches remote Supabase except `migrate` and seeds; schema and config are reproducible from git |
| S2 | Backups: defer to Supabase, plus a Spine recovery runbook | No Spine backup machinery; runtime data recovery = Supabase restore + ledger/seed/health re-check |
| S3 | API key rotation is account-scoped self-service via the existing `api-keys` API (create → update consumers → `auth check` → revoke → `usage-logs`). Per P0: any account-bound principal may create/revoke keys in its account with scopes ≤ its own; `system_admin` (or unbound internal machine) is required only for `*:*` scope, `is_internal`, and cross-account ops. Owner confirmed the code's behavior is intended ("trust the code", 2026-11-16) | No new CLI command; rotation needs only an account-scoped key |
| S4 | The environment ladder is recorded in the customer-owned region of `AGENTS.md` (below the `spine-framework:end` marker) | No new config schema; `spine-ship` reads it and asks once and records it if absent |
| S5 | Monorepo ladder: local (Docker Supabase, `gate`, `build`, `db:fixtures`) → commit to `spine-framework/spine` → Netlify auto-deploy `spine-framework-dev` (staging) → staging GREEN → developer instructs Devin to release (`release` skill) | The monorepo is the first instance of S4; release stays a deliberate human instruction |
| S6 | Discovery surfaces: marketing site, GitHub, npm | Discovery content must be verifiable even though the site is outside the package |
| S7 | The marketing site's own Devin retrieves content from spine-ia and uses it in its project (a copy, not a link) | spine-ia holds the canonical, verified source at stable paths; each page carries `verified_against` so the site's Devin can tell when its copy is stale |
| S8 | Support channel: `support.spine-framework.com` | Published escalation path in the `AGENTS.md` template and book |
| S9 | A consumer CI template ships with the framework | Verify-stage gap is closed by a shipped template, not just a doc |
| S10 | Release notes: GitHub releases (written by the `release` skill); the marketing site's Devin retrieves them for the site | No separate release-notes doc tree in the package |

## 2. Matrix (Phase 0+1 verdicts, 2026-11-16)

All previously-U cells verified in Phase 1 — re-check this table against
`docs:release-check --affected` before treating it as current.

Legend (post-Phase-1):

- **V** verified — claims checked against code at `9f90999`,
  `verified_against` bumped, lint-pass. Publishable.
- **✗** missing.

| Stage | What Devin needs to know | What a developer / team needs to know |
|---|---|---|
| **0 Discovery** | V canonical "For AI agents" in `docs/articles/spine-framework.md` + README (site `llms.txt` = site's Devin's pull, pending) | V canonical source (fit/non-goals, vs Supabase, licensing, agency, demo path) + retrieval contract in `docs/articles/README.md` + README (site copy = site's Devin's pull, pending) |
| **1 Install** | V `guide/01` · V `spine-install` (P4) | V `guide/01-install-and-first-run.md` · V `guide/06-join-an-existing-project.md` (P4) |
| **2 Orient** | V `AGENTS.md` template · V `spine-architect` · decisions (no anchors by design) | V `guide/00–05` (+`06` via Install) · V all 15 concepts incl. `team-conventions` (P4) |
| **3 Build** | V 7 build skills; custom-page flow folded into `spine-new-app` (P4) | V all 15 `tasks/` pages · V all 23 entity pages · V `concepts/tenancy.md` (P4) |
| **4 Verify** | V `spine-test` · V `AGENTS.md` verify list | V `testing.md`, `test-your-code.md`, `cli.md` · V `spine-ci.yml` shipped via init/upgrade (P4) · V `tasks/write-a-smoke-test.md` (P4) |
| **5 Ship** | V `spine-ship` (P2) | V `operations/deployment.md`, `operations/migrations.md`, `reference/env-vars.md`, `tasks/declare-your-environments.md` (P2) |
| **6 Operate** | V `spine-troubleshoot`, `spine-operate` (P3) | V `security-checklist.md`, `observability`, `api-keys`, `alerts`, `security` · V `operations/recovery.md` (P3) · V `tasks/rotate-an-api-key.md` (P3) · V `tasks/set-up-monitoring.md` (P3) · V `tasks/onboard-client-staff.md` (P3) |
| **7 Evolve** | V `spine-upgrade` · V `spine-migration` · V `spine-decision-capture` · V `spine-docs-sync` | V `operations/upgrade.md`, `operations/migrations.md` · V release notes Step 10 in `release` skill (P5) · V `tasks/upgrade-many-projects.md` (P5) · V `operations/versioning.md` + decision 0024 (P5) |
| **Troubleshoot** | V `spine-troubleshoot` (escalation named, P5) · `doctor --ticket` verified: writes to local `items` row, not the support site — flagged | V `operations/troubleshooting.md` (escalation section, P5) · V support channel: support.spine-framework.com |

**Phase 0 sweep totals:** 355 living files → 204 anchor-current, 78 DRIFTED,
57 without an anchor (skills and decision records, which don't carry one by
design), 15 asserted-only pages edited after their anchor, 1 missing
frontmatter (`custom/decisions/README.md`). Shipped book: ~68 of 115 pages
drifted. Template skills: 13 of 15 drifted; `spine-new-type` and
`spine-schema` current. `docs:lint`: 540 files, 0 violations.

**Phase 1 result:** all 75 STALE docs claim-checked at HEAD and re-anchored
to `9f90999`; all 15 template skills re-checked (2 dead-key fixes); all 15
self-changed asserted-only pages verified (edits were frontmatter waves).
Zero STALE remains; nothing required withholding.

## 3. Phases

Dependency order: P0 → P1 → (P2 ∥ P3) → P4 → P5 → P6 → P7. P2 and P3 touch
disjoint files except `api-keys.md`; sequence that edit.

### Phase 0 — Baseline and confirm (no publishing changes) — **done 2026-11-16**

**Work**
1. For every U cell, record the contract verdict: `docs:lint` status,
   `verified_against` age, and whether cited `source_files` /
   `depends_on.files` changed since the anchor. Output a per-asset table in
   this plan (§2 updated in place).
2. Confirm the two pre-publication facts:
   - **AGENTS.md customer region survives `upgrade`.** Documented behavior:
     `syncAgentFiles` (`.framework/cli/lib/project-files.ts`) replaces only
     the marker block (`operations/upgrade.md` § Agent files merge behavior).
     Confirm with an existing unit test or add one: run an upgrade on a
     fixture `AGENTS.md` with content after the end marker and assert it is
     byte-identical afterward.
   - **`api-keys` create/revoke authority.** The owner asserts `system_admin`
     (S3). Check this against `.framework/functions/api-keys.ts`: `create`
     and `list` pick `adminDb` for `isSystemAdmin` and otherwise fall back to
     the RLS-scoped `ctx.db`, so a non-admin path may exist. Record what the
     code allows. If it differs from S3, flag it to the owner. Do not
     rewrite S3.
3. Record what CI `init` gives consumers today (if any), as the baseline
   for the shipped template (S9, P4.6). The monorepo has
   `.github/workflows/{unit-tests,boundary-check,smoke-test}.yml`.

**Results**

1. **Verdicts are in §2.** Method: per living doc, lint status plus
   `git diff --name-only <verified_against>..HEAD -- <source_files>`; per
   skill, cited `depends_on.files` changed since the skill's own last
   commit. `docs:lint`: 540 files, 0 violations.
2. **AGENTS.md customer region — CONFIRMED.** `mergeAgentsFile` replaces
   only the marker block; everything after `spine-framework:end` (including
   the template's own "Your project rules" comment) is preserved verbatim.
   New regression test with a `## Environments` ladder fixture:
   `.framework/tests/unit/agent-files.test.ts` ("keeps the customer region
   byte-identical across a syncAgentFiles rerun"; 34/34 pass).
3. **api-keys authority — DISCREPANCY vs S3, owner decision needed.**
   Observed in code:
   - `api-keys.ts` wraps handlers in plain `createHandler`; it does **not**
     call `requireSystemContextWithAudit`/`requireUserContext`.
   - `create`: any authenticated, account-bound principal can create keys.
     Non-system callers are denied `is_internal` and `*:*` scope, and
     requested scopes are clipped to the caller's own scopes
     (S-011, deliberate — `api-keys.ts:243-270`).
   - `revoke`, `list`, `get`, `usage-logs`: scoped to `ctx.accountId` for
     non-system callers.
   - Human callers run through RLS: `api_keys_access FOR ALL` (migration
     042) permits any person who can access an account to insert/update its
     `api_keys` rows — **no role check at any layer**.
   - Machine principals use the service-role `ctx.db` plus manual
     `account_id` filters, so a `cli`-scoped key can mint replacement keys
     (≤ its own scopes) and revoke other keys in its account.
   - Only `*:*` scope, `is_internal` keys, and cross-account operations are
     system-only (`system_admin` or unbound internal machine).
   - The file's own docstring claims "All API key operations require system
     admin privileges" — contradicted by the code; a stale invariant
     comment.
   - **Effective authority:** account-scoped self-service key management by
     any account member or scoped key; system level only for
     wildcard/internal/cross-account. S3 (`system_admin`) was narrower than
     the code.
   - **Resolved 2026-11-16:** owner confirmed the code's behavior is
     intended ("trust the code"). S3 updated; `spine-operate` documents
     rotation as account-scoped self-service. Follow-up: the stale
     docstring invariant is corrected when `api-keys.ts` is next touched
     (P3 rotation work).
4. **CI baseline — CONFIRMED: `init` ships none.** `.framework/templates/
   project.json` (`framework_dirs`, `config_files`, `root_scripts`, `bin`,
   `agent_files`) contains no `.github/` entries; consumers get zero
   workflows today.

**Done when**: §2 shows real verdicts; the two facts are confirmed, with a
test for the first; the CI baseline is recorded. — **Met.**
**Verify**: `npm run docs:lint`, `npm run docs:release-check -- --affected`,
the new or identified upgrade test passes.

### Phase 1 — Bring existing assets to V

**Work**
- Run the `docs-sync` procedure on every U asset that failed in P0: re-check
  each claim, correct code-derived claims, flag rationale to its owner.
- Anything that can't be verified in this phase is withheld from the
  shipped surface (moved out of the book's index or skill set) until it is.
  It is not shipped as-is.

**Done when**: every previously-U cell is V or explicitly withheld.
**Verify**: `npm run docs:lint`, `npm run docs:release-check`.

**Status: done (2026-11-16).** All 75 STALE assets claim-checked at HEAD and
re-anchored to `9f90999`; `docs:lint` 540 files / 0 violations;
`docs:retention-check` 83/83; `docs:release-check --affected` reports zero
STALE. ~15 pages needed real claim fixes, not just re-anchors:

- `alerts.md`, `concepts/automation.md`, `reference/functions/trigger-scheduler.md`
  — removed dead `threshold_alerts`/threshold-evaluation claims (removed in `3b5a7de`).
- `api-keys.md` + `reference/functions/api-keys.md` — documented S-011 scope
  gate (non-system callers can't mint `is_internal`/`*:*`; scopes clipped);
  recorded account-scoped self-service authority per owner confirmation.
- `timers.md`, `tasks/add-a-timer.md`, `reference/functions/timers.md` —
  F-056: API arms `next_execution` on create/update/activation;
  `interval_seconds` is a real fallback, not ignored.
- `triggers.md` — `trigger_type` (defaults `'event'`, NOT NULL since 020) +
  create-time permission gate + machine `created_by: null`.
- `reference/functions/security.md`, `tests.md` — F-051 fix: system-context
  denials are real 401/403s, not HTTP-200-wrapped response objects.
- `reference/functions/invites.md` — `check-domain` returns `{match}` only
  (account_id IDOR removed); `list-invites` + invite mutations pinned to own
  account via `requireAccountAdmin` (`*_admin`/`system_admin`/`system`).
- `reference/functions/integrations.md` — mutations gated by `isAccountAdmin`
  (403 for non-admins).
- `reference/functions/integration-outbound.md` — `delivery_id` foreign-account
  403; `credential_field` pinned to `api_token` for non-system callers.
- `reference/functions/apps.md` — `list` enforces `get_accessible_accounts`
  for cross-account `account_id` params (403).
- `reference/functions/admin-funnel*.md`, `admin-signals.md` — exports are
  `requireSystemContextWithAudit`-gated (still dormant: no `handler` export).
- `reference/app-manifest.md` — added `prod_domains`, `prod_route_prefix`,
  `preview_route_prefix` manifest fields; `reference/spine-config.md` — added
  `brands` multi-brand map.
- `.framework/templates/agent/AGENTS.md`, `spine-new-type`, `spine-schema`
  skills — fixed `system-admin` → `system_admin` dead-key in shipped
  `record_permissions` examples (would have taught consumers a silent-deny
  bug).
- `.devin/skills/decision-capture`, `docs-sync` NO-ANCHOR finding was a false
  positive — skills verify through `depends_on`, not `verified_against`.

**Findings worth owner attention:**
- The `system-admin` dead-key bug had propagated into three shipped surfaces
  (AGENTS.md template + two skills) — the exact defect the docs warn about.
  Fixed; a lint rule for `record_permissions` slugs could catch regressions.
- `docs/articles/*` (asserted-only narratives) all verified clean — their
  post-anchor edits were docs-sync frontmatter waves, and risky claims
  already matched current code.
- Nothing required withholding — every asset verified.

### Phase 2 — Ship

**Work**
1. **Ladder format.** Define the `## Environments` section a project writes
   below the `spine-framework:end` marker in `AGENTS.md`. Each rung has:
   name, target (URL or site), gate, promotion method, post-landing checks.
   The last rung before release is marked as the hand-off point, where
   Devin waits for an explicit instruction. Prose with a fixed heading
   shape, so it stays readable for humans and Devin and needs no new parser.
2. **`spine-ship` template skill** (`.framework/templates/agent/skills/`):
   - read the ladder; if it's absent, ask the developer once and write it (S4)
   - pre-flight: `typecheck`, `test`, `verify`, `migrations status`
   - per rung: gate → `migrate --dry-run` → `migrate` → seeds as declared →
     promote → post-landing checks (`system health`, `system manifest`
     expected version and migrations, `auth check`, the declared smoke)
   - first production deploy only: `bootstrap`
   - stop at the hand-off rung and report GREEN or RED
   - never touch remote Supabase outside `migrate` and seeds (S1)
   - `depends_on` lists every CLI command used
3. **Developer page**: `tasks/declare-your-environments.md`, with the
   monorepo ladder (S5) as the worked example, cross-linked from
   `operations/deployment.md`.
4. **Monorepo instance.** Write the S5 ladder into the repo `AGENTS.md`.
   Re-scope `.devin/skills/release` so that pushing to
   `spine-framework-dev` and the dev-site smoke (its current Steps 1–3) is
   the ladder walk, ending in "staging GREEN". Release begins only when the
   developer instructs it. The definition of staging GREEN comes from the
   release skill's existing Step 3 checklist and is written down once, in
   the ladder.
5. **Decision record** via `decision-capture` (`status: proposed`): the
   ladder lives in the customer `AGENTS.md` region, with the rejected
   alternative (a structured `environments` block in config: new schema,
   upgrade-safety unverified) and the invariant (Devin never promotes past
   the hand-off rung without instruction).

**Done when**: `spine-ship` and the task page pass lint; the monorepo ladder
is written; the release skill starts at "staging GREEN + instruction".
**Verify**: `docs:lint`. A dry walk of the monorepo ladder: one real commit
taken to staging GREEN with `spine-ship`, stopping at the hand-off without
releasing.

**Status: done (2026-11-16), pending dry-walk.** Delivered:

- `tasks/declare-your-environments.md` — the ladder format (`## Environments`
  below `spine-framework:end`; `### <n>.` rungs; `Target`/`Gate`/
  `Promote by`/`Post-landing`/`Hand-off: stop` fields).
- `spine-ship` template skill — 16th shipped skill; reads the ladder (asks
  once and writes it if absent), pre-flights, walks rungs to the hand-off.
- `AGENTS.md` — the monorepo ladder: Local → spine-framework-dev
  (**staging GREEN** defined here, drawn from the release skill's Step 3)
  → Release.
- `release` skill re-scoped: "Two phases — the hand-off rule"; Step 4
  marked RELEASE BEGINS HERE, gated on staging GREEN + explicit
  instruction.
- `templates/agent/AGENTS.md` tail comment now names the `## Environments`
  slot; `docs-contract.md` acceptance matrix gains row T10;
  `deployment.md` cross-links the task page; README index links it.
- Decision `spine-framework:0023-environment-ladder` (proposed): ladder in
  the customer AGENTS.md region; config-block alternative rejected; the
  hand-off invariant.
- `agent-files.test.ts`: expected skill set + counts updated to 16 —
  52/52 unit tests pass; `docs:lint` 543 files clean.

Dry-walk still owed: needs a real pushed commit (dev deploy + smoke) —
run it on the next normal push rather than manufacturing one.

### Phase 3 — Operate

**Work**
1. **`spine-operate` template skill**:
   - health: `doctor`, `system health`, `pipelines executions`, deliveries,
     logs
   - access hygiene: role, invite and API-key-scope audit
   - key rotation per S3
   - escalation: hand off to `spine-troubleshoot`, then `doctor --ticket`
2. **`operations/recovery.md`** (S2):
   - what Supabase backs up, by plan
   - how to restore
   - after a restore: `migrations status` against the ledger → `migrate` →
     seeds → `doctor` → `system health`
   - what git restores (schema, config) vs what only backups restore
     (runtime data)
3. **Key-rotation runbook** (S3, account-scoped self-service): add to
   `api-keys.md` or a `tasks/rotate-an-api-key.md`. One location, linked
   from the other. Document the real authority model (P0.3 result) and fix
   the stale docstring invariant in `api-keys.ts` in the same change.
4. **Monitoring and alerting setup**: a task page built on existing
   `alerts`, `observability`, `notifications` primitives.
5. **Client-staff administration** (team/agency): a task page for
   onboarding a client's people (accounts, invites, roles) as a practice,
   linking to the entity pages.

**Done when**: all pass lint with real `source_files`.
**Verify**: `docs:lint`. Run each `spine-operate` procedure once against
staging (`spine-framework-dev`). For rotation, use a throwaway key with an
owner-approved scope.

**Status: done (2026-11-16), pending live-walk.** Delivered:

- `spine-operate` — 17th shipped skill: health pass (`doctor`, `auth
  whoami`, `system health`/`manifest`, `pipelines list`/`executions`,
  deliveries/logs via API), access-hygiene audit (keys/invites/people),
  rotation pointer, recovery pointer, escalation to `spine-troubleshoot`
  + `doctor --ticket`. Read-mostly by contract.
- `operations/recovery.md` (S2) — Supabase backups by plan, restore paths,
  the ledger-rollback trap, git-vs-backup split, ordered reconciliation
  (`migrations status` → `migrate` → `seed-app` → `doctor` → health).
- `tasks/rotate-an-api-key.md` (S3) — rotation runbook with the confirmed
  account-scoped self-service authority model; `api-keys.ts` docstring
  invariant corrected in the same change; `api-keys.md` links it.
- `tasks/set-up-monitoring.md` — external health probe (needs an
  authenticated key — anon gets 401), failure review over
  logs/deliveries/executions, notifications for in-app signals; honest
  that threshold alerting is unimplemented (fixed a stale
  `threshold.breached` agent note in `observability.md` too).
- `tasks/onboard-client-staff.md` — roles → account → invite → acceptance
  → placement verify → admin hand-off.
- `docs-contract.md` acceptance matrix gains T11/T12; README index
  updated; `troubleshooting.md` links `recovery.md`.
- `agent-files.test.ts`: expected skill set + counts updated to 17.

### Phase 4 — Install, Orient, Build, Verify gaps

**Work**
1. **Framework install for Devin**: either a new `spine-install` skill or a
   section added to the existing install path. Decide by reading
   `guide/01`, choosing the smaller option that gives Devin a scriptable
   `init` → env → `migrate` → `bootstrap` → `doctor` sequence.
2. **Joining an existing project**: a `guide/` section (clone, env, which
   Supabase: local Docker vs shared dev, first `doctor`).
3. **Team conventions**: a `concepts/` or `guide/` page covering who owns
   `custom/decisions/`, review expectations, branch → ladder flow, and where
   team rules live (the customer `AGENTS.md` region).
4. **Tenancy choice** (agency): a concept page, project per client vs
   accounts as tenants, grounded in `accounts.md` and
   `concepts/scope-and-accounts.md`.
5. **Custom page**: a skill for `tasks/build-a-custom-page.md`, or fold it
   into `spine-new-app`. Decide by overlap.
6. **Verify-stage gaps** (S9):
   - **Shipped consumer CI template**, derived from the monorepo workflows
     and starting from the P0.3 baseline. It runs `typecheck`, `test`,
     `verify`, `validate-*`, and is installed by `init` and maintained by
     `upgrade`. Where it lives and how it merges are decided against the
     `profile.agent_files` / project-files mechanics.
   - **Smoke-test pattern page** for custom apps, which `spine-ship`
     post-landing checks and the CI template both reference.

**Done when**: every listed cell is V.
**Verify**: `docs:lint`; `init` in a scratch directory, followed through
the new install path by a cold Devin session.

**Status: done (2026-11-16), pending scratch-init + cold-session walk.**

- **Install**: `spine-install` (18th skill) — deterministic no-browser
  sequence; guide/01 gains pointers to it and to the join page.
- **Join**: `guide/06-join-an-existing-project.md` — clone → env
  (shared-dev vs local-Docker decision) → `migrations status`/`migrate`
  with shared-DB caution → `doctor` → access via invite/scoped key.
- **Conventions**: `concepts/team-conventions.md` — ownership table
  (framework block vs customer region vs `custom/decisions/` vs
  package-owned dirs), branch→ladder flow, what tooling encodes.
- **Tenancy**: `concepts/tenancy.md` — project-per-client vs
  accounts-as-tenants, deciding questions, the hybrid, and a
  default-when-unsure; linked from `scope-and-accounts.md`.
- **Custom page**: folded into `spine-new-app` ("Adding a custom page to
  an existing app" — its declared scope already covered it; no 19th
  skill needed for this).
- **CI template (S9)**: `.framework/templates/agent/workflows/spine-ci.yml`
  ships via a third `agent_files` entry — `.github/workflows/` gets
  `dir-replace`, so `spine-*` files are framework-owned and upgrade-
  maintained while consumer workflows are untouched. `dir-replace`
  extended symmetrically: `spine-*` now covers files as well as dirs
  (sync removal + `agent_files` hashing). Workflow runs verify →
  typecheck(×2) → test → build on Node 22.
- **Smoke pattern**: `tasks/write-a-smoke-test.md` — baseline set
  (SPA 200, authed `system health`, manifest version) + change-specific
  non-admin write-then-read; referenced by `spine-ship` post-landing.
- Acceptance matrix gains T13; `agent-files.test.ts` updated to 18
  skills + CI-workflow coverage (37/37 pass).
- **Finding**: the monorepo's own `.github/workflows/` are stale —
  `unit-tests.yml` path-filters on the deleted `v2-core/` tree and
  `smoke-test.yml` probes `/me`+`/tickets` endpoints that don't exist.
  `boundary-check.yml` is the only live one. Flagged to owner.

**Verify caveat:** the scratch-`init` + cold-session acceptance remains
owed per the plan; running it needs `npm pack` + a scratch dir (P7
territory).

### Phase 5 — Evolve and Troubleshoot

**Work**
1. **Consumer release notes** (S10): the `release` skill writes the GitHub
   release notes for every rc/final, aimed at consumers: what changed,
   new migrations, upgrade steps, breaking changes. Notes are built from
   the release's `docs:release-check --affected` output and commit range,
   so they only describe verified changes. The marketing site's Devin
   retrieves them from GitHub. Add the step and its checklist to
   `.devin/skills/release`.
2. **Multi-project upgrades** (agency): a task page for walking N projects
   through `upgrade` → `verify` → `migrate` → each project's ladder.
3. **Version/compatibility policy**: what minor vs patch means for
   consumers (migrations, shipped config, removed commands). Recorded as a
   decision record plus a page.
4. **Escalation path** (S8): replace "flag it to the maintainer" in the
   `AGENTS.md` template with `support.spine-framework.com` and
   `doctor --ticket`. Publish the same path in
   `operations/troubleshooting.md` and `spine-troubleshoot`. Check what
   `doctor --ticket` actually attaches to and whether that matches the
   support site; if it doesn't, flag it to the owner.

**Done when**: all listed cells are V; the template no longer has a "how?"
gap.
**Verify**: `docs:lint`, `docs:release-check`.

**Status: done (2026-11-16).** Delivered:

- **Release notes**: `release` skill gains Step 10 — GitHub release on
  the public mirror, built only from `docs:release-check --affected` +
  the commit range (verified claims); checklist covers what changed,
  new migrations + consumer steps, upgrade steps, breaking changes, and
  the discovery cue for the site's Devin.
- **Multi-project upgrades**: `tasks/upgrade-many-projects.md` — the
  per-project loop (pin → `upgrade --dry-run` → `upgrade` → `verify` →
  `migrate` → `update-app` → own ladder), never `--force` on autopilot.
- **Versioning policy**: `operations/versioning.md` + decision
  `spine-framework:0024-versioning-policy` (proposed) — patch/minor
  semantics, dist-tag channels, the compatibility contract, the
  stub-first deprecation path, the pin-equality rules.
- **Escalation (S8)**: template `AGENTS.md` now names
  support.spine-framework.com; `operations/troubleshooting.md` gains an
  "Escalating to framework support" section; `spine-troubleshoot`
  step 4 names the channel.
- **`doctor --ticket` finding** (flagged to owner): it writes the
  sanitized bundle into `data.diagnostics` of an `items` row in the
  *project's own* DB — it does NOT send anything to
  support.spine-framework.com. Docs now describe it accurately
  (local ticket + human references it in the support report). If the
  intent was an outbound send to the support site, that's a code gap,
  not a doc gap.

### Phase 6 — Discovery

**Work** (S7: the site's Devin retrieves; spine-ia never links or pushes)
1. **Canonical discovery source in `docs/articles/`.** It is already
   allowlisted as living narrative under the existing lint, so no contract
   change is needed. Pages use `asserted_by` for positioning claims and
   `source_files` for capability claims. Claims that can't be verified are
   not published (owner rule). Pages are self-contained (no relative links
   the site's copy would break) and kept at stable paths, so the site's
   Devin can find them again.
2. **Developer/team content**: extend `docs/articles/spine-framework.md`
   with what Spine is, who it's for (developers, agencies), fit and
   non-goals, Spine vs building directly on Supabase, ownership and
   licensing, how fixes reach every client app, and the demo path.
3. **Devin content**: a "For AI agents" section in the same source, which
   the site's Devin turns into `llms.txt` and the README reuses. Covers
   what Spine is, the hard rules (core/custom, admin-data only, migrations
   only), how to evaluate fit, how to install, where the book is once
   installed, and support (S8).
4. **Retrieval contract**: a short index (`docs/articles/README.md`
   section) listing the discovery pages the site's Devin should pull. Each
   carries `verified_against`/`verified_on`, so a re-pull is needed only
   when those change; the GitHub release notes (S10) say when they did.
5. Root `README.md` doubles as the GitHub and npm landing page. Confirm it
   ships in the tarball, and trim it to discovery plus quick start, drawn
   from the same source, linking into the book.

**Done when**: Discovery cells are V in the canonical source and the README;
the retrieval index exists.
**Verify**: `docs:lint`. A trial pull by the site's Devin from the index
(owner-coordinated), confirming the pages need no spine-ia context to
render correctly.

**Results (2026-11-16, lint 556 files / 0 violations):**

- `docs/articles/spine-framework.md` extended — added fit/non-goals,
  Spine-vs-Supabase, ownership/licensing (BUL terms), how fixes propagate,
  demo path (`create @spine-framework/answer-once`), and a "For AI agents"
  section (hard rules, skills surface, book location, support channel) —
  the `llms.txt` source per plan. Capability claims now carry
  `source_files`; positioning stays `asserted_by`; anchor bumped to
  `9f90999`.
- `docs/articles/README.md` — new "Retrieval contract" section: the
  pullable pages (`spine-framework.md`, `answer-once.md`,
  `epistemic-layering.md`), re-pull cues (`verified_*` stamps + S10 release
  notes), self-containment rule, and the asserted-vs-sourced distinction.
- **Retrieval-path fix**: `docs/articles/` was absent from `files` in
  `package.json` — the canonical pages were unreachable via the public
  mirror or tarball. Added; `npm pack --dry-run` confirms 39 article files
  + `README.md` ship. Transport documented in the contract (mirror raw URL
  or tarball unpack).
- Root `README.md` — "For AI agents" aligned to the canonical source
  (hard rules, 18-skill surface, shipped `spine-ci.yml`, support channel);
  stale "there is no MCP server" corrected to "no MCP ships in the package"
  (`.framework/mcp/` exists repo-side, excluded via `!.framework/mcp/`).
- Self-containment verified: no relative links in any pull page.
- Trial pull by the site's Devin (`spine-marketing-site/` — static HTML,
  no git): pending owner coordination; pages verified render-safe.

### Phase 7 — Acceptance

**Work**
- Extend `docs/audit/clean-room-walkthrough.md` with one acceptance row per
  stage × audience: a cold Devin session, and a developer reading only the
  published surface, each reach the stage's exit signal (§1.1).
- Run them against a packed artifact and staging, not the monorepo. Any miss
  is a doc bug: fix it and re-run.
- Archive this plan.

**Done when**: every row passes; §2 is all V (or withheld with an owner
note).
**Verify**: the walkthrough results recorded in the audit doc.

**Results (2026-11-17, clean-room `spine-cleanroom-p7` + local Docker
Supabase stack — real run against packed `spine-framework-0.7.0-rc.1.tgz`,
not the monorepo):**

8 of 9 stage rows PASS; 5D withheld-with-note (ladder format verified,
deploy walk needs a real consumer staging target — env-bounded, not a doc
miss). Acceptance run **caught four real bugs the docs would never have
surfaced**:

1. `validate-schema` accepted the dead `system-admin` slug as satisfying
   the admin grant → a schema that silently denies `system_admin` passed
   validation. Fixed: `validate-schema.ts` now hard-fails `system-admin`
   and requires `system_admin`; test fixtures + `design-schema.md`
   carried the same dead slug — fixed.
2. `system health`/`manifest` sent **no auth header** — always 401,
   `spine-operate`'s entire health pass was unrunnable. Fixed:
   `system.ts` sends `x-api-key` (`SPINE_CLI_API_KEY`/`SPINE_API_KEY`).
3. `system` renderers read `result.data` while the envelope nests the
   payload at `result.data.data` — crash after auth fix. Fixed.
4. `spine-operate` didn't state that runtime CLI commands need
   `dev:netlify` on :8888 (or a deployed site). Fixed in the skill.

Also recorded: consumer-context `decision-records.test.ts` failures
(pre-existing — monorepo-path assumptions in a shipped test),
`/api/auth?action=whoami` 404s machine principals, `system manifest`
endpoint reports `migrations.applied: 0`.

**Pending owner-coordination**: marketing-site Devin trial pull (S7) —
pages verified render-safe; `docs/articles/` now ships in the tarball so
the retrieval path exists. Plan archiving held until the pull + a real
Ship-walk land.

## 4. New assets (summary)

| Asset | Kind | Phase |
|---|---|---|
| `spine-ship` | template skill | P2 |
| `tasks/declare-your-environments.md` | book page | P2 |
| Monorepo `## Environments` ladder in `AGENTS.md` | repo rule | P2 |
| Ladder decision record | decision | P2 |
| `spine-operate` | template skill | P3 |
| `operations/recovery.md` | book page | P3 |
| Key-rotation runbook | book page or section | P3 |
| Monitoring/alerting setup, client-staff admin | book pages | P3 |
| Install path for Devin, joining a project, team conventions, tenancy choice | skill or section, book pages | P4 |
| Custom-page skill (or fold-in), CI template, smoke pattern | skill, template, page | P4 |
| GitHub release-notes step in `release`, multi-project upgrade, version policy, escalation to `support.spine-framework.com` | skill step, pages, decision | P5 |
| Discovery pages in `docs/articles/` + retrieval index, README revision (site's Devin produces site copy and `llms.txt`) | discovery | P6 |

## 5. Risks

| Risk | Mitigation |
|---|---|
| Asset count grows past what's maintainable | Two new operational skills only; everything else composes existing CLI/API; fold-in preferred where overlap exists (P4.1, P4.5) |
| `spine-ship` promotes past where the developer wanted | Hand-off rung is explicit in the ladder; invariant recorded in the P2 decision |
| Ladder silently lost on upgrade | P0 test asserting the customer region is byte-identical after upgrade |
| Discovery claims drift from the product | Canonical source in repo under the same contract; unverifiable claims not published |
| The site's copy goes stale (copy, not link) | `verified_against` on every retrieved page plus release notes flagging changed discovery pages tell the site's Devin when to re-pull |
| Operate procedures tested on production | P3 verification runs against staging only, with throwaway keys |
| S3 and the code disagree on key authority | **Occurred in P0, resolved** — owner confirmed the code is intended; stale docstring fixed in P3 |

## 6. Open questions (owner)

Resolved 2026-11-16: marketing site sourcing (S7), support channel (S8),
consumer CI ships (S9), release notes (S10), api-keys authority (S3 —
account-scoped self-service is intended). No open owner questions.

## 7. Out of scope

- Package & Share (later exercise).
- Spine-owned backup machinery (S2).
- New CLI commands for API keys (S3).
- Changing the docs contract or its scripts.

## 8. Parking lot

- **S8 — MCP ↔ support portal** (owner-confirmed 2026-11-16:
  `support.spine-framework.com` is an **answer-once instance**). Extend the
  shipped `.framework/mcp/` server with a `support` tool group pointed at
  `SPINE_SUPPORT_URL` (default the portal): `support_search` (portal KB),
  `support_create_ticket` (+ attach `doctor` bundle),
  `support_list_tickets`/`status`. Portal side is the load-bearing piece:
  a `support` endpoint + per-customer key issuance + rate limiting on the
  AO instance; the MCP side is a thin client over the same `/api/*` +
  key pattern. Note: `.framework/mcp/` is currently **excluded** from the
  npm `files` list — consumers get no MCP today, so shipping it means
  removing that exclusion (and deciding whether MCP ships at all or only
  the support group). Also closes the `doctor --ticket` delivery gap found in
  P5.4 — the same endpoint could serve `doctor --ticket --send`.
  Identity model (per-customer key vs anonymous-with-rate-limit) still
  needs an owner call when this is picked up.
