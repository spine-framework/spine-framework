---
title: "Phase 1 summary — Engineering Journal evidence review"
status: proposed
kind: plan
class: point-in-time
describes:
  npm_version: "0.10.4"
  commit: "e209bc2b"
provenance:
  - { kind: human, ref: "Owner direction, 2026-11-27 session: create a single zip-ready handoff folder/checklist for sending the Engineering Journal evidence review back to ChatGPT", label: asserted }
---

# Phase 1 summary — what Devin established

This is the compact summary of the evidence-first review.

## Core result

The Engineering Journal project is viable and the trilogy architecture is
strong. The main remaining risk is **narrative overreach**, not gross
fabrication.

That means the next revision should focus on:
- tightening motivation/timeline claims,
- distinguishing current vs historical vs proposed states,
- grounding broad lessons in concrete repo incidents,
- and preserving strong narrative where evidence is already good.

## Strongly confirmed foundations

### 1. The trilogy is real
The `SJ`, `IT`, and `KJ` structures exist as genuine planning artifacts and as a
real draft corpus in the repo.

### 2. The epistemic-layering lesson is real
The repo directly supports the claim that the deeper issue was not memory alone,
but warrant discipline: observed / asserted / inferred plus freshness and
provenance.

### 3. Docs drift and truth-maintenance are real
The docs/skills realignment work and decision 0018 strongly support the move to:
- provenance anchors,
- living vs point-in-time vs gone,
- re-verification when source truth changes,
- docs/skills lock-step.

### 4. The skills story is real
Orientation, docs maintenance, install, ship, operate, and drift-diagnosis all
have strong artifact support. The exact moment the "agent needs jobs" framing
became explicit is more interpretive.

### 5. Factory is not implemented here
Current repo state does **not** contain `custom/apps/factory/`. Factory should
be treated as proposed / exploratory.

## Most useful real incidents to use in the next narrative pass

- 0.6.1 docs audit drift baseline
- duplicated skill drift (`spine-architect` copies diverged)
- cortex-local `admin-data` fork as cautionary evidence
- stamped-schema snapshots causing old/new record divergence
- migration 065 correction lesson
- live DB drift from migration expectations (`embeddings.updated_at`)
- manifest/fresh-clone failure caused by untracked files at regen time
- Jason's Hikes route/public-path/app-loader pitfalls
- environment ladder hand-off rule
- lifecycle-phase caveats where work was delivered but some real-world walk
  still remained owed

## Biggest cautions for the next revision

### Keep Factory proposed
Do not write as if Factory is delivered.

### Treat personal history as owner-confirmation material
Especially:
- support/operations background
- precise original motives
- exact timing of realizations
- polished first-person retrospective phrasing

### Do not let archived plans pose as blanket proof of delivery
Plans and prompts often mix:
- delivered work,
- pending dry/live walks,
- proposed architecture,
- historical intent.

### Current skill inventory is narrower than the broad historical/planned story
Phrase historical/planned skill surfaces carefully.

## What the next revision should achieve

- keep the trilogy
- keep Engineering Journal framing
- get more precise historically
- stay valuable to builders beyond Spine adoption
- add more scar-based evidence
- reduce the owner's review load to targeted questions
