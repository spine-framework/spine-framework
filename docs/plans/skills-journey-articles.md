---
title: "Plan — Journey Series B: The Skills Journey"
status: proposed
kind: plan
class: point-in-time
describes:
  npm_version: "0.10.4"
  commit: "e209bc2b"
provenance:
  - { kind: human, ref: "Owner direction, 2026-11-27 session: create a separate plan for the skills journey articles — the story should focus on the jobs we discovered the agent needed to do, abstracted from Spine into general capabilities", label: asserted }
  - { kind: human, ref: "Owner direction, 2026-11-27 session: include the skills we created, updated, and removed, their purpose, and what led us to create them in the first place", label: asserted }
  - { kind: doc, ref: "docs/plans/developer-lifecycle.md; docs/archive/0.7.0/docs-skills-realignment.md; .framework/decisions/0021-skill-canonical-sources.md; .devin/skills/decision-capture/SKILL.md; .devin/skills/docs-sync/SKILL.md; .devin/skills/release/SKILL.md; .devin/skills/spine_schema_validate/SKILL.md", label: observed }
---

# Plan — skills journey article series

This plan is the companion to `docs/plans/build-prompts/THE-SPINE-JOURNEY-BUILD.md`.
That prompt tells the broad story of how building with agentic AI evolved from
"help me write code" into a need for context, decisions, guides, learnings, and
finally reusable procedures. This file picks up at the pivot:

> We started by teaching the agent about the codebase. Eventually we realized
> we also had to teach it the jobs.

The purpose of this plan is to map those jobs into a second article track:
a skills journey. The series should be understandable to anyone building with
agents, while still showing the concrete Spine skills, updates, and removals
that made the lessons real.

---

## 0. How to read this plan

- This is a **story plan**, not a product spec.
- The unit of explanation is **need → recurring failure mode → capability →
  Spine skill / artifact**.
- The broad journey comes first in the companion prompt; this plan assumes the
  reader already understands the move from output to context to history.
- The goal is not to document every skill equally. The goal is to reveal the
  **jobs the agent kept needing help with**.
- The best articles will read as: "we needed the agent to do X" first, and only
  then "in Spine, that became skill Y."

---

## 1. Thesis

The skills journey is the story of discovering that knowledge alone was not
sufficient. Even after the codebase carried more context, the agent still kept
running into the same kinds of work:

- orienting,
- deciding where changes belong,
- preserving why,
- keeping guidance honest,
- installing and joining cold,
- shipping without freelancing,
- operating live systems,
- diagnosing drift.

At that point the important insight was no longer "the agent needs more
information."

It was:

> The agent needs named jobs with reusable procedures.

Skills are therefore not side features. They are the durable shape of repeated
needs.

### Shared editorial tone and numbering

- Series code: `KJ` (**Skills Journey**).
- Companion series: `SJ` (**Spine Journey**) and `IT` (**Information Trust
  Journey**).
- Use local article IDs in this series: `KJ-01`, `KJ-02`, …
- Keep the trilogy voice consistent: readable first, incident-led, precise,
  warm but unsentimental, and legible to a technical reader who does not know
  Spine.

---

## 2. The article model

Every skills article should use the same narrative structure:

1. **The job** — what we kept needing the agent to do.
2. **Why generic prompting/context was not enough.**
3. **What failure kept recurring.**
4. **The general capability this implies.**
5. **What Spine called it** (skill, rule, or procedure).
6. **What changed after we encoded it.**
7. **What builders can copy without adopting Spine.**

Do not begin with the skill name.

Begin with:
- "We needed the agent to orient before editing."
- "We needed the agent to preserve consequential decisions."
- "We needed the agent to stop at staging, not improvise a release."

Only after the need is felt should the skill name appear.

---

## 3. The capability ladder

This is the macro structure for the series.

### Capability 1 — We needed the agent to orient

**General problem**
A strong model can still make weak changes if it starts acting before it has a
mental map of the system.

**Recurring failure mode**
- re-implementing existing primitives,
- making changes in the wrong layer,
- treating custom code as if it were core,
- missing the core-vs-custom boundary.

**Spine expression**
- `spine-architect`
- orientation docs
- the instruction book becoming canonical

