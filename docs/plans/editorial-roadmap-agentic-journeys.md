---
title: "Plan — master editorial roadmap for the agentic journeys trilogy"
status: proposed
kind: plan
class: point-in-time
describes:
  npm_version: "0.10.4"
  commit: "e209bc2b"
provenance:
  - { kind: human, ref: "Owner direction, 2026-11-27 session: merge the three journey plans into a master editorial roadmap and tighten them so they share a consistent naming scheme, tone, and article numbering", label: asserted }
  - { kind: doc, ref: "docs/plans/build-prompts/THE-SPINE-JOURNEY-BUILD.md; docs/plans/skills-journey-articles.md; docs/plans/information-trust-journey-articles.md", label: observed }
---

# Master editorial roadmap — the agentic journeys trilogy

This roadmap merges three companion series into one coherent editorial program:

- `SJ` — **The Spine Journey**
- `KJ` — **The Skills Journey**
- `IT` — **The Information Trust Journey**

Together they tell one larger story:

1. a builder starts by using AI as developer extension;
2. discovers that output quality depends on context, history, and boundaries;
3. learns that not all information is equally useful or trustworthy;
4. realizes the agent needs named jobs, not just knowledge;
5. encodes those jobs into reusable skills.

Read as a trilogy, these are not three separate content buckets. They are three
angles on the same evolution:
- **SJ** = the human / architectural journey
- **IT** = the epistemic / knowledge-quality journey
- **KJ** = the procedural / capability journey

---

## 0. Shared editorial contract

All three series should obey the same rules.

### Audience
- builders using AI agents as leverage,
- vibe coders moving toward systems thinking,
- technical founders, solo builders, agencies,
- engineers who want to make agentic workflows reliable.

### Tone
- readable first,
- incident-led rather than abstract-first,
- precise, not fluffy,
- warm but unsentimental,
- accessible to a technical reader who does not know Spine.

### Standard article movement
Each article should generally move through:
1. what we were trying to do,
2. what kept going wrong or felt insufficient,
3. the general lesson,
4. how Spine expressed that lesson,
5. what changed,
6. what a builder can steal.

### Naming / numbering
- `SJ-01`, `SJ-02`, ... for Spine Journey articles
- `IT-01`, `IT-02`, ... for Information Trust Journey articles
- `KJ-01`, `KJ-02`, ... for Skills Journey articles

These IDs are for editorial planning and cross-reference. They are not required
as public-facing titles, but they should exist in outlines, briefs, and review
notes.

---

## 1. Series roles

### Series A — `SJ` / The Spine Journey
**Question it answers:**
How did the builder's relationship to the agent evolve from "help me code" to
"help me reason inside a trustworthy system"?

**Primary deliverable:**
a broad, human, narrative-friendly entry point.

**Companion files:**
- `docs/plans/build-prompts/THE-SPINE-JOURNEY-BUILD.md`

### Series B — `IT` / The Information Trust Journey
**Question it answers:**
What kinds of information actually improved the agent's work, what kinds caused
false confidence, and how do you keep knowledge current and trusted?

**Primary deliverable:**
the epistemic layer of the story.

**Companion files:**
- `docs/plans/information-trust-journey-articles.md`

### Series C — `KJ` / The Skills Journey
**Question it answers:**
Once we knew the agent needed more than knowledge, what recurring jobs became
visible, and which of those jobs turned into skills?

**Primary deliverable:**
the capability/procedure layer of the story.

**Companion files:**
- `docs/plans/skills-journey-articles.md`

---

## 2. Recommended publish order

The strongest order is not all of one series, then all of the next. The three
tracks should braid together.

## Wave 1 — origin and pressure build
Purpose: establish the human origin story and the first epistemic cracks.

1. `SJ-01` — From "build me a thing" to "teach the machine why"
2. `SJ-02` — Memory is not enough
3. `IT-01` — When more context stopped helping
4. `IT-02` — What turned out to be genuinely useful information

## Wave 2 — architecture and epistemic hardening
Purpose: show that system shape and knowledge shape hardened together.

