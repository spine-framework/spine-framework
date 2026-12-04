---
title: "Build prompt — Framework hygiene layer (capture contract, workaround lifecycle, debt scan)"
status: active
kind: plan
class: point-in-time
describes:
  npm_version: "0.10.4"
  commit: "6fa54490"
provenance:
  - { kind: human, ref: "Owner direction, 2026-11-26 session: workarounds are a legitimate lifecycle state — born knowing how they die; core absorbs or expels, never shims; knowledge and capture contracts ride with the framework, Factory is state/routing only", label: asserted }
---

# Framework hygiene layer — work order

You are Devin, working in the **spine-ia monorepo** (the framework's own
source — not a downstream install). This work order ships three related
things into the framework itself: the working-artifacts contract every
Spine project should carry, the workaround lifecycle doctrine with its
enforcement, and the hygiene scan that keeps both honest.

The doctrine this encodes, stated once: **Spine is the physics — what a
project is, how to work it, how knowledge is captured. Factory is the
management — what to do next, who approved it.** Everything in this file
is physics: it must be true and useful for a Spine project that never
installs Factory.

## 1. Environment setup

- Work directly on `main` in `~/CascadeProjects/spine-ia` per
  `AGENTS.md` — the `## Environments` ladder and `## Verify before
  finishing` list are law. `npm run gate` must pass before any push.
- Read `AGENTS.md` first, then `.framework/src/instructions/concepts/`
  (`spine-way.md`, `core-vs-custom.md`) and
  `concepts/decision-records.md` — they define the conventions this work
  extends, not just describes.
- **Docs are part of the change.** Any file in a page's `source_files`
  frontmatter that you edit means re-verifying that page and bumping
  `verified_against`/`verified_on` in the same change. Use the
  `docs-sync` skill procedure.
- Decision records go in `.framework/decisions/`, `status: proposed`,
  via the `decision-capture` skill format. They fail `verify:decisions
  --strict` until a human accepts them — that is expected, not an error.

## 2. Work item A — the working-artifacts contract goes upstream

The capture protocol two downstream builds already proved (art-mojo-3,
factory-1): owner-prefixed files at the project root, per-step
Did/Verified/Doc-skill-gaps/Notes-for-next-run install entries, `G-###`
findings with owner routing, `BUILD-LOG.md` decision journal. It
currently lives only inside build prompts — promote it to framework
behavior:

- **Skeleton scaffolding at `init`** — ship template skeletons for
  `FRAMEWORK-INSTALL-LOG.md`, `FRAMEWORK-UPDATE-LOG.md`,
  `FRAMEWORK-GAPS.md`, `GAPS.md`, `BUILD-LOG.md` in
  `.framework/templates/project/` and have `init` create them when
  absent (never overwrite — check `mergePackageJson`/gitignore steps for
  the existing create-if-absent convention). `APP-<slug>-*.md` names
  stay conventions, not scaffolded files — the slug isn't known at init.
- **`concepts/working-artifacts.md`** — a new instruction-book page:
  the file table, the owner-prefix routing rule (the prefix is the
  routing — for humans and for later ingestion), the entry formats
  (`G-###` field names, install-log step shape, BUILD-LOG convention),
  and the edge case: in the framework source repo itself the
  `FRAMEWORK-*` names don't apply — its gaps arrive as downstream
  remediation projects.
- **AGENTS.md template block** — add a `## Working artifacts` section
  to `.framework/templates/agent/AGENTS.md` inside the framework-owned
  markers: what the files are, that findings are filed by owner, that
  the log is written *as steps happen* not at the end.
- **Skill touchpoints** — `spine-install` requires a
  `FRAMEWORK-INSTALL-LOG.md` entry per step; `spine-upgrade` requires a
  `FRAMEWORK-UPDATE-LOG.md` entry per run. Update both SKILL.md files'
  sequences minimally — the full format lives in the concepts page;
  skills point at it, never embed it.

## 3. Work item B — the workaround lifecycle

Doctrine: **a workaround is a legitimate, registered lifecycle state —
born knowing how it dies.** Core absorbs or expels; it never shims
unowned. "Workaround" means *compensating for a constraint outside the
code's control* — ugly code is just ugly code, not a workaround.

- **AGENTS.md working rule** (new line in `## Working rules` or a short
  section): shipping a workaround requires registering it — a
  `kind: workaround` decision record naming the constraint it papers
  over, what the real route is, and its exit condition. Unregistered
  workarounds are the defect, not workarounds themselves.
- **Decision-record schema extension** —
  `.framework/cli/lib/decision-records.ts` + validator test: records
  with `kind: workaround` **must** set `exit_condition` (the observable
  signal that means the workaround is deletable — "dependency ≥X",
  "when feature Y lands", never "someday") and `until:` (version/date
  by which it gets a verdict). Missing or vague conditions lint as
  warnings; expired `until:` is an error in strict mode.