**Key source anchors**
- `.framework/templates/agent/skills/spine-architect/SKILL.md`
- `.framework/src/instructions/README.md`
- `.framework/src/instructions/concepts/spine-way.md`
- `.framework/src/instructions/concepts/core-vs-custom.md`
- `.framework/src/instructions/guide/03-domain-model.md`
- `.framework/decisions/0021-skill-canonical-sources.md`

**Article angle**
"Before we needed a better coding agent, we needed an agent that knew where it
was standing."

---

### Capability 2 — We needed the agent to preserve why

**General problem**
Code diffs capture what changed, not why the losing alternative lost or why a
constraint exists.

**Recurring failure mode**
- abandoned approaches repeated,
- hidden invariants rediscovered,
- consequential tradeoffs evaporating into chat logs.

**Spine expression**
- `decision-capture`
- git-native decision records
- a first-class place for invariants, rejected alternatives, and workarounds

**Key source anchors**
- `.devin/skills/decision-capture/SKILL.md`
- `.framework/src/instructions/concepts/decision-records.md`
- `.framework/tests/unit/decision-records.test.ts`
- `custom/tests/decision-records.test.ts`

**Article angle**
"We needed the agent to leave behind more than code. We needed it to leave
behind reasons."

---

### Capability 3 — We needed the agent to keep guidance honest

**General problem**
A doc that sounds authoritative but has drifted from reality is worse than no
doc at all.

**Recurring failure mode**
- stale docs teaching bugs,
- skills pointing at moved files and dead commands,
- duplicated guidance drifting out of sync.

**Spine expression**
- `docs-sync`
- docs/skills realignment
- provenance anchors
- release-time verification

**Key source anchors**
- `.devin/skills/docs-sync/SKILL.md`
- `.framework/decisions/0018-docs-and-skills-lock-step.md`
- `docs/archive/0.7.0/docs-skills-realignment.md`
- `.framework/decisions/0021-skill-canonical-sources.md`

**Article angle**
"The agent didn't just need documentation. It needed documentation that could
still be trusted."

---

### Capability 4 — We needed the agent to install and join cold

**General problem**
A system that only makes sense to a warm insider is hostile to both new humans
and new agents.

**Recurring failure mode**
- setup ambiguity,
- hidden prerequisites,
- confusing first-run paths,
- a cold agent failing before any real work begins.

**Spine expression**
- `spine-install`
- join-an-existing-project flow
- clearer install/orient docs

**Key source anchors**
- `docs/plans/developer-lifecycle.md` (Phase 4)
- `.framework/templates/agent/skills/spine-install/SKILL.md`
- `.framework/src/instructions/guide/01-install-and-first-run.md`
- `.framework/src/instructions/guide/06-join-an-existing-project.md`

**Article angle**
"If the agent can't get in cleanly, nothing downstream is trustworthy."

---

### Capability 5 — We needed the agent to ship with discipline

**General problem**
Agents are good at continuing; shipping requires knowing where to stop.

**Recurring failure mode**
- ambiguous approval,
- treating staging success as release approval,
- skipping environment-specific checks,
- collapsing build/release/support boundaries.

**Spine expression**
- `spine-ship`
- environment ladder in `AGENTS.md`
- re-scoped `release` skill with explicit handoff after staging GREEN

**Key source anchors**
- `docs/plans/developer-lifecycle.md` (Phase 2)
- `.framework/decisions/0023-environment-ladder-in-agents-md.md`
- `.devin/skills/release/SKILL.md`
- `.framework/templates/agent/skills/spine-ship/SKILL.md`

**Article angle**
"We needed the agent to walk the ladder — and know that the ladder has a human
handoff point."

---

### Capability 6 — We needed the agent to operate live systems methodically

**General problem**
Operating software is a different job from building it. Agents need a runbook,
not confidence.

**Recurring failure mode**
- weak health checks,
- unclear recovery steps,
- key rotation ambiguity,
- vague escalation.

**Spine expression**
- `spine-operate`
- operate-stage docs
- recovery / monitoring / staff-onboarding runbooks

**Key source anchors**
- `docs/plans/developer-lifecycle.md` (Phase 3)
- `.framework/templates/agent/skills/spine-operate/SKILL.md`
- `.framework/src/instructions/operations/recovery.md`
- `.framework/src/instructions/tasks/rotate-an-api-key.md`
- `.framework/src/instructions/tasks/set-up-monitoring.md`

**Article angle**
"The same agent that helps you build needs a different shape when it's helping
you run the system."

---

