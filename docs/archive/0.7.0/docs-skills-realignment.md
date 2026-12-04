---
title: "Megaplan — documentation and skills realignment"
status: completed
kind: plan
class: point-in-time
describes:
  npm_version: "0.7.0"
  commit: "ad4e230"
  note: "archived on Phase 9 completion; original realignment anchor was 0.6.1 @ 0397663"
provenance:
  - { kind: human, ref: "Owner direction, 2026-11-13 session: docs validated against code or recorded human knowledge; agentic process keeps knowledge and skills in lock step with releases; Workbench/Portal/Cortex sunset; demo stays; 5-whys retained", label: asserted }
  - { kind: audit, ref: "2026-11-13 read-only survey of docs, skills, gates (grep/read; shell unavailable, so no git dates or line counts)", label: observed }
  - { kind: human, ref: "Owner direction, 2026-11-14: sophisticated simplicity (decision spine-framework:0017) — plan revised from six scripts / ~9-field frontmatter to the reduced core below; findings and phase scope unchanged", label: asserted }
superseded: "archived 2026-11-15 at 0.7.0 — all phases landed"
---

# Megaplan — documentation and skills realignment

## 0. How to read this plan

- **Additive before subtractive.** Nothing is deleted or archived until what it
  taught is demonstrably preserved somewhere checked by a script.
- **The contract is small; enforcement is one lint and one release check.**
  This plan applies decision `spine-framework:0017-sophisticated-simplicity`:
  a living doc states where its truth comes from and when it was checked;
  everything else is derived by scripts, not authored by hand.
- Every phase lists **Work**, **Done when**, and **Verify**. A phase is not
  done on assertion; it is done when the verify step passes.
- Anything marked **UNVERIFIED** is a fact I could not confirm and the plan
  makes Phase 0 confirm it before anything depends on it.
- This file is itself a point-in-time doc: it is anchored to a commit and
  version (frontmatter) and is archived when the plan completes.

## 1. Goal and end state

When this plan is complete, every markdown file and every skill in the repo is
one of exactly three things:

1. **Living** — validated against code (or a recorded human source), anchored
   to a commit, re-verified on every release that touches what it describes,
   and stamped with the npm version it shipped in.
2. **Point-in-time** — frozen, labeled with the commit/version it describes,
   and filed under `docs/archive/<version>/` (or a decision record).
3. **Gone** — only if its content is demonstrably preserved elsewhere
   (retention check passed) and git history/tag retains the original.

And the process is self-sustaining: a release cannot be cut with stale
living docs or skills.

### Definition of done (measurable)

| # | Check | Mechanism |
|---|---|---|
| D1 | No `.md` outside the allowlisted locations | `docs:lint` allowlist rule |
| D2 | Every living doc has non-empty `source_files` or a recorded human source | `docs:lint` provenance rule |
| D3 | Every living doc's `verified_against` is an ancestor of the release commit, and no cited source file changed after it without re-verification | `docs:release-check` |
| D4 | Every shipped doc and skill is stamped with the release npm version/rc in a generated manifest | `docs:release-check` writes `docs-manifest.json` at pack time |
| D5 | Zero references to retired tools, missing paths, missing `npm run` targets, or removed CLI commands in docs or skills | `docs:lint` (covers `SKILL.md` via `depends_on`) |
| D6 | Every 5-whys chain in the baseline corpus exists in its destination, byte-identical or with a recorded edit | `docs:retention-check` |
| D7 | Workbench, Portal, Cortex fully removed from code, config, tests, docs, skills; `gate` and `db:fixtures` green | `npm run gate`, `db:fixtures` |
| D8 | Docs lint runs inside `npm run gate` | `package.json` |
| D9 | A cold agent passes the acceptance matrix (T1–T9, M1–M4) from the shipped book alone | `docs/audit/clean-room-walkthrough.md` |
| D10 | One full rc cycle executed end to end under the new process | Phase 8 |

## 2. Policy (what becomes MUST)

These are the standing rules this plan installs. They are recorded as a
decision record (Phase 2) and enforced by lint/gate, not by convention.

**P1. Anchoring.** Every living doc and skill carries a commit it was verified
against. At release, the release process (not the author) adds the npm
version/rc stamp. Authors never hand-write release versions.

**P2. Validation.** A claim is one of:
- **Code-derived (`observed`)** — validated against source, tests, fixtures or
  machine-generated facts (`docs/audit/facts/`). Listed in `source_files`.
- **Process / why (`asserted`)** — validated by a recorded human source:
  who, when, rationale. Sufficient on its own (owner decision).
