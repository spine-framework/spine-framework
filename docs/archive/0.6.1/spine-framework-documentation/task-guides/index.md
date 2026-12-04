---
title: Task Guides
description: "Overview of end-to-end recipes for adding types, agents, pipelines, webhooks, scheduled jobs, and dashboards to Spine apps."
guide_type: task
status: stable
layer: overview
audience: [developer]
tags: [crud, ai-agents, pipelines, webhooks, scheduled-jobs]
related_primitives: [apps]
related_functions: []
related_guides: [create-an-app]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Task Guides

These guides are end-to-end recipes for extending a Spine app. Each one lists the primitives to create, the functions and hooks to call, and the common pitfalls to avoid.

## Available guides

- [Add a CRUD type](./add-a-crud-type.md) — define a new item/thread/message/link type.
- [Add an AI agent](./add-an-ai-agent.md) — add an LLM-powered agent and call it from your app.
- [Add a pipeline](./add-a-pipeline.md) — create a reusable workflow and bind it to an event.
- [Add a webhook](./add-a-webhook.md) — receive external events through an integration handler.
- [Add a scheduled job](./add-a-scheduled-job.md) — run a pipeline or function on a cron schedule.
- [Build a custom dashboard](./build-a-custom-dashboard.md) — build a custom app page with aggregated data.

Most guides assume you have already created a custom app in `custom/apps/<app>/` with a `manifest.json` and entry point.
