---
title: Account Paths
primitive: account-paths
kind: internal
surfaced_in_admin_ui: false
rls_enabled: false
status: stable
layer: reference
audience: [operator]
tags: [internal]
related_primitives: [accounts]
related_functions: [account-nodes]
description: "Closure table for fast account hierarchy ancestor/descendant traversal."
related_guides: []
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

## Purpose

Closure table for account hierarchy. Stores every ancestor/descendant path so tree traversal is fast.

## Problem it solves

Recursive queries on `accounts.parent_id` are slow and error-prone. A closure table makes queries such as "all descendants of X" and "all ancestors of Y" simple, constant-time lookups.

Its full reasoning lives with its parent — see [accounts](../runtime/accounts.md) `## Problem it solves` (why 3) and the [accounts article](../../../../articles/accounts.md#companion-account_paths).

## What it stores / does

- Stores ancestor/descendant relationship rows derived from `accounts.parent_id`, including self-references at depth zero.

## How it works

- **Backend:** The table is maintained by the `update_account_paths()` trigger function on `public.accounts`, defined in `.framework/migrations/002_rls_and_functions.sql`. Code reads it indirectly through the RPCs `get_account_ancestors` and `get_account_descendants`. `.framework/functions/account-nodes.ts` uses these RPCs to build hierarchy responses.
- **Frontend:** None. The data is exposed through the `account-nodes` API.

## When to use it in a custom app

Use the `account-nodes` API when you need account hierarchy data:

```tsx
const res = await apiFetch('/api/account-nodes?node_id=<id>')
const { node, ancestors, children, descendants } = (await res.json()).data
```

## How to use it

Do not write to `account_paths` directly. Query it through the `account-nodes` endpoint or the `get_account_ancestors` / `get_account_descendants` RPCs.

## Gotchas / rules

- Never write to `account_paths` directly; the trigger on `accounts` maintains it.
- RLS is disabled; access is enforced through the `account-nodes` function and `accounts` RLS.
- Deleting or reparenting an account triggers bulk updates of all its descendant paths.

## Related docs

- [Internal primitives index](index.md)
- [Primitives reference index](../index.md)
