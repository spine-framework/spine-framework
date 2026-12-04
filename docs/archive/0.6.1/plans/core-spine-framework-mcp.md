---
describes:
  commit: e271544
  version: "0.6.1"
  note: "point-in-time plan archived at 0.6.1; superseded by shipped work or the app sunset (0019)"
---

# Core Spine Framework MCP Plan

## Purpose

Move Code Intelligence Layer (CIL) and framework/architect reasoning into `.framework/` as core platform capabilities. The resulting `spine-framework` MCP is the single AI entry point for code intelligence and framework decision support. It is not tied to any custom app.

## Scope

- `spine_cil_*` tools (renamed from `cil_*`) for code intelligence.
- `spine_architect_*` tools for framework reasoning and proposal evaluation.
- `spine_kb_*` tools for knowledge base retrieval (optional).
- `spine_admin_data` proxy for generic runtime CRUD (optional).
- Core CIL pipeline library shared by the MCP and app functions.

## Where it lives

- `.framework/mcp/index.ts` — `McpServer({ name: 'spine-framework' })`.
- `.framework/mcp/shared/db.ts` — Supabase service-role client.
- `.framework/mcp/shared/load-env.ts` — env loading.
- `.framework/mcp/tools/cil/*.ts` — CIL tools.
- `.framework/mcp/tools/architect/*.ts` — architect tools.
- `.framework/functions/_shared/cil.ts` — core CIL pipeline logic (forked from `custom/apps/cortex/functions/_shared/cil-state.ts`). The existing `cortex` copy stays in place until the cut-over.

## Architecture

```text
User / Skill
    ↓
spine-framework MCP
    ├── spine_cil_*  →  .framework/functions/_shared/cil.ts  →  Supabase (items, embeddings)
    ├── spine_architect_*  →  .framework docs + manifest data
    └── spine_kb_*  →  KB tables

Workbench / other apps
    ↓
custom apps call the same .framework/functions/_shared/cil.ts or HTTP wrappers
```

Core does **not** import from `custom/`.

## Transition strategy (completed)

The `spine-cil` server (`custom/apps/cortex/mcp/index.ts`) was removed and `npm run mcp` was repointed to `spine-framework` as part of the KB + Observability MCP retirement pass. `spine-framework` is the only registered CIL/KB/architect/observability MCP going forward.

## Tool reference

### CIL tools (`spine_cil_*`)

| Tool | Purpose | Source file to port |
|---|---|---|
| `spine_cil_search_chunks` | Hybrid semantic + text search over CIL chunks | `custom/apps/cortex/mcp/tools/search.ts` |
| `spine_cil_find_context` | Pre-edit context brief by chunk name | `custom/apps/cortex/mcp/tools/context.ts` |
| `spine_cil_get_context` | Pre-edit context brief by chunk id | `custom/apps/cortex/mcp/tools/context.ts` |
| `spine_cil_post_edit` | Drift report after an edit | `custom/apps/cortex/mcp/tools/context.ts` |
| `spine_cil_blast_radius` | BFS transitive caller impact | `custom/apps/cortex/mcp/tools/graph.ts` |
| `spine_cil_get_callers` | Direct callers of a chunk | `custom/apps/cortex/mcp/tools/graph.ts` |
| `spine_cil_validate_file` | Validate all chunk hashes in a file | `custom/apps/cortex/mcp/tools/validate.ts` |
| `spine_cil_reindex_chunk` | Re-read a chunk and update hash | `custom/apps/cortex/mcp/tools/validate.ts` |
| `spine_cil_validate_docs` | Check documentation completeness | `custom/apps/cortex/mcp/tools/validate.ts` |
| `spine_cil_list_projects` | List CIL projects | `custom/apps/cortex/mcp/tools/project.ts` |
| `spine_cil_project_status` | Get project pipeline stats | `custom/apps/cortex/mcp/tools/project.ts` |
| `spine_cil_doc_gap_report` | Find undocumented chunks | `custom/apps/cortex/mcp/tools/project.ts` |
| `spine_cil_list_files` | List indexed files in a project | `custom/apps/cortex/mcp/tools/project.ts` |

### Architect tools (`spine_architect_*`)

| Tool | Purpose |
|---|---|
| `spine_architect_evaluate` | Evaluate a proposal against Spine fundamentals |
| `spine_get_fundamental` | Return a named fundamental rule |
| `spine_core_vs_custom_check` | Advise whether a change belongs in `.framework/` or `custom/` |
| `spine_design_schema_validate` | Validate a proposed `design_schema` |
| `spine_app_manifest_list` | List installed apps |
| `spine_app_manifest_get` | Get one app manifest |

## Implementation phases

1. **Bootstrap** `.framework/mcp/` with `index.ts`, `shared/db.ts`, `shared/load-env.ts`.
2. **Spike** `spine_cil_search_chunks` and `spine_cil_find_context` to verify end-to-end against the same data.
3. **Fork core CIL library**: copy `custom/apps/cortex/functions/_shared/cil-state.ts` to `.framework/functions/_shared/cil.ts`. The `cortex` copy remains in place.
4. **Port and rename** all CIL tools from `custom/apps/cortex/mcp/tools/*` to `.framework/mcp/tools/cil/*.ts`.
5. **Implement architect tools**, starting with `spine_architect_evaluate` and `spine_core_vs_custom_check`.
6. **Add parallel server**: update `package.json` `mcp` script and add `spine-framework` to Devin config while `spine-cil` remains.
7. **Verify** `spine-framework` thoroughly; keep `spine-cil` available as fallback.
8. **Fork Devin artifacts**: create `sf-cil-*` copies of `.devin/instructions/cil-mcp.md`, `.devin/skills/cil-*`, and `.devin/workflows/cil-*` that call `spine_cil_*` on `spine-framework`.
9. **Cut-over**: switch default skill/invocation usage to the `sf-cil-*` set after verification.
10. **Clean up**: remove `spine-cil` from Devin config and delete `cortex/mcp/`, `cortex` CIL functions, and the old `cil-*` `.devin` files only after the cut-over is complete.

## Migration notes

- The CIL data is neutral: `cil_project`, `cil_file`, `cil_chunk` are global types and `items`/`embeddings` records are not owned by `cortex`. Both `spine-cil` and `spine-framework` can read and write the same rows during the transition.
- Tool names change `cil_*` → `spine_cil_*`; the `sf-cil-*` forked callers use the new names while the original `cil-*` files keep the old names.
- `.devin` instructions, skills, and workflows are forked into `sf-cil-*` copies. The original `cil-*` files continue to target `spine-cil` until cut-over.
- `spine-cil` code is not modified or deleted until `spine-framework` is verified and the skill/config cut-over is done.
- CIL seed types should move from `custom/apps/cortex/seed/` to `.framework/seeds/` (or be co-owned by Workbench seed) — decide before coding.
- `custom/apps/workbench/functions/custom_workbench-cil-*` become thin HTTP wrappers around `.framework/functions/_shared/cil.ts` after `spine-framework` is live.

## Verification

- `npm run mcp` starts the `spine-framework` server.
- `spine_cil_search_chunks` and `spine_cil_find_context` return results.
- `npm run assemble:functions` succeeds and Workbench CIL functions resolve `./_shared/cil`.
- Re-index changed files with `spine_cil_reindex_chunk` and `spine_cil_validate_file`.

## Open items

- Final location of CIL seed types (`.framework/seeds/` vs `custom/apps/workbench/seed/`).
- Whether `spine_kb_*` search belongs in this MCP or a separate KB MCP.
- Whether `spine_admin_data` belongs here or is left to custom functions.
