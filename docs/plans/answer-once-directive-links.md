---
title: "Plan — AO directive links steady state (retire semantic directive recall)"
status: proposed
kind: plan
class: point-in-time
describes:
  npm_version: "0.7.0-rc.1"
  commit: "6c7c0b40fd5e0012920e42ad034bccdf06b99db5"
provenance:
  - { kind: human, ref: "Owner direction, 2026-11-20 session: chose option C — directives surface through article→directive links; semantic recall is scaffolding to retire", label: asserted }
  - { kind: audit, ref: "2026-11-20 AO prod (civwbyzxmnxxtaokxzxq): 2 active ao_triage_directive items (identical titles), 0 ao_article_directive links, ~8 published KB articles; ticket ec38f55a matched via recall provenance", label: observed }
  - { kind: audit, ref: "2026-11-20 code: resolveLinkedDirectives (.framework/functions/_shared/agent-runner.ts:134), dual-pass buildContext :211-:289, matched_directive_provenance recorded :307 but not stamped on ticket, apply_directive executor gates :1963+ and tool-hide :4496, finalizeAnalysis auto-link custom/apps/answer-once/functions/custom_answeronce-journey.ts:761, prompt-config metadata slugs custom/apps/answer-once/seed/prompt-configs.json:37-42", label: observed }
supersedes_when: "Phase 5 complete — directive_recall disabled in prod + seed with linked coverage proven; archive to docs/archive/<release>/ with final state"
---

# Plan — AO directive links steady state

## 0. How to read this plan

- Directives are **admin-authored action records, not search results**. The
  target model: a customer's message retrieves a KB article; articles linked
  to directives carry those directives into the model's context; the model
  applies one via `apply_directive`. Semantic vector recall over directives
  exists only as bootstrap scaffolding behind `directive_recall.enabled` and
  is retired when link coverage is proven.
- Most of the machinery already exists (see §2). The work is **content,
  one small UI affordance, coverage instrumentation, and a flag flip** —
  not new subsystems. Sophisticated simplicity applies throughout.
- Deploy channel is dogfood-first (`spine-support` →
  `support.spine-framework.com`); public release is a separate, explicit
  instruction per the promotion ladder.

## 1. Model — target state

```
customer message
   └─ retrieveKnowledge (KB sources, ONE embedding call)
        └─ retrieved article(s)
             └─ links (ao_article_directive)  ← indexed reads, ~150ms
                  └─ active directive(s) join the matched set (provenance 'linked')
                       └─ model calls apply_directive (episode-scoped gate:
                          only ids it was shown; status=active at apply time)
                            └─ directive actions execute (tag, escalate,
                               run_pipelines → Make → Slack…)
```

The no-article action class ("have sales contact me") is covered by
**carrier articles**: KB articles authored to match the action's intent
class, whose linked directive rides along when the article retrieves.

## 2. What exists vs what's missing

### Exists (verified in code)

| Piece | Location |
|---|---|
| `ao_article_directive` link type + `directive_link_type_slug` config | `seed/prompt-configs.json:39`, `seed/types.json` |
| `resolveLinkedDirectives` — links surfaced from retrieved articles, provenance `'linked'`, inherits article similarity | `agent-runner.ts:134` |
| Auto-link on dual-candidate resolutions (`source_ticket_id` provenance, deduped) | `custom_answeronce-journey.ts:761` |
| Directive lifecycle `suggested→active→disabled`; dormant drafts never reach the model | `DirectivesPage.tsx`, executor `d.status==='active'` gate |
| Episode-scoped `matched_directive_ids` gate + `apply_directive` hidden when nothing matched | `agent-runner.ts:299,4496` |
| `directive_recall.enabled` flag + provenance map `'recall'/'linked'/'both'` | `prompt-configs.json:40`, `agent-runner.ts:280-307` |
| Cross-account gates: `platform.actions` envelope + `ao_directive_subscription` | `agent-runner.ts:2020+` |

### Missing