- **Inferred** — allowed only if labeled, and never as the only support for a
  shipped claim.
A page with neither `source_files` nor `asserted_by` fails lint.

**P3. Classes.** Docs are *living* or *point-in-time*. Plans, audits, and
reports are point-in-time by definition: they must declare the commit/version
they describe, and are archived the release after they are completed or
superseded.

**P4. Capture.** A change is incomplete until the docs and skills that cover it
are re-verified in the same change (existing contract in
`internal/docs-contract.md` and the shipped `AGENTS.md` template, now enforced).

**P5. The why is a first-class asset.** 5-whys chains, decision records,
`## Agent notes`, and `docs/agents/debugging-notes.md` are never discarded by
cleanup. They are migrated, with provenance, or retained as-is.

## 3. Baseline findings this plan resolves

Short form of the 2026-11-13 survey; Phase 0 turns it into a per-file table.

| Area | Finding |
|---|---|
| Agent instructions | `.devin/instructions.md` describes CIL as "in progress", refers to `npm run mcp` (no such script), `docs/agents/cil-legacy.md` (absent), `cil-*` skills (absent) |
| Release skill | Gate 0 step 1 still requires `cil_*` re-sync; describes `gate` without `verify:decisions` |
| Gate | `docs:lint` is not in `npm run gate`; `AGENTS.md` verify list omits it; lint only scans the instruction book |
| Two "canonical" trees | `docs/README.md` names `docs/spine-framework-documentation/`; root README and docs-contract name `.framework/src/instructions/` |
| Why layer | 44 reference pages carry `## Problem it solves` + 5-whys (many human-confirmed 2026-11-13); about 40 narrative articles in `docs/articles/` |
| Unverified tree | `docs/spine-framework-documentation/` (about 113 files): `status: stable` but no `verified_on`/`source_files`; some CIL references |
| Stale root docs | `STRUCTURE.md` (function/migration counts, `apps/cortex`), `PLAN.md`, root `security-audit.md` |
| Shipped but historical | `.framework/docs/` (reports, progress, audits; `runtime-types.md` has 651 CIL matches) |
| Retired system docs | `docs/cil/*`, CIL-era `docs/plans/*`, `custom/archive-devin/` |
| Skills | 14 template skills (README says 13); `spine-architect` exists in two places (repo copy points at the old docs tree); `spine_schema_validate` vs template `spine-schema`; `ao_*` skills exist in `custom/.devin/` and `custom/apps/answer-once/agent/skills/` |
| Answer Once | `src/instructions/` and `agent/instructions/` appear duplicated (**UNVERIFIED** whether generated); CIL Q&A page needs a read |
| Sunset | Workbench/Portal/Cortex referenced in `spine.config.json` (3 copies, one shipped in `.framework/public/`), `boundary-check.sh` (2 copies), `project-files.ts`, `webhook-registry.ts`, 5+ unit tests, `db-fixtures.ts`, `acceptance-walk.mts`, decision records 0013/0014, `AGENTS.md:40` |

## 4. Target architecture

### 4.1 Locations and classes (the allowlist)

**Audience determines location** (owner direction 2026-11-14). Three doc
domains: *framework-consumer* docs ship with `spine-framework` (book,
templates, `.framework/` shipped dirs); *app-consumer* docs ship with that
app's package (`src/instructions/`, `docs/`, `agent/` staged copies); *monorepo*
docs serve people working on spine-ia (`docs/`, `AGENTS.md`, `.devin/`).
The npm `files` array is the enforcement surface: repo-root and `docs/` never
ship, so anything a consumer needs must live under `.framework/` or the app's
shipped dirs — and nothing internal may sit under `.framework/`. Same rule
for skills.

