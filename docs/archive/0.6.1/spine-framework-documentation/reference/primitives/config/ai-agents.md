---
title: AI Agents
primitive: ai-agents
kind: config
surfaced_in_admin_ui: true
rls_enabled: true
status: stable
layer: reference
audience: [developer]
tags: [ai-agents, prompt-configs, pipelines, embeddings]
related_primitives: [prompt-configs, pipelines, embeddings]
related_functions: [ai-agents, ai-interactions]
description: "Stored configurations for LLM-powered agents with model, prompt, and tool bindings."
related_guides: [add-an-ai-agent]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

## Purpose

Stored configurations for LLM-powered agents, including model config, system prompt, and tool bindings.

## Problem it solves

You want reusable AI personas (support triage, solution assistant) whose prompts and models can be edited in admin without redeploying code.

**Why it exists (5-whys):**

1. Personas, models, and tool envelopes change per app and per deployment — code-bound agents mean redeploys for prompt tuning.
2. `config` JSONB (model, tools, retrieval policy, behavior knobs) beats a column per possible knob — agent configuration is open-ended.
3. `UNIQUE(app_id, slug)` + `type_id` make agents domain vocabulary — "triage agent" vs "solution agent" are app-declared, seeded, and upgradable like every other config primitive.
4. The agent runner is generic — it resolves agent row → prompt config → tool envelope per episode. One runner, many personas, zero per-agent code.
5. **Root:** AI behavior is the newest layer of "domain as data" — `ai_agents` makes the agent itself a governed declaration so what runs autonomously is seeded, scoped, and editable in admin. *(confirmed 2026-11-13)*

See the long-form article: [Why ai-agents exists](../../../../articles/ai-agents.md).

## What it stores / does

- `name`, `agent_type`, `model_config`, `system_prompt`, and `tools`.
- Referenced by name/slug from custom functions and the `ai-agents` API.

## How it works

- **Backend:** `.framework/functions/ai-agents.ts` exposes CRUD and a `run` action. `ai-interactions.ts` captures feedback.
- **Frontend:** `AIAgentsPage.tsx` and `AIAgentDetailPage.tsx`.

## When to use it in a custom app

Use AI agents when your app needs LLM inference configurable by admins:

- First-line support triage.
- KB article generation from a ticket.
- Codebase Q&A.

## How to use it

```json
// seed/ai-agents.json
{
  "name": "Support Triage Agent",
  "agent_type": "support_triage",
  "model_config": { "model": "gpt-4o-mini", "temperature": 0.2 },
  "system_prompt": "You classify incoming support messages...",
  "tools": ["search_knowledge", "create_ticket"]
}
```

```ts
const agentId = await resolveAgentId('Support Triage Agent')
const { data } = await adminDb.from('ai_agents').select('*').eq('id', agentId).single()
// run inference with data.system_prompt and data.model_config
```

## Gotchas / rules

- Agent names are hardcoded by convention in custom functions. If you rename an agent, update every function that references it.
- `agent_type` is a convention, not a strict enum.
- Tool names must match capabilities implemented in your calling code.

## Related docs

- [Prompt Configs](prompt-configs.md)
- [Embeddings](embeddings.md)
