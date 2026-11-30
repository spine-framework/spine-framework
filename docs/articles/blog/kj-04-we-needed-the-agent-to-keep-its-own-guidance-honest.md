---
title: "KJ-04 — We needed the agent to keep its own guidance honest"
kind: narrative
verified_against: e209bc2b
verified_on: 2026-11-27
asserted_by:
  - "Owner direction + editorial roadmap, 2026-11-27 — agentic journeys trilogy draft"
---


# KJ-04 — We needed the agent to keep its own guidance honest

A surprising recurring job was not writing code at all. It was maintaining
the trustworthiness of the instructions the agent itself relied on.

Once docs and skills become part of the development environment, they stop
being passive reference material. They become operational dependencies. That
means they need their own upkeep path. Otherwise the agent is building on a
floor that quietly moved months ago.

In Spine, that recurring job became `docs-sync`: find the affected docs and
skills, re-check them against current truth, correct what drifted, and only
bump verification anchors for the pages that were actually checked.

The lesson worth stealing is that guidance should not get a free pass just
because it lives near the code. If the agent depends on it, guidance needs a
maintenance workflow of its own.
