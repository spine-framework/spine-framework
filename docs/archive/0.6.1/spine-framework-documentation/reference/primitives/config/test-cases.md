---
title: Test Cases
primitive: test-cases
kind: config
surfaced_in_admin_ui: false
rls_enabled: false
status: stable
layer: reference
audience: [developer]
tags: [test-cases, ai-agents]
related_primitives: [items]
related_functions: [eval-harness, admin-data]
description: "Evaluation test-case definitions used to measure AI/retrieval quality."
related_guides: [test-your-code]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

## Purpose

Evaluation test-case definitions used to measure AI/retrieval quality.

## Problem it solves

You need stored ground-truth questions with expected answers, tiers, and source IDs so that evaluation harnesses can score embedding, search, and agent pipelines.

**Why it exists (5-whys):**

1. Evaluating search, embeddings, and agents needs stored ground truth — questions, expected answers, tiers — seeded and versioned like other config, not hardcoded in test files.
2. Typed (`type_id`) + `UNIQUE(app_id, slug)` make test suites domain vocabulary — each app's evals travel with its seeds.
3. `test_runs` and `test_results` are separate because a run is an event (suite, counts, duration) while results are per-case detail — the summary exists without a thousand rows; the detail exists only when needed.
4. Results live in-database rather than CI artifacts because "is this agent improving" is a trend query — CI logs expire; rows don't.
5. **Root:** quality is data too — test definitions and outcomes live in the governed schema so evaluation is seedable, auditable, and trendable per app/account. *(confirmed 2026-11-13)*

See the long-form article: [Why test-cases exists](../../../../articles/test-cases.md).

## What it stores / does

- `slug`, `name`, `description`, `config`, and `metadata`.
- The eval harness stores actual case data inside `items` of type `eval_test_case`.

## How it works

- **Backend:** `public.test_cases` is registered as a `RAW_ENTITY` in `.framework/functions/admin-data.ts`, so it can be read/written generically. However, `.framework/functions/eval-harness.ts` and custom workbench functions currently store test cases as `items` of type `eval_test_case`.
- **Frontend:** No admin page. Test cases are managed through the `eval-harness` API or seeded as items.

## When to use it in a custom app

Use test cases when building eval/QA harnesses for RAG or agentic features.

## How to use it

```bash
curl -X POST /.netlify/functions/eval-harness \
  -H "Content-Type: application/json" \
  -d '{"action":"create_test_case","question":"How do I reset my password?","expected_tier":"medium"}'
```

This creates an `item` of type `eval_test_case`, not a row in `public.test_cases`.

## Gotchas / rules

- The `public.test_cases` table is defined and supported by `admin-data.ts`, but the active eval harness stores cases as `items`.
- Workbench creates test plans as `items` and stores test-case metadata inside `data.test_case_ids`.
- This table currently has RLS disabled. Enforce access in code or enable RLS with policies.

## Related docs

- [Runtime primitives](../runtime/index.md)
