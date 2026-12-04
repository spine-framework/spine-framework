---
title: "Review — Engineering Journal evidence packets (round 2)"
status: proposed
kind: plan
class: point-in-time
describes:
  npm_version: "0.10.4"
  commit: "e209bc2b"
provenance:
  - { kind: human, ref: "Owner direction, 2026-11-27 session: continue the evidence-first review with structured article packets for the Engineering Journal manuscripts", label: asserted }
  - { kind: doc, ref: "docs/plans/engineering-journal-evidence-review-round1.md; /Users/thistle/Downloads/spine-framework-engineering-journeys.zip; docs/articles/blog/; docs/agents/epistemic-layering.md; docs/agents/debugging-notes.md; docs/plans/developer-lifecycle.md; docs/archive/0.7.0/docs-skills-realignment.md; .framework/decisions/0001-admin-data-only.md; .framework/decisions/0013-stamped-schema-snapshots.md; .framework/decisions/0017-sophisticated-simplicity.md; .framework/decisions/0018-docs-and-skills-lock-step.md; .framework/decisions/0019-sunset-cortex-portal-workbench.md; .framework/decisions/0021-skill-canonical-sources.md; .framework/decisions/0023-environment-ladder-in-agents-md.md; .framework/templates/agent/skills/spine-architect/SKILL.md; .devin/skills/docs-sync/SKILL.md; AGENTS.md", label: observed }
---

# Engineering Journal evidence packets — round 2

This pass converts the round-1 findings into article-level review packets. The
packets are **evidence-first editorial inputs**, not publication copy. Their
job is to help the next narrative revision distinguish:
- what is strongly supported,
- what is historical but accurate,
- what is proposed or retired,
- what needs owner confirmation,
- and what should be tightened or removed.

## 1. Method and limitations

These packets are **article-level**, not sentence-by-sentence legal markup.
Each packet identifies the manuscript's core thesis, the main substantive claim
clusters, the evidence class/time status most appropriate for those clusters,
and the specific editorial cautions I see from repo review.

### Evidence classes
- **Observed** — directly supported by checked repo artifacts in this pass
- **Asserted** — stated by owner/editorial source, not repo-provable here
- **Inferred** — reasonable synthesis from checked artifacts
- **Unsupported** — not substantiated in this pass

### Time status
- **Current** — representative of present repo state
- **Historical** — accurate for a past phase, not necessarily current
- **Proposed** — appears in plans/prompts/roadmaps, not delivered behavior
- **Retired** — formerly present, then removed or superseded

## 2. Shared evidence anchors

These anchors recur across many packets:

- `docs/agents/epistemic-layering.md` — warrant discipline; observed/asserted/inferred; CIL retirement framing
- `.framework/decisions/0018-docs-and-skills-lock-step.md` — docs drift, provenance, living/point-in-time/gone, enforceable freshness
- `.framework/decisions/0017-sophisticated-simplicity.md` — sophisticated simplicity as named principle
- `.framework/decisions/0021-skill-canonical-sources.md` — canonical skill source, pointer stubs, `spine_schema_validate` scope
- `.framework/decisions/0023-environment-ladder-in-agents-md.md` — hand-off rung, ladder in AGENTS, `spine-ship`
- `.framework/decisions/0001-admin-data-only.md` — canonical runtime CRUD path
- `.framework/decisions/0013-stamped-schema-snapshots.md` — stamped schemas, drift between old/new records
- `.framework/decisions/0019-sunset-cortex-portal-workbench.md` — retired apps, CIL-era cautions, dead-path cleanup
- `docs/archive/0.7.0/docs-skills-realignment.md` — the audit/remediation arc
- `docs/plans/developer-lifecycle.md` — install/ship/operate/skill evolution, dry-walk caveats, current-vs-planned distinctions
- `docs/agents/debugging-notes.md` — concrete engineering scars
- `.framework/templates/agent/skills/spine-architect/SKILL.md` — orientation job and rules
- `.devin/skills/docs-sync/SKILL.md` — guidance-maintenance job
- `AGENTS.md` — current verify discipline, ladder, and monorepo rules

## 3. Packet structure

Each packet contains:
- **Core thesis**
- **Claim clusters** (summarized)
- **Evidence / time summary**
- **Cautions**
- **Stronger incidents / anchors to add**
- **Owner-only questions** (only where genuinely needed)

---

# Series A — The Spine Journey (`SJ`)

