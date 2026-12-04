---
title: "Build prompt — Journey Series A: The Spine Journey"
status: active
kind: plan
class: point-in-time
describes:
  npm_version: "0.10.4"
  commit: "e209bc2b"
provenance:
  - { kind: human, ref: "Owner direction, 2026-11-27 session: capture The Spine Journey as a broad-to-granular story that begins with building 'a thing' with agentic AI, then moves through context, decisions, guides, learnings, and finally the skills we discovered we needed", label: asserted }
  - { kind: human, ref: "Owner direction, 2026-11-27 session: the story must not end after the early principle articles; it should pivot into the recurring jobs the agent needed help with, abstracted from Spine into general agent capabilities", label: asserted }
  - { kind: doc, ref: "docs/agents/epistemic-layering.md; .framework/decisions/0017-sophisticated-simplicity.md; .framework/decisions/0018-docs-and-skills-lock-step.md; .framework/decisions/0021-skill-canonical-sources.md; docs/plans/developer-lifecycle.md", label: observed }
---

# The Spine Journey — build prompt

You are Devin, working in the **spine-ia monorepo**. Your task is to turn the
origin and evolution of Spine Framework into a readable, human journey story:
not a changelog, not a doctrine dump, and not a repo-internal memo, but a
series a smart **vibe coder** could read and genuinely follow.

The series begins with a personal origin:

> I started with the idea to build "a thing" and to use agentic AI to do it.
> I was essentially the developer, extended by AI. Then I started pushing for
> more — not just code output, but an understanding of what caused that output.
> That led to context, then decision history, then guides, learnings, and
> eventually skills.

That arc is the backbone. Protect it.

---

## 1. Core thesis

The series must tell this story clearly:

1. At first, AI is a **developer extension**.
2. Then the developer realizes code quality is downstream of the surrounding
   **knowledge environment**.
3. Then the developer realizes raw context is still not enough; the agent also
   needs **history, intent, rules, and procedures**.
4. Then the recurring jobs become visible.
5. Then those jobs harden into **skills**.

This is not merely the story of a framework being built. It is the story of a
builder discovering, step by step, what an agent actually needs in order to
work well.

The crucial transition line, stated in your own words, should be something like:

> We started by teaching the agent about the codebase. Eventually we realized
> we also had to teach it the jobs.

---

## 2. Audience and tone

Primary audience:
- builders using AI agents as leverage,
- vibe coders moving from prompting to systems thinking,
- technical founders / solo developers / agencies,
- developers curious about how to make agentic workflows actually reliable.

Tone requirements:
- **Readable first.** Prefer human language before repo language.
- **Natural, not academic.** The reader should feel led through a real journey.
- **Precise, not fluffy.** Every principle must land in a real incident,
  artifact, or change.
- **Warm but unsentimental.** The value comes from scars, not hype.
- **Never assume the reader knows Spine.** Introduce framework terms only after
  the general lesson is clear.

The test: a strong technical generalist with no Spine context should still be
able to follow the story and pull useful lessons from it.

### Series code and companion tracks

- Series code: `SJ` (**Spine Journey**).
- Companion series: `KJ` (**Skills Journey**) and `IT` (**Information Trust
  Journey**).
- Use local article IDs in this series: `SJ-01`, `SJ-02`, … so the trilogy can
  cross-reference cleanly without pretending it is one long undifferentiated
  list.

---

## 3. Narrative rules

### 3.1 The series is a journey, not a taxonomy

Do **not** structure it as:
- here are all our principles,
- here are all our docs,
- here are all our skills.

Instead structure it as discovery:
- what we wanted,
- what went wrong,
- what that revealed,
- what we changed,
- what larger lesson survived.

### 3.2 Every article must move through three layers

Each entry should move in this order:
1. **General lesson** — what anyone building with agents can learn.
2. **Spine manifestation** — how that lesson showed up in Spine Framework.
3. **Concrete scar / artifact** — the decision, bug, migration, workflow,
   skill, or removal that made the lesson real.

### 3.3 The early principle articles are a ramp, not the ending

The first stretch of the series should cover the broad lessons:
- AI as extension,
- context,
- decision history,
- truth vs commentary,
- simplicity,
- boundaries.

