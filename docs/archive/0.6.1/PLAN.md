---
describes:
  commit: e271544
  version: "0.6.1"
  note: "root doc archived at 0.6.1"
---

# Spine Framework — Launch Prep Plan

**Status:** planning complete, awaiting implementation start  
**Last updated:** 2026-08-03  
**Owner:** Spine Framework Architect / Devin

---

## 1. Executive summary

This plan consolidates the launch-prep work into five workstreams. The highest priority is fixing the core migration set, because the current `public.embeddings` table definition in `001_schema.sql` does not match what the framework code expects, which breaks fresh installs, vector search, and CIL embedding generation.

### Critical launch blockers

1. `public.embeddings` is defined as a config-style table; the code expects a vector table with `embedding vector(1536)`, `document_id`, `chunk_index`, `content`, etc.
2. Fresh installs likely lack `ENABLE ROW LEVEL SECURITY` on base tables (only archived migration `006_rls.sql` contained those statements).
3. `public.observability` has RLS disabled and needs policies so the Knowledge Agent can read it safely.
4. Custom-app-specific seeds (workbench, cortex, portal) are scattered inside `.framework/migrations/`, violating the core/custom boundary.

---

## 2. Decisions

| Topic | Decision |
|---|---|
| Migration strategy | Hybrid small core migration set: structure, rules, indexes, permissions, core system data only. App-specific seeds move to `custom/apps/<slug>/seed/`. |
| Lens configuration | Declare per-app lens config in `custom/apps/<slug>/manifest.json` under `config.knowledge_lens`; `install-app` copies it to `public.apps.config`. Runtime agent reads from the DB row. |
| Knowledge Agent scope | No rewrite of CIL or KB functions. Agent retrieves across existing sources: KB articles (`items` of KB types), CIL chunks (`items` with `kb_type = 'cil_chunk'`), and logs/observability. |
| Admin UI instructions | Add a reusable `PageInstructions` collapse component to every admin page; hardcoded copy for now. |
| Customer status page | Dynamic, derived from `logs` / `observability` outcomes. |
| Archive | Keep `migrations/archive/` for now; prune before final launch. |
| Unused CIL tables | Drop `cil_files`, `cil_chunks`, `cil_docs`, `cil_ingestion_status` from fresh-install schema (confirmed unused by active code). |
| Embeddings table shape | Restore the archived vector-table shape: `model_id`, `document_id`, `chunk_index`, `content`, `embedding vector(1536)`, `metadata`, plus lifecycle columns `approved_at`, `revoked_at`, `content_hash`. |

---

## 3. Workstreams

### Workstream 1: Consolidated core migration set

**Goal:** A clean, small set of framework migrations that produce a working, secure fresh install.

#### 1.1 Schema corrections

- Fix `public.embeddings` to the real vector table shape:
  ```sql
  CREATE TABLE public.embeddings (
    id uuid PRIMARY KEY DEFAULT gen_random_uuid(),
    account_id uuid NOT NULL,
    model_id text NOT NULL,
    document_id text NOT NULL,
    chunk_index integer NOT NULL DEFAULT 0,
    content text NOT NULL,
    embedding vector(1536),
    metadata jsonb DEFAULT '{}',
    approved_at timestamptz,
    revoked_at timestamptz,
    content_hash text,
    created_at timestamptz DEFAULT now(),
    updated_at timestamptz DEFAULT now(),
    UNIQUE(model_id, document_id, chunk_index)
  );
  ```
- Drop the unused legacy CIL tables from fresh install: `cil_files`, `cil_chunks`, `cil_docs`, `cil_ingestion_status`.
- Keep `items`, `threads`, `messages`, `links`, `attachments`, `watchers`, `accounts`, `people`, `types`, `apps`, `roles`, `link_types`, `pipelines`, `pipeline_executions`, `triggers`, `trigger_executions`, `timers`, `prompt_configs`, `integrations`, `logs`, `observability`, `test_runs`, `test_cases`, `ai_agents`, `api_keys`, `invites`, `alerts`, `item_progress`, `account_paths`, `system_settings`, `webhook_handlers`, `webhook_deliveries`, `api_key_usage_logs`.

#### 1.2 RLS and policies

