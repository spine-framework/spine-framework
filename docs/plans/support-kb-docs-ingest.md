---
title: "Plan — shipped docs into the public support KB (ao_kb_shared)"
status: proposed
kind: plan
class: point-in-time
describes:
  npm_version: "0.7.0-rc.2"
  commit: "64211f2"
provenance:
  - { kind: human, ref: "Owner direction, 2026-11-20 session: ingest the same shipped docs the marketing pipeline consumes — excluding internal — into the support KB as public articles; doc set = instruction book + AO agent instructions/QA + skill templates; KB list = tag+filter grouping; prod target = civwbyzxmnxxtaokxzxq", label: asserted }
  - { kind: audit, ref: "2026-11-20 docs-manifest.json @ 0.7.0-rc.2: 266 shipped entries — 126 shipped-book (1 internal: internal/docs-contract.md), 103 custom/apps/answer-once, 19 shipped-template, 18 custom/apps/demo (excluded)", label: observed }
  - { kind: audit, ref: "2026-11-20 code: publishArticle shared path idempotent on data->>source_article_id (custom_answeronce-journey.ts:884-925, module-private :833); kbIngest shared embedding lifecycle (.framework/functions/_shared/kb.ts); ingest precedent scripts/kb-ingest-docs.ts (kb-spine-internal, upsert by source_file); members read platform items post-53b6df1", label: observed }
supersedes_when: "Phase 4 smoke complete and ingest re-run lands cleanly on a subsequent release — archive to docs/archive/<release>/"
---

# Plan — shipped docs into the public support KB

## 0. How to read this plan

- **Goal:** every doc the marketing pipeline can consume — the shipped
  instruction book, AO agent instructions/QA pages, and skill templates —
  exists on AO prod (`civwbyzxmnxxtaokxzxq`) as an embedded, retrievable,
  member-visible KB article, so the support AI answers framework questions
  from first-party docs and customers can browse them.
- **"Public" means `ao_kb_shared`.** The platform-scope shared artifact is
  the existing primitive for cross-tenant KB content: auto-homed on
  `spine-system` at publish, embedded via `kbIngest`, listed on the customer
  KB page, readable by tenant members since `53b6df1`.
- **Most of the machinery exists.** The work is one ingest runner, one
  export (publishArticle is module-private), a sanitization pass, a KB-page
  grouping affordance, and smoke. Not new subsystems.

## 1. Model — target state

```
mirror repo / npm tarball          AO prod (civwbyzxmnxxtaokxzxq)
docs-manifest.json (266)
  │ filter: shipped-book (−internal/)          ┌─ ao_kb_article (source, spine-system acct)
  │        + custom/apps/answer-once/**        │     data.source_file / source_commit /
  │        + .framework/templates/agent/**     │     content_hash / product=spine-framework
  │                                   ingest   │            │
  └──→ scripts/ao-docs-ingest.ts ─────────────→│     publishArticle(flavor=shared)
        (upsert by source_file)                │            ▼
        + content-hash skip                    └─ ao_kb_shared (platform artifact, stable id)
        + deactivate pruned docs                     embedded via kbIngest → match_embeddings
                                                             │
                                      customer KB page ──────┴─ triage retrieveKnowledge
                                      (grouped by product)
```

- Source articles live on `spine-system` — they are global docs, not tenant
  data. The KB page filters out `learning_scope='shared'` source candidates
  and renders the artifact, so list identity stays the `ao_kb_shared` row.
- Article IDs are stable across re-ingests (upsert by `source_file`;
  shared artifact idempotent on `source_article_id`), so KB links never rot.

## 2. What is already true

| Piece | State |
|---|---|
| `ao_kb_article` → publish shared → `ao_kb_shared` + embed | Working — 42 artifacts live on AO prod |
| `publishArticle` shared path | Idempotent reuse of artifact on `data->>source_article_id` (`custom_answeronce-journey.ts:884-925`) |
| `publishArticle` callable from a script | **No** — module-private (`:833`); needs an export (one line) |
| Member read of platform items | Fixed in `53b6df1` — `ao_kb_shared` reachable via admin-data list/get |
| Ingest runner precedent | `scripts/kb-ingest-docs.ts` — upsert by `source_file`, frontmatter→tags/category, `adminDb` ctx |
| `product`/`category`/`tags` fields | Present on KB records — grouping mechanism already in schema |
| Prod credentials | **Gap** — `.env` points at spine-dev; AO prod `SUPABASE_SERVICE_ROLE_KEY` is user-held |

## 3. Doc set

| Include | Count |
|---|---|
| `.framework/src/instructions/**` minus `internal/` | 125 |
| `custom/apps/answer-once/**` (agent instructions incl. QA pages) | 103 |
| `.framework/templates/agent/skills/**` | 19 |
| **Total** | **247** |
| Exclude | `internal/docs-contract.md`, `custom/apps/demo/**`, all non-shipped docs (`docs/agents`, `plans`, `audit`) — absent from the manifest by construction |

