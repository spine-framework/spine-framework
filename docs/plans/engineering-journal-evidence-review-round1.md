---
title: "Review — Engineering Journal evidence-first pass (round 1)"
status: proposed
kind: plan
class: point-in-time
describes:
  npm_version: "0.10.4"
  commit: "e209bc2b"
provenance:
  - { kind: human, ref: "Owner direction, 2026-11-27 session: perform an evidence-first review of the Engineering Journal manuscripts before owner memory review", label: asserted }
  - { kind: doc, ref: "docs/plans/editorial-roadmap-agentic-journeys.md; docs/plans/build-prompts/THE-SPINE-JOURNEY-BUILD.md; docs/plans/skills-journey-articles.md; docs/plans/information-trust-journey-articles.md; /Users/thistle/Downloads/spine-framework-engineering-journeys.zip EDITORIAL_HANDOFF.md", label: observed }
---

# Engineering Journal evidence-first pass — round 1

This is the first evidence-first review pass over the candidate Engineering
Journal manuscripts. It is intentionally **evidence-led**, not owner-memory-led.
The goal is to establish what the repository and archived project artifacts can
support before personal recollection and narrative reconstruction are asked to do
work only they can do.

## 1. Scope reviewed in this round

Reviewed directly in this pass:
- trilogy planning artifacts in `docs/plans/`
- current draft article set in `docs/articles/blog/`
- editorial handoff in `/Users/thistle/Downloads/spine-framework-engineering-journeys.zip`
- representative rewritten articles from the zip (`SJ-01`, `SJ-07`, `KJ-11`)
- key source-of-truth docs:
  - `docs/agents/epistemic-layering.md`
  - `.framework/decisions/0018-docs-and-skills-lock-step.md`
  - `docs/agents/debugging-notes.md`
  - skill inventories in `.devin/skills/` and `custom/.devin/skills/`

Not yet exhaustively packetized article-by-article in this round:
- every substantive sentence in all 30 rewritten manuscripts
- every historical claim implied by first-person voice

That deeper packetization remains the next operational step.

## 2. Review model

Claims should be classified on two axes.

### Evidence class
- **Observed** — directly supported by repository artifacts or checked files
- **Asserted** — stated by owner / editorial handoff / decision rationale, not independently verified in this pass
- **Inferred** — reasonable synthesis from checked artifacts, but not directly stated as such in one place
- **Unsupported** — not substantiated by reviewed evidence in this pass

### Time status
- **Current** — still representative of present repo state
- **Historical** — accurate for a past phase but not current
- **Proposed** — appears in plans/prompts/roadmaps, not implemented product behavior
- **Retired** — formerly present, later removed or superseded

## 3. High-confidence observed findings

### O1. The trilogy architecture is real in the repo
Observed.

The three series exist as explicit planning artifacts:
- `SJ` / Spine Journey
- `IT` / Information Trust Journey
- `KJ` / Skills Journey

The master roadmap and article plans are present in `docs/plans/`, and the
current draft article set exists in `docs/articles/blog/` with matching IDs and
wave structure.

### O2. The core epistemic lesson is strongly supported
Observed.

`docs/agents/epistemic-layering.md` clearly supports the claim that the repo's
knowledge system evolved around the distinction between **observed / asserted /
inferred**, and that the problem was not memory alone but warrant discipline.

### O3. Documentation drift and lock-step enforcement are strongly supported
Observed.

Decision `0018` directly supports the claims that:
- docs had drifted,
- provenance anchors were introduced,
- living vs point-in-time vs gone became the model,
- docs/skills re-verification was made enforceable,
- `docs-sync` is part of the solution.

### O4. Current monorepo-local skills inventory is smaller than a naive reading might imply
Observed / Current.

Current repo-local skills under `.devin/skills/` are:
- `decision-capture`
- `docs-sync`
- `release`
- `spine-architect`
- `spine_schema_validate`

Current installed app skills under `custom/.devin/skills/` are:
- `ao_install`
- `ao_kb-review`
- `ao_ticket-lifecycle`
- `d_inspect-run`
- `d_reset-run`
- `d_run-journey`

Any manuscript language that implies all historical or shipped template skills
are present as active monorepo-local skills today should be tightened.

### O5. Factory is not a delivered app in this repo state
Observed / Proposed.

`custom/apps/factory/` is absent in the current repo state checked in this pass.
Factory currently appears in build prompts and plans, not as a delivered custom
app. Any manuscript language implying Factory is implemented must be corrected.

### O6. Debugging notes do support the existence of concrete engineering scars
Observed.

`docs/agents/debugging-notes.md` contains real, concrete pitfalls around:
- manifest / fresh-clone drift
- live DB drift from migration files
- typecheck baseline noise
- explicit account filters vs RLS
- query-shape misunderstandings
- dormant endpoints
- route collisions
- other reproducible gotchas

So the Information Trust series can safely lean on "scar tissue as knowledge" —
but should cite these as examples rather than imply every remembered incident is
already independently verified.

