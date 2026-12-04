---
title: Deployment
operation: deployment
status: stable
layer: reference
description: "Step-by-step build, assemble, verify, and deploy workflow for shipping Spine to Netlify."
audience: [developer, operator]
tags: [deployment, build, operations, install-app, migrations]
related_primitives: [apps, _spine-migrations]
related_functions: [system-cron, ai-interactions]
related_guides: [migrations, environment-variables, security-audit-checklist, install-app]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Deployment

Spine is deployed as a single frontend bundle plus Netlify functions. Custom apps are dynamically imported at runtime and do not become separate bundles.

## Deployment checklist

- [ ] Migrations for the release have been run against the target database.
- [ ] `.env` variables are set in the Netlify dashboard or secrets manager.
- [ ] Service role keys are not exposed in the client bundle unless intentionally required.
- [ ] `npm run assemble && npm run verify` passes locally and in CI.
- [ ] Build succeeds with `npm run build`.
- [ ] Smoke tests pass against the deployed preview.

## Build pipeline

| Step | Command | Output |
|---|---|---|
| Assemble core + custom code | `npm run assemble` | `.assembled/`, `.netlify/functions/` |
| Verify integrity | `npm run verify` | validation report |
| Build production bundle | `npm run build` | `dist/` |

`npm run build` internally runs `assemble`, `verify`, and `vite build`.

## Deployment steps

1. **Prepare the database**
   ```bash
   npm run spine-framework migrate
   ```

2. **Assemble the project**
   ```bash
   npm run assemble
   npm run verify
   ```

3. **Build the production bundle**
   ```bash
   npm run build
   ```

4. **Deploy to Netlify**
   - Push to the connected Git branch, or
   - Run `netlify deploy --prod --dir=dist --functions=.netlify/functions` if deploying manually.

## Netlify function serving

- After assembly, functions are served from `.netlify/functions/`.
- Routes under `/api/*` proxy to the corresponding Netlify functions.
- A few functions (`system-cron.ts`, `ai-interactions.ts`) are called directly at `/.netlify/functions/*`.

## Environment variables in Netlify

| Scope | How to set |
|---|---|
| Build-time | Netlify site settings → Environment variables |
| Runtime functions | Same; functions read `process.env` |
| Browser | Only `VITE_*` variables are inlined by Vite |

## Rollback

1. Revert the code in Git and redeploy the previous build.
2. If a migration was destructive, restore from a backup; there is no automatic down-migration runner.

## Gotchas

- Custom apps are loaded dynamically by the framework. Adding or removing an app only requires running `install-app` and deploying; it does not change the build output size.
- `netlify dev` can serve stale files if `dist/` is not cleaned. Run the full `npm run assemble` pipeline first.
- If `route_prefix` changes, update all internal links to use `useAppPath()` instead of hardcoded paths.
