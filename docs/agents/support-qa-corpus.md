---
title: "support.answer-once.com — Q&A corpus"
kind: reference
verified_against: d3dd0efc
verified_on: 2026-12-03
source_files:
  - custom/apps/answer-once/src/instructions/qa/
---

# support.answer-once.com — Q&A corpus (moved)

The corpus now lives as per-question files inside the shipped app:

- `custom/apps/answer-once/src/instructions/qa/` (canonical)
- `custom/apps/answer-once/agent/instructions/qa/` (mirror — keep identical)

Each `qa/<slug>.md` is one ticket↔article unit: `## Q` posts as the customer
ticket, `## A` posts as the staff reply, `suggested_kb_tag` in frontmatter is
the publish tag. `qa/README.md` has the full index and the drive-through
workflow.

## support.answer-once.com specifics

- Publish everything `shared` — the site is a public product support surface
  for evaluators and installers. Maintainer/dev-internal knowledge stays in
  spine-ia, never in the KB.
- Two answers are deployment-dependent — adjust wording when posting:
  `will-i-get-an-email-when-support-replies.md` (this instance's Resend config)
  and `how-fast-should-i-expect-an-answer.md` (staffing).
- Framework-level questions live in `framework-qa-corpus.md` (this directory)
  and do *not* belong on the AO support site — parked for a future
  framework-facing surface.

## Suggested run order

1. **Portal basics:** what-is-answer-once → how-do-i-submit-a-support-ticket →
   what-do-the-ticket-statuses-mean →
   what-is-pending-resolution-and-why-did-my-ticket-resolve-its →
   how-do-i-reply-to-a-ticket → where-can-i-see-all-my-tickets →
   what-is-the-knowledgebase-page → who-can-see-my-tickets.
2. **Loop verification:** re-ask batch 1 reworded; confirm cited AI answers
   instead of human tickets (why-did-i-get-an-answer-instantly-instead-of-waiting-for-sup).
3. **Team & privacy:** how-do-i-add-teammates-to-our-account →
   whats-the-difference-between-a-member-and-a-member-admin →
   does-answer-once-learn-from-my-tickets →
   why-can-i-see-some-knowledge-base-articles-but-not-others.
4. **Operator:** how-do-i-install-answer-once →
   what-environment-variables-does-answer-once-need →
   does-answer-once-come-with-a-pre-loaded-knowledge-base →
   how-does-the-ai-triage-actually-decide-to-answer-vs-escalate →
   what-are-the-three-publish-flavors-for-a-kb-article →
   what-is-a-candidate-article-and-the-kb-review-page →
   how-do-embeddings-stay-fresh-when-articles-change →
   what-does-the-auto-resolve-cron-do →
   how-do-i-upgrade-the-framework-vs-the-app.
