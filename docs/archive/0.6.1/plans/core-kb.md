---
describes:
  commit: e271544
  version: "0.6.1"
  note: "point-in-time plan archived at 0.6.1; superseded by shipped work or the app sunset (0019)"
---

# Core Spine KB Plan

## Purpose

Build a core knowledge base service in `.framework/` that owns multi-vector semantic search, explicit embedding lifecycle, and KB access for AI agents. Custom apps extend it by installing their own `kb-*` types and content, but they never duplicate the embedding/search infrastructure.

## Scope

- Core `kb` shared module and HTTP endpoint.
- `spine_kb_*` tools in the `spine-framework` MCP.
- Base `kb-*` types: `kb-spine-admin`, `kb-spine-internal`, `kb-spine-public`, `kb-account`.
- CIL integration: `kb.search` can include `cil_chunk` results.
- AI agent integration via `spine_kb_search` tool and `prompt_config.retrievalPolicy`.
- Custom app `kb-*` types (e.g. `kb-portal-public`) using the core `kb` service.

## Where it lives

```text
.framework/
  functions/
    admin-data.ts              (existing, full CRUD exports)
    kb.ts                      (Netlify HTTP endpoint, thin wrapper)
    _shared/
      kb.ts                    (core kb logic: search, ingest, reindex, revoke)
  mcp/
    tools/
      kb/                      (spine_kb_* tools)
        search.ts
        upsert.ts
        delete.ts
        ingest.ts
        reindex.ts
        revoke.ts
        publish.ts
        list-types.ts
  migrations/
    045_kb_items_rls.sql       (items scope='platform' RLS branch)
    046_kb_types.sql           (seed base kb-* types)
    047_match_embeddings_kb.sql (add filter_document_ids or sync with agent-runner usage)
    048_kb_embeddings.sql      (optional: embedding table RLS/indexes if needed)
  seeds/
    types/kb.json              (or co-located in 046 migration)

custom/apps/<app>/
  seed/types.json              (per-app kb-* types)
  pages/kb/*                   (optional app UI)
```

Core owns mechanism; custom owns content and app-specific schemas.

## Architecture

```text
User / AI Agent / Custom App
    ↓
/api/kb  or  spine-framework MCP (spine_kb_*)
    ↓
.framework/functions/_shared/kb.ts
    ├── record CRUD  →  import create/update/remove from admin-data.ts
    ├── search       →  match_embeddings + ctx.db items fetch + sanitizeRecordData
    ├── ingest       →  multi-vector embedding into public.embeddings
    ├── reindex      →  re-embed all published records of a type
    └── revoke       →  remove embeddings for a record
```

- `kb` never writes `items` directly. Record create/update/delete goes through the `admin-data` handler exports.
- `kb` reads `design_schema.functionality.kb` to know which fields to embed and chunk.
- Embeddings are explicit: `kb.ingest` is only invoked by `spine_kb_ingest`, `spine_kb_publish`, `spine_kb_reindex`, or the custom HTTP `/api/kb?action=ingest`.
- `kb.ingest` only embeds records with `status === 'published'`.
- `kb.search` post-filters by `type_slugs`, `app_id`, and `record_permissions`.

## Multi-type retrieval

`kb.search` is designed to retrieve across multiple `kb-*` types in a single query.

- **Input:** `query`, `type_slugs: string[]`, `sources: ('kb' | 'code' | 'all')[]`, optional `app_id`, optional `vector_fields`, `limit`, `offset`.
- **Scope:** For `sources` that include platform `kb-*` types, `match_embeddings` is called with the user's account plus `spine-system`. For account-only types, it uses the user's account.
- **Vector search:** The query is embedded once and `match_embeddings` is called. If `vector_fields` are specified, the search is filtered to those `metadata.vector_type` values. `filter_item_types`/`filter_document_ids` can be used if the RPC supports them; otherwise results are post-filtered by `metadata.type_slug`.
- **Record fetch + sanitization:** `kb.search` fetches each matched `items` record by `document_id` and runs `sanitizeRecordData` using that record's stamped `design_schema.record_permissions`. This is how a mixed result set can contain `kb-spine-public`, `kb-account`, and `kb-portal-public` records, each governed by its own type's permissions.
- **Projection:** Each sanitized record is projected to a common `kb_result` shape (`id`, `type_slug`, `title`, `snippet`, `app_id`, `similarity`, `source`).
- **Deduplication:** Multiple embeddings can point to the same record (e.g. title + chunks). `kb.search` deduplicates by `document_id`, keeping the highest similarity.
- **CIL / code source:** `sources: ['code']` includes `cil_chunk` results. `sources: ['all']` includes both `kb-*` and `cil_chunk`.

