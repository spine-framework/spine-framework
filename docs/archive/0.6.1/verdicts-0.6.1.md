---
title: "Docs verdicts — 0.6.1 baseline"
kind: report
class: point-in-time
describes: { npm_version: "0.6.1", commit: "304a84c" }
generated: "2026-11-14"
---

# Per-file verdict table — docs/skills realignment baseline

Phase 0 deliverable of `docs/archive/0.7.0/docs-skills-realignment.md`. Draft for
owner review before Phase 1. Verdicts: **keep** (living, stays), **verify**
(living, needs content check in its phase), **merge→archive** (mine content
into the book, then archive the file), **archive** (point-in-time, move to
`docs/archive/0.6.1/`), **rewrite**, **delete** (only after preservation is
demonstrated).

## UNVERIFIED items — resolved

| # | Question | Answer |
|---|---|---|
| 1 | Is `.framework/docs/` shipped? | **Yes.** `package.json` `files` ships `.framework/` wholesale minus 10 named `.framework/docs/*` exclusions; the other 14 files ship. |
| 2 | Is `docs/spine-framework-documentation/` shipped? | **No.** Not under any `files` entry — repo-only. |
| 3 | What does the admin UI **Instructions** button read? | `.framework/src/instructions/**` only, via `import.meta.glob` in `.framework/src/components/admin/PageInstructions.tsx`, keyed by a fixed pageKey→doc map (13 keys). It never touches `docs/spine-framework-documentation/` — archiving D cannot break it. |
| 4 | AO `src/instructions/` vs `agent/instructions/` | **Derived, already verified.** `src/instructions/` is the live source; `agent/instructions/` is a packaging-time staged copy. `validate-app` sha1-compares the trees and warns on drift (same for `agent/skills/` ↔ `custom/.devin/skills/`). |
| 5 | Is `demo` published? | **No** — `spine-framework-demo` returns npm 404. It ships via `export-standalone` → `answer-once-demo` repo → Netlify. Anchored to framework version + its deploy, per plan §4.4. |
| 6 | Published versions vs `package.json` | `spine-framework` **0.6.1** (matches), `@spine-framework/answer-once` **0.3.0**. |
| 7 | How rcs are cut | npm dist-tags `latest`/`rc`/`next`; `npm publish --tag rc` for prereleases; version bumps are their own commit; app `manifest.json` version must equal `package.json` (per release skill). |

## Audience × shipping audit (round 2, `npm pack --dry-run` on 0.6.1)

Owner rule: *audience determines location* — consumer-facing docs MUST ship;
internal docs MUST NOT ship. Enforcement surface is the `files` array.

**Ships today** (framework tarball, ~163 `.md`): all 17
`.framework/decisions/` ✓ (consumer agents read `applies_to` records — correct
to ship), `.framework/src/instructions/` (115) ✓, `.framework/templates/agent/`
(15) ✓, `.framework/README.md` ✓, root `README.md` + `LICENSE.md` ✓ —
plus **`.framework/docs/` (14 files)**, the mismatch.

**`.framework/docs/` shipped files — verdicts**

| File | Audience verdict | Disposition |
|---|---|---|
| `apis/{index,admin-configs,admin-data,internal,runtime}.md`, `API.md` | consumer-ish API docs | P3: fold unique content into book `reference/api/` → remove |
| `authorization-model.md`, `permission-examples.md` | consumer | P3: fold into book concepts → remove |
| `guides/{getting-started,cli-guide,import-guide,testing-guide}.md` | consumer | P3: coverage vs book `guide/`+`tasks/` → fold unique → remove |
| `runtime-types.md` (187 kB, 651 CIL hits) | internal junk | P5: archive repo-side |
| 10 files already excluded in `files` | internal reports | P5: archive repo-side |

After P5: `.framework/docs/` ceases to exist as a location; package shrinks.

**Other mismatches**

| File | Issue | Disposition |
|---|---|---|
| root `README.md` | ships = it *is* the npm landing page | P1: must serve consumer-developer first; monorepo notes point inward |
| `docs/articles/` (39) | repo-only; narratives about framework primitives | deliberate: keep repo-side — durable 5-whys move into book entity pages; articles are the maintainer's long-form layer |
| `docs/answer-once/*-qa-corpus.md` | AO eval corpora, repo-only | internal — correct as-is |
| `.devin/skills/{spine-architect,spine_schema_validate}` | stale duplicates of shipped `spine-architect`/`spine-schema` | P6: shipped template is source; repo copies removed or made derived |

