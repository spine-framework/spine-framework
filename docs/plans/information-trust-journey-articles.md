---
title: "Plan — Journey Series C: The Information Trust Journey"
status: proposed
kind: plan
class: point-in-time
describes:
  npm_version: "0.10.4"
  commit: "e209bc2b"
provenance:
  - { kind: human, ref: "Owner direction, 2026-11-27 session: create a third article series about what information turned out to be useful for building better, what information was not useful, and why we needed a way to keep knowledge current and trusted", label: asserted }
  - { kind: human, ref: "Owner direction, 2026-11-27 session: this series should complement both The Spine Journey and the Skills Journey, not repeat them", label: asserted }
  - { kind: doc, ref: "docs/agents/epistemic-layering.md; .framework/decisions/0018-docs-and-skills-lock-step.md; docs/archive/0.7.0/docs-skills-realignment.md; docs/agents/debugging-notes.md", label: observed }
---

# Plan — information, trust, and freshness article series

This plan is the companion to:
- `docs/plans/build-prompts/THE-SPINE-JOURNEY-BUILD.md`
- `docs/plans/skills-journey-articles.md`

Those two series tell:
- the broad human journey from "build me a thing" to context, decisions,
  guides, learnings, and skills;
- the reusable jobs the agent eventually needed help with.

This series tells a different but equally important story:

> We learned that not all information helps an agent build better. Some
> information sharpens judgment. Some information creates false confidence. And
> once we knew the difference, we needed a way to keep the useful knowledge
> current and trusted.

This is the knowledge-quality series.

---

## 0. How to read this plan

- This is a **story plan**, not a docs spec.
- The main question is not "what documentation do we have?"
- The main question is:

  **What kinds of information actually improved outcomes, which kinds did not,
  and how did we learn to separate them?**

- The series should move from broad lessons about information quality into
  Spine-specific knowledge systems: observed / asserted / inferred,
  provenance, re-verification, decision records, debugging notes, and the
  difference between live truth and historical narrative.
- The best entries should feel like hard-earned epistemic discipline, not
  abstract knowledge management theory.

---

## 1. Thesis

The information/trust series is the story of discovering that **better context
is not the same thing as better knowledge**.

At first, it was tempting to think that more information would automatically
improve the agent's work. In practice, we learned a more painful distinction:

- some information was **useful because it was current, scoped, and tied to a
  real source of truth**;
- some information was **harmful because it was stale, generated, duplicated,
  orphaned from evidence, or phrased with more certainty than it deserved**.

From there came the deeper lesson:

> A system using agents needs not just context, but a discipline for deciding
> what to trust, what to recompute, what to archive, and what to treat as
> commentary rather than truth.

That discipline became one of the defining pieces of Spine.

### Shared editorial tone and numbering

- Series code: `IT` (**Information Trust Journey**).
- Companion series: `SJ` (**Spine Journey**) and `KJ` (**Skills Journey**).
- Use local article IDs in this series: `IT-01`, `IT-02`, …
- Keep the trilogy voice consistent: readable first, incident-led, precise,
  warm but unsentimental, and understandable to a technical reader who does not
  know Spine.

---

## 2. What this series is about

This series should answer three big questions:

### 2.1 What information actually helped the agent build better?
Examples:
- code itself,
- deterministic tests and fixtures,
- current migration files,
- current instruction-book pages with provenance,
- decision records explaining non-obvious constraints,
- debugging notes tied to repeated scars,
- release/runbook knowledge with clear ownership.

### 2.2 What information sounded useful but wasn't trustworthy enough?
Examples:
- stale summaries,
- drifted docs,
- duplicated skill copies,
- generated artifacts mistaken for primary truth,
- assumptions about live state based only on files,
- historical plans treated like current contract,
- broad "memory" with no freshness or warrant.

### 2.3 How do you keep the useful knowledge current?
Examples:
- provenance anchors,
- `docs-sync`,
- `docs:lint`,
- `docs:release-check`,
- `docs:retention-check`,
- decision-record validation,
- fixtures proving behavior against real artifacts,
- a discipline of correcting, archiving, or deleting instead of hand-waving.

---

## 3. The central distinction

The series should keep returning to one core distinction:

### Useful information
Information that improves action because it has:
- a clear source,
- a known scope,
- a freshness story,
- a reason to be trusted,
- and a place in the workflow.

### Dangerous information
Information that harms action because it:
- sounds authoritative without warrant,
- is stale but unlabeled,
- was generated and then curated as if it were truth,
- duplicates another source and drifts,
- describes intended state while live state has drifted,
- or preserves old assumptions longer than the code preserves them.

A good recurring phrase for the series is:

> The problem wasn't only missing information. It was information with the wrong
> epistemic shape.

---

## 4. The strongest general lesson

The broadest portable lesson is this:

