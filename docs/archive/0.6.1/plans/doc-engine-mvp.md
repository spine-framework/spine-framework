---
describes:
  commit: e271544
  version: "0.6.1"
  note: "point-in-time plan archived at 0.6.1; superseded by shipped work or the app sunset (0019)"
---

# Doc Engine MVP Plan

This is the merged, actionable plan for the Spine Documentation Engine. It combines the product/permission design from the original `doc-engine-mvp.md` with the technical depth of `core-kb.md`. For implementation-level details on `kb.search`, `kb.ingest`, multi-vector embeddings, and the `match_embeddings` RPC, see <ref_file file="/Users/thistle/CascadeProjects/spine-ia/docs/plans/core-kb.md" />.

## Purpose

Deliver a single, core Documentation Engine that any Spine surface can reuse for authoring, publishing, and retrieving articles. The engine lives in `.framework/` and is exposed through the `spine_kb_*` MCP tools and `/api/kb`. Custom apps do not duplicate the embedding/search infrastructure and do not need their own `kb-*` types; they use the four global types.

## Decisions

1. **Content format** — Markdown in a simple textarea for the MVP. Rich text is a post-MVP enhancement.
2. **Type family** — Only four global types. No `kb-cortex-*`, `kb-portal-*`, or `kb-workbench-*` types. Custom apps use `app_id` (or no `app_id`) if they need to tag records as theirs.
3. **Role expansion** — List the current non-`member` employee roles in each type's `record_permissions`. Adding a future employee role will require a migration; that is acceptable for the MVP.
4. **Customer role** — `member` is the customer proxy and the only customer-facing role.
5. **UI ownership** — The editor, list, search, and article view are core components in `.framework/src/components/kb/` and core admin pages. Custom apps can link to or embed them, not re-implement them.

## Spine Way principles for this work

1. **Core owns the mechanism and the primary UI; custom apps own routing, nav, and branding.**
2. **Runtime record CRUD goes through `/api/admin-data` or the `spine_kb_*` MCP tools.**
3. **Types define behavior via `design_schema`** — fields, views, permissions, `functionality.kb`.
4. **RLS and `record_permissions` are the source of truth for access.**
5. **Custom apps use `@core/*` aliases and `useAppPath()`.**
6. **Migrations are idempotent, ordered, and reversible in spirit.**
7. **Backend-only secrets; frontend uses `VITE_SUPABASE_*` keys only.**

## Type family

Only these four global types. The existing `core-kb.md` planned additional `kb-<app>-*` types; those are not used.

| Slug | Meaning | Scope | Audience | Display name |
|---|---|---|---|---|
| `kb-spine-admin` | System-only docs | `platform` | `system_admin` | System |
| `kb-spine-internal` | Spine employee docs | `platform` | All non-`member` roles | Internal |
| `kb-spine-public` | Customer-facing docs | `platform` | All non-`member` roles CRU, `member` R | Public |
| `kb-account` | Account-private docs | `account` | All non-`member` roles CRU, `member` CRU | Private |

### `record_permissions` (real roles)

Use the actual slugs in `public.roles`. For the MVP, list the current non-`member` employee roles: `system_admin`, `support`, `engineering_admin`, `engineering`, `devops`, `incident_commander`.

#### `kb-spine-admin`

```json
"record_permissions": {
  "system_admin": ["create", "read", "update", "delete"]
}
```

#### `kb-spine-internal`

```json
"record_permissions": {
  "system_admin": ["create", "read", "update", "delete"],
  "support": ["create", "read", "update"],
  "engineering_admin": ["create", "read", "update"],
  "engineering": ["create", "read", "update"],
  "devops": ["create", "read", "update"],
  "incident_commander": ["create", "read", "update"]
}
```

#### `kb-spine-public`

```json
"record_permissions": {
  "system_admin": ["create", "read", "update", "delete"],
  "support": ["create", "read", "update"],
  "engineering_admin": ["create", "read", "update"],
  "engineering": ["create", "read", "update"],
  "devops": ["create", "read", "update"],
  "incident_commander": ["create", "read", "update"],
  "member": ["read"]
}
```

#### `kb-account`

```json
"record_permissions": {
  "system_admin": ["create", "read", "update", "delete"],
  "support": ["create", "read", "update"],
  "engineering_admin": ["create", "read", "update"],
  "engineering": ["create", "read", "update"],
  "devops": ["create", "read", "update"],
  "incident_commander": ["create", "read", "update"],
  "member": ["create", "read", "update"]
}
```

