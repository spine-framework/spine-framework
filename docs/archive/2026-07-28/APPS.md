---
describes:
  commit: docs-baseline-0.6.1
  version: "pre-0.6.1"
  note: "pre-contract docs snapshot archived 2026-07-28; see git history for provenance"
---

# Spine Framework App Development

Apps are the primary way to extend Spine Framework functionality. This guide covers creating, installing, and managing apps.

## What is an App?

An app in Spine Framework is:
- A self-contained feature module
- Has its own types, roles, and permissions
- Can define pages, components, and API endpoints
- Installs into `custom/apps/<app-slug>/`

## App Structure

```
custom/apps/my-app/
├── index.tsx           # Entry point & routes
├── manifest.json       # App configuration
├── seed/
│   ├── types.json     # Custom types
│   ├── roles.json     # Custom roles
│   └── link-types.json # Link definitions
├── pages/
│   ├── Dashboard.tsx
│   └── Settings.tsx
├── components/
│   └── MyComponent.tsx
├── api/
│   └── handlers.ts
├── hooks/
│   └── useMyData.ts
└── README.md
```

## manifest.json

The manifest defines your app's metadata and configuration:

```json
{
  "slug": "my-app",
  "name": "My App",
  "description": "What this app does",
  "version": "1.0.0",
  "icon": "app-icon",
  "color": "#3B82F6",
  "route_prefix": "/my-app",
  "renderer": "generic",
  "min_role": "member",
  "nav_items": [
    {
      "label": "Dashboard",
      "path": "/my-app",
      "icon": "layout-dashboard"
    }
  ]
}
```

### Renderer Types

- `generic` - Uses framework's generic app shell
- `custom` - Full custom rendering (you control everything)
- `none` - No UI (backend-only app)

## Creating an App

### 1. Scaffold the App

```bash
npx spine-cli app:create my-app
```

### 2. Define Types

Edit `seed/types.json`:

```json
[
  {
    "kind": "item",
    "slug": "my_entity",
    "name": "My Entity",
    "description": "Custom entity for my app",
    "icon": "box",
    "color": "#3B82F6",
    "ownership": "tenant",
    "is_active": true,
    "design_schema": {
      "scope": "account",
      "fields": {
        "title": {
          "label": "Title",
          "required": true,
          "data_type": "text",
          "permissions": {
            "system_admin": ["read", "write"],
            "member": ["read"]
          }
        }
      },
      "record_permissions": {
        "member": ["read"],
        "system_admin": ["create", "read", "update", "delete"]
      }
    }
  }
]
```

### 3. Create Pages

```tsx
// pages/Dashboard.tsx
import { useItems } from '../../../.framework/src/hooks/useItems'

export function Dashboard() {
  const { items, loading } = useItems('my_entity')

  if (loading) return <div>Loading...</div>

  return (
    <div>
      <h1>My Entities</h1>
      {items.map(item => (
        <div key={item.id}>{item.data.title}</div>
      ))}
    </div>
  )
}
```

### 4. Wire Up Routes

```tsx
// index.tsx
import { Routes, Route } from 'react-router-dom'
import { Dashboard } from './pages/Dashboard'

export default function MyApp() {
  return (
    <Routes>
      <Route path="/" element={<Dashboard />} />
    </Routes>
  )
}
```

### 5. Install & Test

```bash
# The CLI automatically installs to custom/apps/
npx spine-cli app:install ./my-app

# Apply seed data
npx spine-cli seed --app=my-app

# Restart dev server
npm run dev
```

## Publishing Apps

### Prepare for npm

1. Update `package.json`:

```json
{
  "name": "spine-framework-my-app",
  "version": "1.0.0",
  "files": [
    "index.tsx",
    "manifest.json",
    "seed/",
    "pages/",
    "components/"
  ],
  "peerDependencies": {
    "spine-framework": ">=0.1.0"
  }
}
```

2. Build and test:

```bash
npm run build
npm run test
```

3. Publish:

```bash
npm publish --tag next
```

## App Installation API

Programmatically install apps:

```typescript
import { installApp } from 'spine-framework/cli'

await installApp({
  source: 'npm',  // or 'local', 'git'
  name: 'spine-framework-portal',
  targetDir: './custom/apps/portal'
})
```

## Best Practices

### Do:
- Keep apps self-contained
- Use semantic versioning
- Document your types and roles
- Provide sensible defaults

### Don't:
- Modify framework core tables
- Hardcode IDs or slugs that might conflict
- Skip the manifest.json
- Forget to handle errors gracefully

## Example Apps

- **portal** - Customer portal with courses, community, support
- **cortex** - AI-powered CRM, support, knowledge base
- **marketplace** - Extension marketplace for apps

See `custom/apps/` for reference implementations.
