---
title: "SJ-04 — If the path is shared, it must be canonical"
kind: narrative
verified_against: e209bc2b
verified_on: 2026-11-27
asserted_by:
  - "Owner direction + editorial roadmap, 2026-11-27 — agentic journeys trilogy draft"
---


# SJ-04 — If the path is shared, it must be canonical

One of the most expensive illusions in a growing system is the idea that a
dozen slightly different versions of the same critical path are harmless.
They are not harmless. They are drift machines.

Spine learned this around runtime CRUD. It was not enough for the framework
to provide a shared endpoint in theory if apps could still wrap or fork that
path in practice. The more important the path, the more dangerous the fork.

The general lesson is broad: if every serious app or team needs the same
behavior — validation, permissions, audit, triggers, stamping, safety — then
that behavior has to live in one governed place. Otherwise every local
workaround teaches the system a slightly different truth.

This is especially important with agents. A duplicated path looks like a
reusable pattern. The agent cannot always see that it is actually a local
fork of a contract that should have remained singular.

So the rule became simple: if the path is shared, make it canonical. Use the
real path or admit that the framework is missing something and extend it in
a principled way. Do not let convenience create shadow infrastructure.

That discipline is not glamorous. It is one of the quiet reasons systems
remain intelligible after their first successful demo.
