---
title: "Handoff — Engineering Journal Phase 1 evidence review for ChatGPT"
status: proposed
kind: plan
class: point-in-time
describes:
  npm_version: "0.10.4"
  commit: "e209bc2b"
provenance:
  - { kind: human, ref: "Owner direction, 2026-11-27 session: package Devin's evidence-first historical review so it can be sent back to ChatGPT for narrative reconstruction", label: asserted }
  - { kind: doc, ref: "docs/plans/engineering-journal-evidence-review-round1.md; docs/plans/engineering-journal-evidence-review-round2-packets.md; /Users/thistle/Downloads/spine-framework-engineering-journeys.zip EDITORIAL_HANDOFF.md", label: observed }
---

# Engineering Journal — Phase 1 evidence review handoff for ChatGPT

This file packages the completed **Phase 1 — Devin: Establish historical truth**
pass so the next narrative reconstruction can proceed on top of explicit evidence
classifications rather than memory-first review.

## 1. What Devin completed

Devin reviewed the candidate Engineering Journal material against available
repository evidence, decisions, archived plans, historical documentation,
current skill inventories, and implementation artifacts.

Deliverables produced:
- `docs/plans/engineering-journal-evidence-review-round1.md`
- `docs/plans/engineering-journal-evidence-review-round2-packets.md`

Use this handoff as the executive summary and those two files as the detailed
working substrate.

## 2. Review model used

For each substantive claim, Devin evaluated two independent axes.

### Evidence class
- **Observed** — supported directly by checked repository artifacts
- **Asserted** — stated by owner/editorial source, not independently verified in repo
- **Inferred** — a reasonable conclusion drawn from available evidence
- **Unsupported** — insufficient evidence in this pass

### Time status
- **Current** — still representative of current repo state
- **Historical** — accurate for an earlier phase but not current
- **Proposed** — present in plans/prompts/roadmaps, not delivered behavior
- **Retired** — formerly present, later removed or superseded

Historical status is tracked separately from evidence class.

## 3. Primary review artifacts

### Executive and risk overview
- `docs/plans/engineering-journal-evidence-review-round1.md`

This contains:
- review model
- high-confidence findings
- current risk bands
- owner-only question areas
- the biggest cross-cutting cautions

### Article-level packets
- `docs/plans/engineering-journal-evidence-review-round2-packets.md`

This contains per-article packets for all 30 journal articles, including:
- core thesis
- main claim clusters
- evidence/time summary
- cautions
- stronger incidents/anchors to add
- owner-only questions where genuinely needed

## 4. Strongest confirmed findings from Phase 1

These are the most important conclusions ChatGPT should treat as solid ground.

### A. The trilogy architecture is real and coherent
Observed.

The three-series structure (`SJ`, `IT`, `KJ`) exists as real planning artifacts
and has been instantiated in the repo's draft article set.

### B. The epistemic-layering thesis is strongly supported
Observed.

The repo directly supports the claim that the deeper problem was not memory
alone but **warrant discipline** — the distinction between observed, asserted,
and inferred, plus freshness and provenance.

### C. Docs drift and enforceable truth-maintenance are strongly supported
Observed.

Decision `0018` and the docs realignment archive strongly support the move to:
- provenance anchors,
- living vs point-in-time vs gone,
- affected-page re-verification,
- docs/skills lock-step.

### D. Skills as recurring jobs are well supported, but the sequencing is often reconstructed
Observed + Inferred.

The existence of orientation, docs maintenance, install, ship, operate, and
diagnosis skills/jobs is well supported. The exact retrospective narrative of
when the "agent needs jobs" framing became explicit is more interpretive.

### E. Factory is not a delivered app in the current repo state
Observed / Proposed.

`custom/apps/factory/` is absent. Factory currently belongs in the journal as a
**design direction / proposed architecture**, not delivered framework/product
behavior.

### F. Real scar tissue exists and should be used more aggressively
Observed.

The repo contains concrete incidents that strengthen storytelling beyond general
principles. Several are listed below.

## 5. Actual incidents Devin surfaced that can strengthen the journal

These are especially useful because they are real engineering scars, not merely
editorial abstractions.