> Agents do not merely need context. They need **warranted context**.

That idea should be unpacked for readers who are not inside Spine using plain
language first, then Spine's actual vocabulary:
- observed,
- asserted,
- inferred.

The series should show that this was not philosophical ornament; it was a
practical response to repeated errors. <ref not for publication; planning only>

---

## 5. Article model

Every article in this series should follow the same shape:

1. **The information problem**
   - what kind of information we thought would help
2. **What actually happened**
   - where it succeeded or misled us
3. **The general lesson**
   - what builders using agents should learn
4. **What Spine changed**
   - doctrine, docs, tests, decision records, release checks, or process
5. **What became trusted, and what was demoted**
   - source of truth vs commentary vs archive
6. **Builder takeaway**
   - what someone should do in their own system

Begin with incidents, not abstractions.

---

## 6. Series structure

Organize the series in four movements.

### Movement I — More information is not automatically better
This establishes the problem.

### Movement II — We learned which information actually mattered
This identifies useful knowledge types.

### Movement III — We learned which information lied to us
This identifies misleading knowledge types.

### Movement IV — We built trust-maintenance into the system
This explains freshness, provenance, and enforcement.

---

## 7. Proposed article backlog

### IT-01 — **When more context stopped helping**

**Purpose**
Open the series by challenging the naive belief that the answer was always "feed
more context to the agent."

**General lesson**
More information only helps if it reduces uncertainty in a trustworthy way.
Otherwise it increases noise and false confidence.

**Spine expression**
This is the prelude to epistemic layering and the eventual rejection of vague
"memory" as enough.

**Likely source anchors**
- `docs/agents/epistemic-layering.md`
- `docs/archive/2026-07-28/spine-framework-mcp-and-skills-plan.md`

---

### IT-02 — **What turned out to be genuinely useful information**

**Purpose**
Name the information that actually improved outcomes.

**General lesson**
Useful information is usually:
- close to execution,
- scoped to the task,
- source-linked,
- and easy to verify.

**Spine expression**
Highlight the strongest truth sources:
- code,
- tests,
- fixtures,
- current docs with `source_files`,
- current decision records,
- current runbooks.

**Likely source anchors**
- `docs/agents/epistemic-layering.md`
- `.framework/src/instructions/README.md`
- `docs/agents/debugging-notes.md`

---

### IT-03 — **What looked useful but kept misleading us**

**Purpose**
Make the dangerous knowledge shapes vivid.

**General lesson**
The most dangerous information is not obviously wrong information. It is stale,
confident, plausible information.

**Spine expression**
Examples:
- stale session summaries,
- unverified second doc trees,
- duplicated skills drifting apart,
- generated outputs treated like maintained truth,
- intended state mistaken for live state.

**Likely source anchors**
- `docs/agents/epistemic-layering.md`
- `docs/archive/0.7.0/docs-skills-realignment.md`
- `.framework/decisions/0021-skill-canonical-sources.md`

---

### IT-04 — **Why generated artifacts are terrible authorities**

**Purpose**
Explain the repo's rule that generated artifacts are never sources of truth.

**General lesson**
Anything regenerable should be recomputed, not lovingly curated into a false
knowledge layer.

**Spine expression**
This is a direct doctrine in epistemic layering and connects to retired CIL-era
memory assumptions.

**Likely source anchors**
- `docs/agents/epistemic-layering.md`
- `docs/archive/0.7.0/docs-skills-realignment.md`

---

### IT-05 — **The difference between what the file says and what reality says**

**Purpose**
Show that truth can drift between code/migrations/docs and live state.

**General lesson**
In systems work, declared state and live state often diverge. Builders need a
habit of checking reality, not only reading declarations.

**Spine expression**
Examples from debugging notes:
- `embeddings.updated_at` drift,
- manifest/tracking surprises,
- staging/build artifacts vs fresh clone,
- RLS/explicit filter interactions.

**Likely source anchors**
- `docs/agents/debugging-notes.md`
- `docs/agents/epistemic-layering.md`

---

### IT-06 — **Why we needed observed, asserted, and inferred**

**Purpose**
Introduce Spine's actual vocabulary after the reader already feels the problem.

**General lesson**
A useful knowledge system must distinguish:
- what was directly verified,
- what someone stated,
- what we reconstructed.

**Spine expression**
This is the heart of epistemic layering.

**Likely source anchors**
- `docs/agents/epistemic-layering.md`

---

### IT-07 — **The docs were not just stale — they were epistemically broken**

**Purpose**
Tell the story behind docs/skills realignment.

**General lesson**
Documentation quality is not about volume. It is about whether each page has a
credible relationship to truth.

**Spine expression**
- provenance anchors,
- living vs point-in-time vs gone,
- affected-page re-verification,
- the end of the "third state" where docs were neither current nor archived.

