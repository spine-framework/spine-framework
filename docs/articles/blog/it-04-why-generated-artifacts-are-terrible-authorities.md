---
title: "IT-04 — Why generated artifacts are terrible authorities"
kind: narrative
verified_against: e209bc2b
verified_on: 2026-11-27
asserted_by:
  - "Owner direction + editorial roadmap, 2026-11-27 — agentic journeys trilogy draft"
---


# IT-04 — Why generated artifacts are terrible authorities

Generated artifacts are seductive. They feel comprehensive. They feel fresh.
They look like a layer of intelligence sitting neatly on top of the system.
The problem is that they often borrow authority they have not earned.

In Spine, one of the cleanest lessons was that generated artifacts should not
pose as primary truth. If something can be recomputed, it should usually be
recomputed. The minute you start curating generated output as if it were a
reviewed knowledge base, you take on a new freshness burden without gaining a
real source of authority.

The general lesson is broader than code indexes or embeddings. Any generated
description of a live system decays the moment the underlying system changes.
If no mechanism forces the description to be regenerated or re-verified, it
becomes a confidence trap.

That does not mean generated material is useless. It means its role should be
narrow. It can accelerate lookup, support diagnostics, or provide derivative
views. It should not quietly become the thing your builders trust more than
the underlying reality.
