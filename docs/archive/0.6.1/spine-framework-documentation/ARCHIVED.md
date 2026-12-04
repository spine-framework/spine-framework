---
describes:
  commit: b8f5a8c
  version: "0.6.1"
kind: index
---

# ARCHIVED — docs/spine-framework-documentation/ (pre-book tree, 0.6.1)

This tree was the framework's documentation before the shipped instruction
book (`.framework/src/instructions/`) existed. It was archived at release
0.6.1 under the docs/skills realignment plan — **accuracy or archival, no
third state**.

- Canonical documentation: `.framework/src/instructions/` (ships in the
  npm package; enforced by `npm run docs:lint`).
- The 44 primitive 5-whys chains migrated verbatim into book pages'
  `## Why it exists` sections (verified by `npm run docs:retention-check`).
- Per-file dispositions: `docs/audit/coverage-matrix-0.6.1.md`.
- Content here is historical — do not cite it from living docs, and expect
  stale claims (e.g., per-table RLS flags predate `046_security_missing_rls`).