This is the retrieval mechanism that makes "search across several record types" work without re-implementing `record_permissions` or `scope` per result.

## Type matrix

| Type slug | scope | record_permissions | audience |
|---|---|---|---|
| `kb-spine-admin` | `platform` | `system-admin` CRUD | system admin only |
| `kb-spine-internal` | `platform` | `system-admin` CRUD, `spine-employee` CRU | spine employees |
| `kb-spine-public` | `platform` | `system-admin` CRUD, `spine-employee` CRU, `customer` R | customers + employees |
| `kb-account` | `account` | `system-admin` CRUD, `spine-employee` CRU, `customer` CRU | account members + support |
| `kb-<app>-internal` | `platform` | app-specific employee roles CRU | app users |
| `kb-<app>-public` | `platform` | app-specific employee roles CRU, `customer` R | app users + customers |

All KB types include a `status` field (`draft`, `published`, `archived`) and a `functionality.kb` block for vector config.

## Tool reference

### Core `spine_kb_*` tools

| Tool | Purpose | Record CRUD | Embedding call |
|---|---|---|---|
| `spine_kb_search` | Multi-type semantic search across `kb-*` and optionally `cil_chunk`; input: `query`, `type_slugs[]`, `sources[]`, `app_id?`, `vector_fields?` | none | none |
| `spine_kb_upsert` | Create or update a KB record | `admin-data` create/update | none |
| `spine_kb_delete` | Delete a KB record | `admin-data` delete | `kb.revoke` (cleanup) |
| `spine_kb_publish` | Set `status: published` | `admin-data` update | `kb.ingest` |
| `spine_kb_ingest` | Explicitly embed or re-embed one record | none | `kb.ingest` |
| `spine_kb_revoke` | Remove embeddings without deleting the record | none | `kb.revoke` |
| `spine_kb_reindex` | Re-embed all published records of a `kb-*` type | none | `kb.reindex` |
| `spine_kb_list_types` | List installed `kb-*` types | none | none |

### `kb` HTTP endpoint actions

- `GET /api/kb?action=search`
- `POST /api/kb?action=ingest` — explicit embed
- `POST /api/kb?action=reindex`
- `POST /api/kb?action=revoke`

Record create/update/delete is not exposed on `/api/kb`; those go through `/api/admin-data` or the MCP `spine_kb_upsert`/`delete` wrappers.

## Multi-vector embedding

`design_schema.functionality.kb` drives what gets embedded:

```json
"functionality": {
  "kb": {
    "vector_fields": ["title", "content", "tags"],
    "chunk_field": "content",
    "chunk_size": 800,
    "chunk_overlap": 100
  }
}
```

- One embedding is generated per `vector_fields` entry.
- The `chunk_field` is additionally split and each chunk gets an embedding.
- `metadata` on each embedding row stores `type_slug`, `app_id`, `vector_type`, `security_level`, and `status`.
- Custom apps add fields to `design_schema.fields` and to `vector_fields`; the core `kb.ingest` honors them.

## AI agent integration

- `spine_kb_search` is available as a tool to any AI agent in the `spine-framework` MCP.
- `prompt_config.retrievalPolicy` can list `kb-*` and `cil_chunk` in `item_types`, with `max_security_level` filtering.
- Long term: `agent-runner` should call the core `kb` search directly so it respects `record_permissions`.

## CIL as code KB

- `kb-spine-*` types contain documentation.
- `cil_chunk` items contain code context.
- `spine_kb_search` accepts a `sources` parameter: `kb`, `code`, or `all`.
- CIL pipeline continues to own chunk/embedding creation; `kb` only consumes `cil_chunk` embeddings.

## Implementation phases

1. **Prerequisites**
   - Confirm `items` RLS `scope='platform'` branch or add migration `045_kb_items_rls.sql`.
   - Reconcile `match_embeddings` RPC signature with `agent-runner.ts` usage; add `filter_document_ids` if needed.
   - Add `design_schema.functionality.kb` to the design schema spec.

2. **Bootstrap `kb` shared module and endpoint**
   - Create `.framework/functions/_shared/kb.ts` with stubbed `search`, `ingest`, `reindex`, `revoke`.
   - Create `.framework/functions/kb.ts` as the HTTP endpoint.
   - Add `npm run mcp:spine-framework` registration verification step.

3. **Seed base `kb-*` types**
   - Write migration `046_kb_types.sql` or `seeds/types/kb.json` for the four base types.
   - Each type has `status`, `title`, `content`, `tags`, `app_id`, and `functionality.kb`.