## SJ-01 — From “build me a thing” to “teach the machine why”

**Core thesis**
The project began as practical software building with AI assistance and evolved
into a deeper effort to improve the environment the agent reasons inside.

**Claim clusters**
1. The original motivation was building useful software faster, not inventing a framework methodology.
2. Rebuilding shared business-app infrastructure repeatedly was part of the problem.
3. Working with Devin exposed continuity/history gaps that pushed the work toward framework + knowledge-environment design.

**Evidence / time summary**
- (1) **Asserted / Historical**
- (2) **Inferred / Historical** from framework shape, domain model, and repeated infrastructure primitives
- (3) **Inferred / Historical** strongly consistent with epistemic-layering artifacts and later skills/plans

**Cautions**
- First-person motivation and personal timeline are not repo-provable.
- ChatGPT rewrite adds biographical framing (`twenty-plus years in support/ops`) that is **asserted**, not observed.
- Avoid implying the trilogy architecture was consciously present at the beginning.

**Stronger incidents / anchors to add**
- `docs/agents/epistemic-layering.md` for the continuity/warrant problem
- `docs/plans/build-prompts/JASONS-HIKES-REQUIREMENTS.md` and `ART-MOJO-REQUIREMENTS.md` as downstream evidence that the framework was being used to build concrete products, not only theorized

**Owner-only questions**
- Was the shared-infrastructure frustration explicit at the start, or is that retrospective compression?
- Do you want the support/operations background stated publicly?

---

## SJ-02 — Memory is not enough

**Core thesis**
The deeper problem was not missing memory alone; it was missing warrant and
freshness discipline.

**Claim clusters**
1. More memory without provenance can increase confident error.
2. The repo's response became observed/asserted/inferred plus freshness mechanisms.
3. CIL-era retrieval was insufficient because it did not distinguish knowledge quality.

**Evidence / time summary**
- (1) **Observed / Current** in `docs/agents/epistemic-layering.md`
- (2) **Observed / Current** in epistemic-layering docs and docs/skills contract
- (3) **Observed / Historical / Retired** via epistemic-layering + 079 references + realignment docs

**Cautions**
- Strongly supportable article overall.
- Avoid implying a single dramatic realization date unless owner confirms one.

**Stronger incidents / anchors to add**
- `docs/agents/epistemic-layering.md`
- `docs/archive/0.7.0/docs-skills-realignment.md` baseline findings

**Owner-only questions**
- None required for technical validity; only needed for personal framing.

---

## SJ-03 — A framework needs a border

**Core thesis**
Upgrade safety required a clear core/custom ownership boundary.

**Claim clusters**
1. Shared code and project code must be owned differently.
2. Agents especially need that border to be explicit.
3. The border enabled clearer answers about what belongs upstream vs locally.

**Evidence / time summary**
- (1) **Observed / Current** via `AGENTS.md`, template AGENTS, `spine-architect`
- (2) **Inferred / Current** from the same artifacts and skill guidance
- (3) **Inferred / Current** and consistent with support/escalation guidance

**Cautions**
- Do not overstate enforcement as fully automatic; some boundary discipline is by review and docs, not only code checks.

**Stronger incidents / anchors to add**
- Template `AGENTS.md`
- `spine-architect` orientation workflow

**Owner-only questions**
- None required.

---

## SJ-04 — If the path is shared, it must be canonical

**Core thesis**
Critical shared behavior must live in one governed path rather than per-app
wrappers.

**Claim clusters**
1. Runtime record CRUD belongs on `/api/admin-data`.
2. Forked/wrapped CRUD paths drift and bypass shared guarantees.
3. Shared canonical paths matter even more with agents.

**Evidence / time summary**
- (1) **Observed / Current** via `0001-admin-data-only` and `AGENTS.md`
- (2) **Observed / Historical+Current** via `0001` and `0019` (cortex-local fork caution)
- (3) **Inferred / Current** from the same evidence set

**Cautions**
- No issue with the principle; be careful not to imply there is already a hard lint preventing all custom wrappers.

**Stronger incidents / anchors to add**
- `0001-admin-data-only`
- `0019-sunset-cortex-portal-workbench` cautionary fork evidence

**Owner-only questions**
- None required.

---

## SJ-05 — Context wasn't enough

**Core thesis**
File retrieval and local context were helpful but insufficient; decision
history, guides, and differentiated knowledge were needed too.

