---
title: "Spine Framework — Q&A corpus (framework-facing)"
kind: narrative
audience: developers, agents
verified_against: f5be9cb
verified_on: 2026-11-03
asserted_by:
  - "AO support-corpus extraction — human-authored Q&A set, parked for a future framework-facing support surface"
---

# Spine Framework — Q&A corpus (framework-facing surface)

Framework-level questions and answers extracted from the AO support corpus.

**Not for support.answer-once.com.** That site is scoped to the Answer Once
product surface; publishing these there — especially as `shared` — would inject
framework internals into every customer account's knowledge base on that
instance. This file is reserved for a framework-facing support surface (dev
docs, or a future framework support instance). Same drive-through-the-loop
format as `support-qa-corpus.md` if such a surface ever runs AO.

---

## Part 3 — Spine Framework: high-level questions

#### Q: What is Spine Framework?

**A:** Spine is a modular, multi-tenant application platform: React +
TypeScript + Tailwind on the frontend, Supabase (PostgreSQL, Auth, Realtime) on
the backend, and Netlify functions at the edge. Its distinctive idea is that
all domain meaning — types, fields, permissions, views — lives in **data**, not
in framework code, so many different apps (a support desk, a demo
showcase) can share one upgradeable core.

`[faq]` · shared

---

#### Q: What's the difference between `.framework/` and `custom/`?

**A:** `.framework/` is the read-only core: app shell, router, auth, shared UI,
API handlers, migrations, CLI. `custom/` is your workspace: apps, functions,
migrations. Dependencies flow one way — custom imports core via `@core/*`
aliases, and core never knows custom exists. That boundary is what makes
framework upgrades safe: `spine-framework upgrade` can replace the whole core
without touching your code.

`[faq]` · shared

---

#### Q: What is a Spine "app"?

**A:** An app is a bundle declared by a `manifest.json` — slug, route prefix,
nav items, required roles, seed files — installed as a row in `public.apps`.
Two renderer modes: `custom` (the app ships its own React pages, like Answer
Once) or `generic` (Spine renders list/detail pages directly from the type
schemas, no UI code needed).

`[faq]` · shared

---

#### Q: What are types and `design_schema`?

**A:** A type is a named record definition — "support ticket", "KB article" —
stored in `public.types` with a `design_schema` describing its fields, views,
permissions, and functionality. Runtime records are rows in generic tables
(`items`, `threads`, `messages`, …) stamped with a type. Because behavior is
data, adding a domain object is a seed change, not a code change.

`[faq]` · shared

---

#### Q: What's the difference between `design_schema` and `validation_schema`?

**A:** `design_schema` is the authored definition — fields, views, record
permissions. `validation_schema` is **generated** from it and drives server-side
payload validation in `admin-data`. Never hand-edit `validation_schema`;
change `design_schema` and regenerate. Stale or missing validation schema
breaks record writes.

`[faq]` · shared

---

#### Q: Where do record fields actually live in the database?

**A:** It depends on the field's `system` flag. `system: true` fields (like
`title`, `status`) are real top-level columns on the record. Everything else
lives inside the record's `data` JSON (`record.data.my_field`). Send payloads
accordingly — that's why a type's field list doesn't match the table columns
one-to-one.

`[faq]` · shared

---

#### Q: What is `/api/admin-data` and why does everything go through it?

**A:** `admin-data` is the single CRUD endpoint for runtime records — items,
threads, messages, links, attachments, watchers. It enforces type resolution,
`validation_schema`, record/field permissions, audit, and triggers in one
place. Custom apps must call it rather than writing their own CRUD functions —
a wrapper would bypass all of that shared logic.

`[faq]` · shared

---

#### Q: How does multi-tenancy work?

**A:** Every runtime record belongs to exactly one account, and every request
runs in an account context derived from the caller's membership. `accounts` are
the tenants (nestable for hierarchies), `people` are identities, and
role-bearing memberships join them — one person can hold different roles in
different accounts and switch their active account explicitly. Isolation is
enforced by Postgres RLS, not application code.

