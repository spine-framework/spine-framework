---
title: Install and first run
audience: developers, agents
kind: guide
verified_against: 187b598a
verified_on: 2026-12-03
source_files:
  - .framework/cli/commands/init.ts
  - .framework/cli/lib/project-files.ts
  - .framework/templates/project.json
  - .framework/templates/spine.config.neutral.json
  - .framework/cli/commands/migrate.ts
  - .framework/cli/commands/bootstrap.ts
  - .env.example
  - netlify.toml
  - scripts/dev-netlify.sh
  - scripts/netlify-dev-wrapper.sh
  - config/vite.config.ts
  - .framework/public/_redirects
  - .framework/src/App.tsx
  - .framework/src/pages/SetupPage.tsx
  - .framework/src/pages/auth/RegisterPage.tsx
  - .framework/functions/invites.ts
  - .framework/migrations/052_registration_security.sql
---

# Install and first run

Prerequisites: Node ≥ 22.13 and npm ≥ 10 (recorded in `.spine-manifest.json`
by init), a Supabase project, and (for local dev) the Netlify CLI — pinned as a
devDependency, so `npm install` puts it in `node_modules`. The local-stack
route additionally needs Docker running and the Supabase CLI
(`brew install supabase/tap/supabase`).

> **Joining a project that already exists?** This page is the from-scratch
> install — see [Join an existing project](06-join-an-existing-project.md)
> for the clone → env → migrate → `doctor` short path.
>
> **Running this as an agent?** The `spine-install` skill is the
> deterministic, no-browser sequence for this page.

## Step 1 — scaffold

```bash
npm install spine-framework
npx spine-framework init          # or: init <dir>
```

Tarball/pre-release installs work the same way: `npm i
./spine-framework-<ver>.tgz` — `init` keeps the `file:` spec in
`package.json` rather than overwriting it with a registry version.

`init` (`.framework/cli/commands/init.ts`) copies the framework-owned file set
declared by `.framework/templates/project.json` into the target directory:

- **`.framework/`** — `cli`, `decisions`, `functions`, `migrations`, `public`,
  `schemas`, `scripts`, `seeds`, `src`, `tests`, `templates`, plus
  `index.html` and `README.md`.
- **`config/`** — `vite.config.ts`, the tsconfig family, `tailwind.config.cjs`,
  `postcss.config.cjs`, `components.json`.
- **Root files** — the shipped `scripts/*.sh` / `*.mts` / `verify-install.ts`
  set, `bin/`, `vitest.config.ts`, `.env.example`, `LICENSE.md`.
- **`custom/`** — the empty workspace `init` creates for your code:
  `custom/apps`, `custom/functions`, `custom/components`,
  `custom/migrations`, `custom/tests`.