### Docs / trust / provenance
1. **0.6.1 docs audit drift**
   - the baseline realignment found every anchored book page stale in at least
     one cited source relationship, plus an unverified second documentation tree.
   - strong support for `SJ-06`, `IT-07`, `IT-08`, `IT-09`.

2. **Duplicated skill drift**
   - `spine-architect` had drifted between repo-local and template copies.
   - strong support for `IT-09`, `KJ-02`, `KJ-10`.

### Runtime architecture / boundaries
3. **Cortex-local `admin-data` fork**
   - preserved in the sunset decision as cautionary evidence for
     `admin-data-only`.
   - strong support for `SJ-04`.

4. **Stamped schema drift**
   - old and new records can behave differently after type changes because
     records snapshot schemas at creation.
   - strong support for `KJ-08` and potentially `IT-05`.

### Migration / live-state truth
5. **Migration 065 correction lesson**
   - guard clause did not mirror the actual uniqueness boundary.
   - strong support for the broader theme that live/history truth must not be
     hand-waved.

6. **`embeddings.updated_at` live DB drift**
   - live DB state disagreed with migration expectations.
   - strong support for `IT-05`.

### Build / packaging / verification
7. **Manifest + untracked-files trap**
   - regenerating `.spine-manifest.json` before `git add` can pass locally and
     fail on fresh clone.
   - strong support for `IT-05`, `IT-10`.

8. **`verify-exports` as real product behavior**
   - export verification is not just DX; it validates the actual deploy graph.
   - useful for `SJ-05`, `KJ-06`.

### Public-surface / app-experiment scars
9. **Jason's Hikes route/public-path problems**
   - route prefix collisions, SPA catch-all surprises, dev-server app loader
     caching.
   - strong support for `IT-10` and `KJ-09`.

10. **Jason's Hikes notification-scope / route-collision notes**
    - concrete examples of assumptions failing in real app experiments.
    - useful for `KJ-09`, `IT-10`.

### Release / process / current-state honesty
11. **Environment ladder / hand-off rule**
    - release starts only after staging GREEN plus explicit instruction.
    - strong support for `KJ-06`.

12. **Delivered-vs-pending caveats in lifecycle work**
    - several lifecycle phases were marked done with specific dry-walk or
      cold-session verifications still owed.
    - useful for keeping the journal honest about partial completion.

13. **Current monorepo workflows stale finding**
    - lifecycle phase 4 explicitly records stale monorepo workflows as a real
      finding.
    - useful as modern evidence that the system keeps discovering truth via
      checks, not aspiration.

## 6. Cross-cutting corrections ChatGPT should apply in revision

### 1. Keep Factory explicitly proposed
Do not describe Factory as delivered functionality. Treat it as an emerging
architecture / design direction / conceptual extension unless new evidence is
introduced.

### 2. Treat biography and personal origin claims as asserted unless the owner confirms them
Examples:
- support/operations career framing
- exact original motivation wording
- exact timing of realizations
- personal conclusions stated as if they are artifact-verified

These may remain in the manuscript, but should be understood as owner-confirmed
or owner-pending narrative material, not repo-proved fact.

### 3. Distinguish current skill inventory from historical or planned skill surfaces
Current active monorepo-local skills are fewer than the total historical and
planned surface implied by the journal.

Current `.devin/skills/` inventory in this repo state:
- `decision-capture`
- `docs-sync`
- `release`
- `spine-architect`
- `spine_schema_validate`

Current installed app skills in `custom/.devin/skills/`:
- `ao_install`
- `ao_kb-review`
- `ao_ticket-lifecycle`
- `d_inspect-run`
- `d_reset-run`
- `d_run-journey`

So historical/proposed/shipped-template skill surfaces should be phrased with
care.

### 4. Do not let archived plans pose as proof of delivery
`docs/plans/developer-lifecycle.md`, build prompts, and archived plans contain a
mixture of:
- delivered work,
- pending dry-walk / live-walk items,
- proposed architecture,
- and historical intent.

Use them as rich evidence, but not as blanket proof that every accepted-looking
cell became live behavior.

### 5. Support synthesis with scars whenever possible
Whenever an article makes a broad claim, try to ground it with one or two of
the actual incidents listed above.