- `ALTER TABLE ... ENABLE ROW LEVEL SECURITY` on every tenant table in the fresh-install schema.
- Add tenant-isolation policies using `current_actor_id()` and `get_accessible_accounts()`.
- Add explicit policies for `public.observability` so the Knowledge Agent can read runtime metrics.

#### 1.3 Boundary cleanup

- Move framework migrations that seed workbench/cortex/portal-specific data into the relevant app's `seed/` directory:
  - `032_workbench_seed.sql`
  - `032_workbench_research_agent.sql`
  - `033_workbench_intake_agent.sql`
  - `034_workbench_child_ticket_types.sql`
  - `035_workbench_child_ticket_agents.sql`
  - `044_update_workbench_types.sql`
  - `048_kb_prompt_integration.sql`
  - `049_kb_custom_app_types.sql`
  - `050_kb_validation_schema.sql`
  - `013_funnel_intelligence.sql`
  - `029_tighten_support_triage_prompt.sql`
- Delete `custom/migrations/001_seed_workbench_types.sql` after merging its content into `custom/apps/workbench/seed/`.
- Resolve the duplicate `032` prefix.

#### 1.4 Proposed new file set

```
.framework/migrations/
  001_core_schema.sql          -- tables, extensions, indexes, triggers
  002_core_rls_and_functions.sql -- auth/RLS helpers, RPCs, policies
  003_core_system_data.sql     -- system_admin, spine-core app, admin app
  004_core_rpc_and_broker.sql  -- match_embeddings, integration broker
  005_core_observability.sql   -- observability RLS policies, trace/metric RPCs
```

Older active migrations are removed/merged into the above; archive is kept for now.

**Verification:** Run `npm run spine-framework migrate -- --dry-run` against a fresh database and confirm every table has RLS enabled.

---

### Workstream 2: Reusable admin instruction component

**Goal:** Every admin page has a consistent, collapsible instructions section.

#### 2.1 Component

Create `.framework/src/components/admin/PageInstructions.tsx` using the existing `Collapsible` pattern from `IntegrationDetailPage.tsx`.

Props:
```tsx
interface PageInstructionsProps {
  title?: string
  description: string
  sections?: Array<{
    title: string
    content: React.ReactNode
  }>
}
```

#### 2.2 Rollout

Add `<PageInstructions ... />` to each page under `.framework/src/pages/admin/`, excluding obvious test pages:

- Exclude: `*ShadcnTestPage.tsx`, `SelectTestPage.tsx`, `IncrementalShadcnTestPage.tsx`, `MinimalShadcnTestPage.tsx`, `ExtendedShadcnTestPage.tsx`, `ProperlyDesignedPage.tsx`, `DesignedPage.tsx`.
- Include: Apps, Types, Roles, Pipelines, Triggers, Timers, AI Agents, Prompt Configs, Embeddings, Integrations, API Keys, Logs, Observability Dashboard, Invites, CIL pages, KB admin page, etc.

Content is hardcoded per page for now.

---

### Workstream 3: Knowledge Agent

**Goal:** A single agent that can answer prompts using articles, CIL chunks, and runtime context without rewriting the existing CIL/KB functions.

#### 3.1 Why no big merge is needed

Both KB articles and CIL chunks are already stored as `items`:

- KB articles: `items` of type `kb_article`, `kb-spine-admin`, `kb-spine-internal`, `kb-spine-public`, `kb-account`.
- CIL chunks: `items` with `data->>kb_type = 'cil_chunk'`.
- Logs/observability: `logs` and `observability` tables, accessible via `/api/logs` and `/api/observability`.

#### 3.2 Lens configuration per app

Add to each app's `manifest.json`:

```json
{
  "config": {
    "knowledge_lens": {
      "default_persona": "developer",
      "personas": {
        "developer": {
          "sources": ["cil_chunk", "kb-spine-internal", "kb-spine-admin", "logs"],
          "vector_types": ["semantic", "structure"],
          "boost": { "cil_chunk": 1.2, "kb-spine-internal": 1.0 }
        },
        "operator": {
          "sources": ["kb-spine-public", "kb-account", "observability", "logs"],
          "vector_types": ["semantic"],
          "boost": { "observability": 1.3 }
        },
        "customer": {
          "sources": ["kb-spine-public", "kb-account"],
          "vector_types": ["semantic"]
        }
      }
    }
  }
}
```