`[faq]` · shared

---

#### Q: How do roles and permissions work?

**A:** Roles (`member`, `support`, `system_admin`, …) are seeded per app and
granted per account membership. Each type's `record_permissions` is the **base
grant** — the most restrictive set of record-level actions per role
(`create`/`read`/`update`/`delete`). `fields.*.permissions` entries only
**override** that base for a specific field — typically to loosen access, or to
lock a `system` field down to `system_admin` writes.

`[faq]` · shared

---

#### Q: What does RLS do in Spine?

**A:** Row Level Security is the last line of defense: Postgres itself decides
which rows a request can see, using the caller's person and accessible
accounts. App-level permissions sit on top, but even a buggy query can't leak
another tenant's rows. `adminDb` bypasses RLS and is reserved for deliberate
cases (like re-homing an internal article); user-scoped work uses `ctx.db`.

`[faq]` · shared

---

#### Q: How do migrations work?

**A:** Ordered, idempotent SQL files named `NNN_description.sql` — framework
migrations run before custom ones, and applied files are recorded in
`_spine_migrations` so re-runs skip safely. Every migration uses
`IF NOT EXISTS` / `ON CONFLICT DO NOTHING` / conditional `DO` blocks. If
`migrate` reports "0 applied, N skipped" on what should be a fresh database,
your `.env` is pointing at a DB that already ran them.

`[faq]` · shared

---

#### Q: What are pipelines, triggers, and timers?

**A:** The automation primitives. **Pipelines** are staged workflows (e.g.,
"reply posted → create notification → send email"). **Triggers** fire pipelines
on record events (created, status transitions). **Timers/scheduled functions**
run jobs on a cron (like AO's daily auto-resolve). All three are seeded as
data per app — no framework code change needed to add automation.

`[faq]` · shared

---

#### Q: How do AI agents and embeddings fit in?

**A:** `ai_agents` + `prompt_configs` are seeded config: an agent is a named
worker bound to a prompt and a job (triage, case analysis). Embeddings power
semantic retrieval — AO's auto-embed triggers generate them at publish and
revoke them on unpublish, with content hashes tracking staleness. The LLM key
(`OPENAI_API_KEY`) stays server-side, referenced by env var, never stored in
the DB.

`[faq]` · shared

---

#### Q: What's the difference between `create-app`, `install-app`, and `seed-app`?

**A:** `create-app` scaffolds a new app directory (`manifest.json`, `index.tsx`,
folders). `install-app`/`seed-app` materialize its seed files into the database —
the `apps` row, types, roles, link types, agents, pipelines, triggers — all
idempotent upserts on conflict keys, so re-seeding is safe.

`[faq]` · shared

---

#### Q: Can I write custom backend logic?

**A:** Yes — custom Netlify functions in your project's custom/functions/ dir (or an app's own
`functions/` dir) assembled alongside core functions at build time. The rule:
orchestrate, don't wrap. Custom functions call `/api/admin-data` for record
CRUD so validation, permissions, audit, and triggers stay intact; use direct
`adminDb` only where you must deliberately bypass RLS.

`[how-to]` · shared

---

#### Q: How is a Spine project deployed?

**A:** Standard Netlify: the repo builds the Vite frontend and assembles
functions into `.assembled/netlify/functions`. Production env vars mirror local
`.env` (Supabase URL/keys, `OPENAI_API_KEY`, etc.) minus the `VITE_`-less
secrets ever reaching the browser. Scheduled functions (like auto-resolve)
register via `netlify.toml` and Netlify blocks public HTTP on them in
production.

`[faq]` · shared

---

#### Q: Which secrets go in the frontend vs. backend?

**A:** Browser code gets only `VITE_SUPABASE_URL` and `VITE_SUPABASE_ANON_KEY`.
`SUPABASE_SERVICE_ROLE_KEY`, `SUPABASE_DB_PASSWORD`, `OPENAI_API_KEY`,
`RESEND_API_KEY` — anything privileged — stays server-side and is referenced
from integrations/config as env-var names, never materialized values. RLS is
what makes the anon key safe to expose.

