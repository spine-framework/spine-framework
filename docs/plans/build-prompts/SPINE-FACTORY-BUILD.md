---
title: "Build prompt — Factory (SDLC management app)"
status: active
kind: plan
class: point-in-time
describes:
  npm_version: "0.10.4"
  commit: "949dbbef"
provenance:
  - { kind: human, ref: "Owner direction, 2026-11 sessions: durable records + transient sessions; pull-first dispatch; f_* types + f-gate-eval single transition path; owner-prefixed working-artifacts contract", label: asserted }
---

# Factory — Application Build Prompt

You are Devin, working in a fresh development environment. Your task is to
build **Factory**, an AI-first software development lifecycle (SDLC)
management application, as a custom application on Spine Framework.

This prompt is a specification of *what* to build and the rules governing
*how* you build it. You determine the implementation approach. Work
systematically, verify everything, and capture what you learn.

---

## 1. Environment setup

1. Install Spine Framework into this environment and bring up a working
   local instance:
   - `npm install spine-framework@0.10.4` → `npx spine-framework init` → configure
     `.env` (local Supabase or spine-dev) → `npx spine-framework migrate` →
     `npx spine-framework bootstrap --email <you choose> --password <you
     choose> --write-env` → `npx spine-framework doctor`.
   - The `spine-install` skill documents this exact sequence — follow it.
2. Invoke the `spine-architect` skill and read the orientation documents it
   names before writing any code (`concepts/spine-way.md`,
   `concepts/core-vs-custom.md`, `guide/03-domain-model.md`).
3. Verify the dev loop runs (`npm run dev:netlify`, site loads, admin
   login works) **before** building Factory. A broken baseline makes every
   later failure ambiguous.
4. **Treat installation as the first gap-hunting phase, not setup to rush
   through.** Log every step in `FRAMEWORK-INSTALL-LOG.md` (§11) as you
   go — install friction is framework feedback like any other finding,
   and it is the cheapest to capture because you are already there.

## 2. What Factory is

Factory is an open-source, AI-first SDLC management application. It lets
independent developers, teams, and organizations collaboratively discover,
scope, build, validate, secure, deliver, maintain, and continuously improve
software using humans and AI agents — with Devin as the primary AI
participant.

Factory is a **management plane, not a build plane**. It coordinates work
that happens in *separate* application development environments. It does
not host application code, does not run builds, and does not require the
applications it manages to be built on Spine Framework.

The organizing principle is the SDLC itself —

> Project → Discovery → Prompt Builder → Build → Testing/Validation →
> Security Scan → Feedback → Delivery

— not ticket hierarchies, epics, sprints, or story points. Do not build
Jira.

### The core architectural insight (do not lose this)

**There are no persistent agents. There are durable work records and
transient sessions.** The SDLC state machine lives in Factory's data. Any
participant — human, interactive Devin session, or an app-side Devin
session — picks up approved work, performs it, writes back status and
evidence, and exits. Never design for two long-lived agent sessions
coordinating in real time.

There are three distinct AI surfaces; keep them separate in your design:

1. **In-app Spine `ai_agents`** — the framework's agent-runner +
   prompt_configs + threads primitives. Cheap LLM calls *inside* Factory's
   runtime for discovery assistance, prompt critique, and findings triage.
2. **An interactive Devin session operating Factory** — a human + Devin
   working in Factory's UI/repo.
3. **App Devin sessions** — ephemeral sessions in managed application
   environments that pull approved work and report back.

## 3. Constraints and principles

These are hard constraints, not suggestions:

- **Do not edit `.framework/`.** It is sealed and upgrade-overwritten.
  Everything Factory needs is built in `custom/`. If you believe the
  framework is missing something, record it as a finding (§11) and build a
  conforming workaround in `custom/` — never patch core.
- **Runtime record CRUD goes through `/api/admin-data` only.** No custom
  Netlify wrappers for creating/listing/updating/deleting records. Custom
  functions are permitted only for non-CRUD operations admin-data cannot
  express (e.g., prompt rendering, gate evaluation, dispatch artifact
  generation) — the `spine-new-function` skill governs this decision.
- **Apps register through `public.apps` + `manifest.json`**, install via
  `install-app`, seed types via the manifest seed block (`conflict:
  "kind,slug"`, `inject_app_id: false`, `ignoreDuplicates: true`).