**Likely source anchors**
- `.framework/decisions/0018-docs-and-skills-lock-step.md`
- `docs/archive/0.7.0/docs-skills-realignment.md`

---

### IT-08 — **Why we had to make freshness enforceable**

**Purpose**
Show that keeping knowledge trusted requires machinery, but only the minimum
necessary machinery.

**General lesson**
If freshness is optional, stale knowledge accumulates until nobody knows what to
trust.

**Spine expression**
- `docs-sync`,
- `docs:lint`,
- `docs:release-check`,
- `docs:retention-check`,
- decision validation,
- version stamping.

**Likely source anchors**
- `.framework/decisions/0018-docs-and-skills-lock-step.md`
- `.devin/skills/docs-sync/SKILL.md`
- `docs/plans/developer-lifecycle.md`

---

### IT-09 — **Canonical sources beat duplicated helpfulness**

**Purpose**
Explain why duplicated docs/skills are often worse than a thinner canonical
source.

**General lesson**
A duplicated explanation that seems convenient today becomes a drift generator
later.

**Spine expression**
- one canonical skill source,
- pointer stubs,
- the instruction book winning over older parallel trees.

**Likely source anchors**
- `.framework/decisions/0021-skill-canonical-sources.md`
- `docs/README.md`
- `docs/archive/0.7.0/docs-skills-realignment.md`

---

### IT-10 — **The debugging notes became one of the most honest knowledge layers**

**Purpose**
Show how scar tissue becomes high-value knowledge when captured properly.

**General lesson**
Some of the best information in an agentic system is not generic doctrine but
specific, repeated, painful surprises.

**Spine expression**
`docs/agents/debugging-notes.md` as a compact record of recurring pitfalls:
what went wrong, what not to assume, what to check first.

**Likely source anchors**
- `docs/agents/debugging-notes.md`

---

### IT-11 — **How to design a trusted information layer for agents**

**Purpose**
Close the series with the generalizable pattern.

**General lesson**
A good agent knowledge environment needs:
- current truth sources,
- explicit historical rationale,
- separation of live docs from archives,
- clear ownership,
- and mechanisms that force re-verification when source truth moves.

**Spine expression**
Summarize the full system without drowning the reader in repo details.

---

## 8. What information categories the series should explicitly sort

The series should explicitly sort information into categories like these.

### High-trust / high-value
- source code,
- current migrations,
- tests tied to behavior,
- fixture runs,
- current docs with provenance,
- accepted decision records,
- debugging notes rooted in repeated real failures,
- release/runbook knowledge with clear ownership.

### Medium-trust / useful with care
- asserted narrative,
- handoff notes,
- point-in-time plans,
- archived audits,
- proposal-stage decisions.

### Low-trust / dangerous if treated as truth
- generated summaries,
- drifted parallel doc trees,
- duplicated skill copies,
- historical plans mistaken for current contract,
- guessed live state,
- stale comments that sound authoritative.

That categorization should stay readable; do not make it feel like a formal
compliance matrix.

---

## 9. Relationship to the other two series

### The Spine Journey asks:
How did the builder's relationship to the agent evolve?

### The Skills Journey asks:
What recurring jobs became reusable procedures?

### This Information/Trust series asks:
What kinds of knowledge actually improved the agent's work, what kinds caused
false confidence, and how do you keep the good knowledge trustworthy over time?

That makes this third series the **epistemic companion** to the other two.

---

## 10. Constraints

- Do **not** let this become generic PKM / knowledge-management content.
- Do **not** write it as a docs-process retrospective only.
- Do **not** over-philosophize; every lesson needs a concrete incident or repo
  artifact behind it.
- Do **not** imply that freshness requires maximal bureaucracy. The repo's own
  lesson is smaller contracts with stronger enforcement.
- Do **not** hide the fact that some knowledge systems were retired because they
  rotted.
- Do **not** flatten everything into "docs good, stale docs bad." The real
  lesson is subtler: **different information deserves different trust.**

---

## 11. Acceptance criteria

This plan is successful if it leads to a series that:

1. Clearly distinguishes useful information from merely available information.
2. Explains why some context helped and some context harmed.
3. Makes observed/asserted/inferred understandable to outsiders.
4. Shows that freshness and trust had to be designed, not assumed.
5. Feels complementary to The Spine Journey and the Skills Journey rather than
   repetitive.
6. Gives builders outside Spine a practical mental model for agent-facing
   knowledge quality.

---

## 12. Definition of success

A reader should finish this series thinking:

- I understand why more information is not automatically better for an agent.
- I know what makes one kind of context trustworthy and another kind risky.
- I understand why current code, tests, fixtures, and provenance matter more
  than vague memory.
- I see how to build a knowledge layer that stays useful instead of slowly
  turning into a source of confident mistakes.