| Gap | Consequence |
|---|---|
| ~~0 `ao_article_directive` links on prod~~ ✅ Phase 3 — link `1ca6d624` created | linked path had never had input; recall was the only working channel |
| ~~No manual link affordance in admin UI~~ ✅ Phase 2 — `DirectivesPage` "Linked articles" | links only arose from dual-candidate resolutions — couldn't bootstrap |
| ~~`directive_provenance` not stamped on tickets~~ ✅ Phase 1 — stamped at apply time | couldn't measure linked-vs-recall coverage without log dives |
| ~~No carrier articles~~ ✅ Phase 3 — `3188bb8c` created (embed pending) | no-article action requests (the sales flow!) can't work without recall |
| `directive_recall.enabled` unset (=enabled) | every step pays a second `retrieveKnowledge` + duplicate embedding (~1.5–2.4s) — correct during parallel-run |
| `ao_article_directive` link type absent on AO prod | resolved — seed row inserted by hand; fresh installs get it via `seed/link-types.json` |

## 3. Phases

### Phase 0 — Baseline & hygiene (no code)

**Work**
- Resolve the two identically-titled directives on AO prod: is duplication
  per-account seeding (expected) or an accident? Decide each directive's
  intended scope (`account` vs platform/`spine-system`).
- Snapshot current state: directives active, links=0, all ticket
  `matched_directive_id` stamps derive from recall.
- Decide the carrier-article strategy per active directive (title + intent
  phrasings each must cover).

**Done when**: duplicates explained/cleaned; carrier list agreed.
**Verify**: prod `items` query shows intended directive set + scope.

**Status (2026-11-20): done.** Prod audit: `764da507` "Please have sales
contact me" on `spine-system` is the only active directive; the apparent
duplicate `48ecc218` is a `disabled` leftover on demo tenant
`rdh-corp-28867` — dormant, no cleanup. Carrier strategy: one spine-system
sales carrier article linked to `764da507`.

### Phase 1 — Instrument coverage (tiny code)

**Work**
- Stamp `directive_provenance` on the ticket at apply time — the value
  already exists as `(config as any).matched_directive_provenance` in
  `buildContext`; carry it through `runCtx` into the `dataPatch` in
  `executeApplyDirective` alongside the existing `matched_directive_*` stamps.
- Optionally surface a recall-vs-linked counter on `ReportingPage` (or a
  SQL view; keep it cheap).

**Done when**: a new directive-applied ticket stamps `directive_provenance`.
**Verify**: `npm run gate` + `npm run build` green; push → dogfood deploy
→ smoke ticket shows the stamp.

**Status (2026-11-20): code shipped** (`a812c8e`, `agent-runner.ts` —
reads `runCtx.config.matched_directive_provenance[directive.id]` into
`dataPatch.directive_provenance`). Deployed to dogfood via `spine-support`
`d38307d`; stamp observation awaits the first post-deploy applied ticket
(Phase 3/4 smokes).

### Phase 2 — Manual link affordance

**Work**
- Pick ONE affordance, consistent with existing surfaces:
  - option A: "Link directive" section on `KBArticlePage` (staff) —
    directive picker + linked list + unlink;
  - option B: "Linked articles" picker on the directive row/detail in
    `DirectivesPage`.
- Implement via `/api/admin-data` `links` create/delete — per the
  admin-data-only rule, no custom endpoint, no backend work.

**Done when**: staff can link/unlink an article↔directive pair in the UI;
link is visible from the directive side.
**Verify**: gate + build green; dogfood deploy; create one real link via UI.

**Status (2026-11-20): shipped** (`a812c8e`, chose option B — "Linked
articles" block on each directive's expanded row in `DirectivesPage`;
list/unlink/link via `/api/admin-data` `links` + `link_types` lookup).
Deployed via `spine-support` `d38307d`.

### Phase 3 — Carrier articles + links (content)

**Work**
- For each active directive: author/publish carrier article(s) whose
  title/body match the directive's intent class; link them via Phase 2.
- Prod concrete case: sales directive → "Contact sales / pricing"
  carrier article, linked.
- Seed the same pattern in `custom/apps/answer-once/seed/` so fresh
  installs demonstrate the model working (article + directive + link).
- **Phrasing matrix smoke**: several paraphrased tickets ("talk to sales",
  "pricing call", "someone call me about buying") → confirm the carrier
  retrieves and the directive rides along (provenance `'linked'`).

**Done when**: every active directive has ≥1 linked carrier; paraphrase
matrix passes on dogfood.
**Verify**: prod `links` count > 0; new tickets stamp provenance 'linked'.