### Capability 7 — We needed the agent to diagnose live-vs-intended drift

**General problem**
The hardest bugs are often not missing code but mismatches between intended
behavior and live stamped state.

**Recurring failure mode**
- a type looks right but records still behave wrong,
- validation and permissions differ across old vs new rows,
- engineers confuse authoring a schema with diagnosing drift.

**Spine expression**
- `spine_schema_validate`
- monorepo diagnostic companion to the shipped schema-authoring path
- restamp-awareness

**Key source anchors**
- `.devin/skills/spine_schema_validate/SKILL.md`
- `.framework/decisions/0013-stamped-schema-snapshots.md`
- `.framework/decisions/0021-skill-canonical-sources.md`

**Article angle**
"Sometimes the agent doesn't need to invent a schema. It needs to explain why
reality disagrees with the schema we thought we had."

---

### Capability 8 — We needed app-specific operating rituals

**General problem**
Once the framework-level skills existed, real app workflows still needed thin,
concrete procedures for repeated domain loops.

**Recurring failure mode**
- product demos run inconsistently,
- KB review loops forgotten or done out of order,
- onboarding/install flows improvised each time.

**Spine expression**
- `ao_install`
- `ao_ticket-lifecycle`
- `ao_kb-review`
- `d_run-journey`
- `d_inspect-run`
- `d_reset-run`

**Key source anchors**
- `custom/.devin/skills/ao_install/SKILL.md`
- `custom/.devin/skills/ao_ticket-lifecycle/SKILL.md`
- `custom/.devin/skills/ao_kb-review/SKILL.md`
- `custom/.devin/skills/d_run-journey/SKILL.md`
- `custom/.devin/skills/d_inspect-run/SKILL.md`
- `custom/.devin/skills/d_reset-run/SKILL.md`

**Article angle**
"Once we understood the pattern, we stopped treating app workflows as tribal
knowledge and turned them into teachable rituals."

---

## 4. The skills we created, updated, and removed

This section should become either a dedicated article or a standing appendix
across the series.

### 4.1 Created / introduced as first-class skills

#### `decision-capture`
- **Purpose:** capture consequential engineering why.
- **Need it answered:** we needed the agent to preserve decisions, not just
  edits.
- **What led to it:** important rationale was living in heads and chats.

#### `docs-sync`
- **Purpose:** re-verify docs and skills when their cited truth changes.
- **Need it answered:** we needed the agent to keep guidance honest.
- **What led to it:** the docs audit showed pervasive drift.

#### `spine-ship`
- **Purpose:** walk an environment ladder and stop at the handoff rung.
- **Need it answered:** we needed the agent to ship with discipline.
- **What led to it:** release was too easy to over-continue.

#### `spine-operate`
- **Purpose:** health, access, recovery, escalation.
- **Need it answered:** we needed the agent to operate live systems
  methodically.
- **What led to it:** operate-stage knowledge was fragmented and easy to miss.

#### `spine-install`
- **Purpose:** deterministic first-run and cold-start procedure.
- **Need it answered:** we needed the agent to get into a project reliably.
- **What led to it:** install/orient/build gaps for cold agents.

#### `spine_schema_validate`
- **Purpose:** diagnose live schema/runtimes, not author from scratch.
- **Need it answered:** we needed the agent to explain drift.
- **What led to it:** authoring and diagnosis are distinct jobs.

### 4.2 Updated / re-scoped skills

#### `spine-architect`
- **Update:** became a pointer to the canonical shipped source instead of a
  drifting fork.
- **General lesson:** duplicated guidance eventually lies.

#### `release`
- **Update:** re-scoped into two phases with an explicit handoff after staging
  GREEN.
- **General lesson:** autonomy needs a boundary at release time.

#### `spine-new-app`
- **Update:** absorbed the custom-page flow instead of spawning a new skill.
- **General lesson:** fold in when scope already exists; do not multiply skills
  gratuitously.

#### `spine-new-type` and `spine-schema`
- **Update:** fixed dead `system-admin` examples teaching a silent-deny bug.
- **General lesson:** the docs/skills layer can encode bugs just as effectively
  as code can.

### 4.3 Removed, folded away, or invalidated skill directions

#### CIL-era skill assumptions
- **What changed:** older guidance assumed a different memory/context system.
- **General lesson:** when the underlying knowledge model changes, the skill
  surface must change with it.

