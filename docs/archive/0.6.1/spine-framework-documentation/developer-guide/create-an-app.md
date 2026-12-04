---
title: Create an App
guide_type: how-to
audience: [developer]
prerequisites: []
layer: guide
status: stable
description: "Scaffold, configure, and register a new custom app on Spine."
tags: [custom-apps, frontend, backend, components, functions]
related_primitives: [apps, types, roles, items, threads]
related_functions: [admin-data, auth]
related_guides: [create-a-type, create-a-function, create-a-component]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Create an App

How to scaffold, configure, and run a new custom app on Spine.

## 1. Scaffold with the CLI

```bash
npm run spine-framework create-app my-app -- --name "My App" --role member
```

Options:

```bash
--name "My App"   # Display name (defaults to title-cased slug)
--role member     # Required role: member | support | system_admin (default: member)
--force           # Overwrite if directory already exists
```

This creates `custom/apps/my-app/manifest.json`, `custom/apps/my-app/index.tsx`,
and a `components/` folder, and inserts a row into the `apps` table.

## 2. Configure manifest.json

```json
// custom/apps/my-app/manifest.json
{
  "name": "My App",
  "slug": "my-app",
  "description": "What this app does",
  "version": "1.0.0",
  "route_prefix": "/my-app",
  "renderer": "custom",
  "required_roles": ["member"],
  "nav_items": [
    { "title": "Dashboard", "path": "/my-app/dashboard", "icon": "LayoutDashboard", "order": 1 }
  ],
  "dependencies": ["items", "threads"],
  "seed": [
    { "file": "seed/types.json", "table": "types", "conflict": "kind,slug", "inject_app_id": false }
  ],
  "entry_point": "./index.tsx"
}
```

Key fields:

- `required_roles` — any matching role on the user grants access (OR logic).
- `renderer` — `"custom"` if you control all UI/routing; `"generic"` if you want
  Spine to render list/detail pages from `nav_items` and type schemas.
- `seed` — seed files applied on install (see [Create a Type](./create-a-type.md)).

## 3. Build index.tsx

`index.tsx` is the React entry point. Core mounts it at `/{slug}/*`.

```tsx
// custom/apps/my-app/index.tsx
import * as React from 'react'
import { Routes, Route, Navigate } from 'react-router-dom'
import { AppShell } from '@core/components/layout/AppShell'
import { useAuth } from '@core/contexts/AuthContext'
import MyAppSidebar from './components/MyAppSidebar'

function Dashboard() {
  const { user } = useAuth()
  return (
    <div className="p-6">
      <h1 className="text-2xl font-bold">Dashboard</h1>
      <p className="text-slate-500">Welcome, {user?.full_name}</p>
    </div>
  )
}

export default function MyApp() {
  return (
    <AppShell sidebar={<MyAppSidebar />}>
      <Routes>
        <Route index element={<Navigate to="dashboard" replace />} />
        <Route path="dashboard" element={<Dashboard />} />
      </Routes>
    </AppShell>
  )
}
```

Rules:

- Always `export default` the root component.
- Use `@core/...` imports for anything from core.
- Routes are relative to `route_prefix` — `/my-app/dashboard` is `path="dashboard"` here.

## 4. Assemble and run

```bash
npm run assemble
netlify dev
```

Navigate to `http://localhost:8888/my-app`.

## 5. Verify

```bash
# App files exist
ls custom/apps/my-app/

# App is registered in the database
curl http://localhost:8888/api/apps?action=list -H "Authorization: Bearer <jwt>"
# response should include your slug
```

## File structure reference

```
custom/apps/my-app/
  manifest.json              required
  index.tsx                  required: default export = root component
  components/
    MyAppSidebar.tsx         optional: custom sidebar
  pages/
    DashboardPage.tsx         optional: split pages out for readability
  seed/
    types.json                optional: type definitions installed on setup
```

## Next steps

- [Create a Type](./create-a-type.md) — define the schema for your app's data
- [Create a Function](./create-a-function.md) — add a backend API to your app
- [Create a Component](./create-a-component.md) — build reusable UI

## Gotchas

- Choose `renderer: "custom"` unless you specifically want the generic
  list/detail shell — mixing the two is confusing.
- `required_roles` is OR, not AND: any one matching role grants access.
- Never import core with a relative path like `../../../../.framework/src/...`;
  use `@core/...`, which resolves to `.assembled/src` in dev and build.
- Forgetting `npm run assemble` after editing `manifest.json` means your
  changes will not show up in `netlify dev`.
