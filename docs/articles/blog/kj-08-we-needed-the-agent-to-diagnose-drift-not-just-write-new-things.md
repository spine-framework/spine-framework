---
title: "KJ-08 — We needed the agent to diagnose drift, not just write new things"
kind: narrative
verified_against: e209bc2b
verified_on: 2026-11-27
asserted_by:
  - "Owner direction + editorial roadmap, 2026-11-27 — agentic journeys trilogy draft"
---


# KJ-08 — We needed the agent to diagnose drift, not just write new things

Many agent workflows are biased toward creation. Write the component. Draft
the migration. Propose the schema. But real systems spend plenty of time in a
different mode: figuring out why expected behavior and live behavior have
diverged.

That recurring job deserves its own shape because diagnosis is not just
reverse authoring. It asks different questions. What state was stamped when?
What changed later? Which layer is reading which version of reality? What is
live on the record and what only exists on the type?

In Spine, that need became `spine_schema_validate`, a skill explicitly about
diagnosing live schema and record drift rather than inventing a new schema
from scratch.

The broader lesson is that mature agent systems should not only help you make
new things. They should help you explain old things that now behave oddly.
