---
title: Prompt Configs
primitive: prompt-configs
kind: config
surfaced_in_admin_ui: true
rls_enabled: true
status: stable
layer: reference
audience: [developer]
tags: [prompt-configs, ai-agents, pipelines]
related_primitives: [ai-agents, pipelines]
related_functions: [prompt-configs]
description: "Reusable LLM prompt templates with variable substitution."
related_guides: [add-an-ai-agent]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

## Purpose

Reusable LLM prompt templates with variable substitution.

## Problem it solves

You want prompts to be editable in admin without redeploying code, and you want consistent variable naming across agents.

**Why it exists (5-whys):**

1. Prompts are edited constantly — code-bound prompts mean redeploys for wording and no audit of what the model was told.
2. `config` + consistent variable conventions (`{{ticket}}`, `{{history}}`) let different agents share prompt structure without forking strings — templating needs declared config, not concatenation.
3. `UNIQUE(app_id, slug)` makes prompts app vocabulary — seeded, versioned per app, overridable per account.
4. Persona (agent) vs text (prompt) evolve independently — one agent can A/B prompts; one prompt can serve multiple agents.
5. **Root:** what you tell the model *is* behavior — `prompt_configs` makes prompts governed data: editable in admin, seeded per app, and resolvable at runtime without a deploy. *(confirmed 2026-11-13)*

See the long-form article: [Why prompt-configs exists](../../../../articles/prompt-configs.md).

## What it stores / does

- `name`/`slug`, `prompt_template`, and optional `variables`.
- Resolved by slug in custom functions.

## How it works

- **Backend:** `.framework/functions/prompt-configs.ts` exposes CRUD.
- **Frontend:** `PromptConfigsPage.tsx` and `PromptConfigDetailPage.tsx`.

## When to use it in a custom app

Use prompt configs for any LLM prompt that might be tuned over time:

- Support triage prompt.
- KB generation prompt.
- Research/intake prompts.

## How to use it

```json
// seed/prompt-configs.json
{
  "name": "workbench_research",
  "prompt_template": "Analyze the following work item...\n\n{{context}}",
  "variables": ["context"]
}
```

```ts
const promptId = await resolvePromptConfigId('workbench_research')
const { data } = await adminDb.from('prompt_configs').select('*').eq('id', promptId).single()
const filled = data.prompt_template.replace('{{context}}', context)
```

## Gotchas / rules

- Prompt slugs are hardcoded in custom functions. Keep them in sync.
- Variable substitution is manual string replacement; there is no built-in templating engine beyond simple `{{var}}` replacement.

## Related docs

- [AI Agents](ai-agents.md)
- [Pipelines](pipelines.md)