But the series must **not** end there.

Those articles are the **pivot** into the second half:
- the recurring jobs the agent kept failing at,
- the realization that the agent needed not only knowledge but procedure,
- the skills that emerged as answers to those repeated needs.

### 3.4 Skills are consequences, not features

Never present skills as "cool things we built."

Present them as:
- repeated failure mode,
- repeated missing capability,
- repeated job,
- distilled procedure,
- named skill.

The framing is:

> We didn't invent skills because skills are cool. We invented them because the
> same missing capability kept showing up.

---

## 4. Series shape

Build the story in **five acts**.

### Act I — AI as developer extension

Tell the early story:
- wanting to build a thing,
- using agentic AI as leverage,
- acting as the human developer extended by the machine.

Goal: make the reader feel the original optimism.

### Act II — Output quality is downstream of context

Show the next discovery:
- the problem was not just generating code,
- it was whether the agent could see enough,
- and whether the surrounding codebase preserved enough meaning.

This is where context enters the story.

### Act III — Context alone is not enough

This is the key hinge.

Show the escalation:
- context helps,
- but raw context still misses intent,
- historical decisions matter,
- prior learnings matter,
- stale docs are dangerous,
- repeated patterns must be named.

This is where decision history, guides, learnings, and truth-maintenance enter.

### Act IV — We realized the agent needed jobs, not just knowledge

This act is the bridge into the skills journey.

Move from:
- the agent knows more,

to:
- the agent still needs to know what kind of task it is performing.

This act should surface the recurring needs in general terms:
- we needed the agent to orient,
- we needed it to capture why,
- we needed it to keep guidance honest,
- we needed it to install and join cold,
- we needed it to ship with discipline,
- we needed it to operate live systems,
- we needed it to diagnose drift.

### Act V — The skills we discovered we needed

This act turns recurring jobs into named capabilities.

It should feel like an earned payoff: the environment taught us what reusable
procedures the agent actually needed.

---

## 5. Article backlog

Plan the series as two connected tracks.

### Track A — The Spine Journey (broad-to-granular)

#### SJ-01 — **From "build me a thing" to "teach the machine why"**
- the origin story,
- AI as extension,
- the first shift from output to causes.

#### SJ-02 — **Memory is not enough**
- general lesson: agents need warrant, not just recall,
- Spine expression: observed / asserted / inferred,
- artifact: epistemic layering.

#### SJ-03 — **A framework needs a border**
- general lesson: shared systems need hard ownership boundaries,
- Spine expression: core vs custom,
- artifact: upgrade safety doctrine.

#### SJ-04 — **If the path is shared, it must be canonical**
- general lesson: critical shared behavior cannot fork per app,
- Spine expression: admin-data,
- artifact: runtime CRUD doctrine.

#### SJ-05 — **Context wasn't enough**
- general lesson: information without intent still fails,
- Spine expression: decision records, docs, learned constraints,
- artifact: the docs/skills realignment and the knowledge contract.

#### SJ-06 — **The docs were lying**
- general lesson: stale guidance is active misinformation,
- Spine expression: provenance anchors and re-verification,
- artifact: docs-sync, docs lint, release checks.

#### SJ-07 — **Simplicity had to become a rule**
- general lesson: complexity accumulates unless simplicity is explicit,
- Spine expression: sophisticated simplicity,
- artifact: decision 0017 and reduced process machinery.

#### SJ-08 — **The agent didn't just need context — it needed jobs**
- the hinge article,
- moves from principles into the skill-discovery arc.

### Track B — Companion series references

- `KJ-*` lives in `docs/plans/skills-journey-articles.md`.
- `IT-*` lives in `docs/plans/information-trust-journey-articles.md`.
- The Spine Journey should point into those series at the hinge moments; it
  should not duplicate their full backlogs.

---

## 6. What must appear in the Spine Journey

The Spine Journey must explicitly show the evolution through these layers:

1. **Code outcome**
2. **Context around code**
3. **Decision history**
4. **Guides and learnings**
5. **Knowledge truth-maintenance**
6. **Named jobs the agent needed help with**
7. **Skills**