#### Proposed `spine-framework-{idea,discovery,initiative,plan,implement}` family
- **What changed:** remained an earlier architectural direction rather than the
  lasting skill surface.
- **General lesson:** not every good-looking architecture survives contact with
  product direction.

#### Proposed `spine-workbench-*` family
- **What changed:** tied to a Workbench-centered phase later invalidated by the
  sunset of Workbench/Portal/Cortex.
- **General lesson:** some skills disappear not because they were wrong in the
  small, but because the surrounding product story changed.

#### Duplicate local copies of shipped skills
- **What changed:** replaced with canonical-source discipline and pointer stubs.
- **General lesson:** two sources of procedural truth is one too many.

---

## 5. Proposed article backlog

This is the recommended article order for the skills journey track.

### KJ-01 — **The moment we realized the agent needed jobs**
The hinge article. Show why context/history still left a gap: the agent needed
reusable procedures for recognizable classes of work.

### KJ-02 — **We needed the agent to orient**
`spine-architect`, the instruction book, the core/custom boundary.

### KJ-03 — **We needed the agent to preserve why**
`decision-capture`, decision records, and the move from chat memory to durable
rationale.

### KJ-04 — **We needed the agent to keep its own guidance honest**
`docs-sync`, provenance, release checks, and why stale procedural knowledge is
especially dangerous.

### KJ-05 — **We needed the agent to get in cold**
`spine-install`, join flows, and what cold-start reliability means.

### KJ-06 — **We needed the agent to know where shipping stops**
`spine-ship`, `release`, environment ladders, and handoff discipline.

### KJ-07 — **We needed the agent to help operate, not just build**
`spine-operate`, recovery, monitoring, and escalation.

### KJ-08 — **We needed the agent to diagnose drift, not just write new things**
`spine_schema_validate` and the schema-stamp lesson.

### KJ-09 — **We needed app rituals, not just framework doctrine**
Answer Once and demo skills as concrete, product-facing procedures.

### KJ-10 — **The skills we killed, folded, or outgrew**
CIL-era assumptions, Workbench-centered plans, duplicate forks, and abandoned
architectural shapes.

### KJ-11 — **What to steal for your own agent stack**
The closing synthesis: capability-first skill design beyond Spine.

---

## 6. What each article must make legible to a non-Spine reader

Every article should leave a reader with:
- the general job the agent needed to perform,
- the reason plain prompting/context did not solve it,
- the shape of a reusable procedure for that job,
- and a practical takeaway they can adapt elsewhere.

The reader should not need to copy Spine's exact skill surface to benefit from
the article.

---

## 7. Relationship to the broad Spine Journey

The two stories should reinforce each other without duplicating too much.

### The Spine Journey track answers:
- How did the builder's relationship to the agent evolve?
- Why were context, decisions, and learnings necessary?
- How did the framework itself harden?

### The Skills Journey track answers:
- Once that evolution happened, what reusable jobs became visible?
- Which ones turned into skills?
- Which skills survived, changed, or were abandoned?

Recommended linkage:
- The broad series should end its first major movement by saying the agent
  needed jobs, not just information.
- The skills series should open from that exact pivot.

---

## 8. Constraints

- Do **not** reduce the skills story to a feature inventory.
- Do **not** present skills as repo-specific magic incantations.
- Do **not** hide removals or abandoned paths; they are part of the real story.
- Do **not** over-index on framework-shipped skills and ignore the app-specific
  ones; use the app skills as proof that the pattern generalized.
- Do **not** let the narrative lose the human thread: each skill exists because
  a repeated pain or ambiguity forced it into existence.

---

## 9. Acceptance criteria

This plan is successful if it leads to a series that:

1. Clearly pivots from "knowledge the agent needed" to "jobs the agent needed
   help with."
2. Explains every major skill as the answer to a repeated capability gap.
3. Includes created, updated, and removed / abandoned skills.
4. Makes sense to readers who are not already inside Spine.
5. Produces practical insights for anyone designing agent workflows.
6. Naturally complements, rather than duplicates, The Spine Journey series.

---

## 10. Definition of success

A reader should finish the skills series thinking:

- I see why reusable agent procedures emerge naturally from repeated work.
- I can distinguish a problem of missing context from a problem of missing job
  structure.
- I understand how one team's concrete skills map to general agent needs.
- I know how to think about skills in my own system: not as shiny features, but
  as durable responses to recurring capability gaps.
