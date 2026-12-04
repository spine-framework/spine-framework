---
title: Test Runs
primitive: test-runs
kind: runtime
surfaced_in_admin_ui: true
rls_enabled: false
status: stable
layer: reference
audience: [operator]
tags: [tests, executions, permissions]
related_primitives: [test-results]
related_functions: [tests]
description: "Summary record of one execution of a test suite with pass/fail counts."
related_guides: [test-your-code]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Test Runs

## Purpose

A summary record of one execution of a test suite (e.g. one Vitest run).

## Problem it solves

You need historical visibility into whether the test suite passed, when it ran, how long it took, and who/what triggered it — without digging through CI logs.

Companion of `test_cases` — its full reasoning is level 3 of the chain in [test-cases](../config/test-cases.md) `## Problem it solves` and the [test-cases article](../../../../articles/test-cases.md).

## What it stores / does

- Stores `suite`, `status`, `started_at`, `finished_at`, `duration_ms`, `total`, `passed`, `failed`, `skipped`, and `triggered_by`.

## How it works

**Backend:** `.framework/tests/reporter.ts` is a custom Vitest reporter that calls `writeRunResults()` to insert a `test_runs` row (and associated `test_results` rows) after a suite finishes. `.framework/functions/tests.ts` exposes `list` (recent runs, filterable by `suite`), `get` (a single run joined with its `test_results`), and `stats` (aggregate pass/fail counts over the last 30 days).

**Frontend:** Admin Testing → Test Runs lists runs and links into a detail view.

## When to use it in a custom app

You typically do not write to this table yourself — the test reporter and harness handle it. Query it if you want to build a custom CI dashboard or gate deploys on recent test health.

## How to use it

```tsx
const res = await apiFetch('/api/tests?action=list&suite=integration')
const runs = (await res.json()).data
```

```tsx
const statsRes = await apiFetch('/api/tests?action=stats')
const stats = (await statsRes.json()).data
```

## Gotchas / rules

- `test_runs` is a "raw" entity in `admin-data.ts` — it is not stamped with `type_id`/`design_schema` like user records.
- **RLS is currently disabled** on `test_runs`. Do not store tenant-sensitive data in test metadata; treat it as internal-only and see the security advisory in [Primitives reference index](../index.md).
- Deleting a `test_runs` row cascades and deletes its associated `test_results` rows.

## Related docs

- [Runtime primitives index](index.md)
- [Test Results](test-results.md)
