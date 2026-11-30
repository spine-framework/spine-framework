---
title: "KJ-03 — We needed the agent to preserve why"
kind: narrative
verified_against: e209bc2b
verified_on: 2026-11-27
asserted_by:
  - "Owner direction + editorial roadmap, 2026-11-27 — agentic journeys trilogy draft"
---


# KJ-03 — We needed the agent to preserve why

Once the agent could navigate better, the next recurring job was preserving
consequential why. Code diffs were not enough. We needed a place to capture
rejected alternatives, discovered invariants, and workarounds whose purpose
would not be obvious six weeks later.

This is the kind of need that hides in plain sight. Every team knows the pain
of forgotten rationale. With agents, the pain sharpens because the system is
constantly re-entered by a participant with no implicit continuity.

In Spine, this became `decision-capture` and the surrounding decision-record
discipline. The key insight was that some choices deserve a durable artifact
whose job is not to describe code, but to preserve the reasoning around the
code.

The portable lesson is that if an important choice had real alternatives,
exposed a load-bearing constraint, or introduced a workaround, it probably
deserves a home better than chat history.
