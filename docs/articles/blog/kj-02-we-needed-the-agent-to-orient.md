---
title: "KJ-02 — We needed the agent to orient"
kind: narrative
verified_against: e209bc2b
verified_on: 2026-11-27
asserted_by:
  - "Owner direction + editorial roadmap, 2026-11-27 — agentic journeys trilogy draft"
---


# KJ-02 — We needed the agent to orient

One of the earliest recurring jobs was orientation. Before the agent changed
anything, it needed to know what kind of system it was in, what the major
primitives were, and where the ownership boundaries lived.

That is a bigger job than "read some files." It means building enough of a
map that later implementation choices have a sane frame. Without that step,
the agent is too likely to treat custom code as if it were core, invent a
wrapper where a primitive already exists, or solve a product problem in the
wrong layer.

In Spine, that recurring need became `spine-architect`. More importantly, it
became a procedure: read the orientation docs, understand the domain model,
check the core-vs-custom boundary, identify the task family, and only then
recommend a path.

The generalizable lesson is simple. Agents need an orientation phase the same
way new humans do. If your environment cannot answer "where am I and what are
the rules here?" before code changes begin, you have made every later step
harder.
