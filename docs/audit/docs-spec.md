---
title: "Docs spec — Spine instruction book"
kind: reference
verified_against: 2635b32
verified_on: 2026-11-15
source_files:
  - scripts/docs-lint.mts
  - scripts/lib/docs-common.mts
  - scripts/docs-release-check.mts
  - scripts/docs-retention-check.mts
---

# Docs spec — Spine instruction book

Repo-only authoring spec for `.framework/src/instructions/**` (the book shipped
in the npm tarball). Companion files:

- `docs/audit/facts/` — machine-generated fact sheets (`scripts/docs-facts.mts`)
- `docs/audit/docs-verification.md` — claim ledger (see below)
- `docs/archive/0.6.1/packaging-triage.md` — ship/exclude decisions (point-in-time)
- `scripts/docs-lint.mts` — repo-wide enforced checks (`npm run docs:lint`, in `gate`)
- `scripts/docs-release-check.mts` — release gate: `--affected` mapping, D3 anchor check, `docs-manifest.json` writer
- `scripts/docs-retention-check.mts` — 5-whys corpus regression check
- `docs-debt.json` — retired 2026-11-15: the shrink-only baseline that
  grandfathered pre-v2 violations reached zero and was deleted

## Frontmatter schema

Every `.md` file in `instructions/` starts with YAML frontmatter:

```yaml
---
title: Human-readable page title        # required
audience: developers, agents            # required, comma list ok
kind: entity                            # required, see taxonomy
verified_against: 2635b32
verified_on: 2026-11-15
source_files:                           # required — list of repo paths the doc was written from
  - .framework/functions/types.ts
  - .framework/src/apps/admin/index.tsx
asserted_by:                            # alternative to source_files — a recorded human source
  - "Jane Doe <jane@co> 2026-11-14: deploy targets confirmed"
---
```

Living docs need `source_files` or `asserted_by` non-empty (the provenance
rule). `SKILL.md` frontmatter instead requires `name`, `description`, and
`depends_on` (`files:`/`commands:`) — the skill-level equivalent of
`source_files`, letting `docs:release-check --affected` map changed code to
the skills that cite it.

## Kind taxonomy

| kind | Purpose |
|---|---|
| `guide` | End-to-end walkthrough; narrated, sequential. |
| `concept` | Mental model; no required procedure. |
| `task` | Single-goal procedure: prerequisites → steps → verification. |
| `reference` | Exhaustive lookup (env vars, CLI, endpoints, enums). |
| `entity` | One Spine entity; must use the 7-section template. |
| `ui` | One admin-UI surface; must use the 7-section template. |
| `index` | Section index / README. |
| `narrative` | Long-form essay (the `docs/articles/` why layer). |
| `qa` | One question → answer unit (app `instructions/qa/` corpus). |
| `plan` | Point-in-time plan; must declare `describes`. |
| `report` | Audit/verdict/coverage report. |

`entity` and `ui` files must contain these `##` headings, verbatim:

`## What this is for` · `## Fields and settings` · `## Minimal configuration` ·
`## Full configuration` · `## Example` · `## Core files` · `## Agent notes`

## Claim ledger

Writers do not assert from memory. Every non-trivial claim in a book page must
be recorded in `docs/audit/docs-verification.md` before the page is marked
verified:

```md
| Page | Claim | Evidence |
|---|---|---|
| instructions/types.md | `record_permissions` is the base grant | .framework/functions/_shared/permissions.ts:225-233 |
```

- Evidence is `path:line` or `path:line-line` in the working tree, or a fact
  sheet row (`docs/audit/facts/<sheet>.md`) plus the underlying `file:line`.
- A page's `verified_against` is the commit at which its ledger rows were
  checked; `verified_on` is the date.
- Unverifiable claims are removed or reworded, not shipped with caveats.

## Shipped-path rule

Every repo path cited in backticks must exist — and because the book ships, the
check is twofold:

1. The path exists in the working tree (`docs-lint` check 5).
2. The path exists in `npm pack` output. Anything excluded via `package.json`
   `files` `!`-entries (`.framework/mcp/`, excluded scratch docs) may only be
   cited from `instructions/internal/` — which itself ships, so prefer linking
   to shipped sources wherever possible.

## Link and reference rules (enforced by docs-lint)

docs-lint v2 is repo-wide: every `.md` is classified by the location
allowlist (plan §4.1) and checked by the rules of its class.

- Relative markdown links must resolve; for the shipped book they must stay
  inside `instructions/`.
- Backticked repo paths must exist — file-relative or repo-rooted.
- `cil_*`, `npm run mcp`, `cil-legacy` references are forbidden in living
  classes (point-in-time docs legitimately discuss retired tooling). A line
  containing `lint-allow` waives the denylist for that line only — for
  intentional retirement-era references where the literal name is itself the
  fact (e.g. a legacy alias still mapped in the runner).
- `kind: entity` pages carry `## Why it exists` — the 5-whys home.
- `depends_on` commands on skills must resolve (`npm run` targets and
  `spine-framework` CLI commands, including nested registrations).
- There is no debt baseline: every violation fails `docs:lint`. The
  grandfathering `docs-debt.json` mechanism still exists (`--write-debt`)
  but is reserved for a future deliberate ratchet, never for passing a
  commit.
- Placeholder files carry valid frontmatter and a `> TODO` body.