**Skills audience audit**: `.framework/templates/agent/skills/` (14) ships to
every consumer ✓. `.devin/skills/` is monorepo-only ✓ (`release` is inherently
monorepo). `agent/skills/` → `custom/.devin/skills/` installs with the app ✓.
**Resolved**: `docs-sync` ships as a template skill (consumers have the same
docs contract as the shipped AGENTS block states).

## Accuracy baseline (round 3): anchors vs current code

Rule (owner 2026-11-14): a doc is verified against current code (or a recorded
human source), or it is archived — no third state. Check run: for every book
page, is `verified_against` an ancestor of HEAD, and did any cited
`source_files` change after it?

| Signal | Count |
|---|---|
| Book pages total | 115 |
| `verified_against` ancestor of HEAD | 114 |
| **Anchor exists but ≥1 cited source changed after it** | **114** |
| No `verified_against` at all | 1 — `concepts/decision-records.md` |

Interpretation: every anchored page is *structurally* compliant but
*evidentially stale* — nothing today re-verifies a page when cited code
moves. Touched ≠ wrong (hot files like `admin-data.ts` churn under every
refactor), so file-touch is a triage signal, not a verdict. Consequences:

- "Keep" on book pages means: **anchor provisional** — each page's claims get
  re-verified by `docs-sync` at the release gate; the 114-page backlog is the
  initial `docs-debt.json` content and may only shrink via claim re-checks.
- `concepts/decision-records.md` unanchored → v2 lint violation (added to
  P2 lint test cases).
- D-tree and `.framework/docs/` files are not "keep" candidates on their own
  claims — they enter the book only through the P3 coverage matrix, which
  verifies each ported claim against code/`docs/audit/facts/` first.
  Unverifiable and unowned → archive.
- `--affected` needs the line-range tuning P8 already anticipates, or the
  signal stays 100% noise.

## Baseline check results (2026-11-14)