- **The verdict set** — document in the AGENTS.md rule + concepts page:
  *absorb* (harden to a named, tested mechanism — the workaround was
  the spec), *move to custom* (project-specific hack, never a core
  concern), *remove* (exit condition fired, evidence required),
  *adaptation* (the constraint is an upstream defect you can't fix —
  re-classify as a supported shim with a name and test, not a
  workaround at all).
- **Per-release re-approval** — `kind: workaround` records go stale
  like `exceptions.yaml` entries: each release consciously re-approves
  the workarounds it ships. Mechanism: `check-decisions.ts --strict`
  already gates release; extend it so `until:` past the *current*
  version fails strict mode.

## 4. Work item C — the hygiene scan

A `spine-hygiene` template skill (`.framework/templates/agent/skills/`)
that turns debt-hunting into a procedure, plus whatever deterministic
substrate it needs. **Hunt widely, propose narrowly, verify before
touching** — output is findings with evidence, never autonomous edits.

- **Declared debt first** — the scan enumerates what the repo already
  admitted: `kind: workaround` records (condition-check each: fired /
  not fired / uncheckable), `enforced_by: []` records (unenforced
  invariants are admitted debt), `Unverified:` lines in docs and
  records, `## Agent notes` caveats, expired `until:` fields.
- **Mechanical inventory** — dead files vs `git ls-files`/manifest,
  unused `package.json` deps vs imports, TODO/FIXME/HACK age,
  `setTimeout`/`sleep`/poll-loop inventory. This layer may be a script
  or a `doctor` check — pick the smaller mechanism that fits (decision
  `0017` applies).
- **Perf-shaped findings need measurement, not suspicion** — sequential
  `await` chains, N+1 query patterns, round-trip-heavy functions: the
  framework emits telemetry (`api_key_usage_logs`, function logging).
  A finding reads "function X issues N sequential queries per call"
  with the log excerpt — never "this looks chatty." Serial awaits are
  the highest false-positive class: check data dependency before
  proposing `Promise.all`.
- **Findings format** — `G-###` entries per the working-artifacts
  contract: evidence, suggested fix, severity, `suggested_owner` —
  owner-prefix routing applies (`.framework/` debt is upstream, never
  patched locally; `custom/` debt is the project's own).
- **The skill itself** — `depends_on` the concepts page + decision
  records concept + the relevant lib files; procedure: enumerate
  declared debt → mechanical inventory → condition-check workarounds →
  write findings register. No edits beyond the register.

## 5. Constraints and non-goals

- This builds **structure, not a cleanup sweep** — do not go refactor
  code the scan flags; the first real sweep is a separate, gated work
  item.
- **Never patch `.framework/` from downstream** — the owner-prefix rule
  exists so findings route to the right repo; this work order is *in*
  the framework so core changes are legitimate here.
- `docs/articles/` and site-facing docs only change if the work alters
  what they claim — check the `--affected` report, don't speculate.
- No new npm dependencies without recording why existing primitives
  couldn't do it (sophisticated simplicity — decision `0017`).

## 6. Acceptance criteria

1. `npm run gate` green; `npm run manifest` regenerated and committed
   in the same commit as protected-tree changes.
2. `npx spine-framework init` in a scratch dir produces the skeleton
   artifact files; existing files are not clobbered on re-init.
3. A `kind: workaround` record missing `exit_condition` or `until:`
   fails validation in strict mode; an expired `until:` fails strict.
4. The `spine-hygiene` skill exists, passes `docs:lint` (frontmatter,
   `depends_on`, allowlisted location), and its procedure terminates in
   a findings register — demonstrated by running it once against
   spine-ia and committing the (honest, possibly short) output.
5. `concepts/working-artifacts.md` exists, is linked from the book's
   index/README where other concepts are linked, and the AGENTS.md
   template section renders into a project on `init`.
6. Docs and skills re-stamped per `docs-sync`; any consequential choice
   (e.g., scan-as-script vs doctor check) captured as a proposed
   decision record.

## 7. How to work

Same capture protocol this work upstreams — eat your own cooking:

- `BUILD-LOG.md` at the repo root: decisions up front with rationale,
  dated entries before/after each work item, verification trail.
- `GAPS.md`: findings owned by this env's own code (here: the framework
  source itself — the `FRAMEWORK-*` names don't apply in spine-ia, per
  the edge case in Work item A).
- File what you actually hit — an empty register is acceptable only if
  genuinely true.

## 8. Definition of success

A Spine project installed tomorrow captures knowledge the way art-mojo
and factory-1 did — because the contract ships with the framework, not
because a prompt carried it. Workarounds stop being invisible: they are
registered, dated, condition-checked, and adjudicated on a schedule.
And the first hygiene scan runs on the framework itself, honestly —
finding whatever is actually there.
