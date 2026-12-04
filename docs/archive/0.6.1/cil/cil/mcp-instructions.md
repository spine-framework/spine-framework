---
describes:
  commit: e271544
  version: "0.6.1"
  note: "CIL-era docs archived at 0.6.1; CIL retired by migration 079"
---

# CIL MCP Agent Instructions

## What is CIL?

CIL (Code Intelligence Layer) is a pipeline that ingests source code files, annotates them with structured markers and documentation, and builds a searchable knowledge base of code chunks. It enables an agent to understand any codebase it is working in — what each piece of code does, how it relates to other code, and what the impact of changing it would be.

This document is your complete operating manual. Read it before acting on any `spine-cil` command. Do not improvise — every step is defined here.

---

## Pipeline Overview

| Step | Command | Status transition | Who does it |
|------|---------|------------------|-------------|
| 4 | `spine-cil chunk files` | `1-selected` → `2-chunked` | Agent |
| 5 | `spine-cil document files` | `2-chunked` → `3-first-pass-complete` | Agent |
| 6 | `spine-cil embed files` | `3-first-pass-complete` → `4-first-pass-embedded` | Server |
| 7 | `spine-cil map files` | `4-first-pass-embedded` → `5-first-pass-mapped` | Server |
| 8 | `spine-cil enrich files` | `5-first-pass-mapped` → `6-second-pass-complete` | Agent |
| 9 | `spine-cil embed files second-pass` | `6-second-pass-complete` → `7-second-pass-embedded` | Server |
| 10 | `spine-cil map files second-pass` | `7-second-pass-embedded` → `8-second-pass-mapped` | Server |
| — | `spine-cil status` | — | Agent reports |
| — | `spine-cil validate` | — | Agent reports |
| — | `spine-cil sync` | — | Agent repairs drift |

**Steps 6, 7, 9, 10** are server-side operations triggered via the UI. Step 6 generates 3 real vectors per chunk (summary, signature, usage). Step 7 builds real call/import graph links between chunks. Steps 9 and 10 repeat these for the second pass with enriched documentation. The agent does not need to call any MCP tool for these steps — just confirm the UI step completes without errors before proceeding.

---

## Natural Language Commands

When the user says any of the following, execute the corresponding step in full without asking for clarification. Read the relevant step section below for exact instructions.

| User says | What to do |
|-----------|-----------|
| `spine-cil chunk files` | Run Step 4 for all files with status `1-selected` |
| `spine-cil document files` | Run Step 5 for all files with status `2-chunked` |
| `spine-cil embed files` | Run Step 6 for all files with status `3-first-pass-complete` |
| `spine-cil map files` | Run Step 7 for all files with status `4-first-pass-embedded` |
| `spine-cil enrich files` | Run Step 8 for all files with status `5-first-pass-mapped` |
| `spine-cil embed files second-pass` | Run Step 9 for all files with status `6-second-pass-complete` |
| `spine-cil map files second-pass` | Run Step 10 for all files with status `7-second-pass-embedded` |
| `spine-cil status` | Call `cil_list_projects` + `cil_project_status`, report human-readable pipeline summary |
| `spine-cil validate` | Call `cil_validate_docs` + `cil_validate_file` for all selected files, report issues |
| `spine-cil sync` | Call `cil_detect_changes`, re-run last step for drifted files, call `cil_mark_dead` for missing files |

---

## Core Rule

**The file is always the source of truth.** All chunk markers and documentation live in the source file as `CIL[BEGIN]`/`CIL[END]` and `CIL[DOC-*]` tags. The database is derived from the file via `cil_store_markers`. Never write documentation directly to the DB and consider the job done — the file must always reflect what is in the DB.

## Workflow Clarification

**Queue vs Selected Paths:**
- `project.selected_paths` = UI search directories where users can select files
- `cil_get_files_by_status()` = Actual work queue of files to process
- **Always use the queue** for processing, never selected_paths directly

**Step Sequence:**
1. **Step 3**: User selects files → files get status "1-selected" 
2. **Step 4**: Queue returns files with status "1-selected" → process → update to "2-chunked"
3. **Step 5**: Queue returns files with status "2-chunked" → process → update to "3-first-pass-complete"
4. **And so on...**

Each step processes the output of the previous step via the queue system.

## Critical Rules - NEVER VIOLATE

1. **CIL[DOC-*] PLACEMENT**: ALL documentation tags MUST be placed INSIDE CIL[BEGIN]/CIL[END] markers. Documentation outside chunk boundaries WILL NOT be captured by RAG.

2. **CORRECT PLACEMENT ORDER**: Code content FIRST, then documentation tags, then CIL[END] marker last. Never place documentation after CIL[END].