**Claim clusters**
1. Code retrieval alone cannot explain why a file looks the way it does.
2. CIL redesign sharpened the separation between different knowledge questions.
3. Release provenance / export verification / migration checks became distinct truth mechanisms.

**Evidence / time summary**
- (1) **Observed / Current** in epistemic-layering language
- (2) **Inferred / Historical** and partially **asserted** unless four-question framing is directly sourced elsewhere
- (3) **Observed / Historical+Current** in docs, decisions, `verify-exports`, developer lifecycle, release-related artifacts

**Cautions**
- The "four questions" framing in the ChatGPT rewrite is not yet directly observed in the repo from this pass; treat as **asserted** unless stronger source found.
- Be careful not to imply a single November rebuild solved all of this at once.

**Stronger incidents / anchors to add**
- `docs/agents/epistemic-layering.md`
- `scripts/verify-exports.ts` references via decisions 0002/0008/0009/0010 if needed later
- `docs/plans/developer-lifecycle.md`

**Owner-only questions**
- Did you explicitly use the four-question model then, or is that a later explanatory frame?

---

## SJ-06 — The docs were lying

**Core thesis**
Stale docs were not just incomplete; they were misleading because they still
sounded authoritative.

**Claim clusters**
1. Documentation drift was severe enough to require structural reform.
2. The fix was living vs point-in-time vs gone, plus provenance and re-verification.
3. Truth-maintenance became part of the product/workflow.

**Evidence / time summary**
- (1) **Observed / Historical** via `0018` and `docs-skills-realignment`
- (2) **Observed / Current** via `0018`
- (3) **Observed / Current** via docs lint/release checks/AGENTS/docs-sync contract

**Cautions**
- Strongly supported article.
- "Lying" is editorial language, not a claim problem.

**Stronger incidents / anchors to add**
- `0018-docs-and-skills-lock-step`
- `docs/archive/0.7.0/docs-skills-realignment.md`

**Owner-only questions**
- None required.

---

## SJ-07 — Simplicity had to become a rule

**Core thesis**
Simplicity had to become an explicit design principle because agents and humans
both tend to add machinery.

**Claim clusters**
1. Complexity had started to reproduce the failure mode it was supposed to solve.
2. The named answer became sophisticated simplicity.
3. The principle prefers smaller contracts and stronger enforcement over sprawling ceremony.

**Evidence / time summary**
- (1) **Observed / Historical** via `0017` context and realignment-plan revision
- (2) **Observed / Current** via `0017`
- (3) **Observed / Current** via `0017`, `0018`, and docs-contract philosophy

**Cautions**
- The CIL-redesign example in the rewrite is plausible but should not imply the principle was invented only there; `0017` ties it specifically to docs/skills realignment review.

**Stronger incidents / anchors to add**
- `0017-sophisticated-simplicity`
- `docs/archive/0.7.0/docs-skills-realignment.md` for the plan simplification story

**Owner-only questions**
- Do you want the CD / "PLAY" example in public-facing prose, or is that better kept as internal shorthand?

---

## SJ-08 — The agent didn't just need context — it needed jobs

**Core thesis**
Once knowledge layers improved, the remaining recurring failures were really job
shapes, not just missing facts.

**Claim clusters**
1. Recurring situations like orienting, preserving why, shipping, and diagnosis became visible.
2. This was the pivot from knowledge design to skill design.
3. Skills emerged as reusable responses to repeated need.

**Evidence / time summary**
- (1) **Observed / Historical+Current** across `spine-architect`, `docs-sync`, `developer-lifecycle`, `spine_schema_validate`, install/operate/ship planning
- (2) **Inferred / Historical** from the sequence of artifacts
- (3) **Observed / Historical+Current** in skill plans and current skill inventory

**Cautions**
- The pivot is editorially strong but temporally synthetic.
- Do not imply a single meeting or commit where this fully snapped into place unless owner confirms that.

**Stronger incidents / anchors to add**
- `docs/plans/developer-lifecycle.md`
- current `.devin/skills/` inventory

**Owner-only questions**
- Did the "jobs" framing become explicit before Factory thinking, or alongside it?

---

# Series B — The Information Trust Journey (`IT`)

## IT-01 — When more context stopped helping

**Core thesis**
More context stopped being the obvious answer once the problem shifted from
finding information to trusting the right information.

**Claim clusters**
1. Early instinct: give the agent more information.
2. Quality of context mattered more than quantity.
3. The knowledge environment had to separate current instructions from historical artifacts.

