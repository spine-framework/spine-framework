---
title: "KJ-05 — We needed the agent to get in cold"
kind: narrative
verified_against: e209bc2b
verified_on: 2026-11-27
asserted_by:
  - "Owner direction + editorial roadmap, 2026-11-27 — agentic journeys trilogy draft"
---


# KJ-05 — We needed the agent to get in cold

Warm systems hide a lot of friction. The person already on the project knows
where the env vars are, which service to boot, which errors are baseline, and
which step can be safely retried. A cold agent knows none of that.

So one of the recurring jobs we discovered was simple: get the agent into a
project cleanly. That means not only a sequence of commands, but the decision
points around them. Is this a fresh install or an existing project? Local DB
or shared dev? What is a healthy first signal? What must work before later
failures can be interpreted?

In Spine, that became `spine-install` and the companion join flow. The skill
mattered because install is not just setup. It is the first proof that the
environment can be reasoned about at all.

The general lesson is that cold-start reliability is one of the best tests of
whether your agent workflow is real or merely familiar to incumbents.