3. **STRIP EXISTING MARKERS**: Always strip ALL existing CIL markers and comments before chunking. Never trust existing markers.

4. **VERIFY CLEAN CODE**: After stripping, verify ZERO comment lines remain before applying new markers.

5. **100% LINE COVERAGE**: Every line must be inside at least one chunk. No orphan lines allowed.

6. **FOLLOW SEQUENCE**: Complete each step fully before moving to the next. Step 4 → Step 5 → Step 6, etc.

7. **USE CORRECT TOOLS**: Use the exact MCP tools specified in each step. Do not improvise or use alternative methods.

---

## Conventions

- **Epoch** — a Unix timestamp obtained once per file at the start of processing. Run `date +%s`. Reuse the same value for every chunk in that file.
- **chunk_id format** — `{filename}_{identity}_{epoch}` where `filename` is the base filename without extension (e.g. `agents`), and `identity` is the function/class/chunk name lowercased (e.g. `registeragentcommands`, `module_header`).
- **file_hash** — `SHA256(raw file UTF-8)` as a 64-char hex string. Always run `shasum -a 256 {absolute_path} | awk '{print $1}'` immediately after saving the file. Never reuse a stale hash.
- **file_path** — always relative from repo root (e.g. `.framework/cli/commands/agents.ts`). Never absolute.
- **repo_path** — the absolute path to the repo root, read from `cil_list_projects`.

---

## Step 4: Chunk

**Status transition:** `1-selected` → `2-chunked`

### Instructions

**1. Get project and queue** (once)
```
cil_list_projects()
→ note project_id and repo_path

cil_get_files_by_status({ project_id, status: "1-selected" })
→ if file_count is 0, stop and inform the user they must select files in the UI first
```

**2. Get epoch** (once for the entire run)
```bash
date +%s
```

**3. For each file in the queue (one at a time):**

**3a. Strip all comments and existing markers — write pure code to disk**

Read the file as it exists on disk. Remove every comment and marker line for the file's type:

| File type | Comment syntax to strip |
|-----------|------------------------|
| `.ts` `.tsx` `.js` `.cjs` `.mts` | `//…`, `/* … */`, `/** … */`, `///…` |
| `.css` | `/* … */` |
| `.sql` | `--…`, `/* … */` |
| `.yaml` `.yml` `.toml` `.sh` | `#…` |
| `.json` | No comments (JSON has none — strip only CIL markers if somehow present) |
| `.md` | `<!-- … -->` |

Also strip all existing CIL markers: `CIL[BEGIN…]`, `CIL[END…]`, `CIL[DOC-…]`.

Write the stripped file back to disk. Do NOT reconstruct code from memory — strip the file that exists on disk.

**3b. Verify zero comments remain**
```bash
grep -cE "^\s*(//|/\*|\*|#|--|<!--)" {absolute_path}   # must return 0
```
Do not proceed until this returns 0.

**3c. Analyze structure and add CIL markers**

Identify logical chunk boundaries:
- One `module_header` chunk covering imports/preamble
- One chunk per top-level function, class, interface, or standalone block
- Every line must belong to at least one chunk — no orphan lines

CIL markers must use the comment syntax of the file type:
- `.ts` `.tsx` `.js` `.css` `.cjs` `.mts`: `// CIL[BEGIN …]` / `// CIL[END …]`
- `.sql`: `-- CIL[BEGIN …]` / `-- CIL[END …]`
- `.yaml` `.yml` `.toml` `.sh`: `# CIL[BEGIN …]` / `# CIL[END …]`
- `.md`: `<!-- CIL[BEGIN …] -->` / `<!-- CIL[END …] -->
- `.json`: not supported — skip chunking for JSON files

Every `CIL[BEGIN]` must include: `chunk_id="{filename}_{identity}_{epoch}"`, `type`, `identity`, `parent`.

No `CIL[DOC-*]` tags at this stage.

**3d. Verify 100% line coverage**

Every line in the file must be inside at least one `BEGIN`/`END` pair. Fix any gaps before proceeding.

**3e. Compute hash, store markers, update status**
```bash
shasum -a 256 {absolute_path} | awk '{print $1}'
```
```
cil_store_markers({
  project_id,
  file_path,   ← relative from repo root
  file_hash,   ← 64-char SHA256 just computed
  markers: [
    { chunk_id, start_line, end_line, type, identity, parent },
    ...
  ]
})
→ verify ok: true and created count matches chunk count
```
```
cil_update_pipeline_status({ project_id, file_path, status: "2-chunked" })
```

Repeat step 3 for the next file. Files already at `2-chunked` will not appear in the queue — runs are safely resumable.

### Definition of Done (per file)
- [ ] File on disk contains only code and CIL markers — no comments, no DOC tags
- [ ] `grep` comment check returns 0
- [ ] Every line is inside at least one chunk
- [ ] `cil_store_markers` returned `ok: true`, `created` count matches
- [ ] Pipeline status updated to `2-chunked`

---

## Step 5: First-Pass Documentation

**Status transition:** `2-chunked` → `3-first-pass-complete`

**Tool used:** `cil_store_markers` (same as Step 4 — file is still the source of truth)

> **Rule: The file is always the source of truth.** Documentation is written into the file as `CIL[DOC-*]` tags and parsed from it by `cil_store_markers`. This applies to all passes — first and second. Never update the DB without first updating the file.

### Pre-conditions
- File is on disk with clean `CIL[BEGIN]`/`CIL[END]` markers and no DOC tags (status `2-chunked`).
- Chunks exist in the DB from Step 4.

### Instructions

**1. Get the project** (once)
```
cil_list_projects()
→ read project_id and repo_path
```

**2. Get the queue** (once)
```
cil_get_files_by_status({ project_id, status: "2-chunked" })
→ returns ordered list of files to process
→ if file_count is 0, stop — nothing to do