**Evidence / time summary**
- (1) **Inferred / Historical** from CIL artifacts and retirement docs
- (2) **Observed / Current** in epistemic-layering doctrine
- (3) **Observed / Current** in docs contract / realignment docs

**Cautions**
- Strong overall, but "I began to question" is owner-memory territory.
- README's public docs link `https://spine-framework.com/docs/` is **unsupported in this pass**; I did not verify that destination from repo evidence.

**Stronger incidents / anchors to add**
- `docs/agents/epistemic-layering.md`
- `docs/archive/0.7.0/docs-skills-realignment.md`

**Owner-only questions**
- None necessary for technical validity beyond personal phrasing.

---

## IT-02 — What turned out to be genuinely useful information

**Core thesis**
The most useful information turned out to be narrow, source-linked, current,
and easy to challenge with reality.

**Claim clusters**
1. Code/tests/fixtures/current docs/current decisions were especially valuable.
2. Useful knowledge was usually close to execution and verification.
3. Elegant summaries were often less trustworthy than boring direct evidence.

**Evidence / time summary**
- (1) **Observed / Current** via epistemic layering and docs contract
- (2) **Inferred / Current** strongly supported by source-of-truth discipline
- (3) **Inferred / Current** editorial synthesis, but faithful

**Cautions**
- This article is conceptually strong but not anchored to one dramatic repo incident; it will benefit from more concrete examples.

**Stronger incidents / anchors to add**
- `docs/agents/debugging-notes.md`
- `docs/audit/clean-room-walkthrough.md` as evidence that some truths only became clear under cold-start testing

**Owner-only questions**
- None required unless you want stronger personal reflection.

---

## IT-03 — What looked useful but kept misleading us

**Core thesis**
The dangerous information was usually plausible, stale, duplicated, or
unlabeled rather than obviously wrong.

**Claim clusters**
1. Parallel trees and drifted copies created false authority.
2. Generated knowledge mixed with reviewed knowledge was risky.
3. Historical plans and summaries could mislead when treated as current contract.

**Evidence / time summary**
- (1) **Observed / Historical** in docs realignment baseline and `0021`
- (2) **Observed / Historical / Retired** via CIL retirement framing
- (3) **Observed / Historical+Current** in archival/doc classification rules

**Cautions**
- Strong article overall.
- Avoid implying all summaries are bad; the repo's position is subtler — stale asserted knowledge is worse than none.

**Stronger incidents / anchors to add**
- `docs/archive/0.7.0/docs-skills-realignment.md` baseline table
- `0021-skill-canonical-sources`

**Owner-only questions**
- None required.

---

## IT-04 — Why generated artifacts are terrible authorities

**Core thesis**
Regenerable artifacts should not pose as primary truth.

**Claim clusters**
1. Generated material can accelerate lookup but should not become maintained authority.
2. CIL-era generated/retrieved layers demonstrated this failure mode.
3. Regenerate or re-derive rather than curate generated artifacts as truth.

**Evidence / time summary**
- (1) **Observed / Current** in epistemic-layering rule of thumb
- (2) **Observed / Historical / Retired** in epistemic-layering history and 079 references
- (3) **Observed / Current** in epistemic-layering doctrine

**Cautions**
- Strongly supported.

**Stronger incidents / anchors to add**
- `docs/agents/epistemic-layering.md`
- docs-contract retired-CIL section if needed later

**Owner-only questions**
- None required.

---

## IT-05 — The difference between what the file says and what reality says

**Core thesis**
Static declarations and live state can drift; reality checks matter.

**Claim clusters**
1. Files and live systems can disagree in meaningful ways.
2. Live disagreement should be treated as a signal, not papered over.
3. Fresh clone / manifest / migration / RLS examples show why.

**Evidence / time summary**
- (1) **Observed / Current** in debugging notes
- (2) **Inferred / Current** but tightly supported
- (3) **Observed / Current** in debugging notes examples

**Cautions**
- Strong article overall.
- Good candidate for multiple concrete vignettes, not just principle prose.

**Stronger incidents / anchors to add**
- manifest untracked-files trap
- `embeddings.updated_at` live-drift example
- explicit account filter vs RLS note

**Owner-only questions**
- None required.

---

## IT-06 — Why we needed observed, asserted and inferred

**Core thesis**
The project needed explicit claim types so that humans and agents would not
lean on weak knowledge like strong knowledge.