| Check | Result |
|---|---|
| `npm run docs:lint` | **1 violation** — `reference/functions/kb.md` (pre-existing; flagged in plan §3 for P1) |
| `npm run gate` | integrity ✅ 745 files · boundary ✅ · unit ✅ 879/879 · `verify:decisions --strict` ❌ on `0017` `proposed` (awaiting owner acceptance or release-scoped exception) |
| 5-whys corpus | **83 entries**: 44 `## Problem it solves` chains (exactly the plan's count), 38 article lede+chain, 1 agent-doc; 36 carry `(confirmed …)` stamps → `docs/audit/baseline/5whys-0.6.1.json` |
| Inventory | 545 `.md` files: 356 living, 30 point-in-time, 154 unknown, 5 legal → `docs/audit/inventory-0.6.1.md` |

## Verdicts by location

### Living — keep

| Location | Files | Verdict | Notes |
|---|---|---|---|
| `.framework/src/instructions/**` | 115 | keep | Canonical tree; P3 adds `## Why it exists` to entity pages |
| `.framework/templates/agent/**` | 15 | keep | Shipped AGENTS block + 14 `spine-*` skills; `depends_on` in P6 |
| `docs/articles/**` | 39 | keep | Narrative layer; P3 adds `kind: narrative` frontmatter |
| `docs/audit/**` spec/ledger/facts/clean-room | 9 (+2 artifacts) | keep | This plan's own artifacts land here |
| `.devin/skills/**` | 4 | keep | `decision-capture`, `release`, `spine-architect`, `spine_schema_validate`; `depends_on` in P6 |
| `AGENTS.md`, `README.md` ×13 (root, custom, .framework, npm, apps, integrations) | 14 | keep/verify | READMEs verified against `reference/cli.md` in P1 |
| `**/decisions/**` | 21 | keep | Existing validator covers them |
| `custom/apps/answer-once/src/instructions/` + `agent/` | ~100 | keep | Staging relationship already enforced by `validate-app`; verify content in P7 |
| `custom/.devin/skills/**` (ao_*, d_*) | 6 | keep | Derived copies — `install-app` stages from `agent/skills/`; P6 makes derivation explicit |
| `custom/apps/<slug>/docs/` (AO `install.md`, `standalone-readme`; demo `install.md`) | 3 | verify | P7 installer check |
| `custom/npm/*/README.md`, `integrations/spine-make/README.md` | 3 | verify | Package READMEs |
| `docs/answer-once/*-qa-corpus.md` | 2 | verify | P7 reconcile with app's Q&A set |
| `docs/agents/**` | ~8 | keep | Living agent notes |
| `**/LICENSE.md` | 5 | keep | Legal, not docs — lint-exempt |

### Point-in-time — archive in place or move to `docs/archive/0.6.1/`

| Location | Files | Verdict | Phase |
|---|---|---|---|
| `docs/cil/*` | 5 | archive | P5 — retired system |
| `docs/plans/` CIL-era (core-kb, core-spine-framework-mcp, doc-engine-mvp, kb-ingestion-observability-mcp, spine-workbench-mcp-and-skills, update-cortex, workbench-mvp-and-core-alignment) | 7 | archive | P5 |
| `docs/plans/integration-broker-plan.md` | 1 | archive (owner approved 2026-11-14 — superseded by shipped integrations/deliveries) | P5 |
| `docs/plans/security-audit.md` + root `security-audit.md` | 2 | archive after open-finding triage | P5 — convert open findings to tracked items first |
| `docs/archive/0.7.0/docs-skills-realignment.md` | 1 | keep until P9, then archive | P9 |
| root `PLAN.md` | 1 | archive | P5 |
| `docs/audit/admin-audit.md`, `docs/audit/packaging-triage.md` | 2 | mark point-in-time in place (they live in the tooling dir) | P5 |
| `docs/archive/**` (existing) | 20 | keep | already archived |
| `.framework/docs/` progress/audit reports | ~14 | archive | P5 — **ships today**: needs release + manifest regen |

### Merge → archive (`docs/spine-framework-documentation/`, 113 files)

Per §4.2: mine into the book, then archive the whole tree in P3's final step.
Per-page split (port vs archive) is the P3 coverage matrix's job — the
per-file verdict there is uniform.

| Subtree | Files | Verdict |
|---|---|---|
| `reference/primitives/**` | 44 + 3 index | **merge** 5-whys + unique RLS/surface facts into book entity pages → archive. Guaranteed by `docs:retention-check` |
| `reference/functions/`, `reference/cli/`, `reference/api/` | 24 | merge unique verified facts → archive; book already has `reference/cli.md` + `api/admin-data.md` |
| `concepts/`, `developer-guide/`, `task-guides/`, `operations/`, `design-schema/`, root pages | 42 | coverage matrix → port unique → archive |

### Sunset (Phase 4)

| Location | Files | Verdict |
|---|---|---|
| `custom/apps/{workbench,portal,cortex}/docs/discovery.md` | 3 | salvage still-true constraints → decision records / `## Agent notes`; then archive | 
| `custom/apps/{workbench,portal,cortex}/` README + LICENSE + `.devin/` | 7 | removed with the app dirs in P4 |
| `custom/archive-devin/` | 7 | removed in P4 (retired workbench skills) |

### Rewrite (Phase 1)

| File | Verdict |
|---|---|
| `.devin/instructions.md` | rewrite as thin pointer to `AGENTS.md`; drop CIL/`npm run mcp`/`cil-legacy`/`cil-*` |
| `.devin/skills/release/SKILL.md` | Gate 0 → `docs-sync` + `docs:lint` + `verify:decisions`; fix `gate` description |
| `.devin/skills/spine-architect/SKILL.md` | repoint doc links to `.framework/src/instructions/` (template is source) |
| `README.md` | drop hard-coded "13 procedures"; verify CLI table |
| `docs/README.md` | state canonical tree truthfully for the interim |
| `STRUCTURE.md` | pointer to `guide/02-project-map.md` now; delete in P5 |

### Delete

| File | Verdict |
|---|---|
| `STRUCTURE.md` | delete in P5 (content still true already lives in `guide/02-project-map.md`) |

## Allowlist amendments adopted during P0

Plan §4.1 was missing rows for real locations; added to the plan:

- `custom/.devin/skills/**` — living, installed (derived via `install-app`).
- `custom/apps/<slug>/docs/**` — living, shipped with the app.
- `custom/npm/*/README.md`, `custom/apps/<slug>/README.md`,
  `integrations/**/README.md` — living.
- `**/LICENSE.md` — legal, lint-exempt.

## Owner sign-off

Approved 2026-11-14 after three audit rounds (inventory/classification,
audience × shipping, anchor accuracy): verdicts adopted, `0017` accepted
(`since: 0.6.1`), broker plan → archive. Phase 1 cleared to proceed.
