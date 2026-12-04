---
title: Add an AI Agent
description: "Guide to seeding an LLM agent, adding prompt configs, and calling it from frontend code or a custom function."
guide_type: task
status: stable
layer: guide
audience: [developer]
tags: [ai-agents, custom-apps]
related_primitives: [ai-agents, prompt-configs]
related_functions: [ai-agents]
related_guides: [create-a-function]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Add an AI Agent

This guide adds a configurable LLM agent to your app and calls it from custom code.

## 1. Seed the agent

Create or edit `custom/apps/<app>/seed/ai-agents.json`:

```json
[
  {
    "name": "Asset Summary Agent",
    "agent_type": "asset_summary",
    "model_config": { "model": "gpt-4o-mini", "temperature": 0.2 },
    "system_prompt": "Summarize the following asset record in one sentence.",
    "tools": ["read_record"]
  }
]
```

Reference it in `manifest.json`:

```json
{
  "seed": [
    { "file": "seed/ai-agents.json", "table": "ai_agents", "conflict": "name", "inject_app_id": true }
  ]
}
```

## 2. Add a prompt config if needed

Create `custom/apps/<app>/seed/prompt-configs.json`:

```json
[
  {
    "name": "asset_summary",
    "purpose": "asset_summary",
    "messages": [
      { "role": "system", "content": "You summarize asset records." }
    ]
  }
]
```

## 3. Call the agent from the frontend

The `ai-agents` function exposes a `run` action. Pass the agent name and the record to summarize:

```tsx
const res = await apiFetch('/.netlify/functions/ai-agents', {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify({
    action: 'run',
    name: 'Asset Summary Agent',
    input: { record: asset }
  })
})
const { data } = await res.json()
```

## 4. (Optional) Wrap the call in a custom function

If you need to combine the agent run with other logic, create a custom function and call the framework endpoint from inside it:

```ts
export default async (req, context) => {
  const { record } = await req.json()

  const res = await fetch(`${process.env.URL}/.netlify/functions/ai-agents`, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({
      action: 'run',
      name: 'Asset Summary Agent',
      input: { record }
    })
  })

  const { data } = await res.json()
  return new Response(JSON.stringify(data))
}
```

## Common pitfalls

- Agent names are referenced by exact string match. If you rename an agent, update every caller.
- `agent_type` is a convention, not an enforced enum. Use it consistently in your code.
- Tool names must match capabilities your calling code implements.
- Capture interactions through `ai-interactions.ts` if you need training feedback or audit history.