**Claim clusters**
1. The three terms are the repo's operational vocabulary for claim warrant.
2. They help separate intent, proof, and hypothesis.
3. A good information environment classifies claims, not just files.

**Evidence / time summary**
- (1) **Observed / Current** via epistemic-layering docs and realignment policy P2
- (2) **Observed / Current**
- (3) **Inferred / Current** strong synthesis

**Cautions**
- Very strong technically.
- ChatGPT rewrite's examples are good and need only minor line-anchoring if later published with citations.

**Stronger incidents / anchors to add**
- `docs/agents/epistemic-layering.md`
- `docs/archive/0.7.0/docs-skills-realignment.md` P2 validation model

**Owner-only questions**
- None required.

---

## IT-07 — The docs were not just stale — they were epistemically broken

**Core thesis**
The real docs problem was not age alone but ambiguous status and weak relation
to truth.

**Claim clusters**
1. Docs needed explicit status and provenance.
2. The solution was structural, not merely editorial.
3. Trustworthy docs exist because the system makes honesty easier than drift.

**Evidence / time summary**
- (1) **Observed / Historical+Current** via `0018` and realignment plan
- (2) **Observed / Current**
- (3) **Inferred / Current** but well grounded

**Cautions**
- Strong article overall.

**Stronger incidents / anchors to add**
- `0018`
- docs realignment D1–D10 goals and baseline findings

**Owner-only questions**
- None required.

---

## IT-08 — Why we had to make freshness enforceable

**Core thesis**
Freshness had to become a workflow/gate property rather than a good intention.

**Claim clusters**
1. Optional freshness loses over time.
2. Docs lint, release checks, retention checks, and docs-sync operationalized freshness.
3. Minimal machinery with strong effect matches Spine's philosophy.

**Evidence / time summary**
- (1) **Inferred / Historical+Current** from the reform itself
- (2) **Observed / Current** via `0018` and `docs-sync`
- (3) **Observed / Current** via `0017` + `0018`

**Cautions**
- Strong article overall.
- Phrase "minimal machinery" carefully — there is real machinery, just deliberately bounded.

**Stronger incidents / anchors to add**
- `0018`
- `docs-sync` procedure

**Owner-only questions**
- None required.

---

## IT-09 — Canonical sources beat duplicated helpfulness

**Core thesis**
A thin canonical source is often safer than duplicated explanatory copies.

**Claim clusters**
1. Duplication began as convenience and produced drift.
2. Skills and docs now prefer one maintained source with pointers/instances.
3. Canonical truth requires explicit ownership.

**Evidence / time summary**
- (1) **Observed / Historical** in `0021` evidence and docs realignment
- (2) **Observed / Current** in `0021`
- (3) **Observed / Current**

**Cautions**
- Strongly supported.

**Stronger incidents / anchors to add**
- `0021-skill-canonical-sources`
- docs realignment baseline's two-canonical-trees finding

**Owner-only questions**
- None required.

---

## IT-10 — The debugging notes became one of the most honest knowledge layers

**Core thesis**
Repeated engineering scars became unusually valuable because they recorded
checks, symptoms, and limits without pretending to be whole-system doctrine.

**Claim clusters**
1. Debugging notes capture repeated, practical traps.
2. Their value is in recording diagnostic checks and boundaries, not just workarounds.
3. They should become a feedback mechanism for future agents/builders.

**Evidence / time summary**
- (1) **Observed / Current** via `docs/agents/debugging-notes.md`
- (2) **Inferred / Current** but strongly aligned with note content
- (3) **Inferred / Current** aspirational but credible

**Cautions**
- The article's strongest evidence is the notes file itself; it will benefit from naming 2–3 concrete examples explicitly.

**Stronger incidents / anchors to add**
- untracked files vs manifest
- migration/live-schema drift
- `import.meta.glob` and route-prefix issues from Jason's Hikes

**Owner-only questions**
- None required.

---

## IT-11 — How to design a trusted information layer for agents

**Core thesis**
A trustworthy agent knowledge layer is a systems design problem about claim
quality, ownership, freshness, and evidence.

**Claim clusters**
1. Truth should stay close to source.
2. Historical rationale and runtime truth need separation.
3. Canonical sources + explicit re-verification make the environment safer.

**Evidence / time summary**
- (1) **Observed / Current** in epistemic layering
- (2) **Observed / Current** in docs contract and decision-record doctrine
- (3) **Observed / Current** via `0018`/`0021`/`docs-sync`