- **Generated files** — `package.json` (your name, framework scripts, the
  framework's dependency set inlined, plus an exact `spine-framework` pin),
  `package-lock.json` (when the package ships the verified lock template),
  `.gitignore`, `netlify.toml`, a neutral `spine.config.json`, and the frozen
  `.spine-manifest.json` integrity manifest.
- **Agent assets** — `AGENTS.md` (the framework-owned rules block between the
  `spine-framework:begin/end` markers — refreshed on upgrade; keep your own
  notes outside the markers) and `.devin/skills/spine-*/` task skills, synced
  from `.framework/templates/agent/`. These are hashed into the manifest's
  `agent_files` map rather than `files`.

`init` is deliberately file-only: it does **not** run `npm install`, write
`.env`, or touch any database or network resource. It refuses to run into a
directory that already has `.framework/` — that is what
`npx spine-framework upgrade` is for.

## Step 2 — `.env`

```bash
cp .env.example .env
```

Required for a working install (`.env.example` has the full list):

| Variable | Used by |
|---|---|
| `VITE_SUPABASE_URL`, `VITE_SUPABASE_ANON_KEY` | the browser app (`.framework/src/lib/supabase.ts`) |
| `SUPABASE_URL`, `SUPABASE_SERVICE_ROLE_KEY`, `SUPABASE_ANON_KEY` | Netlify functions (service-role + user-scoped clients) |
| `SUPABASE_DB_PASSWORD` | `npx spine-framework migrate` — connects directly to `db.<project-ref>.supabase.co:5432` as `postgres` (`.framework/cli/commands/migrate.ts`) |
| `APP_BASE_URL` | invite links and auth redirects (`http://localhost:8888` in dev) |

Where to find them: the URL and both keys are on one page — **Supabase
Dashboard → Project Settings → API Keys** (older dashboards: Settings →
API / Data API); `SUPABASE_DB_PASSWORD` is under **Project Settings →
Database**. Current dashboards issue new-style keys: the **Publishable
key** (`sb_publishable_…`) is the anon key and a **Secret key**
(`sb_secret_…`) is the service-role key — set `*_ANON_KEY` /
`SUPABASE_SERVICE_ROLE_KEY` to them directly. Legacy `anon`/`service_role`
JWTs work identically (verified end-to-end on a hosted project:
`signInWithPassword`, `auth.admin.createUser`, and PostgREST all accept the
new formats).

Optional but worth knowing early: `RESEND_API_KEY` (invite/notification
email), `OPENAI_API_KEY` (AI stage types), `VITE_TURNSTILE_SITE_KEY` (bot
protection on auth pages), `SCHEDULER_API_KEY` (system-cron HTTP guard), and
`INTERNAL_INVOKE_SECRET` — **required for trigger-dispatched pipelines**: if it
is unset, triggers write a `queued` execution row but the pipeline runner is
never invoked (`.framework/functions/_shared/trigger-engine.ts`).

### Local stack — `supabase start` instead of a hosted project

A local Supabase CLI stack covers the same surface with no hosted project:

```bash
supabase init && supabase start    # run inside the project dir
```

`supabase init` may print `[y/N]` prompts about VS Code/IntelliJ Deno
settings — answer either way (or press Enter); the defaults are safe.

`supabase start` prints more than you need. **Use only** the API URL, the
`anon key` JWT, the `service_role key` JWT, and the DB URL/port — ignore
the JWT secret, S3 access/secret keys, and the Studio/Inbucket URLs, which
nothing in `.framework/` reads. Two warnings in its output are benign: a
`supabase/seed.sql` no-match notice (Spine seeds via `spine-framework
migrate`, not the CLI's seed file) and a docker-socket analytics warning.
Point the env vars at it:

| Variable | Local value |
|---|---|
| `VITE_SUPABASE_URL`, `SUPABASE_URL` | `http://127.0.0.1:54321` |
| `VITE_SUPABASE_ANON_KEY`, `SUPABASE_ANON_KEY` | the printed `anon key` JWT |
| `SUPABASE_SERVICE_ROLE_KEY` | the printed `service_role key` JWT |
| `SUPABASE_DB_URL` | `postgresql://postgres:postgres@127.0.0.1:54322/postgres` |

The values above assume the default ports. If you change ports in
`supabase/config.toml` (see the port note below), mirror them here — use the
URLs `supabase status` reports, not this table.

`SUPABASE_DB_URL` is **required** on a local stack — `migrate` only derives
the database host from `SUPABASE_URL` when it is absent, and the hosted-URL
check rejects `127.0.0.1` (see `reference/env-vars.md`). Set
`SUPABASE_DB_PASSWORD=postgres` too — the local stack's postgres password is
`postgres` by default, and any future direct-DB path that prefers the
password over the URL will find it.

If you wire `.env` from `supabase status -o env` output programmatically,
filter for `KEY=VALUE` lines before `eval`'ing — the output can carry a
human `Stopped services: [...]` line alongside the pairs. Preflight the
full local port set in one `lsof`:
`lsof -nP -iTCP:54321-54324 -iTCP:50050 -iTCP:8888 -iTCP:3001 -sTCP:LISTEN`.

Three local-only adjustments the installer can't make for you:

- **CSP.** `netlify.toml`'s `connect-src` allows `https://*.supabase.co`
  only, so browser auth against a local stack fails with a bare "Failed to
  fetch". Add the loopback origins
  `http://127.0.0.1:54321 http://localhost:54321 ws://127.0.0.1:54321
  ws://localhost:54321`. `netlify.toml` is not in `.spine-manifest.json`,
  so `npm run verify` won't flag the edit. Upgrades regenerate the file
  but `renderNetlifyToml` preserves both `[functions."custom_*"]`
  sections **and** extra `connect-src` origins it didn't ship — this CSP
  edit survives `npx spine-framework upgrade`. `netlify dev` does NOT
  hot-reload headers — restart `dev:netlify` after editing. The same holds
  for `.env`: `netlify dev` injects env vars when each function process
  spawns — edits are not re-injected into already-loaded functions, so
  restart `dev:netlify` after changing `.env` too.
- **Services.** The framework uses Postgres, GoTrue auth, PostgREST,
  Kong, and Storage — `storage` must stay **enabled** (the attachments
  upload path creates its buckets lazily on first use; disabling it breaks
  `/api/attachments` and `admin-data` attachment creates). `realtime`,
  `studio`, `inbucket`, `edge_runtime`, and `analytics` may be disabled in
  `supabase/config.toml` (nothing in `.framework/` calls them). Disabling
  them isn't just a resource saving: if `supabase start` stalls or fails
  on an unhealthy optional container, turn those services off and start
  again. If a **required** container fails its healthcheck — e.g.
  `supabase_storage` reporting unhealthy while its own logs read
  "Started Successfully" — don't reconfigure anything: `supabase stop &&
  supabase start` again. These flakes are a known Supabase CLI quirk
  (more common on 2.x; `supabase --version` vs the latest 3.x).
  **When retries don't converge** — a *different* container fails each
  attempt while its own logs read healthy — that signature means the
  CLI's time-boxed healthcheck is lying on a resource-starved Docker VM,
  not that the services are broken. The durable fallback:
  `supabase start --ignore-health-check`, then verify the stack is
  actually serving by probing Kong directly (`curl
  http://127.0.0.1:<api.port>/rest/v1/` should respond, not hang).
  One caveat: `inbucket` is the local SMTP capture — with it off,
  invite/registration emails go nowhere locally. Bootstrap still works
  (`email_confirm: true`), but to exercise email flows keep `inbucket` on
  or set `RESEND_API_KEY`.
- **Email confirmation** is already off: the generated `config.toml` ships
  `[auth.email] enable_confirmations = false`.
- **Ports — macOS ephemeral range.** Supabase's default ports
  (54321–54329, plus shadow/kong neighbors) sit inside macOS's ephemeral
  range (49152–65535, check `sysctl net.inet.ip.portrange.first`). Docker
  and macOS apps grab ephemeral ports constantly, so the first
  `supabase start` on a Mac can lose the race and report containers
  unhealthy or "ports not available" with no usable logs. The durable fix:
  move the published ports below 49152 in `supabase/config.toml`
  (`api.port`, `db.port`, `studio.port`, `inbucket.port`,
  `storage.port`, `auth.port`, `kong` ports) and mirror the new values in
  `.env` per the table above.
- **When `supabase start` fails**, capture logs before retrying — the CLI
  deletes failed containers and their logs on teardown, so a retry loop
  without `--debug` learns nothing. First move: `supabase stop && supabase
  start --debug` (or `docker logs` a surviving container before the CLI
  reaps it). Check `docker info | grep MemTotal` too — the CLI stack
  cold-starts many containers and a marginal Docker Desktop allocation
  (~6% VM overhead under the slider value) surfaces as flaky "unhealthy"
  containers; give Docker ≥6 GiB.

## Step 3 — install deps and verify

```bash
npm install
npm run verify     # scripts/verify-integrity.sh — checks the tree against .spine-manifest.json
```

Expect `npm audit` findings — the pinned dependency set (mostly the
`netlify-cli` devDependency tree) carries known advisories, and the count
jumps between the tarball-only install and the full post-init install. The
shipped `package-lock.json` template is the verified set: do **not** run
`npm audit fix`, which moves pinned versions the manifest was generated
against. Findings are tracked upstream, not per-project.

If `npm run verify` reports a missing `node_modules/.bin/*` (e.g.
`tsx not found`) after a partial or interrupted install, run `npm rebuild`
to recreate bin links before debugging further.

## Step 4 — migrate the database

```bash
npx spine-framework migrate
```

This applies every `.framework/migrations/*.sql` file (and anything in
`custom/migrations/`, unless `--framework-only`) in order, recording each in a
`_spine_migrations` table so reruns are idempotent (`--dry-run` shows pending
files without applying them). File numbering is non-contiguous — retired
migrations are removed from the package rather than renumbered, so gaps are
expected and only lexical order matters. The core migration seeds the `system_admin`
role, the `spine-core` and `admin` apps, the `spine-system` account, and the
core runtime types (`.framework/migrations/003_core_system_data.sql`,
`.framework/migrations/011_spine_system_account.sql`).

`ref-optional` preflight warnings — references to types seeded by app
packages that aren't installed — are expected on a bare install, not errors.

## Step 5 — run it

```bash
npm run dev:netlify
```

`dev:netlify` runs `npm run assemble` first (via `predev:netlify`) and then
`scripts/dev-netlify.sh`, which cleans stale processes and launches the pinned
`netlify dev`. On a bare install, assemble may print `Stubbed missing import
target: custom_make-inbound` — expected: the inbound-webhook registry
(`_shared/webhook-registry.ts`) lazily imports the Make.com adapter, which
lives in an app package, so the bundler emits a stub for the absent module.
The stub throws only if invoked, which can't happen without a registered
handler. Netlify serves the site on **http://localhost:8888** and starts
the Vite dev server on 3001 via `scripts/netlify-dev-wrapper.sh`.
**Wait for the "Local dev server ready" banner** — the first `dev:netlify`
run bundles ~80 functions and can take a couple of minutes before the banner
appears; this is normal, not a hang. The banner means the proxy is up, not
the SPA — the **first `GET /` compiles the frontend** and can take 90s+ on
slower machines; wait for a 200, not just the banner. Early requests during
function bundling can crash the dev server (noted in
`scripts/dev-netlify.sh`). A known-good liveness probe once it serves:
`curl -H "x-api-key: $SPINE_API_KEY" http://localhost:8888/api/admin-data?action=stats&entity=items`
— expect HTTP 200 with a count; there is no `/api/health` endpoint.

Ports are **fixed**: `netlify dev` must bind 8888 and Vite 3001 — both are
pinned by framework-owned config (`netlify.toml` `[dev]` port/targetPort,
regenerated on upgrade; `config/vite.config.ts`, manifest-sealed), and
there is no supported alternate-port
configuration. Moving only one side breaks the `/api` proxy and can
silently cross-connect two Spine projects on the same machine. There is no
supported coexistence — two Spine dev stacks cannot run simultaneously, so
the only option is stopping one (its Supabase data volumes are preserved by
`supabase stop`). Check the ports are free first (`lsof -i :8888 -i :3001`):
`dev-netlify.sh` cleans up stale processes it owns but will not kill an
unrelated server holding the port — a second Spine project's dev stack is
the usual culprit; stop that one yourself.

Ignore `Failed to fetch AI Gateway token … Unauthorized` in `netlify dev`
output — that is the Netlify CLI's own AI feature probing your Netlify
account, unrelated to Spine.

Two URL spaces matter:

- `/api/*` → `/.netlify/functions/:splat`. In dev this is the Vite proxy to
  `localhost:8888` (`config/vite.config.ts`); in production it is the
  `_redirects` rule in `.framework/public/_redirects`.
- Everything else → the React SPA.

`npm run dev:vite` starts *only* Vite on 3001 — fine for frontend work, but
`/api/*` calls still proxy to 8888, so functions need `netlify dev` running.
(`npm run dev` is an alias for `dev:netlify`.)

## First admin — browser-free bootstrap (recommended for automation)

```bash
npx spine-framework bootstrap --email you@example.com --password '<pick-one>' --write-env
```

This is the scriptable path (`S-002`): it creates the first `system_admin`
person bound to the `spine-system` account — the same row shape the
`handle_new_auth_user` trigger writes on registration — creates a confirmed
auth user through `auth.admin.createUser(email_confirm: true)`, and mints a
`sk_` API key, all without a browser. The raw key is printed **once**; only
its PBKDF2 hash is stored. `--write-env` instead upserts it into `.env` as
`SPINE_API_KEY` without printing it — the recommended path for agents, who
would otherwise have to scrape a one-time secret out of scrollback. `--scope <scope>` (repeatable) narrows the key —
the default `*:*` resolves to the `system_admin` role on the machine
principal. Omit `--email`/`--password` and the person record is created
DB-only (no UI login; the minted key still works for `x-api-key` callers).
The command is idempotent: when a `system_admin` already exists in
`spine-system` it skips person creation and just mints another key
(`.framework/cli/commands/bootstrap.ts`).

## First login — what actually happens

Alternatively, register in the browser. The real flow, as the code
implements it:

1. An unauthenticated visitor is redirected to `/login`
   (`.framework/src/App.tsx`). If `VITE_SETUP_MODE=true` is set, the `/` route
   instead shows a static `SetupPage` listing the same steps as this page
   (`.framework/src/pages/SetupPage.tsx`).
2. Go to `/register` and create an account. **The first user to register gets
   `system_admin`**: the `handle_new_auth_user` database trigger detects an
   empty `people` table and binds the new person to the `spine-system` account
   with the `system_admin` role
   (`.framework/migrations/052_registration_security.sql`). If the seeds are
   missing, registration raises instead of creating a rootless user.
3. Non-first, non-invited signups get **no account and no role** — placement
   happens when `complete-registration` runs the server-side RPC
   (`.framework/functions/invites.ts`). An authenticated user without an
   account is routed to `/register?resume=1` until placement finishes, never
   to a 404 (`.framework/src/App.tsx`).
4. After login, a `system_admin` lands on `/spine-framework/admin` — the
   schema-driven admin app from `.framework/src/apps/admin/index.tsx`. Other
   users land on the first app their role can see, or `NoAppPage` when nothing
   is routable.

## Giving your agent access

The verified path for letting an agent (or any machine caller) reach the
runtime API:

1. **Bootstrap an admin + key** — one step, no browser: `npx
   spine-framework bootstrap` (see "First admin" above) both creates the
   `system_admin` and mints a `sk_` key — `--write-env` lands it in `.env`
   as `SPINE_API_KEY` with no copy step. The browser alternative: register
   at `/register` (first user becomes `system_admin`), then create a scoped
   key under **Admin → Configs → API Keys**. Either way the raw key is shown
   **once** — copy it immediately (`.framework/functions/api-keys.ts`).
2. **Give the key to the agent** as the environment variable `SPINE_API_KEY`.
   Agents send `x-api-key: sk_…` on `/api/*` requests; the header resolves to
   a machine principal carrying the key's scopes and account binding
   (`.framework/functions/_shared/principal.ts`). Turnstile is not in this
   path — bot protection only guards the human auth pages.

**Caveat:** for the browser path, Supabase **email confirmation must be
off** in the project (Auth → Providers), or the first registrant cannot sign
in without access to a real inbox. `bootstrap` is unaffected — it creates
the auth user with `email_confirm: true` through the service role.

## Gaps

- **`npx spine-framework dev` is the Vite-only path** — `scripts/assemble.sh`,
  then Vite via `config/vite.config.ts`, equivalent to `npm run dev:vite`
  (`--netlify` for the full `netlify dev` stack on :8888, equivalent to
  `npm run dev:netlify`). `npm run dev` itself is an alias for
  `dev:netlify`.
- **`bootstrap` covers first-run provisioning only.** Subsequent admins are
  added through the invite flow in the admin app (or another `bootstrap`
  run, which skips person creation and only mints a new key).
- **Timers only tick under the Netlify scheduler.** `trigger-scheduler` is a
  scheduled function (`* * * * *` in `netlify.toml`); pipelines triggered by
  timers do not run without it, and trigger dispatch additionally needs
  `INTERNAL_INVOKE_SECRET` (see Step 2).