IMPORTANT: Always use the queue for the work list. Do NOT process files 
directly from project.selected_paths - those are just UI search directories.
```

**3. Get the next file**
```
Take the first file from the queue
→ process all steps below for this file before moving to the next
→ after cil_update_pipeline_status confirms "3-first-pass-complete", return to step 3
→ stop when all files are done
```

**3. For the current file:**

**3a. Read the file from disk**
```
Read {repo_path}/{file_path}
```

**3b. Analyze each chunk using only this file's context**
Do not read other files. Do not use RAG. Base all documentation solely on what is visible in the current file.

**3c. Add `CIL[DOC-*]` tags inside each chunk**
CRITICAL PLACEMENT RULE: All CIL[DOC-*] tags MUST be placed IMMEDIATELY AFTER the CIL[BEGIN] line, BEFORE the code content. This ensures documentation is captured within the chunk boundaries for RAG processing.

Use the comment syntax of the file type: `//` for TS/JS/CSS, `--` for SQL, `#` for YAML/TOML/Shell, `<!-- … -->` for Markdown.

```
// CIL[BEGIN chunk_id="..." type="..." identity="..." parent="..."]
// CIL[DOC-MACRO purpose="..."]
// CIL[DOC-RESPONSIBILITY responsibility="..."]
// CIL[DOC-CONTEXT module="..." layer="..." related_files="[...]"]
// CIL[DOC-CONTRACT inputs="..." outputs="..." errors="..." side_effects="..."]
// CIL[DOC-MICRO logic_summary="..." notable_decisions="[...]"]
// CIL[DOC-CONFIDENCE pass="first" score="0.90" flags="none"]

<code>
// CIL[END chunk_id="..."]
```

For SQL files the same structure uses `--`:
```
-- CIL[BEGIN chunk_id="..." type="..." identity="..." parent="..."]
-- CIL[DOC-MACRO purpose="..."]
-- CIL[DOC-CONFIDENCE pass="first" score="0.90" flags="none"]

<code>
-- CIL[END chunk_id="..."]
```

REQUIRED TAGS FOR ALL CHUNKS:
- `CIL[DOC-MACRO purpose="..."]` — High-level purpose (max 100 chars)
- `CIL[DOC-MICRO logic_summary="..."]` — Implementation details (max 200 chars)  
- `CIL[DOC-CONTRACT inputs="..." outputs="..." side_effects="..."]` — Function contract
- `CIL[DOC-CONTEXT module="..." layer="..."]` — Organization context
- `CIL[DOC-CONFIDENCE pass="first" score="0.x" flags="..."]` — Confidence level

CRITICAL: Documentation outside CIL[BEGIN]/CIL[END] boundaries WILL NOT be captured by RAG.

Tag-to-DB-field mapping (for reference):

| Tag | DB fields populated |
|-----|---------------------|
| `DOC-MACRO purpose="..."` | `macro`, `description` |
| `DOC-RESPONSIBILITY responsibility="..."` | `micro` |
| `DOC-CONTEXT module="..." layer="..." related_files="..."` | `module`, `layer`, `see_also` |
| `DOC-CONTRACT inputs="..." outputs="..." errors="..." side_effects="..."` | `input_spec`, `output_spec`, `throws`, `side_effects` |
| `DOC-MICRO logic_summary="..." notable_decisions="..."` | `micro`, `tags` |
| `DOC-CONFIDENCE pass="first" score="0.0-1.0" flags="..."` | `doc_confidence`, `confidence_score`, `confidence_flags` |