**Cautions**
- Strong synthesis article, but it is primarily a composite editorial conclusion rather than one repo event.
- Keep it from sounding more formalized than the actual repo governance warrants.

**Stronger incidents / anchors to add**
- tie back to `IT-05`, `IT-07`, `IT-09`, and `IT-10`

**Owner-only questions**
- None required unless you want a more personal closing.

---

# Series C — The Skills Journey (`KJ`)

## KJ-01 — The moment we realized the agent needed jobs

**Core thesis**
Repeated classes of work made skill design feel inevitable.

**Claim clusters**
1. The same kinds of work kept recurring beyond raw code generation.
2. Recurring failure modes are evidence of missing job definitions.
3. Skills are named/stabilized recurring jobs.

**Evidence / time summary**
- (1) **Observed / Historical+Current** via lifecycle plan and current skills
- (2) **Inferred / Historical**
- (3) **Inferred / Historical+Current** and consistent with skill program

**Cautions**
- Conceptually strong but more interpretive than artifact-quoted.
- Should cross-link to concrete skill births rather than rely only on abstraction.

**Stronger incidents / anchors to add**
- `docs/plans/developer-lifecycle.md` phases 2–4
- current `.devin/skills/` and `custom/.devin/skills/` inventories

**Owner-only questions**
- When did "jobs" become a conscious framing rather than an emerging pattern?

---

## KJ-02 — We needed the agent to orient

**Core thesis**
Agents need a stable orientation procedure before editing.

**Claim clusters**
1. Orientation is a recurring job distinct from implementation.
2. `spine-architect` formalized that job.
3. The job includes boundary, primitive, and task-family mapping.

**Evidence / time summary**
- (1) **Observed / Current** via `spine-architect`
- (2) **Observed / Current**
- (3) **Observed / Current**

**Cautions**
- Strongly supported.

**Stronger incidents / anchors to add**
- `spine-architect/SKILL.md`
- template AGENTS core/custom block

**Owner-only questions**
- None required.

---

## KJ-03 — We needed the agent to preserve why

**Core thesis**
The system needed a recurring way to preserve consequential rationale.

**Claim clusters**
1. Code diffs do not preserve rejected alternatives or discovered invariants.
2. `decision-capture` is the job wrapper around durable why-capture.
3. Agents particularly amplify the cost of forgotten rationale.

**Evidence / time summary**
- (1) **Observed / Current** in decision-record doctrine and AGENTS
- (2) **Observed / Current** in current skill inventory and repo guidance
- (3) **Inferred / Current** strong synthesis

**Cautions**
- Strong article overall.
- Could use more direct decision-record evidence in a later packet.

**Stronger incidents / anchors to add**
- `AGENTS.md` decision-record section
- `.framework/tests/unit/decision-records.test.ts` if later needed

**Owner-only questions**
- None required.

---

## KJ-04 — We needed the agent to keep its own guidance honest

**Core thesis**
Once docs and skills became dependencies, they needed a recurring maintenance
job of their own.

**Claim clusters**
1. Guidance drift can break downstream work even when code is correct.
2. `docs-sync` is the named maintenance job.
3. Verification metadata must only move when work was actually checked.

**Evidence / time summary**
- (1) **Observed / Historical+Current** in `0018` + docs-sync rationale
- (2) **Observed / Current** in `docs-sync`
- (3) **Observed / Current** in `docs-sync` rules

**Cautions**
- Strongly supported.
- The November marketing-site/docs reconciliation reference is plausible but should be phrased carefully unless more direct source is cited.

**Stronger incidents / anchors to add**
- `.devin/skills/docs-sync/SKILL.md`
- `0018`

**Owner-only questions**
- None required.

---

## KJ-05 — We needed the agent to get in cold

**Core thesis**
Cold-start installation/orientation became a distinct recurring job.

**Claim clusters**
1. Warm insider knowledge hides setup ambiguity.
2. `spine-install` / join flow were created to stabilize cold entry.
3. Install is also an information-gathering and truth-establishing phase.

**Evidence / time summary**
- (1) **Inferred / Current** but strongly credible
- (2) **Observed / Historical+Current** in developer lifecycle phase 4 and current shipped skill count references
- (3) **Inferred / Historical+Current**

**Cautions**
- Strong overall.
- Distinguish between delivered install skill and any broader claims about all cold-start pain being solved.

