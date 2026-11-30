---
title: "KJ-07 — We needed the agent to help operate, not just build"
kind: narrative
verified_against: e209bc2b
verified_on: 2026-11-27
asserted_by:
  - "Owner direction + editorial roadmap, 2026-11-27 — agentic journeys trilogy draft"
---


# KJ-07 — We needed the agent to help operate, not just build

Building and operating are different jobs. The difference matters because an
agent that is useful in one mode can be dangerously naive in the other.

Once a system is live, the recurring needs shift: health checks, recovery,
access hygiene, rotation, escalation, and explaining what to do when things
are partially broken rather than absent.

In Spine, that recurring job became `spine-operate` plus a wider operate
layer of recovery, monitoring, and onboarding runbooks. The skill was not a
replacement for human judgment. It was a way to stop treating operations as
tribal knowledge that happens to be remembered by the person on call.

The portable lesson is that if you want agents to help with live systems, you
need a different procedural contract than you use for writing code. The
system has to teach caution, observability, and escalation, not only action.