**Sanitization denylist** (fail-closed — any match skips the doc into a
review report, never auto-redacts): `spine-ia`, `CascadeProjects`,
`/Users/`, `art-mojo-admin`, dev project ref `jyanuujwuuxhklpusssy`,
`INTERNAL_INVOKE_SECRET`, `SUPABASE_SERVICE_ROLE_KEY`, `_spine_migrations`
ledger details. Public-by-design mentions (support site hosts, npm package
names, site IDs already in release notes) are expected and allowed.

## 4. Phases

### Phase 0 — Doc set + sanitization audit (dry run)  ✅ 2026-11-20
- `scripts/ao-docs-ingest.ts --dry-run`: resolve doc set from
  `docs-manifest.json` (or `--dir` fallback), apply denylist, print
  per-doc verdict + counts. No writes.
- Result: **247 resolved, 247 clean**. Denylist iterates on real signal —
  switched from secret *names* (env-var docs are legitimate public content)
  to credential *value* formats + internal identifiers. Two false positives
  allowed (`postgres:postgres@localhost` default); one real flag fixed at
  source (`install.md` named `spine-ia`).
- Output: the review list (flagged docs) — human confirms each is
  genuinely internal-leaking, or the denylist pattern is adjusted.

### Phase 1 — Ingest runner  ✅ 2026-11-20
- `scripts/ao-docs-ingest.ts` (top-level `scripts/`, AO-app concern —
  modeled on `kb-ingest-docs.ts`):
  - frontmatter → `title`/`description`/`tags`; `category` from path
    segment (guide/reference/tasks/operations/qa); `product:
    'spine-framework'`; `tags` += `docs`.
  - `data.source_file`, `data.source_commit` (docs-manifest `commit`),
    `data.content_hash` — upsert key + drift detection; skip when hash
    unchanged (verified: re-run skipped the 2 smoke docs).
  - create/update `ao_kb_article` via `adminDb` with a service-role ctx
    on `spine-system`; **direct `ao_kb_shared` upsert** keyed on
    `data.source_article_id`, then `kbIngest` — `publishArticle` was not
    reused: it hard-requires `source_ticket_id` and is one-shot per
    article, so docs take a minimal publish-equivalent path.
  - `--prune`: deactivate (`is_active=false`) items whose `source_file`
    left the doc set — deleted/renamed docs don't linger.
  - env: `SUPABASE_URL=https://civwbyzxmnxxtaokxzxq.supabase.co`,
    `SUPABASE_SERVICE_ROLE_KEY` (user-held), `OPENAI_API_KEY`.
- Full prod run: **247 doc artifacts (245 created + 2 smoke docs),
  0 failed, all embedded, 42 organic untouched.** `kbIngest` chunks
  content (~8 chunks/page), resolving the dilution risk below.
  `INTERNAL_INVOKE_SECRET` unset → item triggers didn't dispatch; writes
  + embeddings unaffected.

### Phase 2 — Update-path correctness  ✅ 2026-11-20
- Verified on `accounts.md` (shared `20d843bc`): doc edit → re-ingest →
  `[updated]`, same article + artifact IDs, `data.content` refreshed in
  place, all 8 embedding chunks replaced (newest chunk timestamped after
  the update). No code fix needed — the direct shared-artifact update
  path already refreshes content.
- Revert + re-ingest restored the shipped content; chunks stay clean
  (8 live, no revoked buildup). Idempotent skip path also confirmed:
  unchanged-hash docs are skipped on re-run.

### Phase 3 — KB page grouping
- `KBPage.tsx`: group/filter published articles by `data.product` (or a
  `docs` tag) so the 247 doc articles are a labeled section rather than
  flooding the organic-article list. Small UI change, deployed via the
  normal export path.

### Phase 4 — Smoke
- Member login: doc articles visible in the KB list, grouped; detail
  route loads; members cannot edit.
- Retrieval: submit a framework-how-to ticket ("how do I add a trigger")
  and confirm the triage agent retrieves doc articles (check
  `matched`/`directive_provenance` evidence on the ticket).
- Run against staging first where possible; prod run is data-additive
  and reversible via `--prune`/deactivate.

### Phase 5 — Cadence (deferred decision)
- Re-run manually post-release for now. Optional later: a release-skill
  step next to the `docs-manifest.json` stamp, or a marketing-style
  consumer pulling the manifest itself. Decide after the first manual
  re-ingest proves update semantics.

## 5. Risks / open questions

- **Artifact content on republish** (Phase 2) — the only likely code fix.
- **Embedding dilution** — ~~single-embedding-per-item~~ resolved 2026-11-20:
  `kbIngest` chunks each artifact (~8 chunks/page observed on prod).
- **Skill templates as KB articles** — included per owner direction; if
  retrieval shows them confusing support answers, the filter drops
  `living:shipped-template` (one line).
- **Rate/cost** — ~250 embeddings, trivial. Sequential ingest is fine;
  no concurrency machinery.
- **Sanitization false positives** — fail-closed + review list keeps a
  bad denylist from silently dropping half the corpus (it reports, not
  deletes).

## 6. Verification

- Phase 0/1: dry-run report counts vs manifest (expect 247 − flagged).
- Phase 2: same artifact id, new content hash, new embedding row version.
- Phase 3: member sees grouped list on prod.
- Phase 4: ticket carries doc-article retrieval evidence.
- Repo gates: `npm run gate`, `npm run build`, manifest restamp, docs-sync
  on touched files.
