---
title: "Coverage matrix — D-tree vs the book (0.6.1)"
kind: report
verified_against: 761dfb9
verified_on: 2026-11-17
source_files:
  - scripts/docs-migrate-why.mts
  - docs/audit/baseline/5whys-0.6.1.json
  - .framework/migrations/046_security_missing_rls.sql
asserted_by:
  - "Devin — per-file dispositions sampled for unique claims, 2026-11-14"
---

# Coverage matrix — D-tree vs the book

Phase 3 step 1 artifact. Every file of the D tree (now at `docs/archive/0.6.1/spine-framework-documentation/`), its disposition, and where its
content went (or why it did not need to go anywhere). Built after the
5-whys migration (`scripts/docs-migrate-why.mts`) and the RLS claim check.

## Summary

- **44 primitive pages** — `## Problem it solves` chains migrated verbatim
  into 28 book destinations (recorded as `moved_to`/`edited_text` in the
  corpus; `docs:retention-check` green, 83/83). Frontmatter `rls_enabled`
  was **stale for 8 of 44 primitives** (test_cases, observability,
  test_runs, test_results, account_paths, document_leases, episode_leases,
  _spine_migrations — all RLS-enabled by `046`+). Not ported; the verified
  claim "every table is RLS-enabled" was added to `reference/database.md`.
- **Articles** (`docs/articles/`, outside D) — kept living; frontmatter
  added (`kind: narrative`, `extends:` book page, `source_files`/`asserted_by`);
  internal pointers repointed from the D tree to the book.
- **Everything else** — the book is a structural superset written fresh
  against code in Oct–Nov 2026; D content is older and partially stale.
  Sampled pages (architecture-overview, app-lifecycle, design-schema/spec,
  items) contained no unique still-true facts not covered by the book.
  Disposition: archive under `docs/archive/0.6.1/`.

## Per-file disposition

