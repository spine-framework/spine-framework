---
title: Build a Custom Dashboard
description: "Guide to adding a custom dashboard page, fetching records and observability metrics, and registering app routes."
guide_type: task
status: stable
layer: guide
audience: [developer]
tags: [dashboard, custom-apps, crud]
related_primitives: [apps, items]
related_functions: [admin-data, observability]
related_guides: [create-an-app, create-a-component]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Build a Custom Dashboard

This guide builds a custom page that aggregates records and observability metrics.

## 1. Declare the route in your manifest

```json
{
  "nav_items": [
    { "title": "Dashboard", "path": "/assets/dashboard", "icon": "LayoutDashboard", "order": 1 }
  ]
}
```

## 2. Create the page

Add `custom/apps/<app>/pages/Dashboard.tsx`:

```tsx
import { useEffect, useState } from 'react'
import { apiFetch } from '@core/lib/api'
import { useCurrentApp } from '@core/contexts/AppContext'
import { useAppPath } from '@core/hooks/useAppPath'

export default function Dashboard () {
  const app = useCurrentApp()
  const appPath = useAppPath()
  const [assets, setAssets] = useState([])
  const [metrics, setMetrics] = useState(null)

  useEffect(() => {
    apiFetch('/api/admin-data?action=list&entity=items&type_slug=asset&limit=5')
      .then(r => r.json()).then(j => setAssets(j.data))

    apiFetch('/api/observability?action=event_volume&range=24h')
      .then(r => r.json()).then(j => setMetrics(j.data))
  }, [])

  return (
    <div>
      <h1>{app.name} Dashboard</h1>
      <section>
        <h2>Recent Assets</h2>
        <ul>{assets.map(a => <li key={a.id}>{a.title}</li>)}</ul>
      </section>
      <section>
        <h2>Event Volume (24h)</h2>
        <pre>{JSON.stringify(metrics, null, 2)}</pre>
      </section>
    </div>
  )
}
```

## 3. Register the route in the app entry point

In `custom/apps/<app>/index.tsx`:

```tsx
import { Routes, Route } from 'react-router-dom'
import Dashboard from './pages/Dashboard'

export default function App () {
  return (
    <Routes>
      <Route path="dashboard" element={<Dashboard />} />
    </Routes>
  )
}
```

## 4. Add custom analytics if needed

For app-specific metrics, create a custom function such as `custom_asset-metrics.ts` that queries the database and returns JSON. Call it from the dashboard with `apiFetch('/.netlify/functions/custom_asset-metrics')`.

## Common pitfalls

- Custom app routes are relative to `route_prefix`. Use `useAppPath` for internal links.
- Wrap pages in the framework's `AppProvider` so `useCurrentApp` works.
- Always route runtime record CRUD through `/api/admin-data`; do not create custom Netlify wrappers for record mutations.
- For heavy aggregations, consider a custom backend function and cache the result in a timer-driven item.
