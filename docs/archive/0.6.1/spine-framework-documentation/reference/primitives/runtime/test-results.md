---
title: Test Results
primitive: test-results
kind: runtime
surfaced_in_admin_ui: partial
rls_enabled: false
status: stable
layer: reference
audience: [operator]
tags: [tests, executions, permissions]
related_primitives: [test-runs]
related_functions: [tests]
description: "Individual test-case outcomes stored against a test run record."
related_guides: [test-your-code]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Test Results

## Purpose

Individual test-case outcomes stored against a [Test Runs](test-runs.md) record.

## Problem it solves

A test run summary is not enough to debug a failure; you need per-test status, duration, and the failure message for each individual test case.

Companion of `test_cases` — its full reasoning is level 3 of the chain in [test-cases](../config/test-cases.md) `## Problem it solves` and the [test-cases article](../../../../articles/test-cases.md).

## What it stores / does

- Stores `run_id`, `suite`, `file`, `describe`, `name`, `status`, `duration_ms`, and `error`.

## How it works

**Backend:** `.framework/tests/reporter.ts` writes `test_results` rows when Vitest (or any other configured runner) calls `writeRunResults()` at the end of a suite. `.framework/functions/tests.ts`'s `get` action returns `test_results` joined to their parent `test_runs` row, ordered by `status`.

**Frontend:** Shown inline inside the Testing → Test Runs detail view — there is no standalone Test Results page.

## When to use it in a custom app

You typically do not write to this table yourself; the reporter and test harness handle it automatically whenever the suite runs.

## How to use it

```tsx
const res = await apiFetch('/api/tests?id=<run-id>')
const run = (await res.json()).data // run.results is the array of test_results rows
```

## Gotchas / rules

- `test_results` is deleted when its parent `test_runs` row is deleted (cascade) — do not rely on results outliving their run.
- **RLS is currently disabled** on `test_results`. Treat it as internal-only data; see the security advisory in [Primitives reference index](../index.md).

## Related docs

- [Runtime primitives index](index.md)
- [Test Runs](test-runs.md)