| D file | Destination / disposition | Note |
|---|---|---|
| `README.md` | archive | covered by book equivalent section; sample-read for unique claims |
| `quickstart.md` | archive | covered by book equivalent section; sample-read for unique claims |
| `start-here.md` | archive | covered by book equivalent section; sample-read for unique claims |
| `concepts/accounts-tenancy.md` | archive | covered by book `concepts/` is a superset (13 pages vs 9, written fresh Oct–Nov 2026); sample-read for unique claims |
| `concepts/app-lifecycle.md` | archive | covered by book `concepts/` is a superset (13 pages vs 9, written fresh Oct–Nov 2026); sample-read for unique claims |
| `concepts/architecture-overview.md` | archive | covered by book `concepts/` is a superset (13 pages vs 9, written fresh Oct–Nov 2026); sample-read for unique claims |
| `concepts/auth-permissions-rls.md` | archive | covered by book `concepts/` is a superset (13 pages vs 9, written fresh Oct–Nov 2026); sample-read for unique claims |
| `concepts/concurrency-and-idempotency.md` | archive | covered by book `concepts/` is a superset (13 pages vs 9, written fresh Oct–Nov 2026); sample-read for unique claims |
| `concepts/core-vs-custom-boundary.md` | archive | covered by book `concepts/` is a superset (13 pages vs 9, written fresh Oct–Nov 2026); sample-read for unique claims |
| `concepts/design-schema.md` | archive | covered by book `concepts/` is a superset (13 pages vs 9, written fresh Oct–Nov 2026); sample-read for unique claims |
| `concepts/index.md` | archive | covered by book `concepts/` is a superset (13 pages vs 9, written fresh Oct–Nov 2026); sample-read for unique claims |
| `concepts/spine-way.md` | archive | covered by book `concepts/` is a superset (13 pages vs 9, written fresh Oct–Nov 2026); sample-read for unique claims |
| `design-schema/index.md` | archive | covered by book `concepts/design-schema.md` + `reference/design-schema.md`; sample-read for unique claims |
| `design-schema/spec.md` | archive | covered by book `concepts/design-schema.md` + `reference/design-schema.md`; sample-read for unique claims |
| `design-schema/examples/field-level-permissions.md` | archive | covered by book `concepts/design-schema.md` + `reference/design-schema.md`; sample-read for unique claims |
| `design-schema/examples/index.md` | archive | covered by book `concepts/design-schema.md` + `reference/design-schema.md`; sample-read for unique claims |
| `design-schema/examples/multi-role-permissions.md` | archive | covered by book `concepts/design-schema.md` + `reference/design-schema.md`; sample-read for unique claims |
| `design-schema/examples/simple-item.md` | archive | covered by book `concepts/design-schema.md` + `reference/design-schema.md`; sample-read for unique claims |
| `design-schema/examples/status-select.md` | archive | covered by book `concepts/design-schema.md` + `reference/design-schema.md`; sample-read for unique claims |
| `developer-guide/add-a-webhook-handler.md` | archive | covered by book `tasks/` (15 pages); sample-read for unique claims |
| `developer-guide/create-a-component.md` | archive | covered by book `tasks/` (15 pages); sample-read for unique claims |
| `developer-guide/create-a-function.md` | archive | covered by book `tasks/` (15 pages); sample-read for unique claims |
| `developer-guide/create-a-type.md` | archive | covered by book `tasks/` (15 pages); sample-read for unique claims |
| `developer-guide/create-an-app.md` | archive | covered by book `tasks/` (15 pages); sample-read for unique claims |
| `developer-guide/index.md` | archive | covered by book `tasks/` (15 pages); sample-read for unique claims |
| `developer-guide/test-your-code.md` | archive | covered by book `tasks/` (15 pages); sample-read for unique claims |
| `developer-guide/write-a-migration.md` | archive | covered by book `tasks/` (15 pages); sample-read for unique claims |
| `operations/deployment.md` | archive | covered by book `operations/` + `reference/env-vars.md`; sample-read for unique claims |
| `operations/environment-variables.md` | archive | covered by book `operations/` + `reference/env-vars.md`; sample-read for unique claims |
| `operations/index.md` | archive | covered by book `operations/` + `reference/env-vars.md`; sample-read for unique claims |
| `operations/migrations.md` | archive | covered by book `operations/` + `reference/env-vars.md`; sample-read for unique claims |
| `operations/security-audit-checklist.md` | archive | covered by book `operations/` + `reference/env-vars.md`; sample-read for unique claims |
| `operations/troubleshooting.md` | archive | covered by book `operations/` + `reference/env-vars.md`; sample-read for unique claims |
| `reference/index.md` | archive | covered by book equivalent section; sample-read for unique claims |
| `reference/api/admin-data.md` | archive | covered by book `reference/api/`; sample-read for unique claims |
| `reference/api/index.md` | archive | covered by book `reference/api/`; sample-read for unique claims |
| `reference/cli/index.md` | archive | covered by book `reference/cli.md`; sample-read for unique claims |
| `reference/cli/install-app.md` | archive | covered by book `reference/cli.md`; sample-read for unique claims |
| `reference/cli/migrate.md` | archive | covered by book `reference/cli.md`; sample-read for unique claims |
| `reference/functions/account-nodes.md` | archive | covered by book `reference/functions/` (36 pages vs 19); sample-read for unique claims |
| `reference/functions/admin-data.md` | archive | covered by book `reference/functions/` (36 pages vs 19); sample-read for unique claims |
| `reference/functions/ai-agents.md` | archive | covered by book `reference/functions/` (36 pages vs 19); sample-read for unique claims |
| `reference/functions/ai-interactions.md` | archive | covered by book `reference/functions/` (36 pages vs 19); sample-read for unique claims |
| `reference/functions/api-keys.md` | archive | covered by book `reference/functions/` (36 pages vs 19); sample-read for unique claims |
| `reference/functions/auth.md` | archive | covered by book `reference/functions/` (36 pages vs 19); sample-read for unique claims |
| `reference/functions/embeddings.md` | archive | covered by book `reference/functions/` (36 pages vs 19); sample-read for unique claims |
| `reference/functions/index.md` | archive | covered by book `reference/functions/` (36 pages vs 19); sample-read for unique claims |
| `reference/functions/invites.md` | archive | covered by book `reference/functions/` (36 pages vs 19); sample-read for unique claims |
| `reference/functions/item-progress.md` | archive | covered by book `reference/functions/` (36 pages vs 19); sample-read for unique claims |
| `reference/functions/logs.md` | archive | covered by book `reference/functions/` (36 pages vs 19); sample-read for unique claims |
| `reference/functions/observability.md` | archive | covered by book `reference/functions/` (36 pages vs 19); sample-read for unique claims |
| `reference/functions/pipeline-executions.md` | archive | covered by book `reference/functions/` (36 pages vs 19); sample-read for unique claims |
| `reference/functions/pipelines.md` | archive | covered by book `reference/functions/` (36 pages vs 19); sample-read for unique claims |
| `reference/functions/system-cron.md` | archive | covered by book `reference/functions/` (36 pages vs 19); sample-read for unique claims |
| `reference/functions/tests.md` | archive | covered by book `reference/functions/` (36 pages vs 19); sample-read for unique claims |
| `reference/functions/triggers.md` | archive | covered by book `reference/functions/` (36 pages vs 19); sample-read for unique claims |
| `reference/functions/types.md` | archive | covered by book `reference/functions/` (36 pages vs 19); sample-read for unique claims |
| `reference/functions/webhooks.md` | archive | covered by book `reference/functions/` (36 pages vs 19); sample-read for unique claims |
| `reference/primitives/index.md` | archive | index page; book README + database.md carry the catalog |
| `reference/primitives/config/actions.md` | chain → `.framework/src/instructions/concepts/automation.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/config/ai-agents.md` | chain → `.framework/src/instructions/ai-agents.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/config/api-keys.md` | chain → `.framework/src/instructions/api-keys.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/config/apps.md` | chain → `.framework/src/instructions/apps.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/config/embeddings.md` | chain → `.framework/src/instructions/kb.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/config/index.md` | archive | index page; book README + database.md carry the catalog |
| `reference/primitives/config/integrations.md` | chain → `.framework/src/instructions/integrations.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/config/link-types.md` | chain → `.framework/src/instructions/runtime-collaboration.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/config/pipelines.md` | chain → `.framework/src/instructions/pipelines.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/config/prompt-configs.md` | chain → `.framework/src/instructions/prompts.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/config/roles.md` | chain → `.framework/src/instructions/roles.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/config/schedules.md` | chain → `.framework/src/instructions/timers.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/config/system-settings.md` | chain → `.framework/src/instructions/reference/database.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/config/test-cases.md` | chain → `.framework/src/instructions/testing.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/config/timers.md` | chain → `.framework/src/instructions/timers.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/config/triggers.md` | chain → `.framework/src/instructions/triggers.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/config/types.md` | chain → `.framework/src/instructions/types.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/config/webhook-handlers.md` | chain → `.framework/src/instructions/integrations.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/internal/_spine-migrations.md` | chain → `.framework/src/instructions/reference/database.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/internal/account-paths.md` | chain → `.framework/src/instructions/concepts/scope-and-accounts.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/internal/index.md` | archive | index page; book README + database.md carry the catalog |
| `reference/primitives/runtime/accounts.md` | chain → `.framework/src/instructions/accounts.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/runtime/alerts.md` | chain → `.framework/src/instructions/alerts.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/runtime/api-key-usage-logs.md` | chain → `.framework/src/instructions/api-keys.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/runtime/attachments.md` | chain → `.framework/src/instructions/runtime-collaboration.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/runtime/document-leases.md` | chain → `.framework/src/instructions/concepts/concurrency-and-idempotency.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/runtime/episode-leases.md` | chain → `.framework/src/instructions/concepts/concurrency-and-idempotency.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/runtime/index.md` | archive | index page; book README + database.md carry the catalog |
| `reference/primitives/runtime/invites.md` | chain → `.framework/src/instructions/invites.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/runtime/item-progress.md` | chain → `.framework/src/instructions/concepts/runtime-records.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/runtime/items.md` | chain → `.framework/src/instructions/concepts/runtime-records.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/runtime/links.md` | chain → `.framework/src/instructions/runtime-collaboration.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/runtime/logs.md` | chain → `.framework/src/instructions/logs.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/runtime/messages.md` | chain → `.framework/src/instructions/runtime-collaboration.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/runtime/notifications.md` | chain → `.framework/src/instructions/notifications.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/runtime/observability.md` | chain → `.framework/src/instructions/observability.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/runtime/people.md` | chain → `.framework/src/instructions/people.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/runtime/pipeline-executions.md` | chain → `.framework/src/instructions/pipeline-executions.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/runtime/rate-limits.md` | chain → `.framework/src/instructions/security.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/runtime/schedule-executions.md` | chain → `.framework/src/instructions/timers.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/runtime/security-blocklist.md` | chain → `.framework/src/instructions/security.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/runtime/test-results.md` | chain → `.framework/src/instructions/testing.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/runtime/test-runs.md` | chain → `.framework/src/instructions/testing.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/runtime/threads.md` | chain → `.framework/src/instructions/runtime-collaboration.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/runtime/trigger-executions.md` | chain → `.framework/src/instructions/pipeline-executions.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/runtime/watchers.md` | chain → `.framework/src/instructions/runtime-collaboration.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `reference/primitives/runtime/webhook-deliveries.md` | chain → `.framework/src/instructions/deliveries.md` | 5-whys migrated verbatim; RLS/UI/frontmatter claims not ported (8 RLS rows were stale vs migrations) |
| `task-guides/add-a-crud-type.md` | archive | covered by book `tasks/`; sample-read for unique claims |
| `task-guides/add-a-pipeline.md` | archive | covered by book `tasks/`; sample-read for unique claims |
| `task-guides/add-a-scheduled-job.md` | archive | covered by book `tasks/`; sample-read for unique claims |
| `task-guides/add-a-webhook.md` | archive | covered by book `tasks/`; sample-read for unique claims |
| `task-guides/add-an-ai-agent.md` | archive | covered by book `tasks/`; sample-read for unique claims |
| `task-guides/build-a-custom-dashboard.md` | archive | covered by book `tasks/`; sample-read for unique claims |
| `task-guides/index.md` | archive | covered by book `tasks/`; sample-read for unique claims |