| Location | Class | Owner | Lint |
|---|---|---|---|
| `.framework/src/instructions/**` | living, **shipped** | framework | full |
| `.framework/templates/agent/**` (AGENTS.md block, `spine-*` skills) | living, **shipped** | framework | full |
| `.framework/decisions/`, `custom/apps/<slug>/decisions/`, `custom/decisions/` | living (immutable-ish) | per existing rules | decision validator |
| `custom/apps/<slug>/src/instructions/`, `agent/skills/` | living, shipped with that app | app | full, anchored to the **app's** version |
| `AGENTS.md`, `.devin/instructions.md`, `.devin/skills/**`, `docs/agents/**` | living, repo-only | monorepo | full |
| `docs/articles/**` | living narrative | monorepo | provenance + links; stamped |
| `docs/audit/**` (spec, ledger, facts, clean-room) | living tooling docs | monorepo | links + ledger coverage |
| `README.md`, `custom/README.md`, `.framework/README.md`, `custom/npm/*/README.md`, `custom/apps/<slug>/README.md`, `integrations/**/README.md` | living | monorepo | full |
| `custom/.devin/skills/**` | living, **installed** (copied by `install-app` from `agent/skills/`; derived, not hand-maintained) | app | `depends_on` only |
| `custom/apps/<slug>/docs/**` | living, shipped with that app | app | full |
| `**/LICENSE.md` | legal (not docs) | n/a | exempt |
| `docs/archive/<version>/**` | point-in-time | n/a | banner required; links not checked |
| `docs/plans/**` | point-in-time, **short-lived** | monorepo | must declare `describes`; archived after completion |
| anything else `.md` | **not allowed** | | lint fails |

`STRUCTURE.md` is removed; its content that is still true is already in
`guide/02-project-map.md`.

`docs:lint` applies the same rule set to `SKILL.md` files everywhere they are
allowed: a skill's `depends_on` is the same provenance contract as a doc's.

### 4.2 One canonical living tree, and what happens to the "why"

Decision (my call, revisit at Phase 3 gate): the **instruction book is the
single canonical tree**. `docs/spine-framework-documentation/` is *mined and
merged*, not archived wholesale:

- **5-whys** from the 44 `reference/primitives/**` pages move into the book's
  entity pages as a required `## Why it exists` section (5-whys chain +
  `why_confirmed: { by, on }` frontmatter preserving the existing
  "(confirmed <date>)" stamps). The existing entity pages already follow a
  7-section template; this plan extends the template and lint to require it.
- **Articles** (`docs/articles/**`) stay as the narrative layer. They gain
  frontmatter anchoring them to the entity page they extend and the version
  they were written against.
- **D's other content** (concepts, developer-guide, reference/functions,
  reference/cli, operations, task-guides): a coverage matrix (Phase 3) compares
  each page to the book. Unique, verifiable content is ported into the book.
  The rest goes to `docs/archive/`.
- **Primitive reference** where D's pages contain table/RLS/surface facts that
  the book's entity pages lack: ported and verified against code and
  `docs/audit/facts/db.md`.

If the Phase 3 coverage review shows the book cannot absorb the primitive
reference cleanly, the fallback is to keep `reference/primitives/` as its own
lint-covered tree. In that case it gets the same frontmatter and gate as the
book, and nothing else about the plan changes. Under no option is it left
unverified.

### 4.3 Frontmatter — the whole contract

Authored (by humans/agents). Four fields are universal; three apply only to
specific classes:

```yaml
title:
kind: guide | concept | task | reference | entity | narrative | skill
verified_against: <commit>        # last commit at which claims were checked
verified_on: <date>
source_files: [paths]             # code-derived claims — OR —
asserted_by:                      # process/why claims; required if source_files empty
  - { who: <name or role>, on: <date>, why: <rationale> }
why_confirmed: { by:, on: }       # entity pages only: the 5-whys chain
describes: <commit/version>       # point-in-time docs only
depends_on:                       # skills only
  files: []                       # must exist
  commands: []                    # npm scripts / CLI commands that must exist
```

Lint enforces: `source_files` or `asserted_by` non-empty; every cited file,
script, and command resolves; `describes` present on point-in-time classes.

Generated at release (never hand-edited), in `docs-manifest.json` (shipped in
the package and attached to the release):

```json
{ "version": "0.7.0-rc.1", "commit": "...", "docs": [
  { "path": "...", "verified_against": "...", "source_files_hash": "...", "stamped_version": "0.7.0-rc.1" } ] }
```

Rationale: two sources of truth for versions drift; authors own the commit,
the release owns the version.

### 4.4 Version semantics

- **Framework docs and skills**: anchored to the `spine-framework` npm version.
- **Answer Once docs and skills**: anchored to `@spine-framework/answer-once`.
- **Demo app**: not published as its own package (confirm in Phase 0); anchored
  to the framework version and to its deploy in the release skill.
- **rc**: during an rc cycle docs are stamped `X.Y.Z-rc.N`. Promoting to final
  re-runs `docs:release-check` and re-stamps. A final tag with any rc-stamped
  doc fails.
- **Point-in-time docs**: archived under `docs/archive/<version-of-completion>/`.
- **Decision records**: already carry `until` on supersession; reuse that
  mechanism, add `introduced_in` stamped by the release.

## 5. Agentic process (lock step with releases)

