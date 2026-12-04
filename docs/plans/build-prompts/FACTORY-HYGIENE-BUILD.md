---
title: "Build prompt — Factory hygiene constructs (scan skill, findings routing, gate rules)"
status: active
kind: plan
class: point-in-time
describes:
  npm_version: "0.10.4"
  commit: "6fa54490"
provenance:
  - { kind: human, ref: "Owner direction, 2026-11-26 session: Factory is SDLC state + routing only — knowledge and capture contracts ride with the framework; hygiene is a finding producer inside Factory's existing machinery", label: asserted }
  - { kind: doc, ref: "docs/plans/build-prompts/FRAMEWORK-HYGIENE-BUILD.md — the sibling work order shipping the framework-side contract, doctrine, and scan substrate this builds on", label: observed }
---

# Factory hygiene constructs — work order

You are Devin, working in a **running Factory environment** (the
Factory app already built and installed). This work order makes Factory
*operate* the hygiene doctrine the framework ships — it adds no new
knowledge to Factory, only process machinery: a worker skill that runs
hygiene scans, a project construct that schedules them, and gate rules
that keep hygiene findings honest.

**Prerequisite:** `FRAMEWORK-HYGIENE-BUILD.md` landed — the
working-artifacts contract, workaround lifecycle records
(`exit_condition`/`until:`), and `spine-hygiene` scan procedure must
exist upstream. Factory consumes them; it never redefines them. If any
piece is missing, file it as a finding (`suggested_owner:
spine_framework`) rather than recreating it here — **Factory's
instruction book stays thin by design: it points at framework guidance,
never embeds it.**

## 1. Environment setup

- The Factory env is already installed and running (framework
  `0.10.4+`). Verify first: `npx spine-framework doctor`, the `f_*`
  types resolve, `custom_f-worker` responds to a worker-scoped key.
- Orient per the app's own book: `custom/apps/factory/src/instructions/`
  — entity pages, the pull contract, the dispatch contract, the
  finding lifecycle — and `custom/.devin/skills/f_*` for the shipped
  worker procedures.
- SDLC state lives in records (`items`/`threads`/`links`/`watchers`);
  all record CRUD goes through `/api/admin-data` or the worker
  function surface — never direct DB writes, never custom CRUD
  wrappers (framework decision `0001`).

## 2. What this adds

- **`f_hygiene` app-shipped skill** (`custom/apps/factory/agent/skills/`):
  the worker-side procedure for running a hygiene scan *inside a managed
  app repo*. The scan recipe itself comes from the framework's
  `spine-hygiene` skill — `f_hygiene` wraps it in Factory mechanics:
  obtain the scoped worker key, pull the assigned hygiene project via
  the worker surface, run the scan against the target repo, file each
  result as an `f_finding` with evidence, report progress through the
  lifecycle, never self-authorize past a gate.
- **A `hygiene-scan` prompt construct** — a seeded `f_prompt_construct`
  that produces scan projects: target repo selection, scan depth
  (declared-debt-only vs full mechanical inventory), and the standing
  rule that output is findings, not edits.
- **Findings → remediation routing** — hygiene findings file through the
  existing `f_finding` intake with `suggested_owner` populated the same
  way the artifact prefixes work: `.framework/` debt routes to a
  framework-owned remediation project (upstream — never patched in the
  consumer repo); `custom/` debt routes to a project-owned remediation
  project; cross-cutting items stay for human triage.
- **Gate rules for hygiene findings** — the honesty tiers applied to
  this class specifically:
  - *workaround removal* requires `verifiable_evidence`: the exit
    condition's firing must be demonstrated (version check, config
    state, migration applied) — never "the code looks cleaner without
    it."
  - *guardrail-adjacent changes* (permissions, gates, auth paths,
    anything a `record_permissions`/`system_fields` grant touches)
    require `human_approval` — a self-improvement loop must not edit
    its own guardrails.
  - *mechanical findings* (dead files, unused deps) may report via
    `self_report` — but the *removal* project still routes through the
    normal gate, not the scanner.
- **Dashboard surface** — hygiene findings appear in the standard
  triage queue; no bespoke UI beyond what the generic renderer gives
  `f_finding`.

## 3. Explicitly out of scope

- **No autonomous refactoring.** The scanner finds; remediation
  projects fix — through the same pull/dispatch/gate lifecycle as any
  other work. A scan that also edits is a governance hole, not a
  feature.
- **No framework-side mechanics.** The doctrine, the record schema,
  the `spine-hygiene` scan procedure, and the working-artifacts
  contract all live upstream (`FRAMEWORK-HYGIENE-BUILD.md`). If this
  env lacks them, that's a finding — file it, don't reinvent it.
- No scheduled/periodic autonomous scanning in v1 — hygiene projects
  are created and gated like everything else. A `timers`-driven
  cadence is a later, separately approved item.
- No cross-repo mutation — the worker reports through the API surface;
  it never writes to another env's repo.

## 4. Acceptance criteria

1. `custom/.devin/skills/f_hygiene/` exists after `install-app`, passes
   `docs:lint` conventions (frontmatter, `depends_on`), and its
   procedure demonstrably terminates in `f_finding` records — not code
   edits.
2. A seeded `hygiene-scan` `f_prompt_construct` produces a buildable
   prompt; running the scripted flow — create hygiene project →
   dispatch → worker pulls → scan runs → findings filed → gate blocks
   `delivered` until approval — works end-to-end.
3. A workaround-removal proposal without exit-condition evidence is
   *blocked* at its gate (negative test, not just documented).
4. Findings carry `suggested_owner` and route to the correct owner
   project; a `.framework/` finding can never spawn a remediation
   project that edits `.framework/` locally.
5. The app's instruction book gains pages for the hygiene surface —
   each pointing at (not copying) the framework's contract docs —
   and `## Agent notes` records what the implementation actually does.
6. `npm run typecheck` + `npm run test` + `npx spine-framework
   validate-app` green; doctor healthy.

## 5. How to work

- `APP-FACTORY-INSTALL-LOG.md` / `APP-FACTORY-UPDATE-LOG.md` entries for
  any `install-app`/`update-app` runs; `BUILD-LOG.md` journal with
  decisions up front and a verification trail; `APP-FACTORY-GAPS.md`
  for Factory-owned findings, `FRAMEWORK-GAPS.md` for upstream ones —
  file by owner, full detail in the owning register plus a pointer
  where you hit it.
- An honest "no gaps hit" register is acceptable only if genuinely
  true.

## 6. Definition of success

Factory schedules and governs hygiene the same way it governs any
other work — a scan is a project, a finding is a record, a removal is
a gated remediation. The doctrine survives the handoff: knowledge and
capture contracts stayed upstream, Factory added only state and
routing, and a self-improvement loop can propose but never approve its
own guardrail changes.