4. **Implement `kb.ingest` and `kb.reindex`**
   - Read `design_schema.functionality.kb`.
   - Generate embeddings for each `vector_fields` and chunk.
   - Store in `public.embeddings` with metadata.
   - Only proceed when `record.status === 'published'`.

5. **Implement `kb.search`**
   - Embed query.
   - Call `match_embeddings` with appropriate `account_id` and `vector_type` filters.
   - Fetch records via `ctx.db` or `adminDb`.
   - Sanitize each record with `sanitizeRecordData`.
   - Post-filter by `type_slug`, `app_id`, and `status`.
   - Project to a common `kb_result` shape.

6. **Implement MCP tools**
   - Add `spine_kb_*` tools under `.framework/mcp/tools/kb/`.
   - `spine_kb_upsert` and `spine_kb_delete` import `create`/`update`/`remove` from `admin-data.ts` and call them directly.
   - `spine_kb_publish`/`ingest`/`reindex`/`revoke` call the shared `kb` module.

7. **AI agent and CIL integration**
   - Add `kb-*` types to `prompt_config.retrievalPolicy.item_types` examples.
   - Ensure `kb.search` can include `cil_chunk` via `sources: ['code']`.

8. **Custom app types**
   - Provide a template for per-app `kb-<app>-internal` and `kb-<app>-public` types.
   - Verify custom apps can call `spine_kb_*` tools without duplicating embedding logic.

9. **Replace existing app-specific KB functionality**
   - `custom/apps/cortex/functions/custom_kb-embeddings.ts` → replace search with `spine_kb_search` or `/api/kb?action=search`.
   - `custom/apps/cortex/functions/custom_kb-ingestion.ts` and `custom_kb-chunker.ts` → replace with `spine_kb_upsert` + `spine_kb_publish` (or `/api/admin-data` + `/api/kb?action=ingest`).
   - `custom/apps/cortex/pages/kb/*` → update to use `spine_kb_*` tools and `kb-cortex-*` types.
   - `custom/apps/portal/hooks/useKBArticles.ts` → replace `/api/custom_kb-embeddings` calls with `/api/kb?action=search` or `spine_kb_search` (use `kb-portal-public` / `kb-spine-public` types).
   - `custom/apps/portal/components/KBGenerator.tsx` → save generated article via `spine_kb_upsert` and publish via `spine_kb_publish`, targeting `kb-portal-public`.
   - `custom/apps/workbench` docs/runbook pages → optionally migrate `workbench_docs_ticket` / `workbench_runbook` to `kb-workbench-*` or keep them as workbench records but make them searchable through `spine_kb_search`.
   - Delete or deprecate the `custom_kb-*` functions once the core `kb` service is verified.

## Migration strategy

- **Phase 1:** Build core `kb` types and seed `kb-spine-*` data alongside the existing `kb_article` data. Do not delete existing `kb_article` records or `custom_kb-*` functions yet.
- **Phase 2:** Add per-app `kb-*` types and convert one app at a time, starting with `portal` because its surface is small (`useKBArticles` + `KBGenerator`).
- **Phase 3:** Convert `cortex` pages and `custom_kb-*` functions.
- **Phase 4:** Add `workbench` knowledge sources to `prompt_config.retrievalPolicy` so the research agent can call `spine_kb_search`.
- **Phase 5:** After all callers are switched, mark `custom_kb-*` functions as deprecated and remove them in a later release.

## Verification

- Seed `kb-spine-public` and `kb-spine-internal` types.
- Create a `kb-spine-public` record as draft; verify `spine_kb_ingest` returns without creating embeddings.
- Publish via `spine_kb_publish`; verify embeddings are created in `public.embeddings` for each `vector_fields` and chunks.
- `spine_kb_search` returns the published article for a customer and an internal article for an employee, and filters correctly.
- `spine_kb_search` with `sources: ['code']` returns `cil_chunk` results.
- `spine_kb_upsert` creates a record through `admin-data` and does not auto-embed.
- `spine_kb_delete` removes the record and revokes embeddings.
- Run `boundary-check` to ensure `.framework/` does not import from `custom/`.

## Open items

1. **MCP actor context for write tools:** Does `spine_kb_upsert`/`delete` receive an `actor_id`/`account_id`, or do they run as a service principal with a `kb-mcp` role?
2. **Custom app KB naming:** Per-app types (`kb-portal-public`) or generic `kb-custom-*` with `app_id`?
3. **`match_embeddings` signature:** Sync the repo migration with the DB function that `agent-runner` already uses.
4. **`items` RLS `scope='platform'`:** Verify current DB state and add migration if missing.
5. **`status` as system field:** Use `system: true` (`record.status`) or non-system (`record.data.status`)?