## 7. Highest-risk article areas in the current manuscripts

These do not mean the articles are bad. They are simply the places where
strongest caution is warranted.

### High-risk for owner-confirmation / synthesis tightening
- `SJ-01` — personal origin, motivations, business framing
- `SJ-05` — four-question CIL framing unless better source is found
- `SJ-08` — exact sequencing of the pivot from knowledge to jobs
- `IT-01` — "I began to question..." style timing claims
- `IT-02` — broad synthesis needs more concrete incidents
- `IT-11` — broad framework of trusted information layer is composite synthesis
- `KJ-09` — Jason's Hikes / Art Mojo / app-experiment meaning should stay precise
- `KJ-11` — strategic synthesis, Factory mention, and public framing all need careful wording

### Lower-risk / strongly supportable
- `SJ-02`, `SJ-03`, `SJ-04`, `SJ-06`, `SJ-07`
- `IT-04`, `IT-06`, `IT-07`, `IT-08`, `IT-09`, `IT-10`
- `KJ-02`, `KJ-03`, `KJ-04`, `KJ-05`, `KJ-06`, `KJ-07`, `KJ-08`, `KJ-10`

## 8. Owner-only questions Devin identified

These are the questions worth routing to the owner after narrative revision,
rather than asking for a memory-heavy review of all 30 pieces.

1. Was the shared-infrastructure frustration explicit at the very start, or is
   that retrospective compression?
2. Do you want the support/operations background stated publicly?
3. At what point did you consciously conclude that accumulating knowledge and
   establishing trustworthy knowledge were different problems?
4. Was the four-question CIL redesign framing explicit at the time, or is it a
   later explanatory synthesis?
5. Did the realization about "jobs" emerge as a distinct step in your
   thinking, or is that a later framing placed over several discoveries?
6. How public do you want the Jason's Hikes / Art Mojo experimentation thread to
   be in the journal?
7. Is "improve the conditions of the next build" the public formulation you
   want, or should that idea be phrased differently?
8. Do you want Factory framed publicly as an emerging design exploration now,
   or kept more private until implementation exists?

## 9. Recommended instructions for ChatGPT's next pass

Use the round-2 packets as the main revision substrate and follow these rules:

1. **Do not flatten everything into timid prose.** Keep strong stories where
   evidence supports them.
2. **Where the repo cannot fully prove a claim, classify instead of bluffing.**
   Use narrower wording, historical framing, or explicit owner-confirmation
   markers.
3. **Prefer real incidents over abstract repetition.** The journal will become
   more credible if broad lessons repeatedly land on actual scars.
4. **Keep the trilogy architecture.** The review supports preserving the three
   journeys under the Engineering Journal umbrella.
5. **Keep the journal valuable beyond Spine adoption.** The review agrees that
   the public value lies in the transferable lessons, with Spine as the concrete
   embodiment rather than the only audience.

## 10. What ChatGPT should read next

Minimum recommended inputs for revision:
- this file
- `docs/plans/engineering-journal-evidence-review-round1.md`
- `docs/plans/engineering-journal-evidence-review-round2-packets.md`
- the current manuscript set from the zip / blog drafts

If deeper grounding is needed for specific articles, the packet file already
names the strongest repo anchors per article.

## 11. Short version to paste above the files if needed

Devin completed the evidence-first review pass for the Engineering Journal.
The review is packaged in:
- `engineering-journal-evidence-review-round1.md` (executive findings)
- `engineering-journal-evidence-review-round2-packets.md` (article-level packets)
- `engineering-journal-chatgpt-handoff.md` (this summary)

Please revise the manuscripts using those files as the evidence substrate.
Treat personal motivations/biography as owner-confirmation material unless
explicitly evidenced elsewhere. Keep Factory clearly proposed. Distinguish
current, historical, proposed, and retired states. Strengthen the articles with
real incidents from the repo, especially docs drift, skill-copy drift, the
cortex `admin-data` fork, stamped-schema drift, migration/live-state mismatch,
manifest fresh-clone failures, Jason's Hikes route/public-path issues, and the
environment ladder hand-off rule.