**3d. Save the file to disk**
The file with DOC tags is now the source of truth.

**3e. Re-parse line numbers**
Adding DOC tag lines shifts `start_line`/`end_line` for every chunk that follows the first documented chunk. Re-read the saved file and recalculate the line numbers for every chunk by scanning for `CIL[BEGIN]` and `CIL[END]` markers.

**3f. Compute new file hash**
```bash
shasum -a 256 {absolute_path_to_file} | awk '{print $1}'
```
The file content has changed (new DOC lines added) so the hash from Step 4 is stale. Always run this immediately after saving.

**3g. Call `cil_store_markers`**
Same call structure as Step 4, with updated line numbers and new file hash:
```
cil_store_markers({
  project_id:  <uuid>,
  file_path:   <relative path from repo root>,
  file_hash:   <new 64-char SHA256 hex>,
  markers: [
    {
      chunk_id:   <same chunk_id from Step 4>,
      start_line: <recalculated 1-based integer>,
      end_line:   <recalculated 1-based integer>,
      type:       <same type from Step 4>,
      identity:   <same identity from Step 4>,
      parent:     <same parent from Step 4>
    },
    ...
  ]
})
```
The MCP will re-parse the DOC tags from the file and update all documentation fields on the existing chunk records.

**3h. Verify the response**
- `ok: true`
- `updated` count matches expected number of chunks (all should be updates, not creates)
- No errors

**3i. Update pipeline status**
```
cil_update_pipeline_status({
  project_id: <uuid>,
  file_path:  <relative path>,
  status:     "3-first-pass-complete"
})
```

### Definition of Done (per file)
- [ ] File on disk contains `CIL[DOC-*]` tags inside every chunk
- [ ] `DOC-CONFIDENCE` tag is present on every chunk with `pass="first"`
- [ ] `cil_store_markers` returned `ok: true` with all `updated` (no unexpected `created`)
- [ ] Pipeline status is `3-first-pass-complete`

### Confidence Scoring Guide
- `0.90–1.00` — High confidence, purpose and contract are clear from this file alone
- `0.75–0.89` — Moderate, proceed but flag for second pass review
- `0.50–0.74` — Low, flag. Second pass may resolve
- `<0.50` — Very low, stop and ask for human review

### Common Confidence Flags
`unclear_purpose`, `complex_dependencies`, `external_symbols_unknown`, `no_clear_contract`, `dynamic_code`, `nested_logic_unclear`

---

## Step 6: First-Pass Embed

**Status transition:** `3-first-pass-complete` → `4-first-pass-embedded`

**Nature:** Server-side infrastructure operation. The agent or CIL UI triggers it — no intelligence is required from the agent.

**What it does:** Generates vector embeddings for each chunk using 3 content streams per chunk:
- **Code vector** — pure implementation
- **Documentation vector** — first-pass docs only
- **Hybrid vector** — code + first-pass docs combined

**Trigger model:** Either agent-triggered (calls `cil_generate_embeddings` MCP tool) or UI-triggered (CIL UI "Embed" button). One owner must be designated — avoid both being responsible.

**Status:** Blocked — `cil_generate_embeddings` MCP tool not yet implemented. Pending tool implementation before instructions can be finalised.

---

## Step 7: First-Pass Map

**Status transition:** `4-first-pass-embedded` → `5-first-pass-mapped`

**Nature:** Server-side infrastructure operation. The agent or CIL UI triggers it — no intelligence is required from the agent.

**What it does:** Creates relationship mappings between chunks — imports, calls, exports, tests, and semantic links. Builds the graph used by blast radius analysis and second-pass RAG enrichment.

**Trigger model:** Either agent-triggered (calls `cil_generate_mappings` MCP tool) or UI-triggered (CIL UI "Map" button). One owner must be designated — avoid both being responsible.

**Status:** Blocked — `cil_generate_mappings` MCP tool not yet implemented. Pending tool implementation before instructions can be finalised.

---

## Step 8: Second-Pass Documentation

**Status transition:** `5-first-pass-mapped` → `6-second-pass-complete`

**Nature:** Agent intelligence operation. Devin uses RAG and the graph to enrich first-pass docs with multi-file context, then writes the enriched docs back into the source file.

**Rule: Do not invent context.** Every enrichment claim must come from a RAG result or graph relationship. Add to first-pass docs — do not replace them unless the first-pass content was factually wrong.

### Pre-conditions
- Steps 6 and 7 are complete — embeddings and mappings exist for all chunks.
- File is on disk with first-pass `CIL[DOC-*]` tags (status `5-first-pass-mapped`).