**Status (2026-11-20): in progress.** Prod rows created via MCP (mirroring
admin-data writes): carrier article `3188bb8c` "How do I contact sales or
request a demo?" (`ao_kb_article`, published, `learning_scope: internal`,
spine-system, `embedding_state: pending`), link `1ca6d624` → `764da507`.
Discovered prod drift: the `ao_article_directive` link type was absent on
AO prod (install predates `seed/link-types.json`) — inserted the seed
definition by hand. Remaining: one Re-embed click on the article (ingest
needs the function layer + OpenAI env — raw SQL inserts never embed),
then the phrasing-matrix smoke.

### Phase 4 — Parallel-run validation

**Work**
- Keep recall enabled; watch `directive_provenance` on new tickets over a
  window (N tickets or ~a week of traffic).
- Target: `linked`/`both` provenance on ≥ ~90% of directive matches; any
  `recall`-only match is a coverage leak → add/refine a carrier article.
- Decide the residual-leak policy BEFORE flipping Phase 5 (see open
  questions): either accept leaks falling to generic `escalate_to_human`,
  or add the "list all in-scope directives when count ≤ N" path.

**Done when**: coverage target held across the window, or leak policy decided.
**Verify**: provenance stats query shows the split; no sales-flow regression.

### Phase 5 — Retire semantic recall

**Work**
- Set `directive_recall.enabled=false` in `seed/prompt-configs.json` AND
  on the live AO prod prompt-config record (admin-data update or release-
  train seed/migration — decide which channel per the release skill).
- Regression-check: `apply_directive` hides cleanly when no directive is
  surfaced (`agent-runner.ts:4496` already handles); KB retrieval path
  untouched.
- Measure the latency win in `logs` spans: the second `retrieve_knowledge`
  + `agent.retrieve.embedding` spans should be gone from `build_context`.

**Done when**: flag off in seed + prod; dogfood smoke — sales-intent
ticket still matches via linked carrier and `ao_sales_handoff` still
delivers to Make; `build_context` span ~1.5–2.4s shorter.
**Verify**: live Make delivery row `delivered`; span timings in `logs`.

### Phase 6 — Steady state & docs

**Work**
- The learning loop already auto-links dual-candidate resolutions —
  document the full lifecycle in `docs/agents/answer-once.md`: directive
  lifecycle, carrier-article authoring, how linking works, when to
  re-enable recall (directive count beyond carrier coverage — the scale
  case recall actually exists for).
- Decision record: "directives surface through article links; semantic
  recall is bootstrap scaffolding" — consequential architectural choice
  with an explicit fallback contract.

**Done when**: docs + decision record land; `npm run gate` clean.
**Verify**: `docs:lint` + `verify:decisions` pass.

## 4. Open questions

1. **Coverage leaks**: a carrier that isn't retrieved for a user's
   phrasing loses the directive silently (falls to generic escalate —
   still correct behavior, but loses the pipeline). Phase 4's shadow
   metrics quantify this before the flag flips.
2. ~~**Duplicate directives on prod**~~ — resolved Phase 0: `764da507`
   (spine-system, active) is the live one; `48ecc218` is a disabled
   leftover on demo tenant `rdh-corp-28867`.
3. **Scope**: sales directive stamps `directive_scope: 'account'` today.
   If it should be platform-shared, tenant execution needs
   `ao_directive_subscription` opt-in — decide per directive.
4. **`link_limit: 5`** — an article carrying >5 linked directives
   truncates silently. Fine for now; note the ceiling.
5. **Confidence inheritance** — linked directives take the article's
   similarity score; a weak article match surfaces a directive at low
   confidence. The existing `low_confidence` path absorbs it, but watch
   for odd applications during Phase 4.

## 5. Risks

- **Silent misses** (carrier not retrieved) — mitigated by Phase 3 phrasing
  matrix + Phase 4 provenance monitoring before the flag flips.
- **Links to inactive drafts are filtered** — correct by design, but
  document it so "linked but not firing" isn't mistaken for a bug.
- **Fresh-install behavior**: installs that flip the flag with zero
  carriers get no directive matching at all — seed the carrier pattern
  (Phase 3) and document the requirement.

## 6. Out of scope

- Detached-kick reliability / background-function redesign.
- Sharing the query embedding between KB and directive passes — moot once
  Phase 5 removes the directive pass; the KB pass still embeds once.
- Model-tier changes for inference latency.
- The "list all small sets" fallback — only built if Phase 4 data demands it.