### 5.1 Components — three standing scripts, one skill, one record

| Component | Kind | Purpose |
|---|---|---|
| `docs:lint` (v2) | script | Frontmatter contract, location allowlist, provenance rule, retired-tool denylist, dead path/`npm run`/CLI-command detection, archive banner rule, entity `## Why it exists` section. Applies to `SKILL.md` too (`depends_on`). |
| `docs:release-check` | script | `--affected <base>..<head>` maps changed files through `source_files`/`depends_on.files` to affected docs and skills. Enforces D3/D4. Writes `docs-manifest.json` at pack time. Run by the release skill. |
| `docs:retention-check` | script | Asserts every baseline 5-whys chain exists at its destination (Phase 3 and permanently, as a regression check). |
| `docs-inventory` | script | Phase 0 one-off: the per-file survey. Kept afterward only if it earns its keep. |
| `docs-sync` | **skill** | The agent procedure (below) — how re-verification is actually done. |
| decision record | doc | `0018` — the policy, rejected alternatives, invariants. |

Everything else an earlier draft listed as a separate component
(`docs:affected`, `skills:lint`, `docs-manifest` generator) is a mode of one
of these, not a new thing.

### 5.2 The `docs-sync` agent procedure

Runs in two places: **per change** (before commit) and **at release** (Gate 0).
The claim-evidence table below is the agent's working method — it is how the
work is done and reviewed, not a format any script enforces.

1. Run `docs:release-check --affected` for the change or release range.
2. For each affected doc or skill, re-read the cited source at the current
   commit and re-validate every claim. Write a short claim-evidence table
   (claim, file:line, verdict) in the commit body — it is the review aid, not
   bureaucracy.
3. Code-derived claims that cannot be confirmed are corrected in the same
   change. Process/why claims that now look wrong are **not** silently rewritten:
   the agent flags them for the human who owns them and records the open
   question.
4. New capturable knowledge goes into `## Agent notes`, a decision record
   (`decision-capture` skill), or a test, in that order of preference
   (existing AGENTS.md rule 3).
5. Bump `verified_against`/`verified_on` only for pages whose table is
   complete. The agent never marks a page verified without checking it.
6. A human reviews the diff.

### 5.3 Gate policy

A one-release ratchet, so the backlog is cleared without a permanent waiver:

| Release | Behavior |
|---|---|
| First rc that ships the gate | `docs:release-check` runs in **report mode**; writes `docs-debt.json` baseline; **hard-fails only** on (a) new debt introduced since baseline and (b) any doc or skill touched by the release that is not re-verified |
| Next rc / final | **Hard-fail on any debt**; baseline must be empty |
| After | Hard gate permanently; `docs-debt.json` deleted |

The baseline file is committed and may only shrink. `docs:lint` itself is
added to `npm run gate` in Phase 2; where today's state cannot yet pass,
exemptions live in the baseline file and shrink.

## 6. Phases

Dependency order: P0 → P1 → P2 → P3 → (P4 ∥ P5 ∥ P6 ∥ P7) → P8 → P9.
P4–P7 can proceed in parallel after P3 because they touch disjoint areas, but
P4 and P5 both edit `docs/plans/` and `AGENTS.md`, so sequence those edits.

### Phase 0 — Freeze and baseline (no deletions)

**Work**
1. Stamp this plan's `describes.commit`. Tag `docs-baseline-<version>` on the
   current commit so every original stays retrievable.
2. Write `scripts/docs-inventory.mts`: lists every `.md` and `SKILL.md` with
   path, line count, last-commit date, class (living / point-in-time / unknown),
   frontmatter present?, CIL/retired-tool hits, inbound links. Output
   `docs/audit/inventory-<version>.md` (itself point-in-time).
3. **Extract the 5-whys corpus.** Script pulls every `## Problem it solves`
   chain (44 reference pages) and the article ledes (about 40 articles), plus
   `epistemic-layering` content, into `docs/audit/baseline/5whys-<version>.json`
   with the file, the verbatim text, and any `(confirmed <date>)` stamp.
   This is the ground truth for D6.
4. Resolve every **UNVERIFIED** item:
   - What ships in the npm tarball (`custom/npm/spine-framework` staging,
     `package.json` `files`): is `.framework/docs/` shipped? Is
     `docs/spine-framework-documentation/` shipped or repo-only?
   - Which pages the admin UI's **Instructions** button links to (removal
     must not break these).
   - Are `src/instructions/` and `agent/instructions/` in Answer Once
     generated from each other (and by what)?
   - Is `demo` published as a package or only deployed?
   - Current published npm versions of each package vs `package.json` 0.6.1.
   - How rc versions are cut today (`release` skill, `custom/npm/scripts`).
