---
describes:
  commit: docs-baseline-0.6.1
  version: "pre-0.6.1"
  note: "pre-contract docs snapshot archived 2026-07-28; see git history for provenance"
---

# Spine Framework MCP and Skills — Plan & Primer

> **Purpose:** This document is the canonical starting point for building and using the `spine-framework` MCP server and its paired skill family. It explains the problem, the design, the tool/skill surface, and the phased implementation plan. It is intended to be used as a session primer: a fresh conversation with the AI assistant should begin by reading this file.

---

## 1. Background and problem

Spine is a platform framework. All apps — Workbench, Cortex, Portal — are built on top of the shared `.framework/` layer. Because the framework is large and has strong conventions, development work requires constantly answering the same questions:

- Does this already exist in `.framework/`?
- Should this change live in core or in a custom app?
- Which existing pattern should I reuse?
- What is the correct `design_schema` / `validation_schema` shape?
- Does this require a new type, a new app seed, or just a runtime record?
- How do I correctly use `/api/admin-data` for runtime CRUD?
- What CIL re-sync steps are required after editing?

The AI assistant currently starts each session with no working memory of Spine. It can retrieve the information from the codebase, but it must be reminded *to* retrieve it and *what* to retrieve. The result is repeated framework violations: re-implementing core primitives, creating custom wrappers around `admin-data`, missing CIL sync, guessing at design schemas, and forgetting existing workbench lifecycle functions like `custom_workbench-intake.ts`, `custom_workbench-research.ts`, `custom_workbench-escalate.ts`, `startDiscovery`, and `approveDiscovery`.

The fix is not "try harder." The fix is a **mandatory, tool-assisted workflow**: an MCP layer that exposes Spine-specific capabilities, and a family of skills that enforce a framework-first thought process.

---

## 2. Core insight: the entire lifecycle is idea → discovery → initiative

The Workbench app already models product development as:

```text
idea → discovery → initiative → epic / work item → implementation
```

This conversation itself followed that lifecycle:

| Phase | What we did in this conversation |
|---|---|
| **Idea** | "Let's build a spine-framework MCP and skills." |
| **Discovery** | Researched existing `spine-cil` MCP, Workbench intake/discovery agents, `admin-data` constraints, CIL tooling, design schema rules, and the core-vs-custom boundary. |
| **Initiative** | Converged on a concrete plan: a `spine-framework` MCP plus a family of skills (`spine-framework-idea`, `spine-framework-architect`, `spine-framework-discovery`, `spine-framework-initiative`, `spine-framework-plan`, `spine-framework-implement`). |

The system we are building should make this lifecycle explicit and repeatable. A user can spit-ball an idea, the assistant researches it through the framework lens, and once the user says "track this," the idea becomes a `workbench_work_item` with `work_type: idea` and `intake_disposition: pending`, attached to a thread that preserves the conversation.

---

## 3. What "the Spine way" means at a high level

The Spine way is a set of non-negotiable defaults. Every skill and every MCP tool must respect them. The detailed rules will be documented in a separate session and linked from here. For now, the fundamentals are:

1. **Core vs. Custom**: `.framework/` is shared core. `custom/apps/<app>/` is app-specific. Never re-implement a core primitive inside an app.
2. **Runtime records use `admin-data`**: All CRUD on `items`, `threads`, `messages`, `links`, etc. goes through `/api/admin-data` with a valid `type_slug` and `design_schema`.
3. **Types drive everything**: Every runtime type has a unique slug, a valid `design_schema`, generated `validation_schema`, and correct `record_permissions`.
4. **Apps install via seed files**: New apps ship `types.json`, `link-types.json`, `roles.json`, `type_permissions.json`, `ai-agents.json`, and `prompt-configs.json`; installed via `npm run app-install`.
5. **CIL is the source of truth**: Code is chunked, documented with `CIL[DOC-*]` tags, and re-synced after every edit.
6. **Custom functions live under the app**: `custom/apps/<app>/functions/custom_<app>-*.ts`, using shared middleware, `adminDb`, and `resolveTypeId`.
7. **Workbench uses generic work items**: `workbench_work_item` is the base unit; `work_type` discriminates `idea`, `bug`, `feature`, `epic`, etc.; lifecycle uses `status` and `links`.
8. **Skills orchestrate MCP tools**: A skill is a conversation + decision flow; it calls MCP tools, it does not embed raw SQL or shell.
9. **Verify before finishing**: `npm run verify`, `npm run test:*`, and `scripts/boundary-check.sh` gate any change.
10. **MCP uses service role; runtime uses principal/roles**: The MCP bypasses RLS with `SUPABASE_SERVICE_ROLE_KEY`; user-facing code uses the authenticated principal.

