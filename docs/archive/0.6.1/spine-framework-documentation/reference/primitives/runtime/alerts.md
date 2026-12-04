---
title: Alerts
primitive: alerts
kind: runtime
surfaced_in_admin_ui: false
rls_enabled: true
status: stable
layer: reference
audience: [developer, ai]
tags: [alerts, observability, vestigial]
related_primitives: [logs, observability]
related_functions: [logs]
description: "Declared-but-unused alert table — alert-shaped output is synthesized from logs rows; a dead system-cron path once queried a threshold_alerts table that no migration ever defined (path since removed)."
related_guides: []
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Alerts

## Purpose

**Dropped.** `public.alerts` (created in `001_core_schema.sql` ~line 305) had the generic config-table shape and **zero readers or writers** in the codebase — the second vestigial table alongside `invites`. It was dropped by `080_vestigial_table_drops.sql` (decision `spine-framework:0016`).

## Problem it solves

None today — this page exists so the table's status is documented rather than rediscovered.

**What exists instead:**

- `logs.ts` maps `logs` rows into alert-shaped responses (`metric`, `threshold_value`, `actual_value`) for the admin UI — alert display is synthesized, not stored.
- `system-cron.ts` *previously* read `threshold_alerts` — a table **no migration defines** (archive-lineage residue; the `adminDb` call silently failed every tick). That dead path has been removed; threshold alerting is unimplemented end-to-end.

**Why it would exist (the intent):** threshold alerting needs declared rules (metric + threshold + pipeline to fire) — presumably what `alerts`/`threshold_alerts` were meant to be.

## Gotchas / rules

- The `alerts` table no longer exists — do not resurrect it for alerting features.
- If implementing real alerting: define the table properly (types/severity/pipeline binding) and build the evaluation path fresh — don't reuse `alerts` blindly; its generic-registry shape may not fit.

## Related docs

- [Logs](logs.md)
- [Observability](observability.md)
