---
describes:
  commit: e271544
  version: "0.6.1"
  note: "point-in-time plan archived at 0.6.1; superseded by shipped work or the app sunset (0019)"
---

# KB Ingestion + Observability MCP + Cortex MCP Retirement Plan

## Purpose

Close the two highest-confidence gaps identified in the Knowledge Engine / Observability / Spine Framework MCP discovery pass, and finish the `spine-cil` → `spine-framework` MCP cut-over that was left half-done:

1. **Knowledge** — the `kb-*` infrastructure exists (`.framework/functions/kb.ts`, `spine_kb_*` MCP tools, four seeded types) but holds zero articles. Ingest the existing, well-structured `docs/spine-framework-documentation/` corpus as the first round of content.
2. **Observability** — the `spine-framework` MCP exposes CIL, architect, and KB tools but **no** observability/log tools, so Devin has no MCP-native way to check what the code actually did at runtime. Add a thin `spine_observability_*` / `spine_logs_*` tool module, core-owned, proxying the existing `/api/observability` and `/api/logs` logic.
3. **Cortex MCP retirement** — `custom/apps/cortex/mcp/` is a parallel, now-unused copy of the CIL tools. `npm run mcp` still points at it by default even though Devin is configured against `spine-framework`. Remove the dead server, fix the default script, and correct stale references in `.devin/instructions/`.

This plan does **not** cover the CIL chunking/vector rebuild or the self-improvement loop (log→chunk correlation, eval-harness gating, learning digest, prompt/agent scoring) — those were explicitly deferred pending a freshness audit and usage volume, respectively.

## Non-goals

