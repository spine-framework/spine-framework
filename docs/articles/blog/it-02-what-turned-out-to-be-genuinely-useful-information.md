---
title: "IT-02 — What turned out to be genuinely useful information"
kind: narrative
verified_against: e209bc2b
verified_on: 2026-11-27
asserted_by:
  - "Owner direction + editorial roadmap, 2026-11-27 — agentic journeys trilogy draft"
---


# IT-02 — What turned out to be genuinely useful information

Not all useful information looks glamorous. In practice, the things that
most improved outcomes were usually the least romantic: current code, current
tests, current migrations, fixture results, current runbooks, current docs
with real provenance, and decision records that explained a non-obvious
constraint.

What these have in common is not format. It is trust shape. They are close
to execution. They are narrow enough to verify. They usually have a clear
owner or a clear derivation path. They can be challenged by reality.

This is a valuable corrective for people designing agent workflows. It is
easy to fetishize rich summaries and large memories. But when a model is
about to edit code, boring truth tends to outperform beautifully worded but
weakly warranted explanation.

In Spine, the most useful information was often the thing that could answer,
quickly and concretely, "what is true right now?" A failing fixture. A live
migration file. A validated docs page tied to current source files. A note in
debugging docs that named the pitfall and the check that resolves it.

That does not make higher-level writing unimportant. It simply means that the
stronger the claim, the stronger the warrant required before it should steer
an agent's behavior.
