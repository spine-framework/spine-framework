---
title: ai-agents
description: CRUD backend for AI agent configurations, model settings, tools, and capabilities.
function: ai-agents
status: stable
layer: reference
audience: [developer]
tags: [functions, api, ai-agents, crud]
related_primitives: [ai-agents]
related_functions: [ai-interactions, pipelines, embeddings]
related_guides: [add-an-ai-agent]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# ai-agents

## What it is

CRUD backend for AI agent configurations. Stores model settings, system prompts, tools, and capabilities so that LLM behavior can be edited from the admin UI without redeploying code.

## Route it handles

`/api/ai-agents`

## Key actions / endpoints

| Action | Method | Purpose |
|---|---|---|
| `list` | GET | List agents |
| `get` | GET | Agent by `id` |
| `create` | POST | New agent |
| `update` | PATCH | Update agent |
| `delete` | DELETE | Remove agent |
| `run` | invoked from code | Execute an agent |

## Request / response shape

Create/update body:

```json
{
  "name": "Support Triage Agent",
  "agent_type": "support_triage",
  "model_config": { "model": "gpt-4o-mini", "temperature": 0.2 },
  "system_prompt": "Classify incoming support messages...",
  "tools": ["search_knowledge", "create_ticket"],
  "capabilities": [],
  "constraints": {},
  "metadata": {},
  "app_id": "<uuid>"
}
```

Response is the created or sanitized agent record.

## Example usage

```tsx
const res = await apiFetch('/api/ai-agents?action=create', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({ name: 'Triage', agent_type: 'support_triage', system_prompt: '...' })
})
const agent = await res.json()
```

## Gotchas

- `name` and `agent_type` are required on create.
- `agent_type` is a convention, not a strict enum.
- Tool names must match capabilities implemented by the calling code.
- `run` is typically invoked from backend code or a trigger, not through this handler directly.

## Related docs

- [ai-interactions](./ai-interactions.md)
- [pipelines](./pipelines.md)
- [embeddings](./embeddings.md)