- **`design_schema` is authored; `validation_schema` is generated.** Every
  type needs valid schemas, views for generic rendering, and
  `record_permissions` as the base grant.
- **`system: true` fields** live at `record.<field>`; others at
  `record.data.<field>`. `status`/`is_active` writes require `system_admin`
  or an explicit field-level write grant — plan for this, since lifecycle
  transitions are status writes.
- **Secrets stay server-side**, in `integrations.credentials` — never in
  item `data`, never client-readable.
- **Sophisticated simplicity** (decision `spine-framework:0017`): the
  smallest solution that satisfies the constraint. A state field on a
  project item *is* the lifecycle engine; do not build a workflow engine.
- **Factory must be usable without other Factory-specific infrastructure**:
  a lone developer installs Spine + Factory and gets a working SDLC tool
  driven entirely through its UI.

## 4. Domain model

Create the following Factory-owned types (kind `item`, `scope: account`,
slug prefix `f_` to avoid collisions; adjust names if Spine conventions
suggest better, but keep the prefix). Every type ships with full
`design_schema` (fields, `default_list`/`default_detail` views,
`record_permissions`) so the generic renderer works as a fallback even
where you build custom pages.

### 4.1 `f_application` — managed environment registry

An enduring software asset Factory manages. Fields: `name`, `slug`,
`description`, `repo_url`, `instance_url`, `adapter` (select: `spine` |
`generic`), `spine_version` (last reported), `environment_ref` (reference
to an `integrations` record holding that env's endpoint + scoped key —
credentials never on this item), `default_branch`, `status`
(`registered` / `active` / `suspended` / `retired`), `metadata` (json).

An application entry does not imply the app runs Spine — `adapter:
generic` means the environment's agent integrates via the documented REST
contract instead of Spine-native tooling.

### 4.2 `f_project` — something we want to accomplish

Fields: `title`, `application` (reference → `f_application`),
`project_kind` (select: `new_build` / `defect` / `enhancement` /
`framework_improvement` / `docs_improvement` / `prompt_construct` /
`upgrade` / `security` / `maintenance`), `origin` (select: `idea` /
`customer_defect` / `feature_request` / `roadmap` / `feedback` /
`security_finding` / `dependency` / `other`), `parent_project` (reference
→ `f_project`, optional — projects spawn projects), `objective`
(rich_text — what success looks like), `state` (system-ish lifecycle —
see §4.7), `priority`, `assigned_env` (the application env expected to do
the work — usually same as `application`), `active_prompt` (reference →
`f_build_prompt`), `evidence` (json array of `{kind, uri, note}` —
test_runs, delivery ids, commit SHAs, session URLs), `blocked_reason`.

Cross-project lineage that survives only as references is acceptable; do
not try to make `links` span instances.

### 4.3 `f_discovery` — what we want to accomplish, understood

One per project (or several for large efforts — your call, justify it).
Fields: `project` (ref), `thread` (reference → a `threads` row — discovery
dialogue lives there, not duplicated here), `summary`, `decisions` (json
array of `{decision, rationale, decided_by}`), `scope_in` / `scope_out`
(text arrays), `acceptance_criteria` (json array), `open_questions`,
`status` (`open` / `sufficient` / `closed`). Transitioning to
`sufficient` is the signal Prompt Builder can proceed.

### 4.4 `f_prompt_construct` — reusable, versioned prompt templates

Fields: `name`, `slug`, `applies_to_kind` (matches `project_kind` values
+ `any`), `version` (number), `sections` (json — ordered section
definitions: `{key, title, guidance, required}`), `assembly_instructions`
(how to render a build prompt from a discovery + this construct),
`status` (`draft` / `active` / `retired`). Version increments are new
records or a monotonically bumped field — pick one, document it, keep
history.

Seed at least: `new-application-build`, `defect-correction`,
`enhancement`, `docs-or-guidance-improvement`,
`framework-improvement-report`, `environment-provisioning`.

