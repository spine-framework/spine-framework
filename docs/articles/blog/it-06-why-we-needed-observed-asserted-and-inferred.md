---
title: "IT-06 — Why we needed observed, asserted, and inferred"
kind: narrative
verified_against: e209bc2b
verified_on: 2026-11-27
asserted_by:
  - "Owner direction + editorial roadmap, 2026-11-27 — agentic journeys trilogy draft"
---


# IT-06 — Why we needed observed, asserted, and inferred

Eventually we needed vocabulary for a distinction we had already learned the
hard way. Not every useful statement in the system had the same warrant.

Some claims were observed: directly checked against code, schema, tests, or
fixtures. Some were asserted: stated by a human source, owner, or reviewed
narrative layer. Some were inferred: reconstructed from evidence but not
independently confirmed.

The power of this distinction is not academic tidiness. It is operational
honesty. Once you know what kind of claim you are looking at, you know how
hard to lean on it. You know whether to treat it like runtime truth, design
intent, or a strong hypothesis.

Without this distinction, everything tends to collapse into the same tone of
voice. That is how stale summaries and current tests end up competing as if
they were peers.

The broader lesson is that agents benefit from epistemic typing. They do not
just need content categories like docs, code, and notes. They need claim
categories that say what sort of belief they are allowed to form from the
thing they are reading.
