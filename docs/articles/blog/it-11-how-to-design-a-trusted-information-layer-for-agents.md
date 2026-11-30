---
title: "IT-11 — How to design a trusted information layer for agents"
kind: narrative
verified_against: e209bc2b
verified_on: 2026-11-27
asserted_by:
  - "Owner direction + editorial roadmap, 2026-11-27 — agentic journeys trilogy draft"
---


# IT-11 — How to design a trusted information layer for agents

If you compress all of these lessons into one design brief, it looks
something like this: build a knowledge layer that helps the agent form the
right beliefs at the right time, and make it hard for weakly warranted
beliefs to masquerade as truth.

In practice that means a few durable moves. Keep current truth close to the
source: code, tests, fixtures, runbooks. Distinguish reviewed rationale from
runtime fact. Mark what is observed, asserted, and inferred. Archive
historical material instead of letting it linger as pseudo-current guidance.
Prefer canonical sources over duplicated helpfulness. And enforce freshness
with the smallest machinery that actually works.

This is not a Spine-only pattern. Any serious agentic workflow eventually has
to answer the same questions: what counts as truth here, what counts as
history, what counts as evidence, what should be regenerated, what should be
re-verified, and what should never again sit in the path of action.

The deep lesson is that trusted information is not a content problem. It is a
systems problem. The moment you design for agents, you are designing the
belief environment they operate inside.