Every construct's `assembly_instructions` must append a **standard
capture protocol** section to the prompts it produces — the same
`*-LOG.md` / `*-GAPS.md` owner-prefixed discipline defined in §11 of
this document — with the added line that findings raised during a
managed build should also be submitted back to Factory via
`f_submit_finding`. This is how the improvement loop closes: the file
format and the record schema share the `f_finding` fields, and the
filename prefix *is* the routing — `FRAMEWORK-GAPS.md` → framework
remediation, `APP-<slug>-GAPS.md` → that app, `GAPS.md` → the env's
own project — so a gap entry maps mechanically onto a submitted
finding with its `suggested_owner` already determined.

### 4.5 `f_build_prompt` — the approved work artifact

Fields: `project` (ref), `construct` (ref → `f_prompt_construct` incl.
version used), `rendered` (rich_text — the full markdown prompt),
`critique` (json — the prompt-critic's findings and how each was
resolved), `status` (`draft` / `in_review` / `approved` /
`superseded`), `approved_by` (reference → `people`), `approved_at`,
`dispatched_at`, `dispatch_method` (`manual` / `cli` / `webhook`).

The approved rendered prompt is immutable afterwards — a changed
requirement means a new `f_build_prompt` record, not an edit. This is
what lets you compare original requirements to outcome later.

### 4.6 `f_finding` — development feedback