> **Note:** The detailed definitions, examples, and exception notes for each fundamental will be added in a separate session and linked under "Spine Fundamentals (detailed)."

---

## 4. Goals

1. Make framework-aware reasoning the default, not an opt-in.
2. Give the assistant a deterministic preflight checklist before any code change.
3. Allow users to "spit-ball" ideas without creating records, then formalize the good ones into tracked Workbench items.
4. Surface existing patterns and blast radius early, before implementation starts.
5. Ensure every tracked idea leaves behind CIL documentation, KB articles, and test plans through the SDLC.

---

## 5. Non-goals

1. This MCP does not replace `spine-cil`. It complements it.
2. This skill family does not replace the Workbench Intake Agent. It adds framework-level reasoning on top.
3. We are not building a fully autonomous agent. The skills remain conversational and require user approval for side effects.

---

## 6. Proposed architecture

### 6.1 Layers

```text
User
  ↓ natural language request
Skill family (spine-framework-idea, -architect, -discovery, -initiative, -plan, -implement)
  ↓ calls
MCP servers:
  - spine-framework (framework + workbench lifecycle + SDLC)
  - spine-cil (code intelligence, already exists)
  ↓ query / mutate
Spine backend:
  - .framework/ (core)
  - custom/apps/ (apps)
  - Supabase (runtime records, CIL, KB)
```

### 6.2 MCP server: `spine-framework`

A new stdio MCP server that exposes framework-level, workbench-lifecycle, and SDLC primitives. It should live near the existing `spine-cil` MCP, either at:

- `.framework/mcp/` (because it is framework-level), or
- `custom/apps/cortex/mcp/framework/` (because it shares the established MCP runtime pattern).

The choice is an implementation detail; the tool surface is what matters.

Environment:

```json
{
  "mcpServers": {
    "spine-framework": {
      "command": "npx",
      "args": ["tsx", ".framework/mcp/index.ts"],
      "env": {
        "SUPABASE_URL": "...",
        "SUPABASE_SERVICE_ROLE_KEY": "...",
        "REPO_PATH": "/path/to/spine-ia"
      }
    }
  }
}
```

### 6.3 Existing `spine-cil` MCP

The `spine-cil` MCP already provides code intelligence:

- `cil_search_chunks`, `cil_find_context`, `cil_get_context`
- `cil_blast_radius`, `cil_get_callers`
- `cil_get_file_chunks`, `cil_validate_file`, `cil_reindex_chunk`
- `cil_list_projects`, `cil_project_status`, `cil_doc_gap_report`

The `spine-framework` MCP should not duplicate these. Skills will call `spine-cil` for code intelligence and `spine-framework` for framework lifecycle and SDLC.

---

## 7. Skill family

Each skill is a conversation wrapper around a set of MCP tools. They map directly to the idea → discovery → initiative → plan → implement lifecycle.

| Skill | Phase | Side effects? | Summary |
|---|---|---|---|
| `spine-framework-idea` | Idea | Only on "track this" | Spit-ball mode by default. Evaluates against the framework. Optionally creates a tracked `workbench_work_item` with `work_type: idea`. |
| `spine-framework-architect` | — | None | A reusable reasoning skill. Every other skill calls it first. It answers: does this exist? core or custom? what is the smallest footprint? |
| `spine-framework-discovery` | Discovery | Yes | Takes a tracked idea, runs deep CIL/KB research, produces options and a recommendation, creates a `workbench_discovery` record. |
| `spine-framework-initiative` | Initiative | Yes | Takes an approved discovery, creates a `workbench_initiative` record with a structured plan in `data`. |
| `spine-framework-plan` | Plan | Yes | Breaks the initiative into epics/work items, docs tickets, and test plans, linked to CIL chunks/files. |
| `spine-framework-implement` | Implement | Yes | Guided coding, CIL sync, and verification. |

---

## 8. MCP tool surface

### 8.1 Framework reasoning

| Tool | Description |
|---|---|
| `spine_architect_evaluate(proposal)` | Evaluates a proposal against the Spine Fundamentals and returns a structured recommendation. |
| `spine_get_fundamental(name)` | Returns the detailed rule for a named fundamental. |
| `spine_core_vs_custom_check(file_path or feature_area)` | Advises whether a change belongs in `.framework/` or `custom/apps/`. |
| `spine_app_manifest_list()` / `spine_app_manifest_get(slug)` | Inspect existing apps. |
| `spine_design_schema_validate(schema)` | Validate a proposed `design_schema`. |