5. Run `npm run docs:lint`, `npm run gate`, and record results as the baseline.
6. Per-file verdict table: keep / merge / archive / rewrite / delete, with the
   reason, and where preserved content goes. Review with the owner before P1.

**Done when**: inventory, 5-whys corpus, UNVERIFIED answers, and verdict table
are committed; baseline lint/gate results recorded.
**Verify**: corpus JSON has 44+ reference chains and the article set; every
`.md` in the repo appears in the inventory.

### Phase 1 — Correct what actively misleads agents

Small, high-value, no structural change.

**Work**
- `.devin/instructions.md`: rewrite as a thin pointer to `AGENTS.md`; remove
  CIL, `npm run mcp`, `cil-legacy.md`, `cil-*` skills; fix skills location.
- `.devin/skills/release/SKILL.md`: Gate 0 step 1 → `docs-sync` + `docs:lint` +
  `verify:decisions`; correct the `gate` description.
- `.devin/skills/spine-architect/SKILL.md`: repoint its doc links to the book
  (`.framework/src/instructions/`) so it matches the shipped template.
- `AGENTS.md`: add `docs:lint` to "Verify before finishing"; replace the
  `portal`/`cortex` example at line 40 with an in-repo example that will remain
  (Answer Once or demo) — **coordinate with P4**.
- `README.md`: drop the hard-coded "13 procedures" (or make it generated);
  verify the CLI table against `reference/cli.md` (`create-app`, `seed-app`,
  `pipelines`).
- `docs/README.md`: state the canonical tree truthfully for the interim.
- `STRUCTURE.md`: replace with a short pointer to `guide/02-project-map.md`
  (full removal in P5).
- Fix single-line CIL claims in shipped pages found by P0 (e.g. glossary line
  180, `kb.md:76`, `instructions/README.md:28`, if confirmed stale; some
  mentions are correct retirement notes and stay).

**Done when**: no active agent-facing file instructs use of a retired tool or
nonexistent path.
**Verify**: grep denylist (`cil_`, `npm run mcp`, `cil-legacy`) over living
locations returns only intentional retirement notes (allowlisted).

### Phase 2 — Enforcement infrastructure

Built before the large moves so the cleanup cannot regress. Three scripts;
`docs:lint` covers both docs and `SKILL.md`.

**Work**
1. `docs:lint` v2 (extend `scripts/docs-lint.mts`): frontmatter contract,
   location allowlist, provenance rule (`source_files` or `asserted_by`),
   retired-tool denylist, dead path/`npm run`/CLI-command detection including
   skill `depends_on`, archive banner, entity `## Why it exists` section.
   Unit tests for the lint itself.
2. Add `depends_on` to every existing skill (small frontmatter edit each).
3. `docs:release-check` (`--affected`, D3/D4, manifest writer) and
   `docs:retention-check` (consumes the Phase 0 corpus).
4. Wire `docs:lint` into `npm run gate`; add to CI if one exists (**UNVERIFIED**).
5. Exemption baseline `docs-debt.json` for what Phase 0 shows cannot be fixed
   yet; shrink-only rule enforced by the check.
6. Decision record `.framework/decisions/0018-docs-and-skills-lock-step.md`
   (`status: completed` via `decision-capture`): principle, alternatives
   rejected (author-written version stamps; soft gate forever; archive-all;
   per-doc sign-off), invariants (5-whys never discarded).
7. Update `internal/docs-contract.md`, `docs/audit/docs-spec.md`,
   `AGENTS.md`, and the `decision-capture`/`release` skills to describe the
   new rules.
8. Author the `docs-sync` skill (and the shipped template variant if the
   process should travel with customer projects; decide in this phase).

**Done when**: `npm run gate` includes `docs:lint` and passes with the
committed exemption baseline.
**Verify**: lint unit tests; deliberately break a doc and a skill in a scratch
branch and confirm the gate fails for each rule.

### Phase 3 — Preserve and consolidate the "why" and the reference

The highest-risk content phase; additive until the final step.

**Work**
1. **Coverage matrix** for `docs/spine-framework-documentation/` vs the book:
   for each page, list the claims, whether the book covers them, whether they
   are code-verifiable, and which section receives them.
