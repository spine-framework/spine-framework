---
describes:
  commit: docs-baseline-0.6.1
  version: "pre-0.6.1"
  note: "pre-contract docs snapshot archived 2026-07-28; see git history for provenance"
---

# Spine Framework Architecture

## Overview

Spine Framework is a modular, multi-tenant application platform built on:
- **Frontend**: React + TypeScript + Tailwind CSS
- **Backend**: Supabase (PostgreSQL + Auth + Realtime)
- **Edge**: Netlify/Vercel Edge Functions
- **Extension**: Custom workspace pattern

## Core Principles

1. **Framework-Agnostic Core** - Base platform knows nothing of specific apps
2. **App-Defined Data** - Types, roles, and schemas are defined by apps
3. **Custom Workspace** - Extensions live in `custom/` without modifying core
4. **RLS-First Security** - Row Level Security enforces all permissions

## System Layers

```
┌─────────────────────────────────────────────────────────────┐
│                      CUSTOM WORKSPACE                        │
│  ┌──────────┐ ┌──────────┐ ┌──────────┐ ┌──────────┐      │
│  │   Apps   │ │Components│ │Functions │ │Migrations│      │
│  └──────────┘ └──────────┘ └──────────┘ └──────────┘      │
│  (Your code - safe to modify)                               │
├─────────────────────────────────────────────────────────────┤
│                    SPINE FRAMEWORK                          │
│  ┌─────────────────────────────────────────────────────┐   │
│  │              React + React Router                    │   │
│  │  ┌────────────┐  ┌────────────┐  ┌────────────┐     │   │
│  │  │ App Router │  │   Auth     │  │    API     │     │   │
│  │  └────────────┘  └────────────┘  └────────────┘     │   │
│  └─────────────────────────────────────────────────────┘   │
│  (Read-only - never modify)                                │
├─────────────────────────────────────────────────────────────┤
│                     SUPABASE PLATFORM                         │
│  ┌────────────┐  ┌────────────┐  ┌────────────┐            │
│  │ PostgreSQL │  │    Auth    │  │  Realtime  │            │
│  └────────────┘  └────────────┘  └────────────┘            │
│  (RLS policies enforce security)                            │
└─────────────────────────────────────────────────────────────┘
```

## Database Schema

### Core Entities (spine-core)

| Entity | Purpose | Scope |
|--------|---------|-------|
| `accounts` | Multi-tenant organizations | platform |
| `people` | Users across accounts | platform |
| `items` | Typed records (deals, tickets, posts) | account |
| `threads` | Conversation threads | account |
| `messages` | Individual messages | account |
| `links` | Relationships between items | account |
| `attachments` | File attachments | account |
| `watchers` | Subscription/notification | account |

### Metadata Entities

| Entity | Purpose |
|--------|---------|
| `types` | Type definitions (item, account, link) |
| `apps` | Installed apps registry |
| `roles` | Role definitions and permissions |
| `app_installations` | Per-account app instances |

## Runtime Type System

Types are stored in `types` table with JSON design schemas:

```typescript
interface Type {
  slug: string           // Unique identifier
  kind: 'item' | 'account' | 'link'
  ownership: 'system' | 'tenant' | 'platform'
  design_schema: {
    scope: 'account' | 'platform' | 'system'
    fields: Record<string, FieldDef>
    record_permissions: Record<Role, Permission[]>
    views: Record<string, ViewConfig>
  }
}
```

Fields are defined with:
- Data type (text, number, boolean, select, date, datetime, json, textarea)
- Validation rules
- Permissions per role
- UI configuration

## App System

Apps are runtime-loaded modules:

### Registration
1. App manifest stored in `apps` table
2. Seed data in `custom/apps/<slug>/seed/`
3. Code in `custom/apps/<slug>/` (pages, components, hooks)

### Loading
1. Framework queries `apps` table on boot
2. Dynamic imports for `renderer='custom'` apps
3. Generic shell for `renderer='generic'` apps

### Routing
- Apps define `route_prefix` in manifest
- Framework's AppRouter generates routes dynamically
- First app becomes default redirect (`/` → first app)

## Security Model

### RLS (Row Level Security)

Every table has RLS policies checking:

```sql
-- Example: items table
CREATE POLICY item_access ON items
  FOR ALL USING (
    -- System admin: full access
    auth.role() = 'system_admin'
    OR
    -- Account member: account-scoped access
    (account_id IN (
      SELECT account_id FROM public.memberships
      WHERE person_id = auth.uid()
    ))
  );
```

### Permission Hierarchy

```
system_admin → Full system access
     ↓
support → Cross-account support role
     ↓
member → Standard user (account-scoped)
```

### Field-Level Permissions

```json
{
  "sensitive_field": {
    "permissions": {
      "system_admin": ["read", "write"],
      "support": ["read"],
      "member": []
    }
  }
}
```

## Extension Points

### Custom Apps
Add to `custom/apps/<name>/`:
- `index.tsx` - Entry point
- `manifest.json` - Configuration
- `seed/` - Types, roles, link-types
- `pages/`, `components/`, `hooks/`

### Custom Functions
Add to `custom/functions/`:
- Edge functions for API endpoints
- Webhook handlers
- Background jobs

### Custom Migrations
Add to `custom/migrations/`:
- Database schema changes
- Migration numbers continue from framework

## Data Flow

### Write Path
1. UI calls `apiFetch()` with item data
2. Edge function validates against type schema
3. Supabase inserts with RLS check
4. Realtime broadcasts change
5. UI updates via subscription

### Read Path
1. UI calls `useItems(type)` hook
2. Hook subscribes to realtime changes
3. Initial fetch with account_id filter
4. RLS ensures only accessible items returned

## Build System

### Assembly Process
```
1. Copy .framework/ → build/
2. Copy custom/ → build/
3. Merge app routes
4. Generate type definitions
5. Bundle with Vite
```

### Why Two-Level .devin?

- **Root `.devin/`** - Framework usage (CLI, setup, troubleshooting)
- **Custom `.devin/`** - Extension workflows (app install, custom functions)

This separation keeps framework concerns distinct from extension concerns.

## Deployment

### Framework Package (npm)
- `.framework/` - Core code
- `docs/` - Documentation
- `README.md` - Getting started

### App Packages (npm)
- `seed/` - Configuration data
- `index.tsx` - Entry point
- `manifest.json` - Metadata

### Custom Workspace (project)
- `custom/` - Project-specific code
- `.env` - Environment config
- `supabase/` - Database config

## Performance

### Optimizations
- Lazy-loaded app bundles
- Realtime subscriptions (no polling)
- Pre-computed aggregations in `item_aggregations`
- Funnel intelligence with materialized views

### Scaling Considerations
- Tenant-scoped queries use account_id indexes
- RLS policies add ~5% query overhead
- Edge functions cache auth tokens
- Connection pooling via Supabase

## Further Reading

- [Installation Guide](INSTALL.md)
- [App Development](APPS.md)
- [API Reference](spine-core--api-reference.md)
- [Developer Guides](dev-guides/)