**Stronger incidents / anchors to add**
- `docs/plans/developer-lifecycle.md` phase 4
- install/join docs if later packetized further

**Owner-only questions**
- None required.

---

## KJ-06 — We needed the agent to know where shipping stops

**Core thesis**
Release work required explicit stop points and authorization boundaries.

**Claim clusters**
1. Passing checks do not imply authority to keep promoting.
2. `spine-ship` + re-scoped `release` formalized the ladder and hand-off.
3. Readiness evidence and authorization are different questions.
4. Factory is only a design direction here, not delivered capability.

**Evidence / time summary**
- (1) **Observed / Current** via `0023`, AGENTS, lifecycle plan
- (2) **Observed / Historical+Current** via lifecycle plan + `0023`
- (3) **Inferred / Current** strongly supported
- (4) **Observed / Proposed** (Factory absent in repo state)

**Cautions**
- The rewrite's list of release evidence types (export checks, migration preflight, clean-room testing, guarded app updates, release provenance) is plausible and many are real, but each should be tied carefully to actual artifacts rather than implied as one finished release machine.
- Factory mention must stay explicitly exploratory.

**Stronger incidents / anchors to add**
- `0023-environment-ladder`
- `docs/plans/developer-lifecycle.md` phase 2 and clean-room mentions

**Owner-only questions**
- None required for technical validity.

---

## KJ-07 — We needed the agent to help operate, not just build

**Core thesis**
Operating live systems is a different recurring job from building them.

**Claim clusters**
1. Health/recovery/rotation/escalation required a distinct procedure.
2. `spine-operate` and runbooks emerged to stabilize that work.
3. Operations knowledge should not remain tribal knowledge.

**Evidence / time summary**
- (1) **Observed / Historical+Current** in lifecycle phase 3
- (2) **Observed / Historical+Current** in lifecycle phase 3 delivered outputs
- (3) **Inferred / Current** but strongly aligned

**Cautions**
- Strong overall.
- Be precise that phase status included some live-walk caveats; not every operate flow was exhaustively walked at the time.

**Stronger incidents / anchors to add**
- `docs/plans/developer-lifecycle.md` phase 3
- troubleshooting / recovery / rotate key pages later if needed

**Owner-only questions**
- None required.

---

## KJ-08 — We needed the agent to diagnose drift, not just write new things

**Core thesis**
Diagnosis of live-vs-intended schema/runtime behavior is its own recurring job.

**Claim clusters**
1. Drift diagnosis is distinct from authoring.
2. `spine_schema_validate` exists as a diagnostic complement, not a fork of authoring.
3. Schema stamps and restamp realities make diagnosis necessary.

**Evidence / time summary**
- (1) **Observed / Current** in `0013` and `0021`
- (2) **Observed / Current** in `0021` and current skill inventory
- (3) **Observed / Current** in `0013`

**Cautions**
- Strongly supported.

**Stronger incidents / anchors to add**
- `0013-stamped-schema-snapshots`
- `0021-skill-canonical-sources`

**Owner-only questions**
- None required.

---

## KJ-09 — We needed application rituals, not just framework doctrine

**Core thesis**
Application-specific recurring loops deserve their own skills/rituals in
addition to framework-level doctrine.

**Claim clusters**
1. Answer Once has product-specific flows beyond generic framework primitives.
2. Current app-prefixed skills demonstrate this additional layer.
3. Jason's Hikes and Art Mojo show why not all app knowledge belongs in framework guidance.

**Evidence / time summary**
- (1) **Observed / Current** at a high level via Answer Once docs and app skills
- (2) **Observed / Current** via `custom/.devin/skills/`
- (3) **Observed / Historical / Proposed experiments** for the prompt corpora and debugging notes, but the editorial meaning is partly **inferred**

**Cautions**
- High risk of over-claiming app experiment outcomes. Jason's Hikes and Art Mojo clearly exist as prompt/build-study material; do not imply they are delivered applications unless separately verified.
- "Guided demo" references are supportable only insofar as the `d_*` skills and demo surfaces exist.

**Stronger incidents / anchors to add**
- current `ao_*` and `d_*` skill inventory
- `JASONS-HIKES-REQUIREMENTS.md` / `ART-MOJO-REQUIREMENTS.md`
- debugging-notes entries explicitly tied to Jason's Hikes