### 8.2 Code and knowledge intelligence

These call or proxy the existing `spine-cil` MCP / KB tables:

| Tool | Description |
|---|---|
| `spine_cil_search(q)` | Search CIL chunks. |
| `spine_cil_find_context(chunk_name)` | Pre-edit context brief. |
| `spine_cil_blast_radius(chunk_id)` | Transitive caller impact. |
| `spine_kb_search(q)` | Search knowledgebase articles and dev guides. |
| `spine_kb_get_article(id)` | Retrieve a specific KB article. |

### 8.3 Workbench lifecycle

| Tool | Description |
|---|---|
| `spine_workbench_track_idea(title, description, metadata)` | Creates a `workbench_work_item` with `work_type: idea`, `intake_disposition: pending`. |
| `spine_workbench_start_discovery(idea_id, ...)` | Promotes idea → discovery, creates links and updates statuses. Mirrors `startDiscovery` in `custom/apps/workbench/lib/workbench-data.ts`. |
| `spine_workbench_approve_discovery(discovery_id, ...)` | Promotes discovery → initiative. Mirrors `approveDiscovery`. |
| `spine_workbench_add_thread_message(item_id, content, role)` | Records a reasoning turn to the item's `eng_ticket_thread`. |
| `spine_workbench_create_initiative_plan(initiative_id, plan)` | Stores a structured plan in the initiative's `data`. |
| `spine_workbench_create_docs_ticket(item_id)` | Creates a docs ticket linked to a work item. Wraps `custom_workbench-create-docs-ticket.ts`. |
| `spine_workbench_create_test_plan(item_id)` | Creates a test plan linked to a work item. Wraps `custom_workbench-create-test-plan.ts`. |
| `spine_workbench_link_code(work_item_id, chunk_id?, file_id?, link_type)` | Bidirectional link between a work item and CIL chunks/files. |
| `spine_admin_data(entity, action, ...)` | Generic CRUD wrapper for runtime records. |

### 8.4 SDLC execution

| Tool | Description |
|---|---|
| `spine_run_script(script_name, args)` | Runs a whitelisted npm/script command (`build`, `test`, `lint`, `verify`, `app-install`, `boundary-check`, etc.) and returns output. |

---

## 9. Conversation → tracking → SDLC flow

### 9.1 Spit-ball mode

```text
User: "What if we linked work tickets to code?"
  ↓
spine-framework-idea
  ↓ calls spine_architect_evaluate + spine_cil_search + spine_kb_search
  → "Here is what exists, here are the existing link types,
     here is the admin-data quirk for cross-table links."
  → No DB records created.
```

### 9.2 Track the idea

```text
User: "Track this."
  ↓
spine_workbench_track_idea
  → Creates workbench_work_item:
      work_type: idea
      intake_disposition: pending
      status: backlog
  → Creates eng_ticket_thread linked to the item.
  → Replays spit-ball conversation into thread.
```

### 9.3 Discovery

```text
User: "Let's scope this."
  ↓
spine-framework-discovery
  → Deep CIL research on WorkItemLinks, admin-data, link types.
  → Calls spine_cil_blast_radius on affected chunks.
  → Creates workbench_discovery record linked to the idea.
  → Records recommendation in thread.
```

### 9.4 Initiative

```text
User: "Approve discovery."
  ↓
spine-framework-initiative
  → Creates workbench_initiative record.
  → Stores structured plan in initiative.data.
  → Plan includes CIL doc targets, KB article, test plan scope.
```

### 9.5 Plan

```text
User: "Break this into work."
  ↓
spine-framework-plan
  → Creates child work items.
  → Creates docs ticket and test plan.
  → Links work items to CIL chunks/files.
```

### 9.6 Implement

```text
User: "Implement."
  ↓
spine-framework-implement
  → Guided edits.
  → After each edit: spine_cil_reindex_chunk + spine_cil_validate_file.
  → After completion: spine_run_script("verify") + spine_run_script("test:core").
```

---

## 10. Key data model notes

