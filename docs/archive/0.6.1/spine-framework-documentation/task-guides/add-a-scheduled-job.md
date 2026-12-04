---
title: Add a Scheduled Job
description: "Guide to scheduling recurring work with Spine timers, Netlify cron triggers, and idempotent target functions or pipelines."
guide_type: task
status: stable
layer: guide
audience: [developer]
tags: [scheduled-jobs, pipelines, custom-apps]
related_primitives: [timers, pipelines]
related_functions: [system-cron]
related_guides: [create-a-function]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Add a Scheduled Job

This guide schedules recurring work using a Spine timer.

## 1. Seed the timer

Create or edit `custom/apps/<app>/seed/timers.json`:

```json
[
  {
    "name": "Daily Asset Cleanup",
    "timer_type": "cron",
    "schedule": "0 6 * * *",
    "target_type": "function",
    "target_action": "custom_asset-cleanup.run",
    "pipeline_id": null
  }
]
```

Reference it in `manifest.json`:

```json
{
  "seed": [
    { "file": "seed/timers.json", "table": "timers", "conflict": "name", "inject_app_id": true }
  ]
}
```

## 2. Create the target function

Add `custom/apps/<app>/functions/custom_asset-cleanup.ts`:

```ts
export default async (req, context) => {
  const res = await fetch(`${process.env.URL}/api/admin-data?action=list&entity=items&type_slug=asset&filters=status:archived`, {
    headers: { 'Content-Type': 'application/json' }
  })
  const { data } = await res.json()

  for (const record of data) {
    await fetch(`${process.env.URL}/api/admin-data?entity=items&id=${record.id}`, {
      method: 'PATCH',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ is_active: false })
    })
  }

  return new Response(JSON.stringify({ processed: data.length }))
}
```

## 3. Wire a Netlify cron trigger

Netlify cron/scheduled functions invoke `.framework/functions/system-cron.ts`. Add a scheduled function entry to your `netlify.toml` or scheduled function configuration so `system-cron.ts` runs at the desired interval.

```toml
[functions.system-cron]
schedule = "@daily"
```

## 4. Alternative: pipeline timer

To run a pipeline instead of a function, set:

```json
{
  "target_type": "pipeline",
  "target_action": "run",
  "pipeline_id": "<pipeline-uuid>"
}
```

## Common pitfalls

- `system-cron.ts` evaluates both timers and threshold alerts. Keep your function idempotent.
- Timers run in a service context; use API keys or service-role credentials if calling functions directly.
- Prefer calling `/api/admin-data` from the timer target so that triggers and audit logs still fire.
- A missing or misconfigured Netlify cron trigger means the timer never runs.
