---
id: spine-framework:0040-framework-attribution-markers
title: Always-on framework attribution markers, no version, no opt-out
status: accepted
kind: decision
owner: package
since: 0.10.4
until: null
supersedes: null
superseded_by: null
links: []
applies_to:
  - .framework/index.html
  - netlify.toml
  - .framework/public
  - .framework/functions/_shared/middleware.ts
enforced_by:
  - .framework/tests/unit/framework-markers.test.ts
evidence:
  - { kind: report, ref: "owner direction — discoverability spec session 2026-11-29: markers ship automatically with install and upgrade; always-on attribution with no opt-out is the price of getting the framework for free", label: source }
provenance: captured
---

## Context

Spine Framework wants install-base discoverability (Wappalyzer/BuiltWith
fingerprinting, support diagnostics) and brand attribution. Every marker
must ship automatically in new installs and framework upgrades — which
the ownership model already provides: `.framework/index.html` is
manifest-hashed and assembled verbatim into `dist`; the package
`netlify.toml` `[[headers]]` block is re-rendered on every
`init`/`upgrade` with only app `custom_*` sections preserved; static
files in `.framework/public/` are copied into `dist`.

## Decision

Ship the following attribution markers, always-on, in every install:

- `<meta name="generator" content="Spine Framework">` in
  `.framework/index.html` `<head>`.
- `<!-- Built with Spine Framework | https://spine-framework.com -->`
  in `.framework/index.html`.
- `<html data-framework="spine-framework">` attribute in
  `.framework/index.html`.
- `X-Powered-By: Spine Framework` in the package `netlify.toml`
  `[[headers]] for = "/*"` block. If verification shows the CDN does not
  apply it to function responses, add it in
  `_shared/middleware.ts` where response headers are merged, so `/api/*`
  responses carry it too.
- `/spine-framework.json` — a static machine-readable marker
  `{ "generator": "Spine Framework", "url": "https://spine-framework.com" }`
  in `.framework/public/`.
- `/humans.txt` in `.framework/public/` crediting Spine Framework.

Naming is standardized: display form `Spine Framework`, slug form
`spine-framework`, full URL `https://spine-framework.com` wherever the
value is machine-linkable.

**No version appears in any marker.** No customer opt-out exists:
markers live in sealed or upgrade-re-rendered files, so removing them
breaks `npm run verify` or is silently restored on upgrade. This is
intended — always-on attribution is the price of getting the framework
for free.

## Alternatives rejected

- **Version stamping in public markers** (WordPress-style
  `Spine Framework x.y.z`): aids targeted vulnerability scanning for
  zero benefit. Owner direction: no version anywhere.
- **Opt-out flag or customer-removable marker** (e.g. a
  `spine.config.json` toggle, or documenting removal): defeats the
  purpose — attribution that can be switched off isn't attribution —
  and adds machinery for a case the license already settles.
- **`spine.config.json` as the machine-readable marker**: it is
  customer-owned and `init` never overwrites it; framework identity
  belongs in framework-owned files.
- **Middleware-only `X-Powered-By`**: covers `/api/*` but not static
  pages; the `netlify.toml` header is the broader single point, with
  the middleware path held as fallback only if CDN headers don't reach
  function responses.

## Consequences

- Customers cannot strip attribution without breaking the integrity
  check or having it restored on upgrade — intended, and worth stating
  plainly in docs/licensing rather than leaving implicit.
- `X-Powered-By` deliberately re-introduces what hardened stacks
  (helmet et al.) strip; accepted trade for discoverability, mitigated
  by carrying no version.
- `.framework/tests/unit/framework-markers.test.ts` guards marker
  presence and the no-version rule; a removal is a deliberate change to
  this record, not a routine edit.
- Unverified: whether Netlify applies `[[headers]]` to function
  responses at the CDN layer — verify on staging with `curl -I` against
  an `/api/*` endpoint; if absent, add the header in
  `_shared/middleware.ts` as decided above.