### Available tools for RAG and graph queries

| Tool | Purpose |
|------|---------|
| `cil_search_chunks` | Semantic/hybrid search across all chunks — find related code by description |
| `cil_get_context` | Full context brief for a chunk by UUID — returns contract, blast radius, callees, test paths |
| `cil_find_context` | Same as above but by chunk name |
| `cil_get_callers` | Direct callers of a chunk (depth 1) |
| `cil_blast_radius` | All transitive callers (BFS) |
| `cil_validate_docs` | Check documentation completeness after enrichment |

### Instructions

**1. Get the project** (once)
```
cil_list_projects()
→ read project_id and repo_path
```

**2. Get the queue** (once)
```
cil_get_files_by_status({ project_id, status: "5-first-pass-mapped" })
→ returns ordered list of files to process
→ if file_count is 0, stop — nothing to do
```

**3. Get the next file**
```
Take the first file from the queue
→ process all chunks in this file before moving to the next file
→ after cil_update_pipeline_status confirms "6-second-pass-complete", return to step 3
→ stop when all files are done
```

**3. For the current file:**

**3a. Get the file's chunks**
```
cil_get_file_chunks({ project_id, file_path })
→ returns all chunks with their UUIDs, names, and line ranges
```

**3b. Read the file from disk**
```
Read {repo_path}/{file_path}
→ this gives you the current first-pass DOC tags to build on
```

**3c. For each chunk, run RAG queries in parallel**

Use the chunk's `macro` and code content as the search query. Run all queries simultaneously:

```
cil_search_chunks({ q: "<chunk purpose or content>", project_id, mode: "semantic", limit: 5 })
→ finds semantically related chunks across the codebase

cil_get_context({ chunk_id: "<uuid>" })
→ returns callers, callees, blast radius, test paths, config dependencies
```

**3d. Synthesize enrichment**

From the RAG results, extract only what is directly evidenced:
- Which chunks call this chunk (`callers`)
- Which chunks this chunk calls (`callees`)
- Related modules discovered via semantic search (`related_modules`)
- Test paths that exercise this chunk (`test_paths`)
- Any cross-file usage patterns (`usage_patterns`)
- Resolution of any first-pass confidence flags

Do not add claims that cannot be traced to a specific RAG result.

**3e. Update `CIL[DOC-*]` tags in the file**

Rewrite the doc tags for the chunk inside the file. Add enrichment to existing tags, update `DOC-CONTEXT` with related files, and update `DOC-CONFIDENCE` to `pass="second"` with a revised score. Preserve all first-pass content unless it was factually wrong.

```
// CIL[DOC-MACRO purpose="..."]
// CIL[DOC-RESPONSIBILITY responsibility="..."]
// CIL[DOC-CONTEXT module="..." layer="..." related_files="[\"path/a.ts\",\"path/b.ts\"]"]
// CIL[DOC-CONTRACT inputs="..." outputs="..." errors="..." side_effects="..."]
// CIL[DOC-MICRO logic_summary="..." notable_decisions="[...]"]
// CIL[DOC-CONFIDENCE pass="second" score="0.95" flags="none"]
```

Repeat 3c–3e for every chunk in the file.

**3f. Save the file to disk**
The enriched file is now the source of truth.

**3g. Re-parse line numbers and compute new file hash**
Adding or modifying DOC tag lines shifts line numbers. Re-read the saved file and recalculate all `start_line`/`end_line` values by scanning for `CIL[BEGIN]`/`CIL[END]` markers.

```bash
shasum -a 256 {absolute_path_to_file} | awk '{print $1}'
```

**3h. Call `cil_store_markers`**
Same call structure as Steps 4 and 5, with recalculated line numbers and new file hash. The MCP will re-parse the enriched DOC tags and update all documentation fields.

```
cil_store_markers({
  project_id:  <uuid>,
  file_path:   <relative path>,
  file_hash:   <new 64-char SHA256 hex>,
  markers:     [{ chunk_id, start_line, end_line, type, identity, parent }, ...]
})
```

**3i. Verify the response**
- `ok: true`
- All results show `updated` — no unexpected `created`
- No errors

**3j. Update pipeline status**
```
cil_update_pipeline_status({
  project_id: <uuid>,
  file_path:  <relative path>,
  status:     "6-second-pass-complete"
})
```

**4. Final validation** (after all files complete)
```
cil_validate_docs({ project_id })
→ confirms all chunks have required fields populated
→ flags any remaining gaps for human review
```