2. **5-whys migration.** For each primitive, add `## Why it exists` to the
   book's entity page with the chain verbatim and
   `why_confirmed` copied from the source stamp. Where a chain contains a
   code-checkable claim (e.g. "schema lives in the database"), add
   `source_files` for that step and verify it; where it is purely rationale,
   record `asserted_by` using the existing confirmation.
3. **Port unique primitive reference facts** (RLS, surfaces, how-it-works)
   into entity pages, verified against code and `docs/audit/facts/`, using the
   `docs-sync` procedure and the claim-evidence table. Record each in
   `docs/audit/docs-verification.md`.
4. **Articles**: add frontmatter (`kind: narrative`, `extends: <entity page>`,
   `verified_against`, `asserted_by` where applicable). Fix the one stale path
   convention in `docs/articles/README.md` once the reference moves.
5. **Other D content**: port or archive per the matrix.
6. Run `docs:retention-check`: every chain in the Phase 0 corpus present at its
   destination.
7. **Only then**: move `docs/spine-framework-documentation/` to
   `docs/archive/<version>/` with a banner pointing to the book, and fix
   `docs/README.md` and `AGENTS.md` (path trigger referencing the 5-whys
   location).
8. Update the book's `README.md` index, add cold-agent acceptance rows for the
   new "why" content.

**Done when**: retention check passes; coverage matrix shows no unmatched
unique content; D archived with banner.
**Verify**: `docs:retention-check`, `docs:lint`, acceptance rows T1/T3 re-run.

### Phase 4 — Sunset Workbench, Portal, Cortex

Ordering matters. The decision-record validator checks `applies_to` only for
`accepted`/`proposed` records and skips `superseded` ones
(`.framework/tests/unit/decision-records.test.ts`), so supersede first.

**Work**
1. **Salvage knowledge first.** Read the three apps' `docs/discovery.md` and
   related plans; move anything that is a still-true constraint into decision
   records or `## Agent notes`. Mark the remainder point-in-time and archive.
   Record what each app taught (cortex/demo agent-steps → decision 0014 context).
2. **Decision records**: 0013 and 0014 (and any others listing these paths):
   mark `superseded`/add `until` or retarget `applies_to` to surviving files
   (demo/AO) *before* deleting files. Reciprocal fields per the validator.
   Add a decision record for the sunset itself (including the data and
   migration policy below).
3. **Tests that use these apps as fixtures** (`runtime-isolation`,
   `invites-security`, `core-isolation`, `analytics`,
   `custom/tests/support-triage-finalize`, `demo-triage-namespace`,
   `answer-once-ui`): replace with synthetic or AO/demo fixtures so isolation
   coverage is not lost. This is a test-coverage task, not a deletion task.
4. **Config/code**: remove the three apps from `spine.config.json`,
   `public/spine.config.json`, and `.framework/public/spine.config.json`
   (shipped: needs a framework release and `npm run manifest`);
   `boundary-check.sh` (both copies); `project-files.ts:257`;
   `webhook-registry.ts:95`; `db-fixtures.ts`; `acceptance-walk.mts`;
   workspace entries and `custom/npm/spine-framework/scripts/postinstall.js`
   as applicable.
5. **Migrations and data**: applied migrations are immutable (AGENTS.md rule
   4). App-owned migrations stay in history. Decide with the owner, and record,
   whether app-seeded types/rows on live projects get a forward-only cleanup
   migration (guarded to mirror the unique constraints, per the 065 lesson)
   or are left inert. **No data deletion without explicit owner approval.**
6. **Directories**: tag `sunset-cortex-portal-workbench` on the last commit
   containing them; then remove `custom/apps/{cortex,portal,workbench}`.
   Remove their skills (`custom/archive-devin`, workbench `.devin/AGENTS.md`).
7. Fix docs: `custom/README.md` app tree, remaining references.
8. Run `db:fixtures` (migration/seed paths changed), `typecheck`,
   `typecheck:functions`, `test:boundary`, `build`, `verify:exports`.

**Done when**: D7. `gate`, `db:fixtures`, `build`, and the export check green
and a grep for the three slugs in living locations returns only intentional
history (decision-record prose, archive).
**Verify**: the command list above plus the grep.

### Phase 5 — Archive and prune the rest

**Work** (each item: banner with the commit/version it describes, moved under
`docs/archive/<version>/`, no deletion)
- `docs/cil/*`, CIL-era `docs/plans/*`, `docs/plans/integration-broker-plan.md`
  (Draft; keep only if still planned — then re-anchor it).
- Root `PLAN.md`, root `security-audit.md`, `docs/plans/security-audit.md`.
  Before archiving, **convert every still-open finding** into a tracked item or
  decision record, and mark resolved ones with the commit/migration that
  resolved them (e.g. migration 075 for the SECURITY DEFINER exposure; verify
  rather than assume).