- A tracked idea is a `workbench_work_item` with `work_type: idea` and `intake_disposition: pending`. The `workbench_work_item` type already exists and is the generic work item type; `work_type` discriminates the role. <ref_snippet file="/Users/thistle/CascadeProjects/spine-ia/custom/apps/workbench/seed/types.json" lines="29-44" />
- The `links` table is generic (`source_type`, `source_id`, `target_type`, `target_id`) and already supports linking work items to CIL chunks/files via link types like `workbench_concerns_chunk` and `workbench_concerns_file`. <ref_snippet file="/Users/thistle/CascadeProjects/spine-ia/.framework/migrations/001_schema.sql" lines="312-322" />
- Existing Workbench functions already implement parts of this lifecycle: `custom_workbench-intake.ts`, `custom_workbench-research.ts`, `custom_workbench-escalate.ts`, `custom_workbench-create-docs-ticket.ts`, `custom_workbench-create-test-plan.ts`, and `lib/workbench-data.ts` helpers `startDiscovery` / `approveDiscovery`. The MCP tools should reuse this logic rather than re-implementing it.

---

## 11. Implementation phases

### Phase 1: Spine Fundamentals documentation
- Document each of the 10 fundamentals with concrete examples and file references.
- Store them in `docs/spine-fundamentals.md` and index them as KB/CIL content.
- Create a `spine_get_fundamental` MCP tool.

### Phase 2: `spine-framework-architect` skill and evaluation tool
- Build `spine_architect_evaluate`.
- Build the `spine-framework-architect` skill that uses it.
- This is the reusable reasoning guardrail.

### Phase 3: `spine-framework-idea` + tracking
- Build the idea skill with spit-ball and "track this" modes.
- Build `spine_workbench_track_idea`.
- Add CIL/KB search to the skill.

### Phase 4: Discovery and Initiative skills
- Build `spine-framework-discovery` and `spine-framework-initiative`.
- Build promotion tools: `spine_workbench_start_discovery`, `spine_workbench_approve_discovery`.
- Build plan storage tool: `spine_workbench_create_initiative_plan`.

### Phase 5: Plan and Implement skills
- Build `spine-framework-plan` with docs/test-plan creation and code linking.
- Build `spine-framework-implement` with CIL sync and verification script execution.

### Phase 6: Integration and dogfooding
- Use the skills to continue improving themselves.
- Capture lessons learned into the KB and refine the fundamentals.

---

## 12. How to use this document as a session primer

When starting a fresh session:

1. Read this file first.
2. Also read `docs/spine-fundamentals.md` (once written).
3. For any new task, begin with `spine-framework-architect` evaluation.
4. Only proceed to implementation after the architect evaluation has confirmed: existence, location (core vs. custom), footprint, and reusable patterns.

---

## 13. Open items / next steps

1. **Confirm file location** for this plan and for `spine-fundamentals.md`.
2. **Write the detailed Spine Fundamentals** in a separate session.
3. **Decide MCP server location**: `.framework/mcp/` or `custom/apps/cortex/mcp/framework/`.
4. **Confirm workbench_idea tracking approach**: `workbench_work_item` with `work_type: idea` and `intake_disposition: pending`.
5. **Decide how existing Workbench functions are invoked** from MCP: import handlers with synthetic context, or call local dev server HTTP, or re-implement.
6. **Confirm script whitelist** for `spine_run_script`.
7. **Confirm whether `spine-cil` tools should be proxied inside `spine-framework`** or whether skills should simply call both MCPs.

---

## 14. Related files

- Existing CIL MCP: `custom/apps/cortex/mcp/README.md`
- CIL agent instructions: `docs/cil/mcp-instructions.md`
- Workbench lifecycle helpers: `custom/apps/workbench/lib/workbench-data.ts`
- Workbench intake function: `custom/apps/workbench/functions/custom_workbench-intake.ts`
- Workbench research function: `custom/apps/workbench/functions/custom_workbench-research.ts`
- Workbench escalate function: `custom/apps/workbench/functions/custom_workbench-escalate.ts`
- Workbench docs ticket function: `custom/apps/workbench/functions/custom_workbench-create-docs-ticket.ts`
- Workbench test plan function: `custom/apps/workbench/functions/custom_workbench-create-test-plan.ts`
- Admin-data handler: `.framework/functions/admin-data.ts`
- Schema (links, CIL): `.framework/migrations/001_schema.sql`
- Workbench item type seed: `custom/apps/workbench/seed/types.json`
- Discovery type seed: `custom/apps/workbench/seed/types-discovery.json`
- Initiative type seed: `custom/apps/workbench/seed/types-initiative.json`