`install-app` copies this into `public.apps.config`. The agent reads `public.apps.config.knowledge_lens` at runtime.

#### 3.3 Retrieval pipeline

1. Determine persona from prompt context or user role.
2. Read lens config for allowed sources and boosts.
3. Parallel retrieval:
   - Semantic/text search over `items` (KB + CIL) via `/api/admin-data` and `/api/embeddings?action=search`.
   - Recent logs / observability context via `/api/logs` and `/api/observability`.
4. Combine, apply source boosts, and generate answer.

#### 3.4 Required DB support

- Fixed `public.embeddings` table (Workstream 1).
- RLS policies on `public.observability` so the agent can read it.

---

### Workstream 4: Security audit

| Priority | Item |
|---|---|
| Critical | Fix `public.embeddings` schema and enable RLS on all tenant tables in fresh install. |
| Critical | Add RLS policies for `public.observability`. |
| Critical | Move custom-app seeds out of framework migrations. |
| High | Audit `GRANT EXECUTE ... TO anon` on `match_embeddings` and observability RPCs. |
| High | Verify custom functions route runtime CRUD through `/api/admin-data`. |
| High | Review `integrations.credentials` and `api_keys` secret handling (currently JSONB). |
| Medium | Separate production/local secrets; ensure no service role keys in client bundle. |
| Medium | Add retention policy for `logs` and `observability`. |

---

### Workstream 5: Performance quick wins

| Priority | Item | Effort |
|---|---|---|
| High | Add GIN indexes on `items.data`, `logs.metadata`, `observability.context`. | Small |
| High | Add partial indexes on `logs(account_id, started_at)` for trace queries. | Small |
| High | Confirm HNSW index on `embeddings.embedding` exists and is usable. | Small |
| Medium | Implement retention/cleanup for `logs` and `observability`. | Medium |
| Medium | Review custom app hooks for N+1 queries. | Medium |
| Low | Add materialized views for dashboards if metrics prove slow. | Large |

---

### Workstream 6: Dynamic customer status page

**Goal:** A public-facing page showing green/yellow/red status for core functions.

**Approach:**
- Derive health from `logs` and `observability`.
- Map each "core function" to a root span name or `source` value.
- Compute recent error rate / outcome over a sliding window (e.g. last hour).
- Display status cards: green (healthy), yellow (degraded), red (failing).

**Data source:** `get_trace_stats`, `get_metric_series`, or direct `logs` aggregation.

---

## 4. Shortest path with greatest return

If we can only do a few things before launch, do these in order:

1. **Fix `public.embeddings` in the consolidated schema.** Without this, fresh installs have no vector search and CIL breaks.
2. **Enable RLS on all tenant tables and add observability policies.** Without this, the system is not secure.
3. **Move app-specific seeds out of framework migrations.** Without this, the core/custom boundary is blurred and upgrades are unsafe.
4. **Add the reusable `PageInstructions` component to admin pages.** Low risk, high UX value.
5. **Implement the Knowledge Agent using existing endpoints and manifest-based lens config.** Builds on #1 and #2.

---

## 5. Next step

Start **Workstream 1** by drafting the new consolidated core migration set:

```bash
# Proposed action for Devin:
# 1. Create .framework/migrations/001_core_schema.sql
#    - correct public.embeddings table
#    - remove unused cil_* tables
#    - enable RLS on every tenant table
# 2. Create .framework/migrations/002_core_rls_and_functions.sql
#    - current_actor_id, get_accessible_accounts, account_paths trigger
#    - tenant isolation policies
# 3. Create .framework/migrations/003_core_system_data.sql
# 4. Create .framework/migrations/004_core_rpc_and_broker.sql
# 5. Create .framework/migrations/005_core_observability.sql
# 6. Move app-specific seeds to custom/apps/<slug>/seed/
# 7. Delete custom/migrations/001_seed_workbench_types.sql
# 8. Run --dry-run and verify
```

**Confirmation needed from user:** Proceed with drafting the consolidated core migration set as the next step?