- `.framework/docs/`: classify each file. Keep-and-verify candidates
  (`authorization-model.md`, `permission-examples.md`, `apis/*`,
  `guides/*`) are folded into the book or given frontmatter and kept
  (shipping decision from P0). Progress/audit reports archived.
  Because this ships, it requires a framework release and manifest regen.
- `STRUCTURE.md` removal; `custom/archive-devin/` handled in P4.
- `docs/audit/*`: keep the spec, ledger, facts, and clean-room walkthrough;
  mark the one-off audits (`admin-audit.md`, `packaging-triage.md`) point-in-time.
- Turn on the allowlist in hard mode.

**Done when**: D1 and D5 pass over the whole tree.
**Verify**: `docs:lint` allowlist rule, `docs:retention-check`.

### Phase 6 — Skills realignment

**Work**
1. Inventory all skills: 14 shipped templates, `.devin/skills/` (4),
   `custom/.devin/skills/` (6), AO `agent/skills/` (3), workbench `.devin/`.
2. Resolve duplicates: `spine-architect` (two copies — the shipped template
   is the source; the repo copy either links or is removed) and
   `spine_schema_validate` vs `spine-schema` → one source each.
   `ao_*` skills in `custom/.devin/skills/` vs
   `custom/apps/answer-once/agent/skills/`: `install-app` copies the latter to
   the former, so the copy in `.devin/` is derived; make that explicit and
   verified, not hand-maintained.
3. Every skill carries `depends_on`; `docs:lint` checks it — fix each failure.
4. Every skill links its task/reference doc, and every task doc names its
   skill (contract rule that exists today but isn't checked).
5. Add `docs-sync` and a `docs:release-check` step to `release`.
6. Retire skills tied to sunsetted apps and CIL (see P4/P5).
7. `d_*` (demo) skills: verify against `custom/apps/demo`, anchor to the
   framework version.

**Done when**: `docs:lint` green over every skill; no duplicated skill without
a declared source/derivation.
**Verify**: lint; run each retained skill's Verify step once where feasible
(especially `release`, `spine-troubleshoot`, `spine-install-app`).

### Phase 7 — Answer Once and demo documentation

**Work**
- Determine and document how `src/instructions/` and `agent/instructions/`
  relate; make one the source, the other generated, and lint both.
- Anchor AO docs and skills to the AO package version; ensure they ship in the
  AO tarball with a manifest.
- Review pages that mention CIL; keep intentional "no CIL required" content
  (rewritten as a retirement statement), fix anything stale.
- Reconcile `docs/answer-once/*-qa-corpus.md` with the app's Q&A set.
- Verify `docs/agents/answer-once.md` and `docs/install.md` against the
  installer (`decisions/0002-packaged-artifact-install-contract.md` applies).
- Demo: verify `custom/apps/demo/src/instructions` and skills; update the
  release skill's AO + demo tables to match.

**Done when**: AO and demo docs/skills pass lint; duplication resolved.
**Verify**: `docs:lint`, installing AO from a packed artifact in a scratch
project with the book intact, `npm run db:fixtures`.

### Phase 8 — Release integration and dry run

**Work**
1. Update `release` skill: Gate 0 (docs-sync, lint, retention, `--affected`),
   a release-time gate (`docs:release-check` + manifest), and rc re-stamp on
   promote.
2. Cut a real **rc** under the new process from this branch. Steps: affected
   report → docs-sync → gate in the policy's first-rc mode → pack (manifest
   inside) → install into a scratch project → smoke.
3. Run the cold-agent acceptance matrix (T1–T9, M1–M4) against the packed
   artifact, not the monorepo. Any miss is a doc bug, per the existing
   contract; fix the book and re-run.
4. Tune thresholds (e.g. only flag docs when cited line ranges changed, if
   shared files make the signal too noisy).
5. Flip to hard-fail for any debt; empty `docs-debt.json`.

**Done when**: D9 and D10.
**Verify**: the rc artifact's `docs-manifest.json` lists every shipped doc with
the rc version; acceptance matrix passes.

### Phase 9 — Steady state

**Work**
- Confirm decision record `0018` → `accepted` (owner action).
- Document the per-change and per-release procedure in `AGENTS.md` and
  `docs-contract.md`.
- Archive this plan with its final state.
- Add a recurring check (per release) that `docs:retention-check` and the
  allowlist still hold.

## 7. Release mapping