Make it obvious that each new layer emerged because the prior one was
insufficient.

---

## 7. Source material that should shape the story

Use the repo's strongest existing truth sources and "why" sources:

- `docs/agents/epistemic-layering.md`
- `.framework/src/instructions/concepts/spine-way.md`
- `.framework/src/instructions/concepts/core-vs-custom.md`
- `.framework/src/instructions/guide/03-domain-model.md`
- `.framework/decisions/0001-admin-data-only.md`
- `.framework/decisions/0011-applied-migration-correction-065.md`
- `.framework/decisions/0013-stamped-schema-snapshots.md`
- `.framework/decisions/0017-sophisticated-simplicity.md`
- `.framework/decisions/0018-docs-and-skills-lock-step.md`
- `.framework/decisions/0019-sunset-cortex-portal-workbench.md`
- `.framework/decisions/0020-open-security-surface.md`
- `.framework/decisions/0021-skill-canonical-sources.md`
- `.framework/decisions/0023-environment-ladder-in-agents-md.md`
- `.framework/decisions/0024-versioning-policy.md`
- `.framework/decisions/0031-admin-data-canonical-data.md`
- `.framework/decisions/0032-system-column-write-model.md`
- `.framework/decisions/0033-atomic-mutation-doctrine.md`
- `docs/plans/developer-lifecycle.md`
- `docs/archive/0.7.0/docs-skills-realignment.md`
- `docs/archive/2026-07-28/spine-framework-mcp-and-skills-plan.md`
- `docs/archive/0.6.1/plans/spine-workbench-mcp-and-skills.md`

You are not required to cite all of them in a single article, but the series
must clearly reflect the lessons they record.

---

## 8. Writing rules for each article

Every article should answer, plainly:

1. **What were we trying to do?**
2. **What kept going wrong or feeling insufficient?**
3. **What general lesson emerged?**
4. **What changed in Spine because of that lesson?**
5. **What should a builder using agents do differently tomorrow?**

### Required structure per article

- Cold open (incident, frustration, contradiction, or turning point)
- General lesson
- How it showed up in Spine
- What changed (artifact / workflow / skill / decision / removal)
- Builder takeaway
- What remains unresolved

Do not skip the unresolved section. Open edges increase credibility.

---

## 9. Constraints

- Do **not** write the series as internal repo archaeology.
- Do **not** assume the reader knows Spine terminology.
- Do **not** make the series a tutorial for using specific current tools.
- Do **not** let the series become a generic AI manifesto divorced from real
  technical incidents.
- Do **not** end before the shift into skills.
- Do **not** treat every skill as equally important. Favor the skills that
  reveal the deepest recurring agent needs.

---

## 10. Deliverables

Produce a durable editorial package, not just a vague direction.

Minimum expected outputs:

1. A **series thesis** in 1–2 strong paragraphs.
2. A **five-act narrative map**.
3. A **table of contents** for the Spine Journey articles.
4. A short **purpose statement** for each article.
5. A clear **pivot note** marking where the broad journey moves into the skill
   journey.
6. A companion pointer to the separate **skills journey plan**.

Optional but encouraged:
- sample opening lines,
- sample recurring phrases or framing language,
- a glossary of terms that need plain-language introductions.

---

## 11. Acceptance criteria

This prompt is successful only if it would lead a future writing session to
produce a series that:

1. Reads like a real journey from developer-extension AI to agent-aware
   framework design.
2. Works for readers who do **not** already know Spine.
3. Shows the escalation from code output → context → decision history → guides
   and learnings → skills.
4. Treats the first broad principle articles as a ramp, not the ending.
5. Naturally pivots into the repeated jobs the agent needed help with.
6. Makes it obvious that skills are solutions to recurring failures, not shiny
   add-ons.
7. Feels legible to vibe coders without becoming shallow.

---

## 12. Definition of success

A reader should finish the series feeling:

- I understand how a builder's relationship to the agent evolved.
- I understand why a codebase needed context, decisions, guides, and truth
  maintenance.
- I understand why that still was not enough.
- I understand why recurring jobs turned into skills.
- I can apply the same thinking in my own agent-assisted project, even if I
  never use Spine.
