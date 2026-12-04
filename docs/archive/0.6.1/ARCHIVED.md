---
describes:
  commit: e271544
  version: "0.6.1"
kind: index
---

# ARCHIVED — docs/archive/0.6.1/

Point-in-time material frozen at release 0.6.1 under the docs/skills
realignment plan — **accuracy or archival, no third state**. Nothing here is
living documentation; consult the book (`.framework/src/instructions/`) or
current `docs/` for what is true today.

| Tree | What it was | Why it's here |
|---|---|---|
| `spine-framework-documentation/` | Pre-book documentation tree (113 files) | Canonical content consolidated into the book; see `docs/audit/coverage-matrix-0.6.1.md` |
| `cil/` | Code Intelligence Layer docs + schema | CIL retired by migration 079 |
| `plans/` | CIL/sunset-era plans + the 2026-08 security audit plan | Subjects shipped or removed (decision 0019) |
| `framework-docs/` | `.framework/docs/` — shipped pre-book reports | Superseded by the book; removal shrinks the npm package |
| `PLAN.md` | 2026-08 launch prep plan | Planning era ended |
| `security-audit.md` | Root security audit (5 criticals, 2 highs) | Findings triaged — see its resolution table; open items tracked in decision `0020-open-security-surface` |