| Release | Contents | Why |
|---|---|---|
| rc.1 | P1, P2, P3 (additive part: migrated 5-whys, new sections), P6 partial | Additive only; shipped book grows; nothing removed |
| rc.2 | P3 final (archive D), P4 (code and config), P5 (shipped `.framework/docs` moves), P6, P7 | Subtractive; includes shipped-config changes; requires `npm run manifest` and migration note if any |
| final | P8 hard gate, clean baseline | Gate is hard |

Version bump (minor vs patch) is for the owner: P4 changes shipped config
(`.framework/public/spine.config.json`) and removes apps, which reads as a
minor.

## 8. Risks and mitigations

| Risk | Mitigation |
|---|---|
| Valuable content lost in consolidation | Phase 0 snapshot, baseline git tag, `docs:retention-check`, additive-before-subtractive ordering |
| "Verified" becomes a rubber stamp | Claim-evidence table is the required working method; lint rejects pages with neither `source_files` nor `asserted_by` |
| Shipped docs removed break customer agents or UI Instructions links | P0 maps UI links; redirects/stubs where needed; removal only in a release |
| Re-verification noise for widely shared files (`principal.ts`, `admin-data.ts`) | Line-range-aware `--affected`; tune in P8 |
| Sunset removes isolation test coverage | Fixtures replaced before removal; same assertions kept |
| Decision records fail validator when apps are removed | Supersede/retarget first (validator skips superseded `applies_to`) |
| Applied migrations / live data | Migrations stay; any cleanup migration is forward-only, guarded, owner-approved; no data deletion without explicit confirmation |
| Two sources of version truth | Authors own commit, release owns version (4.3) |
| Process doc "why" can be wrong yet still stamped | `asserted_by` records the owner; agent flags, never rewrites, rationale it can't verify |
| Machinery outlives its purpose | Three standing scripts total; the contract is the frontmatter, not the tooling (decision 0017) |
| Plan itself rots | It is point-in-time, anchored, and archived at P9 |

## 9. Decision records

1. `0017-sophisticated-simplicity` — **written** (`status: completed`) with this
   revision; awaits owner acceptance.
2. `0018-docs-and-skills-lock-step` — the policy and gate (Phase 2).
3. Sunset of Workbench/Portal/Cortex — scope, data/migration policy,
   retired fixtures (Phase 4).
4. Canonical documentation tree and the fate of the "why" layer (Phase 3).
5. (If adopted) skills ownership and derivation rules (Phase 6).

## 10. Open questions (owner)

1. After Phase 0 answers what ships: confirm the 4.2 consolidation choice (merge
   into the book) vs the fallback (keep `reference/primitives/` as a lint-covered
   tree).
2. Data policy for sunsetted apps' seeded types/rows on live projects: leave
   inert, or forward-only cleanup migration?
3. Minor vs patch version for the release carrying the sunset.
4. ~~Should `docs-sync` ship in customer projects?~~ **Resolved 2026-11-14**:
   it ships as a template skill — the shipped AGENTS block already obligates
   consumers to re-verify docs on change, so the procedure ships with the
   obligation.
5. Is there CI beyond local `npm run gate`? (UNVERIFIED; if so, wire the docs
   gate there.)
6. Accept `0017-sophisticated-simplicity`?

## 11. Out of scope

- New product documentation (new features) except where required to
  re-verify existing pages.
- Redesigning the admin UI "Instructions" feature.
- Rewriting the Answer Once product Q&A content beyond verification fixes.

---

## Final state (archived 0.7.0)

All phases landed on `main` between `0397663` and the 0.7.0-rc cycle:

- **P0–P7** as planned (see phase commits; tags `docs-baseline-0.6.1`,
  `sunset-cortex-portal-workbench`).
- **P8** — `docs-debt.json` emptied and deleted (`2fde220`); the lint gate is
  hard with no baseline. `--affected` over the full realignment range
  re-verified in topological waves; all 130 citing docs settled.
- **Release wiring** — `docs-manifest.json` (252 shipped docs) lands in the
  tarball; rc→final restamp documented in the release skill.
- **P9** — steady-state procedure recorded in `docs-contract.md`
  (`--affected` semantics, citation hygiene), `docs-sync` skill (bump
  order), and `AGENTS.md`. `--affected` tuned: a doc's own change can never
  flag it; citation cycles and generated-output citations documented as
  unverifiable and removed.
- **Cold-agent matrix** — acceptance matrix remains the pre-release gate;
  run per `docs/audit/clean-room-walkthrough.md`.
