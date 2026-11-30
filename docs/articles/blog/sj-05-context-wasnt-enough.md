---
title: "SJ-05 — Context wasn't enough"
kind: narrative
verified_against: e209bc2b
verified_on: 2026-11-27
asserted_by:
  - "Owner direction + editorial roadmap, 2026-11-27 — agentic journeys trilogy draft"
---


# SJ-05 — Context wasn't enough

There is a moment in almost every agent-heavy workflow where improved
retrieval stops feeling like the full answer. The agent sees more, yet the
mistakes that remain are strangely familiar. They are not syntax mistakes.
They are judgment mistakes.

That is where we landed. Context helped the model find files, patterns,
names, and nearby examples. What it did not reliably carry was why an old
choice had been made, which alternative had already failed, which constraint
was real but non-obvious, or which part of the system only looked alive.

In other words, context was giving the agent more surface area without enough
intention. The next layer had to be decision history, guides, recurring
lessons, and durable explanations. Not because explanation is morally nice,
but because good code was repeatedly downstream of those invisible facts.

This is a useful distinction for any builder. There is contextual knowledge
that helps you navigate the codebase, and there is historical knowledge that
helps you avoid repeating the same bad idea. Treating them as the same thing
produces a fragile workflow.

Spine's answer was to keep pushing the missing layers into the repo itself:
instruction pages, decision records, agent notes, debugging notes, and a
growing discipline around what deserves to be captured. That was the point
where the system stopped being merely searchable and started becoming
legible.