### Definition of Done (per file)
- [ ] Every chunk has `DOC-CONFIDENCE pass="second"`
- [ ] `related_files` in `DOC-CONTEXT` reflects cross-file relationships found via RAG
- [ ] All first-pass confidence flags are either resolved or re-flagged with explanation
- [ ] `cil_store_markers` returned `ok: true` with all `updated`
- [ ] Pipeline status is `6-second-pass-complete`

### Enrichment Rules
- **Multi-file context only** — do not repeat what was already clear from the file alone
- **Do not invent** — every claim must come from a RAG result or graph relationship
- **Cite sources** — note which tool returned the evidence (e.g. `found via cil_get_context callers`)
- **Preserve first-pass content** — add and refine, do not erase
- **Confidence must increase** — second-pass score should be ≥ first-pass score unless new concerns were discovered

---

## Step 9: Embed (Second Pass)

**Status transition:** `6-second-pass-complete` → `7-second-pass-embedded`

**Nature:** Hybrid — agent prepares vector content streams during step 8, server-side tool embeds them. Agent role ends when `DOC-VECTOR` tags are written into the file.

**Status:** Blocked — `cil_generate_embeddings` MCP tool not yet implemented. DB schema may also need updating to store multiple embeddings per chunk with a `vector_type` discriminator. Both must be resolved before this step can run.

---

### Vector Schema — 9 vectors per chunk

All 9 slots must exist in the DB for every chunk from the start. This keeps the schema stable regardless of which vectors have been populated. Vectors 8 and 9 are deferred until human input is provided — the slot exists with a placeholder, embedding is not generated until content is approved.

#### Query types each vector is designed to answer

| # | Vector | Query it answers | Source | Who authors it |
|---|--------|-----------------|--------|----------------|
| 1 | **Code** | "Find code that does X" — similarity by implementation | Raw `code_content` from DB | Server (mechanical) |
| 2 | **Documentation** | "Find code described as X" — similarity by purpose | Enriched DOC tag fields from DB | Server (mechanical) |
| 3 | **Hybrid** | "Find code that does X and is described as Y" | Code + documentation concatenated | Server (mechanical) |
| 4 | **Context** | "What system role does this play? Who calls it?" | `DOC-VECTOR type="context"` written in step 8 | Agent — from `cil_get_context` callers/callees |
| 5 | **Blast Radius** | "What is impacted if I change this?" — entry point to live graph | `DOC-VECTOR type="blast_radius"` written in step 8 | Agent — from `cil_blast_radius` |
| 6 | **Configuration** | "What env vars, constants, or config does this read/write?" | `DOC-VECTOR type="configuration"` written in step 8 | Agent — read directly from `code_content` |
| 7 | **Constraint** | "What values are allowed here, and what does each drive downstream?" | `DOC-VECTOR type="constraint"` written in step 8 | Agent — from validation logic + blast radius per value |
| 8 | **Implementation Pattern** | "How is this typically used? Show me a how-to." | `DOC-VECTOR type="implementation_pattern"` | Human-authored — flagged pending. Agent coverage-dependent |
| 9 | **User Journey** | "What end-to-end flow does this participate in?" | `DOC-VECTOR type="user_journey"` | Human-authored — flagged pending. Requires product knowledge |

> **Note on vectors 8 and 9:** These require understanding of product intent and user workflows that cannot be reliably derived from code alone. The agent writes placeholder tags with `status="pending_human_input"`. Embeddings for these slots are generated only after a human has authored or approved the content via the CIL UI.

> **Note on blast radius (vector 5):** The vector is an entry point — it gets you to the right chunk. For the full live answer to "what breaks?", use the graph tools `cil_blast_radius` and `cil_get_callers` directly. The static vector and the live graph are complementary.

---

### `DOC-VECTOR` tag design requirement

During step 8, the agent writes `DOC-VECTOR` tags for vectors 4–7 inside each chunk's markers, and placeholder tags for vectors 8–9. Vectors 1–3 are not written as tags — the server derives them mechanically from DB fields.

```
// CIL[DOC-VECTOR type="context" content="Called by installApp and validateApp. Provides the shared CLI context object used across all commands. Layer: cli."]
// CIL[DOC-VECTOR type="blast_radius" content="Changes affect 12 chunks across 4 files. Direct callers: buildCliContext, registerAgentCommands, registerAuthCommands."]
// CIL[DOC-VECTOR type="configuration" content="Reads SPINE_ADMIN_KEY and SPINE_PROJECT_ID from environment. Fails fast if either is absent."]
// CIL[DOC-VECTOR type="constraint" content="account_strategy: 'new' creates a fresh account; 'existing' requires target_account to be set and drives account lookup downstream. app_type: 'full'|'ui' requires index.tsx and pages/; 'backend' requires functions/."]
// CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
// CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
```

---

### Pending human input flag