- No change to `custom/apps/workbench/functions/custom_workbench-cil-*` (Workbench is out of scope for this plan; a separate audit should confirm those already proxy `.framework/functions/_shared/cil.ts`).
- No change to Cortex's other `custom_kb-*`/`custom_cortex-*`/`custom_schema-ingestion.ts`/`custom_code-ingestion.ts` functions. These look like a legacy, pre-core KB/CIL pipeline specific to the Cortex app's own UI and may still be in active use by Cortex pages — deleting them needs its own investigation, not a side effect of this MCP cleanup.
- No new aggregation/correlation logic for observability — this phase is read-only proxying of metrics and logs that already exist.
- No unified "search across code + docs + logs" skill yet (that's a natural follow-on once `spine_kb_search` and `spine_observability_*`/`spine_logs_*` both exist, but is its own piece of work).

## Where it lives

```text
.framework/
  functions/
    kb.ts                          (existing, unchanged)
    observability.ts               (existing, unchanged — source of truth for metrics)
    logs.ts                        (existing, unchanged — source of truth for log queries)
    _shared/
      observability.ts             (NEW — shared logic reused by both the HTTP handler and MCP tools, if not already factored out)
  mcp/
    index.ts                       (registers new observability tool module; drops nothing)
    tools/
      observability/
        metrics.ts                 (NEW — spine_observability_* tools)
        logs.ts                    (NEW — spine_logs_* tools)

scripts/
  kb-ingest-docs.ts                (NEW — one-time + re-runnable ingestion script:
                                     docs/spine-framework-documentation/**/*.md → kb-spine-internal records)

docs/spine-framework-documentation/   (unchanged — remains source of truth; KB records are a synced projection)

custom/apps/cortex/mcp/            (DELETED — dead parallel CIL MCP server)
package.json                       (mcp script repointed/removed)
.devin/instructions/cil-mcp.md     (stale "Cortex" wording corrected)
```

Core owns the mechanism (`kb.ts`, `observability.ts`, `logs.ts`, MCP tool modules); the doc corpus stays where it is and is treated as the authoring source, not replaced.

---

## Phase 1 — KB ingestion from `docs/spine-framework-documentation`

### 1a. Confirm the frontmatter → `kb-*` field mapping

Every page already has `title`, `description`, `audience`, `tags`, `layer`, `related_*`. Map to the `kb-spine-internal` `design_schema.fields` from `docs/plans/doc-engine-mvp.md`:

| Doc frontmatter | KB field |
|---|---|
| `title` | `title` |
| `description` | `description` |
| body content (markdown after frontmatter) | `content` |
| `tags` | `tags` (only keep values already in the `kb-*` `tags` option list; add missing ones to the type's options if needed) |
| `layer` (`concept`/`reference`/`guide`/`overview`) | `category` (map `concept`→`how-to`, `reference`→`runbook`, `guide`→`tutorial` — confirm mapping with a quick sample pass before running the full ingest) |
| n/a | `product`: `spine-framework` (all pages in this corpus) |
| n/a | `status`: `published` (so `kb.ingest` embeds them immediately) |
| n/a | `source_file`: relative path, e.g. `docs/spine-framework-documentation/concepts/spine-way.md` (for traceability and future drift checks) |

Every page in this corpus is `audience: [developer, ..., ai]`-flavored, not customer-facing — all ingest as **`kb-spine-internal`**, not `kb-spine-public`. Spot-check the full page list for any that should be `kb-spine-public` before the bulk run (none identified in the discovery pass, but confirm).

### 1b. Write the ingestion script

`scripts/kb-ingest-docs.ts`:
- Walk `docs/spine-framework-documentation/manifest.json` (already an index of every page) rather than globbing the filesystem, so ordering/coverage matches what the docs authors intended.
- For each page: read frontmatter + body, map fields per 1a, call `spine_kb_upsert` (create or update by `source_file`) then `spine_kb_publish`.
- Idempotent: re-running should update existing records (matched by `source_file`) rather than duplicating them — use `source_file` as the natural dedupe key alongside `type_slug`.
- Log a summary: created / updated / skipped counts.

### 1c. Run and verify

- Run the script against the full corpus.
- Verify via `spine_kb_search({ query: "design schema permissions", type_slugs: ["kb-spine-internal"] })` returns the relevant article.
- Verify `spine_kb_search({ sources: ["all"] })` returns a mix of `kb-*` and `cil_chunk` results for a query that should hit both (e.g. "admin-data validation").
- Spot-check 3-5 articles' rendered `content` against the source `.md` for fidelity (frontmatter stripped correctly, markdown intact).

### 1d. Keep it in sync (minimal, not the full CIL-style freshness system)

- Re-running `kb-ingest-docs.ts` should be safe and cheap enough to do whenever `docs/spine-framework-documentation/` changes — no need for a commit hook in this phase, just document "re-run this script after editing framework docs" in the corpus's own README/manifest notes.
- A CI/pre-commit hook for this is a reasonable fast-follow, not required for this phase.

**Definition of done (Phase 1):**
- [ ] `kb-ingest-docs.ts` exists and is re-runnable
- [ ] Every page in `docs/spine-framework-documentation/manifest.json` has a corresponding `kb-spine-internal` record, `status: published`
- [ ] `spine_kb_search` returns real results for at least 5 representative framework questions
- [ ] No customer-facing (`kb-spine-public`) records created from this corpus without explicit review

---

## Phase 2 — Observability MCP tools (core)

### 2a. Scope: thin proxy, no new aggregation

Mirror the actions already implemented in `.framework/functions/observability.ts` and `logs.ts`:

**`spine_observability_*`** (metrics):
| Tool | Proxies |
|---|---|
| `spine_observability_event_volume` | `action=event_volume` |
| `spine_observability_error_rate` | `action=error_rate` |
| `spine_observability_latency_percentiles` | `action=latency_percentiles` |
| `spine_observability_pipeline_stats` | `action=pipeline_stats` |
| `spine_observability_top_actors` | `action=top_actors` |
| `spine_observability_ai_support_metrics` | `action=ai_support_metrics` |

**`spine_logs_*`** (raw logs):
| Tool | Proxies |
|---|---|
| `spine_logs_search` | `action=search` (full-text) |
| `spine_logs_for_target` | `action=target` (logs for a specific record) |
| `spine_logs_for_account` | `action=account` |
| `spine_logs_stats` | `action=stats` |

No `cleanup`/write actions exposed via MCP — those stay privileged, admin-UI-only operations, not agent-invokable.

### 2b. Call shared logic directly, not HTTP

Following the pattern already used by `spine_kb_*` and `spine_cil_*` (which call `_shared` modules, not `fetch()` against the Netlify functions): if `observability.ts`/`logs.ts` don't already separate their query logic from the HTTP handler wrapper, extract the query logic into `_shared/observability.ts` / reuse existing `_shared/logging.ts`, and have both the HTTP handler and the new MCP tools call the shared function. Check `_shared/logging.ts` (already referenced in `AGENTS.md`-adjacent code) before writing new shared code — it may already contain what's needed.

### 2c. Register in `.framework/mcp/index.ts`

Add alongside the existing tool registrations:
```ts
import * as observabilityMetricsTools from './tools/observability/metrics.js'
import * as observabilityLogsTools from './tools/observability/logs.js'
...
observabilityMetricsTools.register(server)
observabilityLogsTools.register(server)
```

### 2d. Verify

- `spine_observability_error_rate({ since: "<24h ago>" })` returns real data from an environment with existing traffic.
- `spine_logs_search({ query: "..." })` returns matching log rows.
- `npm run test:boundary` still passes (new MCP tool files must not create any `custom/` → `.framework/` or reverse violations).

**Definition of done (Phase 2):**
- [ ] `spine_observability_*` and `spine_logs_*` tools registered and callable
- [ ] Tools call shared core logic directly (no internal HTTP round-trip)
- [ ] No write/cleanup actions exposed via MCP
- [ ] `npm run test:boundary` passes

---

## Phase 3 — Retire the Cortex MCP server

### 3a. Confirm nothing still depends on it

- `~/.config/devin/mcp_config.json` already registers only `spine-framework` and `spine-workbench` — no `spine-cil` server is configured, confirming the old server isn't in active use by this Devin setup.
- Grep for any remaining `cil_*` (non-`spine_cil_*`) tool invocations across `.devin/skills/`, `custom/.devin/skills/`, and `.devin/instructions/` to confirm the naming cut-over is complete (initial pass found none — re-verify at execution time in case new skills were added since).
- Confirm no `custom/apps/cortex/functions/*` imports from `custom/apps/cortex/mcp/*` (the MCP server should be a standalone entry point, not a shared dependency of the Cortex app itself).

### 3b. Delete the dead server

- Remove `custom/apps/cortex/mcp/` in its entirety (`index.ts`, `load-env.ts`, `db.ts`, `README.md`, `tools/*`).

### 3c. Fix `package.json`

- Current: `"mcp": "tsx --env-file=.env custom/apps/cortex/mcp/index.ts"` — this is stale and would break once `custom/apps/cortex/mcp/` is deleted.
- Change: make `"mcp"` an alias for the real server (`"mcp": "npm run mcp:spine-framework"`), or drop `"mcp"` entirely and standardize on the explicit `"mcp:spine-framework"` name. Prefer keeping a plain `"mcp"` alias for muscle-memory/onboarding, pointed at `.framework/mcp/index.ts`.

### 3d. Fix stale documentation references

- `.devin/instructions/cil-mcp.md` line 3: "It wraps the Cortex CIL Netlify functions" → correct to reference `.framework/functions/_shared/cil.ts` (core, not Cortex-owned).
- Scan `.devin/instructions/cil-agent.md` and `.devin/workflows/cil-*.md` for any remaining Cortex-specific paths or assumptions (initial grep found none, but confirm at execution time).
- Update `docs/plans/core-spine-framework-mcp.md`'s "Transition strategy" section to note the cut-over is complete and Phase 4 cleanup (this phase) has been executed, rather than leaving it as an open/future plan.

**Definition of done (Phase 3):**
- [ ] `custom/apps/cortex/mcp/` deleted
- [ ] `npm run mcp` launches `.framework/mcp/index.ts` successfully
- [ ] No remaining references to `custom/apps/cortex/mcp` in `package.json`, `.devin/`, or `docs/plans/`
- [ ] `.devin/instructions/cil-mcp.md` no longer describes the MCP server as wrapping Cortex functions
- [ ] `core-spine-framework-mcp.md` updated to reflect completed cut-over

---

## Overall verification

- [ ] `npm run mcp` starts the `spine-framework` server (Cortex's is gone)
- [ ] `spine_kb_search` returns real framework documentation results
- [ ] `spine_observability_*` / `spine_logs_*` tools return real data
- [ ] `npm run test:boundary`, `npm run lint`, `npm run test` all pass
- [ ] No dangling references to the Cortex MCP server anywhere in the repo

## Open items / decisions needed before execution

1. **`layer` → `category` mapping** (1a) — confirm the proposed mapping with a small sample (5-10 pages) before running the full ingest.
2. **Doc drift policy** — Phase 1 intentionally skips an automated freshness/re-sync hook. Decide if that's acceptable for now or should be added in this same pass.
3. **Shared observability logic location** — confirm whether `_shared/logging.ts` already contains reusable query logic or whether new `_shared/observability.ts` extraction is needed (requires reading `observability.ts`/`logs.ts` handler bodies at execution time).
4. **Cortex's legacy `custom_kb-*`/`custom_cil-ingest`-style functions** — explicitly out of scope here, but flagged for a follow-up audit given they predate the core KB/CIL implementations and may be dead weight similar to the MCP server.