5. `SJ-03` — A framework needs a border
6. `SJ-04` — If the path is shared, it must be canonical
7. `IT-03` — What looked useful but kept misleading us
8. `IT-04` — Why generated artifacts are terrible authorities
9. `IT-05` — The difference between what the file says and what reality says
10. `IT-06` — Why we needed observed, asserted, and inferred
11. `IT-07` — The docs were not just stale — they were epistemically broken
12. `IT-08` — Why we had to make freshness enforceable
13. `SJ-05` — Context wasn't enough
14. `SJ-06` — The docs were lying
15. `SJ-07` — Simplicity had to become a rule

## Wave 3 — the pivot from knowledge to jobs
Purpose: make the transition into procedure feel inevitable.

16. `SJ-08` — The agent didn't just need context — it needed jobs
17. `KJ-01` — The moment we realized the agent needed jobs

## Wave 4 — the core skills
Purpose: show the reusable procedures that emerged from repeated need.

18. `KJ-02` — We needed the agent to orient
19. `KJ-03` — We needed the agent to preserve why
20. `KJ-04` — We needed the agent to keep its own guidance honest
21. `KJ-05` — We needed the agent to get in cold
22. `KJ-06` — We needed the agent to know where shipping stops
23. `KJ-07` — We needed the agent to help operate, not just build
24. `KJ-08` — We needed the agent to diagnose drift, not just write new things

## Wave 5 — app rituals, removals, and synthesis
Purpose: show generalization, cleanup, and final takeaways.

25. `KJ-09` — We needed app rituals, not just framework doctrine
26. `KJ-10` — The skills we killed, folded, or outgrew
27. `IT-09` — Canonical sources beat duplicated helpfulness
28. `IT-10` — The debugging notes became one of the most honest knowledge layers
29. `IT-11` — How to design a trusted information layer for agents
30. `KJ-11` — What to steal for your own agent stack

This order preserves the emotional progression:
- optimism,
- friction,
- hardening,
- epistemic discipline,
- procedural discipline,
- synthesis.

---

## 3. What each wave should accomplish

### Wave 1 outcome
The reader understands the initial allure of AI as leverage and sees the first
sign that output quality is downstream of the surrounding knowledge environment.

### Wave 2 outcome
The reader understands that both architecture and knowledge needed discipline:
boundaries, canonical paths, provenance, and reality checks.

### Wave 3 outcome
The reader accepts the key pivot: knowledge alone was not enough; the agent also
needed to know what job it was doing.

### Wave 4 outcome
The reader sees the framework's skills not as shiny features but as durable
responses to repeated capability gaps.

### Wave 5 outcome
The reader sees the full pattern: what generalized, what was retired, and what
can be copied into other agentic systems.

---

## 4. Cross-linking rules

Each series should cross-link intentionally.

### `SJ` should point to:
- `IT` when the issue is trust/freshness/provenance,
- `KJ` when the issue becomes a recurring job/procedure.

### `IT` should point to:
- `SJ` for the larger narrative context,
- `KJ` when an epistemic lesson hardened into an operational skill.

### `KJ` should point to:
- `SJ` for the human/architectural story behind the skill,
- `IT` when the skill's existence depends on knowledge quality.

A good rule of thumb:
- **SJ explains why the world changed**
- **IT explains what became trustworthy**
- **KJ explains what became repeatable**

---

## 5. What not to lose in the merge

### Do not lose the human origin
The broad story starts with one builder trying to get more out of the agent.
That personal escalation is the entry point.

### Do not lose the negative lessons
Some information misled. Some plans died. Some skills were folded away. Some
architectural directions did not survive. Keep the removals.

### Do not lose the generality
Every article should preserve a lesson that matters beyond Spine.

### Do not lose the concrete artifacts
Decision records, docs, debugging notes, tests, runbooks, skills, and sunsets
are what make the series credible.

---

## 6. Editorial outputs this roadmap should drive

Minimum bundle:

1. trilogy one-sentence thesis,
2. per-series thesis,
3. wave-by-wave publish plan,
4. per-article brief with:
   - ID,
   - working title,
   - one-sentence promise,
   - key source anchors,
   - cross-links to related articles,
5. a shared glossary for recurring terms,
6. a recurring closing section template: "what to steal for your own stack."

---

## 7. Definition of success

This roadmap succeeds if it yields a program where:
- the three series feel like one coherent body of thought,
- the names and article IDs are consistent,
- the tone stays steady across all tracks,
- the reader can enter from any one series and still discover the others,
- and the combined body tells a full story about building with agents:
  human ambition, architectural hardening, epistemic discipline, and reusable
  procedures.
