---
describes:
  commit: e271544
  version: "0.6.1"
  note: "point-in-time plan archived at 0.6.1; superseded by shipped work or the app sunset (0019)"
---

# Spine Workbench MCP and Skills Plan

## Purpose

Provide AI tools and skills for the Workbench product/SDLC lifecycle: documentation, product, planning, and delivery. The `spine-workbench` MCP lives in `custom/apps/workbench/mcp/` and wraps existing Workbench functions. It delegates code intelligence and framework reasoning to the core `spine-framework` MCP.

## Scope

- `spine_workbench_*` tools for Workbench lifecycle actions.
- Workbench-specific skills: `spine-workbench-idea`, `spine-workbench-discovery`, `spine-workbench-initiative`, `spine-workbench-plan`, `spine-workbench-implement`.
- Does **not** include CIL or framework reasoning; those live in `spine-framework`.

## Where it lives

- `custom/apps/workbench/mcp/index.ts` — `McpServer({ name: 'spine-workbench' })`.
- `custom/apps/workbench/mcp/shared/db.ts` and `load-env.ts`.
- `custom/apps/workbench/mcp/tools/lifecycle.ts` — intake / discovery / initiative.
- `custom/apps/workbench/mcp/tools/docs.ts` — docs ticket creation.
- `custom/apps/workbench/mcp/tools/test.ts` — test plan creation.
- `custom/apps/workbench/mcp/tools/code-links.ts` — link work items to CIL chunks/files.
- `custom/apps/workbench/.devin/skills/` or `custom/.devin/skills/` for Workbench skills.

## Architecture

```text
User / Skill
    ↓
spine-workbench MCP / skills
    ├── side effects  →  custom/apps/workbench/functions/*  →  /api/admin-data
    └── reasoning     →  calls spine-framework MCP (spine_cil_*, spine_architect_*)
```

## Dependencies

- `spine-workbench` depends on `spine-framework` for CIL and architect tools. It does **not** call `spine-cil`.
- `spine-framework` must be up and verified before `spine-workbench` skills are built, so that `spine_cil_*` and `spine_architect_*` calls work end-to-end.
- During the transition, `spine-cil` continues to serve existing skills; `spine-workbench` is not wired to it.

## Tool reference

### Lifecycle (`spine_workbench_*`)

| Tool | Purpose | Wraps |
|---|---|---|
| `spine_workbench_track_idea` | Create a `workbench_work_item` with `work_type: idea` | `custom_workbench-intake.ts` / `admin-data` |
| `spine_workbench_start_discovery` | Promote idea → discovery, link them, update statuses | `lib/workbench-data.ts` `startDiscovery` |
| `spine_workbench_approve_discovery` | Promote discovery → initiative, link them | `lib/workbench-data.ts` `approveDiscovery` |
| `spine_workbench_convert_idea` | Convert an idea to an atomic work item | `lib/workbench-data.ts` `convertIdeaToAtomic` |
| `spine_workbench_reject_idea` | Close idea as rejected | `lib/workbench-data.ts` `rejectIdea` |
| `spine_workbench_park_idea` | Move idea to parking | `lib/workbench-data.ts` `parkIdea` |
| `spine_workbench_add_thread_message` | Add a message to the item's `eng_ticket_thread` | `custom_workbench-add-comment.ts` |
| `spine_workbench_run_intake_agent` | Run Workbench Intake Agent on an item | `custom_workbench-intake.ts` |
| `spine_workbench_run_research_agent` | Run Workbench Research Agent on an item | `custom_workbench-research.ts` |

### Documentation / Test / SDLC

| Tool | Purpose | Wraps |
|---|---|---|
| `spine_workbench_create_docs_ticket` | Create a docs ticket linked to a work item | `custom_workbench-create-docs-ticket.ts` |
| `spine_workbench_create_test_plan` | Create a test plan linked to a work item | `custom_workbench-create-test-plan.ts` |
| `spine_workbench_link_code` | Link a work item to a CIL chunk or file | `workbench` link types + `admin-data` |
| `spine_workbench_escalate` | Escalate a work item to incident or another app | `custom_workbench-escalate.ts` |

## Skills

| Skill | Phase | Side effects? | Calls |
|---|---|---|---|
| `spine-workbench-idea` | Idea | On "track this" | `spine_architect_evaluate`, `spine_cil_search`, `spine_workbench_track_idea` |
| `spine-workbench-discovery` | Discovery | Yes | `spine_cil_*`, `spine_kb_*`, `spine_workbench_start_discovery` |
| `spine-workbench-initiative` | Initiative | Yes | `spine_architect_evaluate`, `spine_workbench_approve_discovery` |
| `spine-workbench-plan` | Plan | Yes | `spine_workbench_create_docs_ticket`, `spine_workbench_create_test_plan`, `spine_workbench_link_code` |
| `spine-workbench-implement` | Implement | Yes | `spine_cil_find_context`, edits, `spine_cil_reindex_chunk`, verification tools |

## Data model

- **Idea**: `workbench_work_item` with `work_type: idea`, `intake_disposition: pending`.
- **Discovery**: `workbench_discovery`, linked to idea via `workbench_originated_from`.
- **Initiative**: `workbench_initiative`, linked to discovery via `workbench_originated_from`.
- **Thread**: `eng_ticket_thread` / `eng_ticket_comment` linked to work items.
- **Code links**: `workbench_concerns_chunk` / `workbench_concerns_file` or generic `links` with the appropriate link type.

## Implementation phases

1. **Prerequisite**: `spine-framework` MCP is up with `spine_cil_*` and `spine_architect_*` tools verified.
2. **Bootstrap** `custom/apps/workbench/mcp/` with `index.ts`, `shared/db.ts`, `shared/load-env.ts`.
3. **Lifecycle tools**: `spine_workbench_track_idea`, `spine_workbench_start_discovery`, `spine_workbench_approve_discovery` wrapping `lib/workbench-data.ts`.
4. **Agent tools**: `spine_workbench_run_intake_agent`, `spine_workbench_run_research_agent`.
5. **SDLC tools**: docs, test plan, code links, escalate.
6. **Skills**: create `spine-workbench-{idea,discovery,initiative,plan,implement}` skills that call `spine-framework` for reasoning and `spine-workbench` for side effects.
7. **Config**: add `spine-workbench` server and `mcp__spine-workbench__*` permissions to Devin config.
8. **Pages**: optionally expose MCP-driven actions in `workbench/pages/*`.

## Verification

- Start `spine-workbench` MCP alongside `spine-framework`.
- Call `spine_workbench_track_idea` and verify a `workbench_work_item` is created.
- Call `spine_workbench_start_discovery` and verify a linked `workbench_discovery` is created.
- Run `spine-workbench-discovery` skill end-to-end.

## Open items

- Whether `spine_workbench_*` tools should be prefixed `workbench_*` instead.
- Whether `spine_run_script` belongs in `spine-framework` (generic) or `spine-workbench` (product-specific).
- Skill location: `custom/apps/workbench/.devin/skills/` vs `custom/.devin/skills/`.
