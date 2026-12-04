---
title: Quickstart
status: stable
layer: overview
audience: [developer]
description: "Install Spine, configure environment variables, run migrations, and create your first app locally."
tags: [documentation, quickstart, guide]
related_primitives: []
related_functions: []
related_guides: [create-an-app]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Quickstart

Get a Spine project running locally in a few minutes.

> The canonical, continuously verified install procedure lives in
> `.framework/src/instructions/guide/01-install-and-first-run.md`. This page is
> the short version.

## Prerequisites

- Node.js 22+ and npm 10+
- A Supabase project (URL, anon/publishable key, service-role/secret key,
  database password)
- Netlify CLI — pinned as a devDependency, so `npm install` provides it
  (do not install it globally; `npm run dev:netlify` uses the pinned binary)

## 1. Scaffold the project

```bash
npm create spine-framework@latest my-app
cd my-app
```

That runs `spine-framework init` for you. The manual equivalent:

```bash
mkdir my-app && cd my-app
npm install spine-framework
npx spine-framework init
```

`init` copies the framework file set (`.framework/`, `config/`, `scripts/`,
`bin/`), writes `package.json` / `package-lock.json` / `netlify.toml` /
`spine.config.json` / `.env.example`, creates an empty `custom/` workspace,
and freezes a `.spine-manifest.json` integrity manifest. It does **not** run
`npm install`, write `.env`, or touch your database.

## 2. Configure environment variables

```bash
cp .env.example .env
```

Required for a working install:

```env
VITE_SUPABASE_URL=https://your-project.supabase.co
VITE_SUPABASE_ANON_KEY=your-anon-or-publishable-key

SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your-anon-or-publishable-key
SUPABASE_SERVICE_ROLE_KEY=your-service-role-or-secret-key
SUPABASE_DB_PASSWORD=your-db-password

APP_BASE_URL=http://localhost:8888
```

The Supabase URL and keys are under **Project Settings → API Keys**
("Publishable key" = anon, "Secret key" = service-role);
`SUPABASE_DB_PASSWORD` is under **Project Settings → Database**.

## 3. Install dependencies and migrate

```bash
npm install
npm run verify                  # integrity-checks the tree against .spine-manifest.json
npx spine-framework migrate     # creates tables, RLS, seeds system data (idempotent)
```

## 4. Start the dev server

```bash
npm run dev:netlify             # http://localhost:8888 — functions + UI
```

`dev:netlify` runs `npm run assemble` first (via `predev:netlify`), cleans
stale processes, then launches the pinned `netlify dev`. Wait for the
"Local dev server ready" banner — first run bundles ~80 functions.

`npm run dev` starts only the Vite dev server on port 3001 — fine for
frontend work, but `/api/*` calls still proxy to 8888, so functions need
`dev:netlify` running. Ports are fixed: `netlify dev` binds 8888 and Vite
3001; check they are free first (`lsof -i :8888 -i :3001`).

## 5. First login

Browser path: open `http://localhost:8888`, go to `/register`, and create an
account — **the first registrant becomes `system_admin`** and lands on
`/spine-framework/admin`. Requires **Supabase email confirmation OFF**
(Auth → Providers) or a real inbox.

Headless path (scriptable):

```bash
npx spine-framework bootstrap --email you@example.com --password '<pick-one>'
```

Creates the first `system_admin`, a confirmed auth user, and a `sk_` API
key — printed once.

## 6. Create your first custom app

```bash
npx spine-framework create-app my-app --name "My App" --role member
```

This scaffolds `custom/apps/my-app/` (index, manifest, starter pages) and
registers it. Apply any app seeds and reassemble:

```bash
npm run spine-framework -- seed-app my-app   # if the app declares seeds
npm run dev:netlify
```

`install-app` is for **npm-published** app packages — a local app under
`custom/apps/` is already installed.

## Next steps

- `.framework/src/instructions/guide/01-install-and-first-run.md` — the
  complete verified procedure (bootstrap, agent access, ports, pitfalls).
- `.framework/src/instructions/guide/04-first-app.md` — build your first app.
- [design-schema/examples/simple-item.md](./design-schema/examples/simple-item.md)
  for a copy-pasteable schema example.
