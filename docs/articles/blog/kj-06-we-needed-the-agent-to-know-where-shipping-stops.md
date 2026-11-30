---
title: "KJ-06 — We needed the agent to know where shipping stops"
kind: narrative
verified_against: e209bc2b
verified_on: 2026-11-27
asserted_by:
  - "Owner direction + editorial roadmap, 2026-11-27 — agentic journeys trilogy draft"
---


# KJ-06 — We needed the agent to know where shipping stops

Agents are often eager continuers. If step three worked, they will happily
move into step four unless the system makes the boundary explicit.

Shipping exposed why that is dangerous. The difference between staging green
and release approval is obvious to a disciplined human process and easy to
blur in an autonomous-looking flow.

In Spine, the recurring job became explicit ladder walking: validate the rung,
promote to the next rung, stop at the handoff point, wait for instruction.
That eventually became `spine-ship` plus a re-scoped `release` skill.

The broader lesson is that an autonomous system needs named stopping places.
It is not enough to say "be careful around release." The workflow has to
encode where autonomy ends and human intent must re-enter.