### `design_schema.fields`

```json
{
  "title": { "data_type": "text", "label": "Title", "required": true, "system": true },
  "description": { "data_type": "textarea", "label": "Description", "required": false, "system": true },
  "status": { "data_type": "select", "label": "Status", "required": true, "system": true, "options": ["draft", "published", "archived"] },
  "content": { "data_type": "textarea", "label": "Content", "required": true },

  "tags": { "data_type": "multiselect", "label": "Tags", "required": false, "options": ["support", "how-to", "faq", "tutorial"] },
  "category": { "data_type": "multiselect", "label": "Category", "required": false, "options": ["how-to", "runbook", "policy", "faq", "tutorial"] },
  "product": { "data_type": "multiselect", "label": "Product", "required": false, "options": ["spine-framework", "cortex", "workbench", "portal"] },
  "version": { "data_type": "text", "label": "Version", "required": false },

  "last_reviewed_at": { "data_type": "datetime", "label": "Last Reviewed", "required": false },
  "reviewer_id": { "data_type": "text", "label": "Reviewer ID", "required": false },
  "is_ai_generated": { "data_type": "boolean", "label": "AI Generated", "required": false },

  "customer_segment": { "data_type": "multiselect", "label": "Customer Segment", "required": false, "options": ["enterprise", "startup", "all"] },
  "feature_flag": { "data_type": "text", "label": "Feature Flag", "required": false },

  "work_ticket_id": { "data_type": "text", "label": "Work Ticket ID", "required": false },
  "source_file": { "data_type": "text", "label": "Source File Path", "required": false },
  "source_function": { "data_type": "text", "label": "Source Function", "required": false }
}
```

No field-level permission overrides are needed. The base `record_permissions` already grant `member` only `read` on `kb-spine-public` and `create/read/update` on `kb-account`.

#### Notes on filter fields

- `tags` is the general, free-form tag bucket.
- `category` is the higher-level bucket: `how-to`, `runbook`, `policy`, `faq`, `tutorial`.
- `product` replaces a dedicated `app` field. It tags which product or surface the article applies to (`spine-framework`, `cortex`, `workbench`, `portal`). A multiselect allows cross-product articles.
- `version` is for release-specific docs.
- `customer_segment` is mainly useful for `kb-spine-public` and `kb-account` (public or account-specific docs).
- `feature_flag` lets a doc be gated by an active feature.
- `work_ticket_id`, `source_file`, and `source_function` connect an article to Workbench work and source code.
- `last_reviewed_at`, `reviewer_id`, and `is_ai_generated` support review cadence and provenance.

### `functionality.kb`

```json
{
  "kb": {
    "vector_fields": ["title", "description", "content", "tags"],
    "chunk_field": "content",
    "chunk_size": 800,
    "chunk_overlap": 100
  }
}
```

## Publishing lifecycle

The engine uses an explicit embed lifecycle. No automatic embedding on create or update.

1. **Draft**
   - `spine_kb_upsert` (MCP) or `/api/admin-data?entity=items&action=create|update` (UI).
   - `status` is `draft`. No embeddings.

2. **Publish**
   - `spine_kb_publish` (MCP) or `/api/kb?action=publish`.
   - Sets `status='published'`, then calls `kbIngest`.
   - `kbIngest` reads `design_schema.functionality.kb`, revokes old embeddings for the record, generates embeddings for each `vector_fields` and chunks the `chunk_field`.
   - Embeddings are stored in `public.embeddings` with `metadata` storing `type_slug`, `item_type`, `vector_type`, `security_level`, and `status`.
   - Only `status === 'published'` records are embedded.

3. **Revoke**
   - `spine_kb_revoke` or `/api/kb?action=revoke`.
   - Removes embeddings without deleting the record. Use to hide an article from search while keeping it as a draft.

4. **Reindex**
   - `spine_kb_reindex` or `/api/kb?action=reindex`.
   - Re-embeds all `status='published'` records of a given `kb-*` type.
   - Use after changing `design_schema.functionality.kb` (e.g. chunk size or vector fields).

5. **Archive / Delete**
   - Archive: `spine_kb_upsert` with `status='archived'`, then `spine_kb_revoke`.
   - Delete: `spine_kb_delete` calls `admin-data` remove and `kbRevoke` to clean up embeddings.

## AI retrieval

### Core search

`spine_kb_search` and `GET /api/kb?action=search` provide multi-type semantic search.