When a chunk has any `DOC-VECTOR` tag with `status="pending_human_input"`, the chunk is flagged in the DB as:

```
vectors_pending_human_review: ["implementation_pattern", "user_journey"]
```

The CIL UI surfaces these chunks for human authoring. Vectors 1–7 are embedded immediately once step 8 is complete. Vectors 8 and 9 are embedded only after human content is approved.

---

### Step 9 agent actions (once `cil_generate_embeddings` is implemented)

**1. Get the queue**
```
cil_list_projects()
→ filter to files with status "6-second-pass-complete"
```

**2. For each file, call `cil_generate_embeddings`**
```
cil_generate_embeddings({
  project_id: <uuid>,
  file_path:  <relative path>,
  vectors: {
    code:                   <from code_content in DB>,
    documentation:          <from DOC tag fields in DB>,
    hybrid:                 <code + documentation>,
    context:                <from DOC-VECTOR type="context">,
    blast_radius:           <from DOC-VECTOR type="blast_radius">,
    configuration:          <from DOC-VECTOR type="configuration">,
    constraint:             <from DOC-VECTOR type="constraint">,
    implementation_pattern: <skip if status="pending_human_input">,
    user_journey:           <skip if status="pending_human_input">
  }
})
```

**3. Update pipeline status**
```
cil_update_pipeline_status({
  project_id: <uuid>,
  file_path:  <relative path>,
  status:     "7-second-pass-embedded"
})
```

### Definition of Done (per file)
- [ ] All 9 `DOC-VECTOR` slots present in file (7 with content, 2 as pending placeholders)
- [ ] Vectors 1–7 embedded successfully
- [ ] Chunks with pending vectors flagged as `vectors_pending_human_review: ["implementation_pattern", "user_journey"]`
- [ ] Pipeline status is `7-second-pass-embedded`

---

## Step 10: Map (Second Pass)

**Status transition:** `7-second-pass-embedded` → `8-second-pass-mapped`

**Nature:** Server-side infrastructure operation — same pattern as Step 7 but with enhanced mappings using second-pass embeddings.

**Nature:** Server-side infrastructure operation — triggered via the UI map button. The static analysis pipeline runs server-side and updates `file_statuses` to `8-second-pass-mapped` when complete.

---

## MCP Tool Reference

### Ingestion & Pipeline — `pipeline.ts`

#### `cil_store_markers`
Parse an annotated source file and upsert chunks into the DB. Used in steps 4, 5, and 8.
```
cil_store_markers({
  project_id:  <uuid>,
  file_path:   <relative from repo root>,
  file_hash:   <64-char SHA256 — run shasum immediately before calling>,
  markers: [{
    chunk_id:   "{filename}_{identity}_{epoch}",
    start_line: <1-based, line of CIL[BEGIN]>,
    end_line:   <1-based, line of CIL[END]>,
    type:       "module_header"|"function"|"class"|"interface"|"component"|"hook"|"handler"|"inline",
    identity:   <exact name or "__module_header__">,
    parent:     <chunk_id of direct parent or "none">
  }]
})
```
Parses `CIL[DOC-*]` and `CIL[DOC-VECTOR]` tags from the file and stores them in the chunk record. Returns `{ ok, created, updated, errors }`.

#### `cil_update_pipeline_status`
Advance a file's pipeline status. Call after completing each step for a file.
```
cil_update_pipeline_status({
  project_id: <uuid>,
  file_path:  <relative path>,
  status:     "1-selected"|"2-chunked"|"3-first-pass-complete"|"4-first-pass-embedded"|
              "5-first-pass-mapped"|"6-second-pass-complete"|"7-second-pass-embedded"|"8-second-pass-mapped"
})
```

---

### Project & Queue — `project.ts`

#### `cil_list_projects`
List all registered CIL projects. Returns `project_id`, `repo_path`, `selected_paths`. Entry point for every pipeline step.
```
cil_list_projects()
```

#### `cil_get_files_by_status`
Get the ordered work queue for a pipeline step — all files at a given status. Use this to build the queue at the start of each step instead of filtering `selected_paths` manually.
```
cil_get_files_by_status({
  project_id: <uuid>,
  status:     "1-selected"|"2-chunked"|"3-first-pass-complete"| ...
})
→ returns { files: [{ file_path, status, chunk_count, updated_at }] }
```

#### `cil_project_status`
Pipeline coverage stats — chunk count, embedding coverage, doc coverage, pending review count.
```
cil_project_status({ project_id: <uuid> })
```

#### `cil_doc_gap_report`
List chunks with no AI-generated or human-verified documentation.
```
cil_doc_gap_report({ project_id: <uuid>, limit: 20 })
```

---