**Owner-only questions**
- How public do you want the experimentation thread (Jason's Hikes / Art Mojo) to be in the journal?

---

## KJ-10 — The skills we killed, folded or outgrew

**Core thesis**
Skill evolution includes removal, folding, and invalidation when the product or
knowledge model changes.

**Claim clusters**
1. Some directions were tied to CIL-era assumptions.
2. Some ideas were Workbench-centered and died with that product center.
3. Some narrower scopes were absorbed into broader skills.

**Evidence / time summary**
- (1) **Observed / Historical / Retired** via CIL retirement and archived plans
- (2) **Observed / Historical / Retired** via `0019` and archived plans
- (3) **Observed / Historical+Current** in developer-lifecycle custom-page folded into `spine-new-app`

**Cautions**
- Strong article, but it needs careful naming so historical proposals are not mistaken for delivered skills.
- Good place to distinguish retired, proposed-only, and folded scopes.

**Stronger incidents / anchors to add**
- `0019-sunset-cortex-portal-workbench`
- archived MCP / Workbench plan docs
- developer lifecycle phase 4 custom-page fold-in

**Owner-only questions**
- None required.

---

## KJ-11 — What to steal for your own agent stack

**Core thesis**
The transferable lesson is not Spine's exact skill catalog but the pattern for
recognizing when a recurring job deserves stabilization.

**Claim clusters**
1. Recurring jobs can be identified by repeated explanation/correction/reconstruction work.
2. Skills should define purpose, prerequisites, sources, quality bar, and stopping conditions.
3. Jason's Hikes / Art Mojo / Factory illustrate how build feedback informs future framework evolution.
4. The goal is to improve the conditions of the next build, not just emit more code.

**Evidence / time summary**
- (1) **Inferred / Current** strong synthesis from all skills work
- (2) **Inferred / Current** but consistent with actual skill shapes
- (3) Jason's Hikes / Art Mojo = **Observed / Historical experiments**; Factory = **Observed / Proposed**
- (4) **Asserted+Inferred / Current** — philosophically aligned, not repo-provable as a direct quote unless sourced elsewhere

**Cautions**
- This is a synthesis article and therefore one of the higher-risk pieces for narrative overreach.
- Keep Factory clearly proposed.
- Do not imply Jason's Hikes / Art Mojo produced validated generalized conclusions beyond what the artifacts support.

**Stronger incidents / anchors to add**
- build-prompt documents for Jason's Hikes and Art Mojo
- current app-skill inventory
- roadmap wave summary from `editorial-roadmap-agentic-journeys.md`

**Owner-only questions**
- Is "improve the conditions of the next build" your preferred public formulation, or should it be phrased differently?

---

## 4. Cross-cutting corrections I recommend before the next narrative pass

1. **Keep Factory explicitly proposed.** Current repo state does not show a delivered `custom/apps/factory/` app.
2. **Mark personal biography as asserted.** Especially support/operations years, original motivations, and timing of realizations.
3. **Differentiate current skill inventory from historical/planned skill surfaces.** Current monorepo-local skills are fewer than the broader journal narrative may imply.
4. **Do not let archived plans pose as delivered capability.** Developer-lifecycle and build prompts are rich evidence, but they mix delivered, pending dry-walk, and purely proposed states.
5. **Support broad synthesis with concrete scars.** The strongest recurring sources for this are:
   - docs realignment baseline findings,
   - debugging-notes incidents,
   - environment-ladder decision,
   - skill-canonical-source drift evidence,
   - sunset / retired-app cleanup,
   - schema-stamp invariants,
   - admin-data-only doctrine.
6. **Treat the public docs URL in the zip README as unverified in this pass.** I did not establish it from repo evidence.

## 5. Missing evidence I would still like to mine in a later pass

- more direct archived references to the November CIL redesign framing
- more line-anchored evidence for release-provenance language in the KJ shipping article
- direct evidence for any specific "four-question" framing if that is to remain in the prose
- more exact support for personal-sequence claims if the owner wants those treated as more than asserted recollection

## 6. Recommended next step

Send these packets to the narrative reconstruction pass with two explicit rules:

1. **Do not flatten all uncertain material into weaker prose.** Preserve strong stories where they are supportable.
2. **Where the repo cannot fully prove the point, classify rather than bluff.** Use owner-confirmed recollection, explicit historical framing, or narrower wording.

This should make the owner review smaller and sharper: a targeted question set,
not a memory-intensive proofread of the whole journal.