Fields: `source_application` (ref → `f_application`, or null for
Factory-internal), `source_project` (ref, optional), `reporter` (select:
`human` / `app_devin` / `factory_devin` / `system`), `category` (select:
`framework_gap` / `framework_docs` / `framework_skill` / `app_defect` /
`app_gap` / `prompt_ambiguity` / `construct_deficiency` /
`factory_gap` / `process_friction` / `security` / `other`),
`severity` (`blocker` / `major` / `minor` / `observation`),
`blocking` (boolean), `what_attempted`, `expected`, `actual`,
`workaround`, `suggested_owner` (select: `spine_framework` /
`managed_application` / `prompt_construct` / `unknown`) +
`owner_application` (ref → `f_application` when the owner is a managed
app — including Factory itself: `APP-FACTORY-GAPS.md` entries route to
Factory's own remediation queue through the same mechanism),
`evidence` (json refs),
`state` (`new` / `triaged` / `consolidated` / `rejected` / `deferred` /
`routed` / `in_remediation` / `verifying` / `resolved`),
`remediation_project` (ref → `f_project`), `resolution_note`.

The `verifying → resolved` transition requires evidence the original
problem no longer occurs (a passing regression, a clean subsequent build
report) — never resolve on merge alone.

### 4.7 Lifecycle and gates

Project states (store as a field; the transitions are the lifecycle):

```
draft → discovery → prompt_building → pending_approval → approved
      → dispatched → in_progress → verifying → delivered → closed
                     ↘ blocked ↗          ↘ deferred / cancelled
```

`f_gate` type: `project` (or `applies_to_kind` for a policy default),
`from_state`, `to_state`, `requires` (select: `human_approval` /
`verifiable_evidence` / `self_report`), `evidence_spec` (json — what
counts, e.g. `{kind: "test_run", suite: "unit", status: "passed"}`),
`label`, `is_active`. If no gate record matches a transition, apply the
app-config default policy (seed: everything below `approved` is free
flow; entering `approved` and `delivered` requires `human_approval`;
entering `verifying` accepts `self_report`).

**Gate honesty tiers are first-class.** Every gate displays which tier
it is. `self_report` gates are explicitly labeled as trust-based in the
UI — do not present them as enforcement.

A custom function `f-gate-eval` (non-CRUD, allowed) evaluates whether a
requested transition's gates are satisfied, checks supplied evidence
against `evidence_spec`, and performs the transition atomically — or
returns precisely which gates block. The UI calls it; so does the
app-side MCP surface. This is the *single point of transition logic* —
do not scatter state changes through direct `status` updates elsewhere.

## 5. Functional requirements

### 5.1 Application registry

CRUD + detail page per managed application: its projects (filtered
list), open findings, registered credential binding (integrations
record reference — display name only, never the secret), last-contact
timestamp, reported framework version.

### 5.2 Project workspace

The central page. Shows: lifecycle state with a visible state machine,
allowed transitions (each rendering its gates and their satisfaction),
linked discovery, active/superseded build prompts, findings raised
against it, child projects, evidence ledger, and its thread.

State transitions go through `f-gate-eval` only. Blocked transitions
show exactly which gate failed and what would satisfy it.

### 5.3 Discovery

Each project gets a discovery thread (reuse `threads`/`messages`/
`watchers` + notifications — do not build chat). Seed an `ai_agents`
row + prompt config — **"Discovery assistant"** — a thread participant
that asks clarifying questions, challenges scope, identifies unstated
assumptions, and drafts acceptance criteria for human review. It
proposes; humans decide what lands in the `f_discovery` record.

### 5.4 Prompt Builder

Flow: project with `discovery.status = sufficient` → select construct →
assemble draft `f_build_prompt` (sections filled from discovery +
project fields + construct `assembly_instructions`) → **Prompt critic**
(a second seeded `ai_agents` row + prompt config) reviews for: missing
information, ambiguous requirements, contradictory instructions, weak
or absent acceptance criteria, unresolved decisions, leaked
implementation prescription. It returns structured critique onto the
record; it must **not** silently invent business requirements — it
flags gaps, humans resolve them → human approves → status `approved`,
record freezes.

Prompt output is a complete markdown document — the artifact an app
Devin will execute. Include a download/copy affordance (manual handoff
remains a supported fallback forever).

### 5.5 Handoff — pull-first, push-ready

**Pull (primary mechanism, build this):** an app-side Devin authenticates
to this Factory instance with a scoped `sk_` API key and retrieves its
approved work through a dedicated worker endpoint — **not** admin-data.

Important security fact that shapes this design (verified in
`_shared/permissions.ts`/`principal.ts`): a machine principal's id is its
`api_keys` row id, with no `people` row — so **scoped keys get
default-deny record permissions and can do nothing meaningful through
admin-data** (`*:*` keys are effectively system_admin and must never be
issued to workers). The worker surface is therefore a custom function
(`custom_f-worker`) that:

- requires `machineHasScope(ctx.principal, 'factory:worker')`;
- resolves the caller's environment server-side from the calling key
  (e.g. `api_keys.integration_id` → `f_application.environment_ref`) —
  never trusts a caller-supplied env identity;
- exposes: `ready_work` (approved, undispatched projects for the caller's
  env), `get_project` (project + rendered prompt + acceptance criteria),
  `report_status` (transition request routed through `f-gate-eval`),
  `submit_evidence`, `submit_finding`, `request_clarification`
  (posts to the project thread, flags `blocked` where appropriate);
- can never write `state` directly, never approve, and never satisfy a
  `human_approval` gate (worker principals are not human).

Defense-in-depth: bind each env's worker keys to a dedicated child
account so even a leaked key is contained. Ship a Factory MCP server
(§6.3) proxying these tools; document the equivalent plain-HTTP calls
so the contract works without MCP too.

**Dispatch (build the artifact, keep execution thin):** a `dispatch`
action on an approved prompt produces (a) a rendered prompt file and
(b) ready-to-run command text —
`devin --cloud -p --prompt-file <file>` — plus an optional webhook
dispatch through `integrations`/`integration-outbound` into a managed
env's registered inbound handler when configured. Record the dispatch
event (`dispatched_at`, `dispatch_method`, delivery id if webhook).
Do not build session management — Devin's own session lifecycle is
Devin's problem; durable records are yours.

### 5.6 Findings intake, triage, routing

- Findings arrive from the UI, from app Devins (`f_submit_finding`), or
  from Factory's own operation.
- Seed a **"Findings triage"** agent: on new findings it suggests
  duplicates/consolidation candidates and a `suggested_owner` —
  proposals only; a human triages (accept/consolidate/reject/defer).
- `Route` action creates (or links) a remediation `f_project` —
  `origin: feedback` — preserving the finding ↔ project lineage both
  directions.
- A finding whose `suggested_owner` is `spine_framework` on a
  `suggested_owner: upstream` basis produces a formatted upstream
  report artifact (title, repro, evidence, workaround) suitable for
  support.spine-framework.com / a GitHub issue — an artifact to send,
  not an auto-submission. No Factory instance ever gains authority
  inside another organization's environment.

### 5.7 Delivery and outcomes

`delivered` requires a human gate by default. The delivery record of
truth is the project's evidence ledger plus a `delivery_outcome`
field (`shipped` / `verified` / `rolled_back`) and where applicable a
delivery/webhook id. For Spine-managed envs, record reported
`test_runs`/manifest data as evidence refs — references, not copies.

### 5.8 Dashboard

Home page: projects by state (columns), blocked items, findings
awaiting triage, recent dispatches, stale `in_progress` projects (no
status report in N days — configurable). Generic-rendered list pages
stay available for every type.

### 5.9 Factory manages itself

Seed `f_application`: Factory's own repo/instance. Its improvement
projects run through the identical lifecycle — no special self-
improvement subsystem. The operator principal used for routine Factory
operation must **not** hold `system_admin` and must lack write grants
on gate/permission-affecting records: self-improvement is a normal
project; changing the guardrails is not.

## 6. Shipped agent assets

### 6.1 App-shipped skills (`custom/apps/factory/agent/skills/`)

These land in `custom/.devin/skills/` on `install-app` — the same
mechanism `answer-once` uses (`ao_*`, `d_*` prefixes). Ship:

- `f_operate` — how a Devin session helps a human operate Factory:
  create/register applications, run discovery, drive prompt building,
  evaluate gates, triage findings, spawn remediation projects,
  interpret the dashboard.
- `f_project_worker` — how an app-side Devin participates: obtain a
  scoped key, pull ready work, report status through gates, submit
  evidence, submit findings, request clarification, honor
  `dispatch_method` and never self-authorize past a gate.
- `f_feedback` — the finding format and when/how to submit one (this
  doubles as the standardized dev-feedback construct — shape it so it
  is useful to any Spine developer even without the rest of Factory).

### 6.2 Instruction book

`custom/apps/factory/src/instructions/` — the app's own book per the
repo convention: README, entity pages per `f_*` type (with `## Why it
exists` reasoning), pages for gate evaluation, the pull contract, the
dispatch contract, and the finding lifecycle. Keep `## Agent notes`
honest as you discover real behavior.

### 6.3 Factory MCP server

`custom/apps/factory/mcp/index.ts` — a stdio MCP server proxying the
`custom_f-worker` tool surface, configured via `REPO_PATH`/`SPINE_URL`/
`SPINE_API_KEY` env vars. Note: `.framework/mcp/` exists only in
framework source and is not part of the shipped 0.10.x package — build
this as a dependency-free stdio JSON-RPC server (newline-delimited JSON,
`tools/list` + `tools/call`). Two assembly gotchas already hit in
practice: app `mcp/` files are assembled into `.assembled/src/` under
the *web* tsconfig (no `@types/node`), so declare `process` ambiently
rather than importing Node types or an MCP SDK; and keep it
dependency-free so `npm run typecheck` stays green. Document
`mcp_config.json` wiring in the instruction book, including the key-
provisioning step (a `factory:worker`-scoped key — never `*:*`).

### 6.4 Seeded agents and prompt configs

Seed via manifest: `f-discovery-assistant`, `f-prompt-critic`,
`f-findings-triage` `ai_agents` + their `prompt_configs` —
`UNIQUE(app_id, slug)`, factory app_id. Compose carefully: agent
`system_prompt` + prompt config `context_template` must not fight each
other.

## 7. Security requirements

- All runtime APIs authenticate with scoped `sk_` keys; document exactly
  which scopes each role needs. App-worker principals see only their own
  env's projects — enforce with `record_permissions` + account scoping,
  not by trusting caller-supplied filters.
- Any `SECURITY DEFINER` function pins `SET search_path = public` and,
  in its migration, `REVOKE ALL ... FROM PUBLIC, anon, authenticated` +
  `GRANT EXECUTE TO service_role` (the 075 lesson — the security-
  definer-grants test enforces it).
- Credentials only in `integrations.credentials`; UI never renders them.
- Gate evaluation runs server-side in `f-gate-eval`; the app-side MCP
  cannot approve, only request transitions and supply evidence.
- `f_build_prompt` approval is a human action on an explicit permission
  grant — not default member write.

## 8. UX requirements

Factory's primary user is a developer + Devin pair, not an admin
console operator. Priorities:

1. Project workspace (§5.2) — the daily surface.
2. Dashboard (§5.8).
3. Discovery view — thread + structured record side by side.
4. Prompt Builder view — construct picker, rendered markdown preview,
   critique panel, approve action.
5. Findings inbox — triage queue with the agent's suggestions inline.
6. Application registry + detail.

Generic list/detail rendering must work for every type regardless of
custom pages.

## 9. Explicitly out of scope

- No ticket/epic/sprint/points machinery.
- No repository hosting, CI running, or code editing inside Factory.
- No persistent agent sessions, session orchestration, or
  agent-to-agent realtime channels.
- No auto-dispatch to managed environments without a recorded dispatch
  action; no cross-organization authority of any kind.
- No duplicating framework docs — link the instruction book.
- No rebuild of KB/embeddings/eval machinery — Factory's knowledge is
  its records; engineering truth stays in the managed apps' repos.

## 10. Acceptance criteria

Build is complete when all of the following are demonstrably true:

1. `npx spine-framework validate-app custom/apps/factory` passes;
   `npm run typecheck` and `npm run test` are green; `npm run verify`
   passes.
2. Every `f_*` type renders in the generic admin (list + detail) with
   working `record_permissions` (verified as a non-admin test user for
   at least the worker role).
3. End-to-end scripted demo (a test or a documented run):
   register a sample `f_application` (a dummy env) → create project
   `new_build` → run discovery (thread + record) → build a prompt from
   the `new-application-build` construct → critic returns structured
   critique → human approves → dispatch produces prompt file +
   `devin --cloud` command text → **simulate an app Devin**: call the
   MCP tools (or their REST equivalents) with a worker-scoped key to
   pull the project, report `in_progress`, submit evidence, request a
   clarification (thread message appears), submit a finding → gate
   blocks `delivered` until human approval → approve → `delivered` →
   finding triaged and routed into a remediation project with lineage
   intact.
4. Unauthorized-path checks: worker key cannot read another env's
   projects, cannot write `status` directly, cannot approve a prompt,
   cannot satisfy a `human_approval` gate.
5. `custom/apps/factory/agent/skills/` + `mcp/` +
   `src/instructions/` exist, and the app's skills land under
   `custom/.devin/skills/` via `install-app` in this env — a second
   scratch project is deliberately not required (two full Spine dev
   stacks on one machine is not a supportable verification cost);
   verify the skills load by reading them.
6. Factory is registered as its own managed application and one real
   self-improvement project exists in it.
7. The §11 capture artifacts exist at the repo root:
   `FRAMEWORK-INSTALL-LOG.md` has a per-step entry for every install
   action plus the summary + standing-caveats sections;
   `APP-FACTORY-INSTALL-LOG.md` exists for the `install-app` run in
   this env; the `*-GAPS.md` registers are populated with whatever you
   actually encountered, filed by owner (an honest "no gaps hit"
   register is acceptable only if genuinely true — real builds always
   hit something); `BUILD-LOG.md` carries the decisions and the
   verification trail.

## 11. How to work — development process requirements

Capture artifacts live at the repo root and are **part of the
deliverable even if they end up nearly empty**. The filename prefix
declares the *owner* of the artifact's subject — this is deliberate:
the prefix is the routing, both for humans reading the repo and for
Factory ingesting findings later.

| File | Subject |
|---|---|
| `FRAMEWORK-INSTALL-LOG.md` | `spine-framework` install into this env |
| `FRAMEWORK-UPDATE-LOG.md` | each `spine-framework upgrade` run |
| `FRAMEWORK-GAPS.md` | findings owned by spine-framework |
| `APP-<slug>-INSTALL-LOG.md` | each `install-app <pkg>` run |
| `APP-<slug>-UPDATE-LOG.md` | each `update-app <pkg>` run |
| `APP-<slug>-GAPS.md` | findings owned by that app package |
| `GAPS.md` | findings owned by *this env's own* code |
| `BUILD-LOG.md` | this env's working journal |

In this build env you will produce `FRAMEWORK-INSTALL-LOG.md`,
`BUILD-LOG.md`, `APP-FACTORY-INSTALL-LOG.md` for the Factory
`install-app` run, and `FRAMEWORK-GAPS.md` / `GAPS.md` as needed.

### 11.1 `*-INSTALL-LOG.md` / `*-UPDATE-LOG.md` — lifecycle-phase capture

One entry per step (install) or per run (update), written *as it
happens*, in this shape:

- **Did** — the exact commands/edits performed. For update logs:
  version from→to, `--dry-run` output, files `--force`'d, migrations
  applied, seed reconciliations.
- **Verified** — the evidence the step succeeded (output excerpts,
  exit codes, probe results — not "it worked").
- **Doc/skill gaps** — anything the skill, guide, or AGENTS.md got
  wrong, omitted, or left ambiguous, with a suggested fix.
- **Notes for next run** — forward guidance: what would make the
  *next* run faster or safer. A first-class capture, not a footnote.
- **Standing caveats** (summary section) — things that will recur:
  files regenerated on upgrade, re-applied local config, false-positive
  warnings, non-obvious state dependencies.

### 11.2 `BUILD-LOG.md` — working journal

Record architecture decisions up front (with rationale), then dated
entries: what you are about to do and why *before* doing it, the
outcome, and any deviation from plan. A claim of "done" without a
verification trail in this log is not done.

### 11.3 `*-GAPS.md` — findings registers, one per owner

Every gap, incorrect doc, broken or missing skill, unexpected behavior,
workaround, or friction point gets a numbered entry (`G-001`, `G-002`,
…) **when you hit it — never deferred to the end** — filed in the
register matching its owner:

- `FRAMEWORK-GAPS.md` — framework code, docs, skills, install/upgrade
  tooling deficiencies (`suggested_owner: spine_framework`).
- `APP-<slug>-GAPS.md` — deficiencies owned by that installed app's
  package (e.g., a bad `f_*` skill → `APP-FACTORY-GAPS.md`).
- `GAPS.md` — deficiencies in this env's own bespoke code/spec.

Each entry uses the `f_finding` field names (dogfooding — the register
is also the schema's conformance proof):

- **context** — what you were trying to do (the requirement or task).
- **what_attempted / expected / actual** — the precise failure.
- **severity** — `blocker` | `major` | `minor` | `observation`, plus
  `blocking: true/false`.
- **workaround** — what you did instead and *where it lives* (file,
  migration, decision record — link it).
- **suggested_owner** — must agree with the file you filed it in
  (`spine_framework` | `app:<slug>` | `project` | `unknown`).
- **should_exist** — the capability, doc, or guidance that would have
  let you proceed directly.

Gaps that produced a consequential workaround must cross-reference the
`custom/decisions/` record that captures it (gap → workaround →
decision is one traceable chain).

**Filing nuance (proven in practice):** when a finding surfaces mid-task
in a different owner's context, file the full entry in the register
where the work lives and mirror a one-line pointer in the owner's
register (e.g. an api-keys gap found while building the worker endpoint:
full entry in `GAPS.md`, pointer in `FRAMEWORK-GAPS.md`). `suggested_
owner` drives routing; the file location preserves context.

### 11.4 Working rules

- **Use the skills.** `spine-architect` before building; `spine-new-app`,
  `spine-new-type`, `spine-schema`, `spine-migration`,
  `spine-new-function`, `spine-add-ai-agent`, `spine-test` as relevant.
  If a skill is wrong or incomplete, that's a `G-###` entry.
- **Capture decisions.** Consequential choices (alternatives rejected,
  invariants discovered, workarounds) go in `custom/decisions/` via
  `spine-decision-capture` — `owner: customer`.
- **Verify at each milestone:** typecheck after every type/function
  batch, run affected tests, exercise the UI path you just built —
  and write the evidence into `BUILD-LOG.md`.
- **When blocked:** prefer a conforming workaround + `G-###` entry over
  heroic deviation. If truly blocked on a framework deficiency, stop,
  record precisely what is missing and why, and flag it — that record
  is itself valuable output.
- **Docs are part of the change.** The app's instruction book,
  `AGENTS.md`, and these three logs stay honest as you go — not as a
  follow-up.

## 12. Definition of success

A second developer — or a future Devin session — can install Spine +
Factory into a clean environment, register an application, run a real
project from idea to delivered, exercise the pull handoff end to end
with scoped credentials, watch a finding become a remediation project,
and never once need you to explain the system. The mechanism is
durable records + transient sessions; the proof is the §10 demo
running clean.
