---
describes:
  commit: e271544
  version: "0.6.1"
  note: "Phase 0 packaging triage for the docs realignment; point-in-time"
kind: audit
---

# Packaging triage — `.framework/docs/` + `.framework/mcp/`

Phase 0 packaging triage. Goal: the npm tarball ships the instruction book and
real consumer docs; it must NOT ship the Spine MCP server or internal scratch
docs. Nothing was deleted — excluded files stay in the repo and are dropped from
the tarball via `!` entries in `package.json` `files`.

## `.framework/mcp/`

- **Decision: EXCLUDE** (`"!.framework/mcp/"` in `files`).
- Reason: Spine MCP server is internal tooling, not part of the shipped product.
  `mcp`/`mcp:spine-framework` scripts removed from `package.json`; `.framework/mcp`
  removed from `framework_dirs` in `.framework/templates/project.json` (so `init`
  no longer copies it into installed projects).

### Other `.framework/mcp` references (not fixed — see notes)

| Location | Kind | Action |
|---|---|---|
| `scripts/cil-repair-markers.mjs:3,27` | comments only | None — repo-only script, comments still describe the mirror source. |
| `custom/apps/demo/standalone.config.json:16` | export config lists `.framework/mcp` | Left as-is — standalone export path is repo-side tooling, not the npm tarball. Flag for owner: decide if standalone exports should keep shipping mcp. |
| `custom/apps/answer-once/standalone.config.json:16` | same | same |
| `.spine-manifest.json` (~25 checksum entries) | generated manifest | Left as-is — regenerate via `npm run manifest` if/when the mcp exclusion is meant to be reflected in the frozen manifest. Repo-side integrity artifact, not shipped. |

No hits in `scripts/verify-integrity.sh`, `scripts/assemble*.sh`,
`scripts/build-manifest.sh`, `scripts/verify-manifest.mts`,
`scripts/checksum-manifest.mts`, `.framework/cli/**`, `bin/`, or `netlify.toml`.

## `.framework/templates/project.json`

- `.framework/mcp` removed from `framework_dirs`.
- `package_scripts` already had no `mcp`/`mcp:spine-framework` entries — nothing to remove.

## `templates/project/` (package.json `files` entry)

- Removed the `"templates/project/"` entry per plan. NOTE: the directory does
  not exist in the repo but IS staged at pack time by
  `custom/npm/scripts/prepack-framework.mjs` (`prepack`/`postpack` scripts), which
  copies `package-lock.json` and a stripped `.gitignore` into
  `templates/project/` for `init` to consume (`.framework/cli/commands/init.ts:102,114`).
  `init` degrades gracefully (prints "package-lock template not shipped — npm
  install will resolve deps" and skips `.gitignore`), but removing the entry
  means the verified lock tree and gitignore template no longer ship. **Flag for
  plan owner:** either keep the entry, or move staging under `.framework/` if the
  lock template should still ship.

## `.framework/docs/` triage

| File | Decision | Reason |
|---|---|---|
| `apis/index.md`, `apis/admin-configs.md`, `apis/admin-data.md`, `apis/internal.md`, `apis/runtime.md` | KEEP | API reference docs intended for consumers. |
| `guides/getting-started.md`, `guides/cli-guide.md`, `guides/import-guide.md`, `guides/testing-guide.md` | KEEP | Consumer-facing how-to guides. |
| `API.md` | KEEP | Public API surface contract for custom code. |
| `authorization-model.md` | KEEP | Real doc — first/second surface authz model. |
| `permission-examples.md` | KEEP | Real doc — permission examples companion. |
| `runtime-types.md` | KEEP | Real doc — runtime type catalog w/ design_schema contracts (CIL-tracked, stable). |
| `audit-results.md` | EXCLUDE | Internal 2026-04 two-pass audit; references dead `v2-core/` layout. |
| `api-docs-progress.md` | EXCLUDE | Internal inline-docs progress tracker. |
| `api-testing-results.md` | EXCLUDE | Internal manual test-run log (April 2026). |
| `api-governance.md` | EXCLUDE | Internal governance checklist, not consumer docs. |
| `gap-remediation-backlog.md` | EXCLUDE | Internal remediation backlog; stale (`v2-core` era). |
| `ui-api-coverage.md` | EXCLUDE | Internal UI-to-API coverage matrix (stale). |
| `ui-adoption-verification.md` | EXCLUDE | Internal adoption verification report (stale). |
| `v2-compatibility-audit.md` | EXCLUDE | Internal schema-compat audit (stale). |
| `assembly-launch-guide.md` | EXCLUDE | Internal assembly process guide; references dead `v2-core/`/`v2-custom/` dirs. |
| `db-api-inventory.md` | EXCLUDE | Internal DB-first API inventory (stale). |
| `admin-routes.md` | EXCLUDE | Stale route inventory per prior audit; superseded by generated `docs/audit/facts/admin-routes.md`. |

All EXCLUDE decisions implemented as `!.framework/docs/<file>` entries in
`package.json` `files` — files remain in the repo for reference.