Input:
- `query` — natural language
- `type_slugs[]` — limit to `kb-spine-admin`, `kb-spine-internal`, `kb-spine-public`, `kb-account`
- `sources[]` — `['kb']`, `['code']`, or `['all']`
- `app_id` — optional filter if an app tags its records with `items.app_id`
- `filters` — optional object for post-match filtering on `record.data`, e.g. `{ product: ['cortex'], category: ['how-to'], customer_segment: ['all'], work_ticket_id: '...' }`
- `vector_fields[]` — search only `title`, `description`, `content`, `tags`
- `limit`, `offset`

The search flow is described in detail in <ref_file file="/Users/thistle/CascadeProjects/spine-ia/docs/plans/core-kb.md" />:

- Query is embedded once.
- `match_embeddings` is called with the user's accessible accounts plus `spine-system` for platform-scoped types.
- `kb.search` fetches matched `items` by `document_id`.
- Each record is sanitized with `sanitizeRecordData` using its stamped `design_schema.record_permissions`.
- Results are post-filtered by `type_slug`, `app_id`, `status`, and any `filters` passed in (e.g. `product`, `category`, `customer_segment`, `work_ticket_id`, `source_file`, `source_function`).
- Multiple embeddings for the same record are deduplicated by `document_id`, keeping the highest similarity.
- Output is the common `kb_result` shape: `id`, `type_slug`, `title`, `snippet`, `app_id`, `similarity`, `status`, `source`, `data`.

### Agent integration

- `spine_kb_search` is registered in the `spine-framework` MCP, so any AI agent can call it.
- `prompt_config.retrievalPolicy` can list `kb-spine-*` and `kb-account` in `item_types`, with `max_security_level` filtering.
- Long term: `agent-runner` should call the core `kb.search` directly so it respects `record_permissions`.

### CIL as code KB

- `kb-spine-*` and `kb-account` types hold documentation.
- `cil_chunk` items hold code context.
- `spine_kb_search` with `sources: ['code']` returns `cil_chunk` results.
- `sources: ['all']` combines `kb-*` and `cil_chunk` results.

### Workbench research

- The `workbench_research` prompt can include the four `kb-*` types in its `retrievalPolicy`.
- `kb.search` with `sources: ['all']` can return both docs and code, giving the Workbench agent combined context.

## Core UI components

The editor, list, search, and article view live in `.framework/src/components/kb/`. A core admin page in `.framework/src/pages/admin/kb/` (or `.framework/src/pages/kb/`) mounts them. This satisfies the scenario where the KB engine is used only as an admin tool, with no custom app UI at all.

### Components

| Component | Purpose |
|---|---|
| `KBArticleEditor` | Create/edit article: title, description, content (Markdown), tags, audience/type, status, save/preview/publish. |
| `KBArticleList` | Search input, status filters, paginated list of articles the current user can see. |
| `KBArticleView` | Read an article, including metadata, tags, and status. |
| `KBArticleSearch` | Standalone search input that returns `kb_result` items. |

### Editor audience dropdown

The audience selector maps to the four global `type_slug`s. The available options are filtered by the current user's role:

- `system_admin` → all four
- any non-`member` employee role → `kb-spine-internal`, `kb-spine-public`, `kb-account`
- `member` → `kb-account` only

This lets a Spine employee write an internal article and a customer article from the same editor without switching surfaces.

## Custom app integration

Custom apps do **not** build their own `kb-*` types or editor pages. They either:

1. **Link to the core KB admin page** from their sidebar or dashboard.
2. **Embed the core `KBArticle*` components** on an app page if the app needs a branded or customer-specific experience.

### Portal

