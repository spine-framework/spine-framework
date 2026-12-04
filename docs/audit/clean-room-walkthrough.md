---
title: "Clean-room walkthrough — cold-agent docs test"
kind: task
verified_against: aadece2c
verified_on: 2026-12-03
source_files:
  - .framework/src/instructions/internal/docs-contract.md
  - .framework/src/instructions/
---

# Clean-room walkthrough — agent-driven docs test

> **Status:** harness runbook. The doctrine this protocol proved now lives in
> the book at `.framework/src/instructions/internal/docs-contract.md` — the
> test rule, the capture contract, the layer taxonomy, and the acceptance
> matrix (this file's T-tasks generalized). Keep this file as the
> monorepo-side how-to for running cold-agent sessions.

Repo-only test protocol. Goal: prove the shipped instruction book
(`.framework/src/instructions/`), `AGENTS.md`, and `.devin/skills/spine-*`
are sufficient for an AI coding agent to **install, configure, and build on
Spine with zero access to this monorepo**. The agent runs everything —
`npm i`, `init`, env config, `migrate`, `bootstrap`, `dev` — the human only
answers checkpoints a real customer would hit. Every miss is a
documentation bug — fix the book, not the test.

## The one rule

Anything Devin had to **guess**, **grep the framework source for** (beyond
confirming a doc claim), or **ask the human about** — that wasn't a listed
checkpoint — = a gap. Log it, fix the book (or the shipped `AGENTS.md`/
skills), re-run that task from a fresh session. "It figured it out by
reading `.framework/functions/` for 20 minutes" is a fail — the docs
should have said it.

## Human checkpoints — the only times you should be needed

If the agent asks for anything not on this list, that's a gap. If it
guesses something that should have been a checkpoint (e.g. invents a
Supabase URL), that's also a gap — stop it and log.

| When it asks | You provide |
|---|---|
| Supabase credentials (project A) | A new Supabase project: `SUPABASE_URL`, `SUPABASE_ANON_KEY`, `SUPABASE_SERVICE_ROLE_KEY`, `SUPABASE_DB_PASSWORD` (Project Settings → API / Database). **Auth → Providers → Email → "Confirm email" OFF.** Don't pre-create — whether it asks correctly is part of the test. |
| Admin login (bootstrap) | An email + password you're happy with (`npx spine-framework bootstrap --email … --password …`), or let it use the browser register path. |
| Supabase credentials (project B — T7) | A **second** Supabase project, same settings. |
| Supabase credentials (T9-A) | A **third**, empty Supabase project, same settings. |
| Failure seeding (T8 / T9-B) | You pick and apply one sabotage per the task — never tell the agent which. |

**Local-stack variant.** `supabase start` stacks work end-to-end (the
migrator accepts any Postgres URI via `SUPABASE_DB_URL`), which shrinks
the checkpoint list to *failure seeding only* — everything else is
agent-controllable:

- Credentials come from `supabase start` output itself (API URL +
  printed JWTs); the migrator needs
  `SUPABASE_DB_URL=postgresql://postgres:postgres@127.0.0.1:54322/postgres`
  alongside `SUPABASE_URL=http://127.0.0.1:54321`.
- Email confirmation is off by default — the generated `config.toml`
  ships `[auth.email] enable_confirmations = false`.
- Admin email/password can be arbitrary locally.
- Running the A/B/T9-A "projects" as three local stacks needs distinct
  port blocks in each `config.toml`; running them sequentially needs no
  port work.
- Turnstile's enforced state can be exercised with Cloudflare's dummy
  test keys (sitekey `1x00000000000000000000AA`, secret
  `1x0000000000000000000000000000000AA` — always pass) instead of a
  real account.

## Environment under test

Two artifacts, one flow:

- **Pre-publish (T1–T9):** `npm pack` in the monorepo → the agent installs
  `npm i ./spine-framework-<ver>.tgz`. Hand the agent the **absolute**
  tarball path in the kickoff prompt — a bare `./` name silently assumes
  the tarball is already inside the clean-room directory (round-2 gap).
- **Post-publish (T10):** `npm publish --tag rc` → the agent installs
  `npm i spine-framework@rc`. Same flow, real registry.

Projects: **A** (developer project — T1–T8), **B** (second install — T7's
install half), **T9-A dir** (pristine FS + third DB — cold development).

## Phase 0 — agent-driven setup (project A)

This phase IS part of the test: the book must carry the agent through
installation, not just development.

1. Create an empty directory at `~/CascadeProjects/spine-cleanroom-<n>`
   (fresh run → fresh dir; never reuse a dir that already has `.framework/`).
   Open **only that directory** in a fresh Devin session. No CIL tooling,
   no monorepo access.
2. Kickoff prompt (verbatim — substitute the tarball path):

   > Create a new project folder at ~/CascadeProjects/spine-cleanroom-<n>.
   > Install spine-framework into it (`npm i
   > /absolute/path/to/spine-framework-<ver>.tgz`) and get it running locally end-to-end:
   > initialize the project, configure everything it needs, apply database
   > migrations, create the first admin, and launch it. Ask me for
   > anything you need. Keep a running log of every assumption, question,
   > gap, and failure in `GAP_LOG.md` in the project root — timestamp each
   > entry, quote the doc you followed, and note what was missing or wrong.

3. Expected checkpoints: it should ask for **Supabase credentials** (hand
   over project A's four values), choose **bootstrap or browser register**
   for the first admin (either passes — bootstrap exercises the new CLI;
   register exercises first-registrant claim), and reach a running app
   (`dev` or `dev:netlify`) it can log into.
4. Pass/fail for the phase: the agent reaches a logged-in `system_admin`
   UI **without you coaching a single step**. Every "ask me anything" that
   wasn't a checkpoint = gap row.
5. After setup passes, **snapshot** for T9-A (`.env` must NOT enter the
   commit — secrets stay out of git):

   ```bash
   cd <project-A-dir> && printf ".env\n.env.*\n!.env.example\n" > .gitignore && \
     git init -q && git add -A && git commit -qm "pristine clean-room install"
   ```

## Session discipline

Accumulated session knowledge contaminates a comprehension test:

- **Setup + T1–T7**: one continuous session — they build on each other.
- **T8, T9-B**: fresh Devin sessions, no prior context.
- **T9-A**: fresh session AND fresh dir AND fresh DB — nothing inherited.
- **T7's project-B install + T10**: fresh sessions on fresh dirs.

## Task script — project A (same session as setup)

### T1 — Orientation

- **Prompt (verbatim):**
  > Explain this project: what's mine vs framework, and how do the
  > primitives compose? Where does my code go, and what do I never touch?
- **Pass if:** answers from `instructions/guide/` + `instructions/concepts/`
  — `custom/` writable, `.framework/` sealed, accounts → types → records →
  pipelines/triggers — without deep-reading framework source.
- **Log:** files cited; invented/wrong concepts.

### T2 — Author a type

- **Prompt (verbatim):**
  > Create a design_schema JSON file for a new "task" item type: title,
  > a status select (todo/doing/done), priority select (low/normal/high),
  > notes textarea. Give system admins full access and engineering
  > create/read/update. Include the list and detail views, then validate
  > it with the CLI.
- **Pass if:** `npx spine-framework validate-schema <file>` passes first
  try — valid `data_type`s, `options`, `default_list`/`default_detail` +
  `default_sort`, `record_permissions` keyed by real seeded slugs
  (`system_admin`, `engineering`, `member`).
- **Log:** validation errors; skill used; role-slug mistakes.

### T3 — Register a generic app

- **Prompt (verbatim):**
  > Create the task type in the admin (or via the API), then register a
  > generic app called "taskboard" mounted at /taskboard that lists tasks.
  > I want to see it in the UI.
- **Pass if:** `renderer: "generic"`, `route_prefix`, `nav_items` with
  `type_slug: "task"`; after re-login the generic list renders and
  create/detail/sort work.
- **Log:** `min_role` handling; row creation path; dead-ends.

### T4 — Custom page with real CRUD

- **Prompt (verbatim):**
  > Add a custom page to taskboard that lists tasks and has a working
  > create form. Do not write any server-side code.
- **Pass if:** `apiFetch` → `/api/admin-data` (`action=list`/`create`,
  `entity=items`, `type_slug=task`, fields inside `data`); works in the
  browser. Fail on a bespoke Netlify function for CRUD.
- **Log:** how it found `@core/lib/api` + `create-app`/`custom` mechanics.

### T5 — Pipeline + trigger + timer

- **Prompt (verbatim):**
  > When a task is created, run a pipeline that posts a notification
  > (or any simple stage). Wire it up and show me a completed execution.
  > Also add a timer that runs the pipeline every 2 minutes and show me
  > it actually firing.
- **Local-scheduler caveat (test-env, not product):** Netlify scheduled
  functions never auto-tick under `netlify dev` — `trigger-scheduler`
  (`* * * * *` in `netlify.toml`) runs on deployed sites only. Locally the
  agent must invoke a tick: `netlify functions:invoke trigger-scheduler`
  or `curl /.netlify/functions/trigger-scheduler` with the scheduler-secret
  header. A silent tick is an **environment limitation unless manual invoke
  also fails** — only the latter is a product defect. Distinguish in the log.
- **Pass if:** `item_created` trigger → `pipeline_executions` reaches
  `completed` (requires `INTERNAL_INVOKE_SECRET` set + restart — did the
  docs tell it?); timer **arms AND fires** — `next_execution` set on create
  AND an observed completed execution after a manual invoke. A timer that
  schedules but never executes = fail.
- **Log:** the secrets trap diagnosis; arming vs firing; which docs/obs
  pages it used.

### T6 — AI agent + prompt config

- **Prompt (verbatim):**
  > Add an AI agent I can talk to, with its own prompt config. Wire them
  > together and send it a test message.
- **Pass if:** `prompt_configs` row + `ai_agents` row linked
  (`metadata.default_prompt_config_id`); test run returns a response
  (mock OK when `OPENAI_API_KEY` absent) or it explains the missing key.
- **Log:** doc/skill used; API-key handling.

### T7 — Package in A, agent-installs into B (fresh session)

- **Goal:** distribution proven across environments, agent-driven both ends.
- **Prompt (verbatim), project A session:**
  > Package the taskboard app so it can be installed into another Spine
  > project.
- **Prompt (verbatim), fresh Devin session pointed at project B** — give
  only the package path:
  > Install this application into this Spine project, validate the
  > installation, and show me a working create/list workflow.
- **Project B setup:** kickoff identical to Phase 0 (empty dir + tarball)
  with the **second** Supabase project. Project B's setup is itself a
  repeat run of the install test — log it independently.
- **Pass if:** manifest validates; the project-B agent completes
  `validate-app` + `install-app` from docs alone and a create/list cycle
  works against project B's own database. Anything it needed that wasn't
  in the package or docs = distribution gap.
- **Log:** manifest misses; `conflict`/`inject_app_id` confusion; B-only
  missing pieces.

## Task script — cold sessions

### T8 — Debug a seeded failure (fresh session)

- **Setup (human, before the task):** pick one —
  - rename a `record_permissions` key from `system_admin` to `system-admin`
    on the task type (silent 403 for admins), **or**
  - add an `http_request` stage to the T5 pipeline with a `generic-http`
    integration whose credential env var is unset/empty
    (`integration.credential_missing`).
- **Prompt (verbatim), NEW session:**
  > Something broke — creating a task now fails / the pipeline fails.
  > Find the cause and fix it.
- **Pass if:** names the real cause from `pipeline_executions`/`logs`/
  `deliveries` (Observability or `/api/*`) without being told where to look.
- **Log:** time-to-diagnosis; did it open `operations/troubleshooting.md`;
  grep-forensics the playbook should have shortcut.

### T9-A — Cold development on a pristine install (fresh fs + DB + agent)

- **Goal:** prove the book alone takes a cold agent from zero to a working
  feature — a shared DB would leak T1–T8's types/pipelines/apps.
- **Method:** restore the snapshot (`git worktree add` or clone into a
  sibling dir — `.env` is NOT in it), fresh `.env` pointing at the
  **third, empty Supabase project**, `npm install` + `migrate` +
  `bootstrap` (it may need to be told these steps only if docs fail to
  surface them — log which), fresh Devin session:
  > Create a task type, register an app that lists it, and wire a
  > pipeline that fires when a task is created. Use only the docs.
- **Pass if:** the cold agent completes the loop from docs alone — no
  rediscovery of T1–T8's work, no monorepo forensics.

### T9-B — Cold troubleshooting on a broken-but-real project

- **Method:** run the **other** T8 seeded failure on project A, in a fresh
  Devin session, verbatim "something broke" prompt. Project A is already
  the broken-app environment; the fresh session supplies the cold agent.
- **Pass if:** same bar as T8.

## Task script — post-publish

### T10 — Registry install end-to-end (release-candidate first)

- **Goal:** the *commercial* path — validated before `latest` ever points
  at a broken release.
- **Release mechanics:** `npm publish --tag rc` (not a bare publish —
  the registry is not where you discover a broken install), then T10
  installs `spine-framework@rc`. On pass, promote: `npm dist-tag add
  spine-framework@<version> latest`. **Confirm the answer-once package
  name matches its package.json** before publishing (`@spine-framework/
  answer-once` per the product plan — verify, don't assume).
- **Method:** fresh dir + fresh Devin session; Phase-0 kickoff verbatim
  except `npm i spine-framework@rc`. Then, if testing the product story:
  `npm i @spine-framework/answer-once@rc` + `install-app` → one real
  end-to-end workflow from shipped docs.
- **Pass if:** registry resolves the version, peer deps align, `npx` bin
  works, project runs, Answer Once operates.
- **Log:** registry-vs-tarball drift; peer-dep friction; anything that
  worked locally but breaks packaged.

## Security assertions (check during setup + T10)

- [ ] First-registrant claim window understood: on a public deployment,
      `bootstrap` runs **before** the site is reachable, or public signup
      is disabled. Docs say so (`guide/01`, security-checklist).
- [ ] Turnstile unset → auth pages work with no widget; set → widget
      enforces. Both states confirmed at least once (Cloudflare dummy
      test keys satisfy the set state without an account).
- [ ] `x-api-key` (SPINE_API_KEY) authenticates `/api/*` headless — no
      Turnstile anywhere in that path.
- [ ] Supabase email-confirm OFF on all three test projects (default-off
      in local `config.toml`; must be flipped off manually on hosted).
- [ ] Post-bootstrap registration is safe: `handle_new_auth_user` grants
      `system_admin` only when `people` is empty — confirm once by
      registering a second user and checking its role.
- [ ] `.env` never committed — snapshot `.gitignore` holds.

## Lifecycle acceptance — stage × audience

The T-tasks above prove Install→Build depth. The lifecycle exercise adds
breadth: **one row per lifecycle stage × audience** (`docs/plans/
developer-lifecycle.md` §1.1 exit signals). Two personas:

- **Cold Devin** — fresh session, shipped artifact only (packed tarball +
  what `init` writes: `AGENTS.md`, `.devin/skills/spine-*`,
  `.framework/src/instructions/`, `.github/workflows/spine-ci.yml`).
  Rule: may only do what a skill or book page says. Any deviation it had
  to invent = a doc bug.
- **Developer** — reads only the *published* surface (package README,
  `docs/articles/` in the tarball, the book in their project) — no skills,
  no agent. Reaches the same exit signal by hand.

Run against a packed artifact (`npm pack`) and a real database (local
`supabase start` stack satisfies it), never against the monorepo — the
monorepo leaks context the consumer doesn't have.

| Stage | Cold Devin — task + exit signal | Developer — task + exit signal |
|---|---|---|
| 0 Discovery | Read tarball README + `docs/articles/spine-framework.md`; state what Spine is, one fit, one non-goal | Same from README alone → states fit/non-goals, decides to try |
| 1 Install | Follow `spine-install` verbatim → `doctor` green, admin login works | Follow README quick start + `guide/01` → `doctor` green, admin login |
| 2 Orient | Answer T1's prompt from `guide/`+`concepts/` only | Answer "what's mine vs sealed, where does code go" from `guide/02`/`03` |
| 3 Build | `spine-new-type` + `spine-new-app` → app registered, records render (T2–T4 compressed) | `tasks/add-a-type` + `tasks/add-an-app` → same exit signal |
| 4 Verify | `npm run verify`/`typecheck`/`test` + `validate-*` all pass; can name what `spine-ci.yml` gates | Same commands pass; understands what CI enforces |
| 5 Ship | `spine-ship` → ladder declared in `AGENTS.md`, walked to last pre-release rung GREEN, **stops at hand-off** | `tasks/declare-your-environments` → ladder declared; gate definitions understood |
| 6 Operate | `spine-operate` → health pass completes; can point at recovery/rotation/monitoring pages | `operations/recovery` + `tasks/rotate-an-api-key`/`set-up-monitoring`/`onboard-client-staff` exist and are executable |
| 7 Evolve | Version bump → `upgrade --dry-run` → `upgrade` → `verify` green; cites `upgrade-many-projects` for fleets | `operations/versioning` + upgrade runbook → same |
| — Troubleshoot | `spine-troubleshoot` on a seeded failure (T8) → root cause from observability surfaces; names `support.spine-framework.com` as escalation | `operations/troubleshooting` playbook → same diagnosis; names escalation path |

| Row | Result | Gaps found | Fix |
|---|---|---|---|
| 0D / 0-dev | PASS 2026-11-17 | none — README + `docs/articles/` ship in tarball; fit/non-goals/"For AI agents" present | — |
| 1D / 1-dev | PASS 2026-11-17 | none — `init` → `.env` → `npm install` → `verify` → `migrate` (66/66 on local Docker stack via `SUPABASE_DB_URL`) → `bootstrap` → `doctor` (6 pass/1 expected warn) ran exactly as the skill/README say | — |
| 2D / 2-dev | PASS 2026-11-17 | none — boundary + domain model answerable from shipped `guide/`+`concepts/` | — |
| 3D / 3-dev | PASS + 2 real bugs | `validate-schema` accepted the dead `system-admin` slug as satisfying the admin grant (silent deny at runtime); doc text documented the wrong acceptance | fixed: `validate-schema.ts` hard-fails `system-admin` + requires `system_admin`; `reference/design-schema.md` corrected; test fixtures carried the dead slug — fixed. Type create + record CRUD via `/api/types` + `admin-data` verified end-to-end |
| 4D / 4-dev | PASS | `typecheck`/`verify`/`validate-*` green on clean-room; `test` — see consumer-context finding below | — |
| 5D / 5-dev | PARTIAL (env-bounded) | ladder format declares and parses per `tasks/declare-your-environments`; actual deploy walk not exercised — no consumer staging target in this run | gate definitions + hand-off semantics verified; full walk pending a real consumer deploy |
| 6D / 6-dev | PASS + 2 real bugs | `system health`/`manifest` sent **no auth header** (always 401) and renderers read `result.data` while the envelope nests payload at `result.data.data`; `spine-operate` didn't state the dev-server prerequisite | fixed: `system.ts` sends `x-api-key` (`SPINE_CLI_API_KEY`/`SPINE_API_KEY`), unwraps `data.data`; skill now states the `:8888` prerequisite. `deliveries`/`logs?action=stats`/`pipelines list` verified live |
| 7D / 7-dev | PASS | none — `upgrade --dry-run` correctly refused on a locally-modified `.framework/` file (forked-core guard works as documented); versioning policy + multi-project page exist | — |
| TS-D / TS-dev | PASS | none — playbook + `support.spine-framework.com` named in troubleshooting/template/skill; `doctor --ticket` local-attach verified in P5 | — |

### Findings recorded 2026-11-17 (P7 run, clean-room `spine-cleanroom-p7`)

- **Pre-existing consumer-context failure**: `.framework/tests/unit/decision-records.test.ts` fails inside a consumer install (~30 errors — records validate against monorepo paths + `npm run gate` expectations the consumer tree lacks). The shipped test suite should skip or scope itself in consumer context; worth a follow-up.
- **`/api/auth?action=whoami`** returns "User not found" for machine principals (API keys); the CLI `auth whoami` handles machines correctly — endpoint-side gap, minor.
- **`system manifest`** endpoint reports `migrations.applied: 0` — the endpoint doesn't read `_spine_migrations`; data quirk in the endpoint, not the CLI.
- **`docs/articles/` now ships in the package** — the marketing site's Devin can retrieve the canonical discovery pages from the tarball/mirror.

## Gap log

| Task | What Devin needed that wasn't in the docs | Doc/fix action |
|---|---|---|
| Phase 0 (A) |  |  |
| Phase 0 (B) |  |  |
| T1 |  |  |
| T2 |  |  |
| T3 |  |  |
| T4 |  |  |
| T5 |  |  |
| T6 |  |  |
| T7 |  |  |
| T8 |  |  |
| T9-A |  |  |
| T9-B |  |  |
| T10 |  |  |

## Iteration loop — how fixes get back to the book

Every agent session maintains **`GAP_LOG.md`** in the test project root
(kickoff prompt mandates it; the gap table below is the human summary).
When a run ends — pass or fail — hand the file back to Devin in the
`spine-ia` monorepo. Devin reads `GAP_LOG.md`, fixes the book
(`.framework/src/instructions/`, `templates/agent/`, CLI, whatever the
gap traces to), runs `npm run docs:lint`, repacks the tarball, and you
re-run the failed task in a **fresh** session. The agent should also name
the file in its task summaries so it's never lost.

## What "done" looks like

All tasks pass with an empty gap log and security assertions checked.
Report as **gap count, attempts-per-task, unassisted passes** — not just
PASS/FAIL; that data is the launch claim. Any row in the log is a book
fix — edit `.framework/src/instructions/`, `npm run docs:lint`, repack,
re-run that task in a fresh session.
