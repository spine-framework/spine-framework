---
title: "Epistemic layering — condensed reasoning"
kind: concept
verified_against: 77e98dc
verified_on: 2026-11-15
asserted_by:
  - "Owner direction — epistemic layering doctrine (docs/articles/epistemic-layering.md, decisions 0017/0018)"
---

# Epistemic layering — condensed reasoning

> Depth doc — what the agentic IDE is missing and how this repo's knowledge system answers it.
> Index: `AGENTS.md` → "Path triggers". Human article: `docs/articles/epistemic-layering.md`.

## The problem, in one line

Agents act on beliefs without knowing their warrant. The missing piece isn't memory — it's the distinction between **observed**, **asserted**, and **inferred**, plus a mechanism keeping knowledge true as code changes.

## The chain (5-whys)

1. Agents confidently break invariants / repeat abandoned approaches.
2. ← They lack the reasoning around code (rejected alternatives, constraints, lessons).
3. ← It lives in heads, chats, and summaries — not where the agent looks while editing.
4. ← Tooling assumes a human supplies continuity; "memory" features are loose notes with no source/freshness/code-linkage.
5. ← **Root:** no warrant discipline. Nothing marks how each belief was earned or keeps it fresh.

## Vocabulary

| Level | Meaning | In this repo |
|---|---|---|
| `observed` | Verified directly — code, schema, fixture run | code itself; `evidence: fixture` labels on fixture results; `observed` labels in provenance records |
| `asserted` | Stated by a source, not re-verified | docs, comments, release-provenance `asserted` claims, handoff summaries |
| `inferred` | Reconstructed from evidence | reasoning chains marked *(inferred)*; anything not independently confirmed |

Rules of thumb:
- **Generated artifacts are never sources of truth.** If it can be regenerated, recompute it — don't curate it.
- **Stale asserted knowledge is worse than none** — it arrives sounding authoritative. (History: this repo's session summaries have propagated false claims; verify high-stakes assertions against source before acting.)
- **"What we think we applied" ≠ "what the file says"** — live state drifts from declared state; diff before trusting (the `embeddings.updated_at` lesson, see `debugging-notes.md`).

## The layers (where things live)

- **What is true** → code + `npm run gate` + `db:fixtures` (deterministic re-derivation).
- **Why it's that way** → decision records (`status` lifecycle, `applies_to` triggers, `enforced_by`), `docs/agents/*`, primitive reasoning (`reference/primitives/**/## Problem it solves` 5-whys), `docs/articles/*`.
- **What we can prove** → fixture results (`evidence:` labels), release provenance (`observed` vs `asserted`), test suites.

## Enforcement (why it doesn't rot like an index)

- Proposed decision records fail `verify:decisions --strict` unless release-approved (`exceptions.yaml`).
- Reference docs + agent docs are hand-maintained artifacts kept truthful on change (working rule 2).
- Manifest + verify track file integrity; fixtures prove behavior against real tarballs, not source-tree assumptions.

## History (context, not narrative)

An earlier code-intelligence layer stored markers/annotations/embeddings in the database — retrieved-context-as-memory. It rotted because generated and reviewed content were undifferentiated and nothing enforced freshness. It was retired non-destructively (migration 079): types deactivated, retrieval paths removed, data retained. The replacement is this layering — not a better index, but warrant-aware sources of different kinds.