- Customer-facing `/kb` uses `KBArticleSearch` + `KBArticleList` filtered to `kb-spine-public` and `kb-account` (account-scoped for the member's account).
- `KBGenerator` saves generated content via `spine_kb_upsert` and publishes via `spine_kb_publish`.

### Cortex

- `/kb` can mount the core `KBArticleList` or link to `/admin/kb`.
- Migrate the two existing `kb-article` drafts to `kb-spine-internal` or `kb-spine-public` (or `kb-account` if account-locked), then publish them through the core engine.
- Remove or deprecate `custom_kb-embeddings.ts`, `custom_kb-ingestion.ts`, and `custom_kb-chunker.ts` once core is verified.

### Workbench

- Replace the current "Under Construction" Knowledge Base section with a link to the core KB admin page or a route that embeds `KBArticleList`.
- Default the editor audience to `kb-spine-internal` because Workbench is an internal surface.

## Threads, messages, attachments, links

Stretch / v1.1 of the doc engine should use the full Spine runtime model:

- `items` — the article
- `threads` attached to the article — review/approval workflow
- `messages` — comments in a review thread
- `attachments` — screenshots, PDFs, diagrams
- `links` — related docs, parent/child articles

For the MVP, the article lives in `items.data.content` and attachments are not required. The `design_schema` should not block these fields, and the UI should not prevent future attachment support.

## MCP tools

### `spine-framework` MCP — architect / core checks

Before writing new code, use:

- `spine_architect_evaluate` — confirm a proposal follows the Spine Way.
- `spine_core_vs_custom_check` — confirm whether a change belongs in `.framework/` or `custom/apps/<app>/`.
- `spine_design_schema_validate` — validate the proposed `design_schema` JSON.
- `spine_app_manifest_list` / `spine_app_manifest_get` — verify apps and `route_prefix`.

### `spine-framework` MCP — KB engine

| Tool | Purpose |
|---|---|
| `spine_kb_upsert` | Create or update a KB article through `admin-data`. |
| `spine_kb_publish` | Set `status: published` and run `kbIngest`. |
| `spine_kb_ingest` | Explicitly embed or re-embed one record. |
| `spine_kb_search` | Multi-type semantic search across the four `kb-*` types and optional `cil_chunk`. |
| `spine_kb_reindex` | Re-embed all published records of a type. |
| `spine_kb_revoke` | Remove embeddings without deleting the record. |
| `spine_kb_delete` | Delete the record and clean up embeddings. |
| `spine_kb_list_types` | List installed `kb-*` types. |

### `spine-workbench` MCP — planning and tracking

- `spine_workbench_approve_discovery` — promote the doc engine idea to an initiative.
- `spine_workbench_create_docs_ticket` — create the docs ticket.
- `spine_workbench_create_test_plan` — create the test plan.
- `spine_workbench_link_code` — link affected chunks (`kb.ts`, `_shared/kb.ts`, `mcp/tools/kb/*`, core UI components, etc.).
- `spine_workbench_add_thread_message` — log progress.

## Migration and data strategy

1. **Migration `045_kb_items_rls.sql`** — already applied. Ensures `items` RLS handles `scope='platform'`.
2. **Migration `046_kb_types.sql`** — apply the four global `kb-*` types with the `record_permissions` in this plan. Update the existing `kb-spine-public` record if its `design_schema` is stale.
3. **Migration `047_match_embeddings_kb.sql`** — already applied. `match_embeddings` supports `filter_item_types` and `filter_document_ids`.
4. **Migration `048_kb_prompt_integration.sql`** — apply if not already, so `prompt_config.retrievalPolicy` recognizes the `kb-*` types.
5. **Migration `049_kb_custom_app_types.sql`** — not used for custom app types under this plan. Consider deleting or leaving unapplied unless app-specific types are needed later.
6. **Data migration** — convert existing `kb-article` records in Cortex to the appropriate global `kb-*` type, then `spine_kb_publish` them.
7. **Embeddings refresh** — run `spine_kb_reindex` for each `kb-*` type after permission/type changes.

## Verification / acceptance criteria

- [ ] `kb-spine-admin`, `kb-spine-internal`, `kb-spine-public`, `kb-account` types exist with the `record_permissions` in this plan.
- [ ] A `system_admin` can create, publish, update, and delete all four types.
- [ ] A non-`member` employee can create `kb-spine-internal`, `kb-spine-public`, and `kb-account` articles.
- [ ] A `member` can only create/read/update `kb-account` articles in their own account.
- [ ] `spine_kb_search` returns articles appropriate to the caller's role and filters out disallowed types.
- [ ] Publishing creates embeddings; revoking removes them; reindexing regenerates them.
- [ ] Core `KBArticleEditor` can create and publish both an internal and a public article from the same surface.
- [ ] Portal, Cortex, and Workbench can reach or embed the core KB UI.
- [ ] Existing `kb-article` records are migrated to the appropriate global `kb-*` type.
- [ ] `boundary-check` passes: `.framework/` does not import from `custom/`.

## Open questions

1. What is the canonical core route for the KB admin UI? `/admin/kb`, `/kb`, or another path?
2. Which employee role(s) should be able to access the core KB admin page? `support` and above, or any non-`member` role?
3. Should `kb-spine-internal` and `kb-spine-public` records use `items.app_id` for ownership, or is the `product` multiselect field sufficient for app/product filtering?
4. Does the Markdown editor need a preview pane in the MVP?