`[faq]` · shared

---

#### Q: Can one user belong to multiple accounts?

**A:** Yes — a person holds separate memberships (with potentially different
roles) in multiple accounts, and switches their active account explicitly via
the auth API. Record access follows the active account's context. This is also
how "master account sees client accounts" works: it's just roles inside the
client account, no special-case code.

`[faq]` · shared

---

#### Q: What are links and attachments for?

**A:** `links` are typed relationships between records — AO's
`ao_source_ticket` link records which ticket produced an article. `attachments`
bind files to records. `watchers` are per-person subscriptions that drive
notifications. All are generic runtime primitives; apps define which types use
them.

`[faq]` · shared

---

#### Q: Where does domain logic live if not in code?

**A:** In `design_schema` — fields, options, views (`default_list`,
`default_detail`), permissions, and functionality bindings. The framework's
generic pages and `admin-data` interpret it at runtime. Hardcoding domain
branches in handlers is the anti-pattern the framework exists to remove.

`[faq]` · shared

---

#### Q: How do I create my first app on Spine?

**A:**

```bash
npm run spine-framework create-app my-app -- --name "My App" --role member
npm run spine-framework install-app my-app
```

Add types in `custom/apps/<app>/seed/types.json` and re-run `install-app`.
Choose `renderer: "generic"` to get working list/detail UI for free, or
`"custom"` to own the pages yourself.

`[tutorial]` · shared

---

#### Q: What runtime primitives exist?

**A:** `accounts` and `people` (platform identity/tenancy), then the
account-scoped records apps actually use: `items` (typed records), `threads`
(conversations), `messages`, `links` (relationships), `attachments`, and
`watchers`. Config-side primitives: `apps`, `types`, `roles`, `link_types`,
`ai_agents`, `prompt_configs`, `pipelines`, `triggers`, `integrations`.

`[faq]` · shared

---

#### Q: Is my data safe from other tenants?

**A:** Three layers: account scoping on every query, record/field permissions
from each type's schema, and Postgres RLS as the enforcement floor. A customer
in account A cannot read account B's records even with a hand-crafted request —
the database refuses. Platform-scope records (like shared KB articles) are the
explicit, reviewed exception.

`[faq]` · shared

---

#### Q: What is the `spine-system` account?

**A:** The platform's own account, seeded by migration and always present.
`system_admin` members live there, company staff roles (like AO's `support`)
are granted there, and platform-scope records (shared KB articles, change
markers) are homed there. It's why "expect empty accounts" is never a valid
fresh-install check — `spine-system` exists by design.

`[faq]` · internal

---

#### Q: How does concurrency/idempotency work for background jobs?

**A:** Spine's rule: long-running work claims an atomic DB lease (insert on
conflict, row lock, or conditional update) — never read-then-write. The holder
heartbeats and releases with a token; supervisors watch persisted state rather
than trusting HTTP responses, and bound their retries. It's what keeps a
scheduled pass or trigger from double-firing side effects.

`[faq]` · internal

---

#### Q: What does "generic renderer" give me for free?

**A:** If your app's manifest says `renderer: "generic"`, Spine renders list and
detail pages straight from each type's `views` in its `design_schema` — sortable
table columns, detail sections, field display types — with zero UI code. You
get a working CRUD app from types alone. `renderer: "custom"` (like Answer
Once) is for apps that own their pages.

`[faq]` · shared

---

#### Q: Where can I read the full framework documentation?

**A:** The shipped instruction book at `.framework/src/instructions/` —
start with `README.md` (the index), `concepts/` for the Spine Way and core
mental models, `guide/` for the project map, `tasks/` for how-tos, and
`reference/` for lookup pages. The pre-consolidation documentation tree is
archived at `docs/archive/0.6.1/` with a `describes` stamp on every file.

`[faq]` · shared

---
