---
title: "SJ-03 — A framework needs a border"
kind: narrative
verified_against: e209bc2b
verified_on: 2026-11-27
asserted_by:
  - "Owner direction + editorial roadmap, 2026-11-27 — agentic journeys trilogy draft"
---


# SJ-03 — A framework needs a border

Shared systems fail in a predictable way: people patch the center from the
outside because it is convenient in the moment. It feels efficient. It feels
practical. It quietly destroys upgradeability.

Spine learned this by hardening the distinction between core and custom.
The framework tree had to be sealed. Project work had to live somewhere
else. That boundary was not aesthetic. It was the condition under which the
framework could be upgraded without destroying the work built on top of it.

This is a useful lesson beyond Spine. As soon as AI enters the workflow,
blurry boundaries become more expensive. A human may remember that a local
patch in a shared layer is temporary. An agent sees reachable code and an
available fix path. Unless the system teaches the boundary explicitly, the
agent will optimize for local success rather than long-term integrity.

So the border has to be legible. It has to be encoded in file layout,
imports, docs, tests, and workflows. "Core never imports custom" is not just
an engineering preference. It is a statement about ownership and survivable
change.

Once that border exists, a lot of other questions get easier. Where does a
new behavior belong? What is safe to customize? What can be upgraded? What
should be reported upstream instead of patched locally? The border is what
turns those questions from judgment calls into repeatable decisions.
