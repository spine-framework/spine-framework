---
title: "IT-05 — The difference between what the file says and what reality says"
kind: narrative
verified_against: e209bc2b
verified_on: 2026-11-27
asserted_by:
  - "Owner direction + editorial roadmap, 2026-11-27 — agentic journeys trilogy draft"
---


# IT-05 — The difference between what the file says and what reality says

One of the hardest habits to build is the habit of distrusting a tidy
declaration when the live system has reasons to drift.

Files say what should exist. Running systems say what does exist. Those two
things overlap most of the time, but not always. A migration says a column
exists; the database in front of you disagrees. A manifest looks correct in
the worktree; a fresh clone fails integrity. A policy says a caller should be
able to read a row; an explicit filter drops it before RLS even matters.

These are not edge cases to dismiss. They are exactly the situations in
which an agent will be most tempted to over-trust the static description.

The lesson is simple and hard: when something important does not line up,
reality wins. Check the live state. Check the actual artifact. Check the
fresh install. Check the deployed behavior. Do not edit history just to make
the files feel coherent.

Systems become more reliable when they treat live disagreement as a signal,
not an inconvenience.