## 4. Findings on the ChatGPT rewrite handoff itself

### H1. The handoff's epistemic posture is good
Observed.

The handoff explicitly says the rewrite is not independently verified, that the
first-person voice needs owner review, that historical vs current vs proposed
must be distinguished, and that Factory is proposed rather than delivered.

### H2. The rewrite introduces first-person biographical claims that are not repo-provable
Asserted.

Example from zip `SJ-01`:
- "After more than twenty years in customer support and operations ..."

This may be true, but it is not something the repository can verify. It belongs
in the **asserted / owner-confirmation** bucket.

### H3. The rewrite appears to strengthen narrative cohesion by synthesis
Inferred.

The sampled rewritten pieces use smooth retrospective language that is stronger
than many point-in-time repo artifacts. That may be editorially desirable, but
it means some connective tissue is likely synthesized rather than directly
observable in repo history.

This is not a defect by itself. It just needs claim-by-claim handling.

## 5. Likely article risk bands

### Low-risk / easier to validate technically
These are mostly principle articles whose core claims are well supported by
existing docs and decisions:
- `SJ-02` Memory is not enough
- `SJ-03` A framework needs a border
- `SJ-04` If the path is shared, it must be canonical
- `SJ-06` The docs were lying
- `SJ-07` Simplicity had to become a rule
- `IT-04` Why generated artifacts are terrible authorities
- `IT-06` Why we needed observed, asserted, and inferred
- `IT-07` The docs were not just stale — they were epistemically broken
- `IT-08` Why we had to make freshness enforceable
- `IT-09` Canonical sources beat duplicated helpfulness

### Medium-risk / needs stronger sequencing and historical distinction
- `SJ-05` Context wasn't enough
- `SJ-08` The agent didn't just need context — it needed jobs
- `IT-01` When more context stopped helping
- `IT-03` What looked useful but kept misleading us
- `IT-05` The difference between what the file says and what reality says
- `IT-10` The debugging notes became one of the most honest knowledge layers
- `KJ-01` The moment we realized the agent needed jobs
- `KJ-10` The skills we killed, folded, or outgrew

### High-risk / likely to require owner confirmation or tighter wording
- `SJ-01` From "build me a thing" to "teach the machine why"
- `IT-02` What turned out to be genuinely useful information
- `IT-11` How to design a trusted information layer for agents
- `KJ-09` We needed app rituals, not just framework doctrine
- `KJ-11` What to steal for your own agent stack

Reason: these are the pieces most likely to combine repo evidence with personal
motivation, broad commercial positioning, or synthesized retrospective meaning.

## 6. Missing-or-underused evidence veins to mine next

These should strengthen the next pass and the manuscripts themselves:

1. `.framework/decisions/0017-sophisticated-simplicity.md`
2. `.framework/decisions/0021-skill-canonical-sources.md`
3. `.framework/decisions/0023-environment-ladder-in-agents-md.md`
4. `.framework/decisions/0024-versioning-policy.md`
5. `.framework/decisions/0031-admin-data-canonical-data.md`
6. `.framework/decisions/0032-system-column-write-model.md`
7. `.framework/decisions/0033-atomic-mutation-doctrine.md`
8. `docs/archive/0.7.0/docs-skills-realignment.md`
9. `docs/plans/developer-lifecycle.md`
10. archived MCP / Workbench plans for retired-path evidence

These are likely to yield stronger concrete incidents and cleaner dating.

## 7. Questions that genuinely need owner confirmation

These are not efficient for repo-only review and should be held for targeted
owner review later.

1. Was the personal origin actually best described as "build useful software,
   not rebuild infrastructure" that early, or is that a later synthesis?
2. Is the "twenty-plus years in customer support and operations" framing one
   you want public and attached to the journal voice?
3. At what point did you consciously conclude that accumulating knowledge and
   establishing trustworthy knowledge were different problems?
4. Did the realization about skills emerge as a distinct step in your thinking,
   or is that a later framing imposed on several overlapping discoveries?
5. Do you want Factory framed publicly as an emerging design exploration, or as
   a more private internal line of thought until implementation exists?

## 8. Recommended next operational step

For the next pass, I should produce **per-article review packets** using this
shape:
- article ID
- core thesis
- substantive claims list
- evidence class per claim
- time status per claim (current / historical / proposed / retired)
- terminology discrepancies
- sequencing cautions
- stronger repo incidents to add
- owner-only questions
- publication cautions

That will give ChatGPT a structured evidence substrate for revision 2 and keep
owner review targeted.

## 9. Round-1 conclusion

The journal project is viable and the trilogy structure is strong.

The current candidate manuscripts appear editorially promising, but they are not
publication-safe yet as historical documents. The repository strongly supports
the existence of the core ideas, several of the architectural and epistemic
lessons, and the existence of concrete engineering scars. The highest remaining
risk is not gross fabrication; it is **narrative overreach** — personal motive,
sequencing, and retrospective synthesis that may be reasonable but not yet
clearly classified.

That is exactly what the next evidence packet pass should resolve.
