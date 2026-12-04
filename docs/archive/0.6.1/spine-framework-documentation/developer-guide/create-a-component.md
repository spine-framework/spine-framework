---
title: Create a Component
guide_type: how-to
audience: [developer]
prerequisites: []
layer: guide
status: stable
description: "Build a React component inside a custom app using core hooks and UI primitives."
tags: [components, frontend, custom-apps]
related_primitives: [apps, items]
related_functions: [admin-data]
related_guides: [create-an-app, create-a-function, test-your-code]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Create a Component

How to build React components inside a custom app using core hooks, UI
primitives, and layout components.

## Where components live

```
custom/apps/my-app/
  components/
    MyAppSidebar.tsx     navigation sidebar
    MyFeatureCard.tsx    any reusable UI piece
    MyDataTable.tsx      data display
```

Components are local to your app and never imported by core.

## 1. Follow the import rules

```tsx
// Correct — use @core alias for anything from core
import { useAuth } from '@core/contexts/AuthContext'
import { Button } from '@core/components/ui/button'
import { AppShell } from '@core/components/layout/AppShell'

// Correct — relative imports within your own app
import MyFeatureCard from './MyFeatureCard'

// Wrong — never use relative paths to .framework
import { useAuth } from '../../../../.framework/src/contexts/AuthContext'
```

## 2. Build a sidebar

```tsx
// custom/apps/my-app/components/MyAppSidebar.tsx
import * as React from 'react'
import { useNavigate, useLocation } from 'react-router-dom'
import {
  Sidebar, SidebarContent, SidebarGroup, SidebarGroupContent,
  SidebarGroupLabel, SidebarHeader, SidebarMenu, SidebarMenuButton,
  SidebarMenuItem, SidebarRail,
} from '@core/components/ui/sidebar'
import { LayoutDashboard } from 'lucide-react'

const navItems = [{ title: 'Dashboard', url: '/my-app/dashboard', icon: LayoutDashboard }]

export function MyAppSidebar() {
  const navigate = useNavigate()
  const location = useLocation()

  return (
    <Sidebar>
      <SidebarHeader><span className="font-semibold px-2">My App</span></SidebarHeader>
      <SidebarContent>
        <SidebarGroup>
          <SidebarGroupLabel>Navigation</SidebarGroupLabel>
          <SidebarGroupContent>
            <SidebarMenu>
              {navItems.map(item => (
                <SidebarMenuItem key={item.url}>
                  <SidebarMenuButton
                    isActive={location.pathname.startsWith(item.url)}
                    onClick={() => navigate(item.url)}
                  >
                    <item.icon className="w-4 h-4" />
                    <span>{item.title}</span>
                  </SidebarMenuButton>
                </SidebarMenuItem>
              ))}
            </SidebarMenu>
          </SidebarGroupContent>
        </SidebarGroup>
      </SidebarContent>
      <SidebarRail />
    </Sidebar>
  )
}
```

## 3. Fetch data in a component

```tsx
import * as React from 'react'
import { apiFetch } from '@core/lib/api'
import { LoadingSpinner } from '@core/components/ui/LoadingSpinner'

interface Item {
  id: string
  title: string
}

export function ItemList() {
  const [items, setItems] = React.useState<Item[]>([])
  const [loading, setLoading] = React.useState(true)

  React.useEffect(() => {
    apiFetch('/api/admin-data?action=list&entity=items&type_slug=my_record')
      .then(r => r.json())
      .then(({ data }) => setItems(data || []))
      .finally(() => setLoading(false))
  }, [])

  if (loading) return <LoadingSpinner />

  return (
    <ul className="space-y-2">
      {items.map(item => (
        <li key={item.id} className="p-3 border rounded">{item.title}</li>
      ))}
    </ul>
  )
}
```

## Available core UI components

All from `@core/components/ui/...` (shadcn/ui): `button` (`Button`), `badge`
(`Badge`), `card` (`Card`, `CardHeader`, `CardContent`), `dialog` (`Dialog`,
`DialogContent`, `DialogHeader`), `input` (`Input`), `select` (`Select`,
`SelectContent`, `SelectItem`), `sidebar` (`Sidebar`, `SidebarMenu`,
`SidebarMenuItem`), `tabs` (`Tabs`, `TabsList`, `TabsTrigger`, `TabsContent`),
`LoadingSpinner` (`@core/components/ui/LoadingSpinner`).

## Available core hooks

| Import | Hook | Purpose |
|--------|------|---------|
| `@core/contexts/AuthContext` | `useAuth()` | Current user, login/logout |
| `@core/contexts/AppContext` | `useCurrentApp()` | Current app record |
| `@core/lib/api` | `apiFetch()` | Auth-aware fetch wrapper |

## Next steps

- [Add a Webhook Handler](./add-a-webhook-handler.md) — react to system events
- [Test Your Code](./test-your-code.md) — test your components and functions

## Gotchas

- `apiFetch` handles auth headers and the `/api` proxy — do not call `fetch`
  directly for authenticated endpoints.
- Fetch runtime records through `/api/admin-data`, not a bespoke function.
- Never reach into `.framework/` with a relative path; use `@core/...`, which
  resolves to `.assembled/src`.
- Components are not shared automatically between apps — duplicate or extract
  to a shared location deliberately if two apps need the same piece.