### Context & Retrieval — `context.ts`

#### `cil_find_context`
Full pre-edit context brief by chunk name. Returns contract, blast radius, callees, test paths, config dependencies, edit_safety verdict. Call before editing any chunk.
```
cil_find_context({ chunk_name: "registerAgentCommands", project_id: <uuid> })
```

#### `cil_get_context`
Same as `cil_find_context` but by UUID.
```
cil_get_context({ chunk_id: <uuid> })
```

#### `cil_post_edit`
Drift report after editing a chunk. Confirms hash and flags downstream impact.
```
cil_post_edit({ chunk_id: <uuid> })
```

---

### Search — `search.ts`

#### `cil_search_chunks`
Semantic/hybrid/text search over indexed chunks. Primary RAG entry point in step 8.
```
cil_search_chunks({
  q:          <description of what you're looking for>,
  project_id: <uuid>,
  mode:       "hybrid"|"semantic"|"text",
  limit:      10
})
```

---

### Graph — `graph.ts`

#### `cil_blast_radius`
All transitive callers of a chunk (BFS). Use before refactoring to understand impact.
```
cil_blast_radius({ chunk_id: <uuid>, max_depth: 4 })
```

#### `cil_get_callers`
Direct callers only (depth 1). Faster than `cil_blast_radius` for quick checks.
```
cil_get_callers({ chunk_id: <uuid> })
```

#### `cil_get_file_chunks`
All chunks in a file sorted by line number. Use at the start of step 5 and 8 to get chunk UUIDs.
```
cil_get_file_chunks({ project_id: <uuid>, file_path: <relative path> })
```

---

### Validation — `validate.ts`

#### `cil_validate_file`
Hash drift check per file — compares stored chunk hashes to current on-disk content. Returns `current`, `drift_detected`, or `not_found` per chunk.
```
cil_validate_file({ project_id: <uuid>, file_path: <relative path> })
```

#### `cil_reindex_chunk`
Re-read a single chunk from disk and update its stored hash and `code_content`. Use after editing a chunk outside of the pipeline.
```
cil_reindex_chunk({ project_id: <uuid>, chunk_id: <uuid> })
```

#### `cil_validate_docs`
Check documentation completeness — flags chunks missing required fields. Run as the final quality gate after step 8.
```
cil_validate_docs({ project_id: <uuid> })
```

---

### Incremental Sync & Vectors — `ingest.ts`

#### `cil_detect_changes`
Detect which selected files have drifted since last ingestion by comparing chunk hashes. Returns `drifted`, `missing`, and `current` file lists. Run before an incremental pass to build an accurate work queue.
```
cil_detect_changes({ project_id: <uuid> })
→ returns { drifted: [...], missing: [...], current: [...] }
```
- `drifted` — file changed, re-run `cil_store_markers`
- `missing` — file deleted or renamed, run `cil_mark_dead`
- `current` — no changes needed

#### `cil_mark_dead`
Mark all chunks for a file as inactive. Use when a file has been deleted or renamed.
For renames: first run `cil_store_markers` on the new path, then `cil_mark_dead` on the old path.
```
cil_mark_dead({
  project_id: <uuid>,
  file_path:  <old relative path>,
  reason:     "file deleted"|"file renamed to X"
})
```

#### `cil_generate_embeddings`
Generate 3 vectors per chunk for a file (summary, signature, usage). Runs server-side — triggered via the UI Embed button. Do not call this MCP tool directly during the pipeline; use the UI step instead.
```
cil_generate_embeddings({ project_id: <uuid>, file_path: <relative path> })
```

#### `cil_generate_mappings`
Build call/import/test graph links for a file or whole project. Runs server-side — triggered via the UI Map button. Do not call this MCP tool directly during the pipeline; use the UI step instead.
```
cil_generate_mappings({ project_id: <uuid>, file_path: <optional>, types: ["calls","imports","tests","semantic"] })
```

#### `cil_get_pending_vectors`
List chunks with vectors awaiting human-authored content. Used by the CIL UI to surface chunks needing human input for `implementation_pattern` and `user_journey` vectors.
```
cil_get_pending_vectors({ project_id: <uuid>, vector_type: "user_journey" })
→ returns { chunks: [{ chunk_id, chunk_name, file_path, pending_vectors }] }
```

#### `cil_set_vector_content`
Accept human-authored content for a pending vector and mark it ready for embedding. After calling, also update the `DOC-VECTOR` tag in the source file and re-run `cil_store_markers` to keep the file as source of truth.
```
cil_set_vector_content({
  chunk_id:    <uuid>,
  vector_type: "implementation_pattern"|"user_journey",
  content:     <human-authored text>
})
```