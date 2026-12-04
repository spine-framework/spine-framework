---
title: "Build prompt — Last Call (expiring-capacity marketplace)"
status: active
kind: plan
class: point-in-time
describes:
  npm_version: "0.10.5"
  commit: "1699cfe9"
provenance:
  - { kind: doc, ref: "docs/plans/build-prompts/LAST-CALL-REQUIREMENTS.md — owner-authored product requirements; the authoritative *what* this work order organizes into Spine terms", label: observed }
  - { kind: human, ref: "Owner direction, 2026-12-03 session: Last Call is public-facing and mobile-first; anonymous browsing is a product requirement; no payment processing — subscription-only revenue; accountability is private strikes, never public reputation", label: asserted }
---

# Last Call — Application Build Prompt

You are Devin, working in a fresh development environment. Your task is to
build **Last Call**, a mobile-first marketplace that lets businesses
monetize capacity that would otherwise go unsold, as a custom application
on Spine Framework.

This prompt is a specification of *what* to build and the rules governing
*how* you build it. You determine the implementation approach. The product
requirements live in `LAST-CALL-REQUIREMENTS.md` beside this file — it is
the authoritative *what*; this document organizes it into a work order and
adds the Spine rules. Work systematically, verify everything, and capture
what you learn.

---

## 1. Environment setup

1. Install Spine Framework into this environment and bring up a working
   local instance:
   - `npm install spine-framework@0.10.5` → `npx spine-framework init` →
     configure `.env` (local Supabase or spine-dev) → `npx spine-framework
     migrate` → `npx spine-framework bootstrap --email <you choose>
     --password <you choose> --write-env` → `npx spine-framework doctor`.
   - The `spine-install` skill documents this exact sequence — follow it.
2. Invoke the `spine-architect` skill and read the orientation documents it
   names before writing any code (`concepts/spine-way.md`,
   `concepts/core-vs-custom.md`, `guide/03-domain-model.md`). Also read:
   - `concepts/concurrency-and-idempotency.md` and framework decision
     `0033-atomic-mutation-doctrine` — capacity claims are atomic
     mutations, not read-then-write.
   - Decision `0034-public-surface-architecture`, the `spine-public-app`
     skill, and `tasks/serve-public-content.md` — anonymous browsing is a
     product requirement, and this is the mechanism.
   - `concepts/auth-and-api-keys.md` — how principals, registration, and
     account placement work before you design identity.
   - `notifications.md`, `timers.md`, `triggers.md`, `integrations.md`,
     `concepts/integrations-and-webhooks.md` — the machinery notifications,
     expiry sweeps, and Stripe webhooks ride on.
3. Verify the dev loop runs (`npm run dev:netlify`, site loads, admin
   login works) **before** building Last Call. A broken baseline makes
   every later failure ambiguous.
4. **Treat installation as the first gap-hunting phase, not setup to rush
   through.** Log every step in `FRAMEWORK-INSTALL-LOG.md` (§11) as you
   go — install friction is framework feedback like any other finding,
   and it is the cheapest to capture because you are already there.

## 2. What Last Call is

An empty restaurant table, an unbooked massage appointment, a vacant hotel
room, an open seat on a fishing charter — revenue that expires. Last Call
lets a business publish a last-minute offer in seconds and lets nearby
customers discover and claim it.

**The business has something available. The customer wants it. Last Call
connects them.**

Last Call solves exactly one problem and is deliberately *not* a
reservation system, a payment platform, a marketing platform, or
business-management software. A business uses it alongside whatever
systems it already runs. Test every design decision against:

> I have something available that will otherwise go unsold. Help me sell
> it before the opportunity disappears.

Commercial shape, which is also a design constraint:

- Offerers pay a flat monthly subscription (initially $9.99). Customers
  participate free, forever.
- Last Call never touches money between the parties — the customer pays
  the business directly. The only revenue Last Call collects is its own
  subscription.
- The aspirational objective ($1M ARR in 90 days, no list, no paid ads)
  means friction and distribution are product requirements: publish in
  under 30 seconds, claim in one or two taps, and every public page is a
  distribution surface.

### The core architectural insight (do not lose this)

**Everything in Last Call expires, and capacity races are real.** Offers
expire, quantities drain, claim deadlines pass, strikes age out,
suspensions lift. The system's correctness is its state transitions under
time and concurrency: two customers racing for the last seat must not both
win; a deadline crossing must stop new claims without erasing confirmed
commitments; an expired offer's URL must keep working as a dead offer, not
a live one. Design the state machine first — the UI is a thin layer over
it. A claim path that works in a demo but oversells under parallel load is
a failed build, not a bug to patch later.

## 3. Constraints and principles

These are hard constraints, not suggestions:

- **Do not edit `.framework/`.** It is sealed and upgrade-overwritten.
  Everything Last Call needs is built in `custom/`. If you believe the
  framework is missing something, record it as a finding (§11) and build
  a conforming workaround in `custom/` — never patch core.
- **Runtime record CRUD goes through `/api/admin-data` only** — including
  its atomic mutations (`action=claim`, `action=cas`,
  `action=insert_once`; framework decision 0033). Custom functions are
  permitted only for operations admin-data cannot express: the anonymous
  read surface (`createPublicHandler`), the claim transaction if `cas`
  proves insufficient for multi-step claim logic, geo-filtered discovery,
  Stripe checkout/webhook handling, and penalty evaluation — the
  `spine-new-function` skill governs each decision.
- **Apps register through `public.apps` + `manifest.json`**, install via
  `install-app`, seed types via the manifest seed block (`conflict:
  "kind,slug"`, `inject_app_id: false`, `ignoreDuplicates: true`).
- **`design_schema` is authored; `validation_schema` is generated.** Every
  type needs valid schemas, `default_list`/`default_detail` views, and
  `record_permissions` as the base grant, so the generic renderer works
  as a fallback even where you build custom pages.
- **`system: true` fields** live at `record.<field>`; others at
  `record.data.<field>`. `status`/`is_active` writes require
  `system_admin` or an explicit field-level write grant — plan for this,
  since offer and commitment lifecycle transitions are status writes.
- **Secrets stay server-side**, in `integrations.credentials` (prefer
  `env_var` sources) — never in item `data`, never client-readable.
- **Anonymous is a first-class principal.** Mount the public surface as
  an `is_public` custom app (decision 0034) and serve anonymous data only
  through `createPublicHandler` functions projecting explicit field
  allowlists — never raw records. `is_public` governs rendering, never
  access.
- **The database decides races.** Capacity decrement and claim
  confirmation are one atomic server-side operation — never
  read-check-write in client code.
- **Sophisticated simplicity** (decision `spine-framework:0017`): the
  smallest solution that satisfies the constraint. A status field plus a
  timer-driven sweep *is* the expiry engine; a `watchers` row *is* a
  follow, if it carries what follows need. Do not build machinery the
  primitives already provide.
- **Cold-start is a requirement.** A lone business installing Last Call
  gets full value by publishing an offer and sharing it with its own
  audience, with zero other participants. The value proposition must
  never depend on marketplace adoption.
- **Payment is display-only.** Accepted payment methods are labels the
  business configures once and the app renders — nothing more. See §5.7;
  this is a boundary, not a feature to soften.

## 4. Domain model

Create the following Last Call–owned types (kind `item`, `scope: account`,
slug prefix `lc_` to avoid collisions; adjust names if Spine conventions
suggest better, but keep the prefix). Every type ships with full
`design_schema` (fields, views, `record_permissions`) so the generic
renderer works as a fallback even where you build custom pages.

An individual is one `people` row: the same person can be a customer on
one offer and an offerer through their own `lc_business` — no separate
identities.

### 4.1 `lc_business` — the offerer's public storefront entity

Fields: `name`, `slug` (the permanent storefront path segment — stable
forever once published), `description`, `logo` (image/attachment),
`website`, `contact_email`, `contact_phone`, `payment_methods`
(multiselect: `cash`, `card`, `venmo`, `paypal`, `zelle`, `cash_app`,
`apple_pay`, `google_pay`, `check`, `other`), `default_instructions`,
`owner` (reference → `people`), `status` (`active` / `suspended`),
`metadata` (json).

A person may operate more than one business; an account may hold several.
Do not build staff/team management into v1 — the owner is the principal.

### 4.2 `lc_location` — a business location

Fields: `business` (reference → `lc_business`), `label`, `address`,
`lat`, `lng`, `is_primary`. The primary location pre-fills every new
offer; multi-location businesses pick per offer.

### 4.3 `lc_offer` — the unit of value, and it expires

Fields: `business` (ref), `location` (ref), `title`, `description`,
`photo` (image/attachment), `category` (select — admin-configurable list
in `lc_policy`), `unit_label` (text — "table for two", "seat",
"appointment", "room night"; the price applies to this unit),
`regular_price` (optional), `price` (required — the Last Call price),
`qty_total`, `qty_remaining`, `available_at` (when the commitment
occurs), `claim_deadline` (required, sensible default),
`cancel_cutoff_at` or `cancel_window_minutes` (the cancellation
deadline — required, derived from policy default, communicated before
claim), `instructions`, `public_slug` (unique public URL segment),
`status` (`draft` / `published` / `sold_out` / `expired` / `cancelled`).

`qty_remaining` is mutated only through the atomic claim path (§5.4) —
never a client-computed write.

### 4.4 `lc_commitment` — a confirmed claim

Fields: `offer` (ref → `lc_offer`), `customer` (ref → `people`), `qty`,
`unit_price` (snapshot at claim time), `expected_total` (snapshot — never
recompute and call it "revenue"), `status` (`confirmed` /
`cancelled_by_customer` / `cancelled_by_business` / `fulfilled` /
`no_show`), `claimed_at`, `cancelled_at`, `resolved_at`,
`customer_snapshot` (json: name + verified contact at claim time — the
fulfillment contact the offerer sees).

A confirmed claim is a commitment to participate, never a payment record.
The offerer marks `fulfilled` or `no_show` in one interaction; an
unmarked commitment never auto-generates an infraction.

### 4.5 `lc_saved_location` — a customer's named search anchor

Fields: `customer` (ref → `people`), `name`, `lat`, `lng`, `radius_mi`,
`notify` (boolean). Several per person; each independently toggles
notification eligibility (§5.9).

### 4.6 Follows — prefer `watchers`

Evaluate the framework `watchers` primitive first: a watcher row on an
`lc_business` *is* "customer follows business" and plugs directly into
recipient resolution for notifications (`notifications.md`). If follow
preferences (immediate vs digest) or storefront-specific display needs
exceed what a watcher row can carry, add a thin `lc_follow` record —
justify the choice in `BUILD-LOG.md` either way. Never build a social
graph: follow is one-directional and private.

### 4.7 `lc_infraction` — a reported accountability incident

Fields: `subject_kind` (`customer` / `business`), `subject_person` (ref)
or `subject_business` (ref), `reporter` (ref → `people`), `commitment`
(ref → `lc_commitment` — one infraction per incident; enforce
uniqueness), `kind` (`no_show` / `late_cancel` /
`business_no_honor` / `business_late_cancel`), `status` (`reported` /
`disputed` / `confirmed` / `withdrawn`), `reported_at`, `disputed_at`,
`resolved_at`, `resolution`, `strike_expires_at` (set when confirmed;
strike expiry is configurable, default 90 days).

A *strike* is a confirmed, unexpired infraction — derive the count rather
than duplicating it.

### 4.8 `lc_suspension` — an active participation restriction

Fields: `subject_kind` (`customer` / `business`), `subject_person` /
`subject_business` (refs), `kind` (`penalty_box` / `suspension` /
`admin_suspension`), `occurrence` (nth penalty-box entry — drives
escalation), `starts_at`, `ends_at`, `status` (`active` / `expired` /
`lifted`). An explicit record, not a derivation — the enforcement check
must be a cheap lookup, and admins must be able to lift one.

### 4.9 `lc_subscription` — the offerer's Stripe subscription

Fields: `business` (ref), `stripe_customer_id`, `stripe_subscription_id`,
`status` (`trialing` / `active` / `past_due` / `cancelled` / `expired`),
`current_period_end`, `cancel_at_period_end`. Stripe identifiers are
references, not secrets; secrets live only in `integrations.credentials`.

### 4.10 `lc_policy` — product policy, configurable without deploy

Fields: `key` (unique), `value` (json). Seeds: `strike_threshold` (3),
`strike_expiry_days` (90), `penalty_durations_days` ([7, 30, 90] by
occurrence), `cancel_window_minutes` default, `default_radius_mi` (5),
`radius_options` ([1,2,5,10,25,50]), `offer_categories`,
`prohibited_categories`, `stripe_price_id`, `subscription_price_cents`
(999). Single-instance config records or app config — pick the smaller
conforming mechanism; the requirement is admin-editable without a deploy.

### 4.11 `lc_report` — a flagged listing or behavior

Fields: `reporter` (ref), `target_kind` (`offer` / `business` /
`person`), `target` (ref), `reason`, `status` (`open` / `reviewed` /
`actioned` / `dismissed`), `admin_note`. Blocking a user is a preference
on the reporter's side (store as data, e.g. `lc_blocked`) — it suppresses
surface, not access.

### 4.12 Offer and commitment lifecycles

Offer: `draft → published → sold_out | expired | cancelled`.
Commitment: `confirmed → fulfilled | no_show | cancelled_by_customer |
cancelled_by_business`.

Rules:

- `published` → `sold_out` when `qty_remaining` reaches 0; a cancellation
  while `sold_out` and still pre-deadline returns the offer to
  `published` and to discovery.
- `claim_deadline` passing → `expired`: the sweep (§5.5) sets it, but the
  claim path must also refuse a claim on a past-deadline offer regardless
  of stored status — never trust the sweep as the only gate.
- `cancelled` notifies every `confirmed` commitment's customer and
  transitions them `cancelled_by_business`; accountability may apply
  (§5.10).
- Editing a published offer must not silently invalidate confirmed
  commitments — material changes (time, location, quantity below claimed,
  cancellation terms) require explicit handling: notify affected
  customers and let them re-confirm or cancel.
- Historical offer URLs always resolve: show the terminal status
  (`sold_out` / `expired` / `cancelled`) plus a link to the business's
  current offers. They must not appear available to visitors or search
  engines.

## 5. Functional requirements

### 5.1 Public surface — anonymous browsing is the product

Mount the public surface as an `is_public` custom app (decision 0034;
`spine-public-app` skill): discover feed, offer detail, business
storefront — all reachable by URL, signed out, with path params and
per-page document head (`<title>`, description, OG tags for share
previews). Sign-in prompts live inside pages, never a redirect wall.

Anonymous data comes only through `createPublicHandler` functions
(`custom_lc-public-*`) projecting explicit allowlists: offers expose
title, description, photo, prices, unit, qty remaining, available_at,
claim_deadline, distance input/output, business name/slug/logo, payment
methods, instructions — never customer data, never commitment lists,
never `lc_*` internals. The handler is the read policy; the anonymous
principal bypasses RLS.

Public pages carry the unobtrusive conversion CTA — *"Have availability
that would otherwise go unsold? Create your own Last Call."* — and share
controls (native share where available, copy link, QR). Verify the SEO
reality honestly: the SPA sets document head per page; if validation
shows crawlers/unfurlers need more, record a gap and evaluate the static
`public/` shell alternative per `serve-public-content.md` — do not
silently ship "previews" nothing reads.

### 5.2 Offerer experience

- Setup: business name, optional description/logo/website, contact,
  one-or-more locations, payment methods, optional default instructions,
  subscription. Everything configured here pre-fills offer creation —
  never re-ask known information.
- **Create Offer is the primary action** and must complete in under 30
  seconds with defaults: title, optional description/photo, optional
  regular price, required price, `unit_label`, quantity, available
  date/time, claim deadline (sensible default), location (primary
  pre-selected), optional instructions.
- **Publish & Share**: one action — the offer is immediately on the
  storefront, at its public URL, discoverable within customers' radii,
  eligible for notifications, and open in the share sheet.
- Management: edit, duplicate (reuses everything except availability and
  deadline, which the offerer confirms), adjust remaining availability
  (never below already-claimed), view confirmed claims with the
  fulfillment contact, cancel, view upcoming commitments, one-tap
  fulfilled / no-show after the scheduled time, view history. Never ask
  the offerer to record payment.

### 5.3 Customer experience

- Browse, search, view offers and storefronts, share — all anonymously.
- Claim: select quantity → claim. Authenticate via passwordless
  (§5.8) at claim time — a returning customer is two taps. Confirmation
  carries business name, offer details, confirmed qty, expected total,
  date/time, address, directions link, payment methods, instructions,
  cancellation conditions — all mirrored in-app and on the
  email-fallback receipt.
- Commitments list: upcoming (directions + details + cancel one tap
  away), fulfilled, cancelled, reported no-shows.
- Follow businesses (§4.6) — quick storefront access + notifications per
  preference. No social features.

### 5.4 The claim path — one atomic transaction

A claim is eligibility-check + capacity-decrement + commitment-insert +
notifications-trigger as **one server-side logical operation**. Prefer
admin-data atomic mutations (`action=cas` for the decrement guard,
`insert_once` for idempotent commit) composed inside a custom
`custom_lc-claim` function if multi-step logic exceeds what the client
should orchestrate — decide on the smallest mechanism that is provably
atomic end-to-end, and document it. Invariants:

- `qty_claimed ≤ qty_remaining`, always — including N parallel claims.
- Refuses when offer is not `published`, deadline has passed, business
  subscription is inactive, or the customer is restricted (§5.10).
- Idempotent: a retried claim must not double-decrement or
  double-confirm.
- Emits the notifications (§5.9) — customer confirmation, offerer
  new-claim — without leaking partial state on failure.
- Cancellation is the mirror: restore `qty_remaining` atomically when
  the offer can still be resold, re-publish a `sold_out` offer that has
  room again, notify the offerer.

Write the concurrency test *first* (§10) — N simultaneous claims against
one remaining unit must produce exactly one success.

### 5.5 Proximity and the expiry sweep

- Locations carry `lat`/`lng`. Discovery computes distance in the query —
  a custom migration enabling `cube`+`earthdistance` (or PostGIS if the
  Supabase project offers it) is sanctioned custom work; a haversine in
  SQL is the fallback. Any `SECURITY DEFINER` follows the 075 grant
  hygiene. Do not build a geo framework — one distance function serving
  discovery and notification-matching is enough.
- Customer controls in discovery itself: selected location (current w/
  permission, any saved location, or arbitrary search point) and radius
  (default 5mi; options 1/2/5/10/25/50). Distance shows on every card.
  Location permission is never mandatory.
- **Expiry sweep**: a `timers` job on a short cadence flips
  `published → expired` past `claim_deadline`, lifts expired
  `lc_suspension` rows, expires aged strikes, and sends upcoming-
  commitment reminders. The sweep is for status hygiene and
  notifications; the claim path enforces deadlines independently of it.

### 5.6 Notifications

Three channels, in priority order: in-app `notifications` rows (the
inbox — written via pipeline `send_notification` or resolved writes per
`notifications.md`), email via `send_email` stage through a configured
integration (required as the guaranteed fallback), and PWA web-push for
installed/permissioned devices (custom — flag in `BUILD-LOG.md` if the
framework surface needs an integration you end up writing).

Coverage: customer — nearby offer published, followed-business new
offer, claim confirmed, offer modified/cancelled, commitment reminder,
infraction reported, strike issued/withdrawn, penalty box enter/exit.
Offerer — new claim, customer cancellation, sold out, expired, upcoming
commitment, infraction reported, subscription events.

Preferences: per-saved-location radius + notify toggle, categories,
followed-business toggle, immediate vs daily digest, quiet hours,
promotional opt-in. **No duplicates** when one offer matches several
locations/preferences — dedupe at fan-out. **No stale sends** — check
offer validity at send time. Every notification deep-links to the offer,
commitment, or action. Push is never required to participate; email is
never required to browse.

### 5.7 Payments stance — a boundary, not a feature

`payment_methods` on `lc_business` is a configured label list rendered
on storefronts, offers, and confirmations. Last Call does not collect,
hold, transfer, verify, refund, tax, or dispute any customer→business
money — there is no payment record anywhere in the schema. `fulfilled`
means "showed up," never "paid."

### 5.8 Identity and subscription

- **Registration**: self-serve, open sign-up via the framework's
  registration config (`new_account` placement) — Last Call cannot run
  on the invite-only model; every person is their own account. If the
  app's registration surface cannot express this, that is a finding,
  not a reason to build parallel auth.
- **Passwordless**: Supabase email OTP / magic link (project-level
  Supabase auth config) with persistent sessions — a returning customer
  never re-enters name or contact. Verified contact info is collected
  once, reused on every claim, and is what the offerer sees on confirmed
  commitments.
- **Subscriptions**: Stripe Checkout + Customer Portal for
  subscribe/update/cancel/history; a `custom_lc-stripe-webhook` endpoint
  verifies Stripe signatures and maps lifecycle events onto
  `lc_subscription.status`. Entitlement checks run server-side at
  publish *and* claim: an inactive subscription blocks new offers and
  new claims, never management/fulfilment/cancellation of existing
  commitments. Price and price-id come from `lc_policy`, not code.

### 5.9 Accountability — the Penalty Box

- Report paths: offerer marks `fulfilled`/`no_show` post-commitment;
  customer reports `business_no_honor` / `business_late_cancel`; both
  one-tap. One infraction per commitment (unique). On-time cancellation
  never generates a strike; cancellation terms are shown pre-claim.
- Dispute: the reported party gets a dispute window; a `disputed`
  infraction cannot count toward suspension until resolved (admin
  review or reporter withdrawal). Withdrawn infractions unwind their
  effects.
- Progression (defaults from `lc_policy`): strike 1 → warning, strike 2
  → final warning, strike 3 → `penalty_box` (7 days). Occurrence 2 →
  30-day, occurrence 3 → 90-day, beyond → admin review. Strikes expire
  (`strike_expiry_days`). Strikes already consumed by a completed
  penalty must not re-trigger on reinstatement — mark them consumed.
- Restrictions: restricted customer cannot claim; restricted offerer
  cannot publish or receive claims. Both keep browsing, sharing,
  existing commitments, cancellation, fulfilment, account access, and
  dispute rights. Auto-restore when the suspension expires (sweep +
  lazy check).
- **Private only.** Strikes, reasons, and restrictions are visible only
  to the affected user and admins. No ratings, reviews, scores, or
  public shaming — ever.

### 5.10 Sharing, growth, metrics

- Every offer: public URL, native share, copy link, QR, OG-ready head.
  Every business: permanent storefront URL + QR — invariant across offer
  churn (a QR printed today resolves forever).
- Metrics are internal and thin: derive commercial, offer-performance,
  and accountability numbers from the records themselves; add a minimal
  `lc_event` stream only for what records cannot answer (visits, shares,
  acquisition source). Never surface analytics to customers/offerers;
  never label `expected_total` as revenue.

### 5.11 Mobile-first / PWA

PWA is the target: manifest + service worker for home-screen install
(never mandatory), camera/photo-library capture for offer photos (with
optimization), geolocation with graceful degradation, web-push where
supported, persistent sessions. Every capability has a working
permission-denied path — a customer who denies location still discovers
by picking a place. Prioritize performance, accessibility, minimal data,
minimal interaction.

### 5.12 Administration

Minimal ops surface, generic renderer where it suffices: manage users,
businesses, offers, subscriptions; review `lc_report` queues and remove
prohibited listings; review/resolve/withdraw infractions and suspensions;
edit `lc_policy` (categories, prohibited categories, thresholds, pricing);
health + metrics views. Admin does not get a back-office empire — the
job is trust, safety, and policy.

## 6. Shipped agent assets

### 6.1 App-shipped skills (`custom/apps/lastcall/agent/skills/`)

These land in `custom/.devin/skills/` on `install-app`. Ship:

- `lc_operate` — how a Devin session helps administer Last Call:
  managing businesses/users/subscriptions, working the report and
  infraction queues, resolving disputes, lifting suspensions, editing
  `lc_policy` — and which policy changes are safe vs. which need a
  human decision.
- `lc_domain` — the domain invariants a future session must not break:
  the atomic claim contract, the expiry sweep vs. lazy enforcement,
  strike/penalty lifecycle including the consumed-strike rule, the
  subscription entitlement boundary, the public projection contract —
  the things a well-meaning refactor would silently destroy.

### 6.2 Instruction book

`custom/apps/lastcall/src/instructions/` — the app's own book per repo
convention: README, entity pages per `lc_*` type (each with `## Why it
exists`), and pages for the claim transaction, the expiry sweep, the
notification fan-out and dedupe rules, the penalty lifecycle, the
subscription lifecycle, and the public-surface/projection contract.
Keep `## Agent notes` honest as you discover real behavior.

### 6.3 Explicitly not shipped

No seeded `ai_agents`/prompt configs — the requirements exclude AI
functionality without a demonstrated need. No MCP server — no external
workers. If you find a demonstrated need mid-build, record it as a
finding; do not ship it speculatively.

## 7. Security requirements

- Anonymous endpoints project allowlisted fields only; the projection
  is the security boundary — audit every `custom_lc-public-*` response
  shape.
- `record_permissions` per role: customers see only their own
  commitments, saved locations, strikes, suspensions; offerers see
  customer contact only on confirmed commitments to their own offers
  (fulfillment need-to-know); `lc_policy` and admin queues are
  admin-only.
- Any `SECURITY DEFINER` function pins `SET search_path = public` and
  revokes/grants per the 075 rule (`REVOKE ALL ... FROM PUBLIC, anon,
  authenticated` + `GRANT EXECUTE TO service_role`).
- Stripe webhook: signature verification before any state change; keys
  via `integrations.credentials` env sources; webhook endpoint takes no
  other caller identity.
- Claim + registration endpoints respect framework rate limiting
  (`checkRateLimit`) — a free claim button is an abuse surface.
- Collect minimum personal data; support account deletion with
  retention limited to what accountability and audit require — document
  what is retained and why.
- Entitlement, penalty, and status enforcement are server-side; the UI
  may hide, but the function must refuse.

## 8. UX requirements

The primary scenario is a phone in one hand. Proposed primary nav —
**Discover / Following / Create / Commitments / Profile** — is a model,
not a prescription; whatever you ship must be that simple. Priorities:

1. Discover feed — fast, proximity-first, distance on every card.
2. Create Offer — under 30 seconds, defaults everywhere, Publish & Share.
3. Offer detail — what/cost/when/where/how-to-pay legible at a glance.
4. Claim — quantity + confirm, two taps for returning customers.
5. Commitments — directions, details, cancel without digging.
6. Storefront — permanent, shareable, followable.

Generic list/detail rendering must work for every `lc_*` type regardless
of custom pages.

## 9. Explicitly out of scope

Per the requirements: customer payment processing, shopping carts,
escrow, payouts, commissions; comprehensive reservation/scheduling/
booking/inventory management; POS integrations; in-app messaging; CRM;
marketing automation; social publishing integrations; public reviews,
ratings, reputation; social networking; loyalty/gamification; delivery;
advertising; enterprise subscription tiers; customer-facing analytics;
AI features; native mobile apps. If something in this list seems to be
the only way to satisfy a requirement, that is a product decision to
surface — not a license to build it quietly.

## 10. Acceptance criteria

Build is complete when all of the following are demonstrably true:

1. `npx spine-framework validate-app custom/apps/lastcall` passes;
   `npm run typecheck` and `npm run test` are green; `npm run verify`
   passes; `npx spine-framework doctor` is healthy.
2. Every `lc_*` type renders in the generic admin (list + detail) with
   working `record_permissions`, verified as non-admin test users in
   the customer and offerer roles.
3. **Scenario 1 — cold start**: a brand-new account subscribes
   (Stripe test mode), configures business + location + payment
   methods, publishes an offer, and shares its URL; the URL renders
   signed-out with correct data and share-ready head.
4. **Scenario 2 — claim**: a second account claims from the shared
   URL — passwordless auth, quantity select, confirm; availability
   decrements; both parties notified; the returning customer claims a
   second offer in two taps.
5. **Scenario 3 — proximity**: offers seeded at varying distances;
   saved home/work locations with different radii filter discovery and
   notification eligibility correctly; location + radius changeable
   from the discovery surface.
6. **Scenario 4 — concurrency (automated test)**: N parallel claims
   against `qty_remaining = 1` yield exactly one confirmed commitment;
   losers get a clean unavailable response; retry of a claim does not
   double-book.
7. **Scenario 5 — cancellation**: pre-deadline cancel restores
   availability, republishes a sold-out offer, notifies the offerer,
   and a new claim succeeds on the freed capacity.
8. **Scenario 6 — expiry**: sweep expires a past-deadline offer; claim
   attempts are refused regardless of stored status; the offer leaves
   discovery; its URL still resolves with clear `expired` state;
   confirmed commitments remain accessible.
9. **Scenario 7 — accountability**: no-show report → notification →
   dispute → resolution; strike progression warning → final warning →
   penalty box with correct restrictions and auto-reinstatement;
   consumed strikes don't re-trigger; the same flow validated against
   a business that fails to honor a commitment.
10. **Scenario 8 — storefront permanence**: the same storefront URL/QR
    resolves correctly before, during, and after multiple offers
    publish, sell out, and expire — showing only live offers.
11. **Scenario 9 — subscription lifecycle**: subscribe → active;
    cancel/webhook events → status transitions; expired entitlement
    blocks publish + claim but not commitment management.
12. **Scenario 10 — mobile/PWA**: on a mobile viewport/device —
    camera-captured offer photo, native share, current-location
    discovery, PWA install optional, notifications deep-linking, email
    fallback, and every permission-denied path still functional.
13. **Unauthorized paths**: anonymous callers cannot reach member APIs
    or non-allowlisted fields; a customer cannot read another's
    commitments, strikes, or saved locations; an expired-subscriber's
    publish/claim attempts fail server-side; a restricted user's claim
    fails server-side.
14. The §11 capture artifacts exist at the repo root, populated with
    what you actually hit — an honest "no gaps" register is acceptable
    only if genuinely true (real builds always hit something).

## 11. How to work — development process requirements

Capture artifacts live at the repo root and are **part of the
deliverable even if they end up nearly empty**. The filename prefix
declares the *owner* of the artifact's subject — the prefix is the
routing.

| File | Subject |
|---|---|
| `FRAMEWORK-INSTALL-LOG.md` | `spine-framework` install into this env |
| `FRAMEWORK-UPDATE-LOG.md` | each `spine-framework upgrade` run |
| `FRAMEWORK-GAPS.md` | findings owned by spine-framework |
| `APP-LASTCALL-INSTALL-LOG.md` | each `install-app lastcall` run |
| `APP-LASTCALL-UPDATE-LOG.md` | each `update-app lastcall` run |
| `APP-LASTCALL-GAPS.md` | findings owned by the Last Call package |
| `GAPS.md` | findings owned by *this env's own* code |
| `BUILD-LOG.md` | this env's working journal |

### 11.1 `*-INSTALL-LOG.md` / `*-UPDATE-LOG.md` — lifecycle-phase capture

One entry per step, written *as it happens*:

- **Did** — exact commands/edits; for updates: version from→to, dry-run
  output, forced files, migrations applied.
- **Verified** — evidence the step succeeded (output excerpts, exit
  codes, probe results — not "it worked").
- **Doc/skill gaps** — anything the skill, guide, or AGENTS.md got
  wrong or left ambiguous, with a suggested fix.
- **Notes for next run** — what would make the *next* run faster or
  safer.
- **Standing caveats** — recurring friction: regenerated files,
  re-applied config, false-positive warnings, hidden state
  dependencies.

### 11.2 `BUILD-LOG.md` — working journal

Architecture decisions up front with rationale (especially: claim-path
mechanism, follow mechanism, geo mechanism, push channel, registration
placement), then dated entries — what and why *before* doing it, the
outcome, deviations. "Done" without a verification trail in this log is
not done.

### 11.3 `*-GAPS.md` — findings registers, one per owner

Every gap, wrong doc, broken/missing skill, surprising behavior,
workaround, or friction point gets a numbered entry (`G-001`, `G-002`,
…) **when you hit it** — filed in the register matching its owner:

- `FRAMEWORK-GAPS.md` — `suggested_owner: spine_framework`.
- `APP-LASTCALL-GAPS.md` — deficiencies in the app's own package.
- `GAPS.md` — this env's bespoke code/spec.

Each entry: **context** (what you were trying to do) ·
**what_attempted / expected / actual** · **severity**
(`blocker`/`major`/`minor`/`observation` + `blocking: true/false`) ·
**workaround** (what you did instead and where it lives) ·
**suggested_owner** · **should_exist** (what would have let you proceed
directly). Workaround-producing gaps cross-reference the
`custom/decisions/` record — gap → workaround → decision is one
traceable chain. Mid-task finding in another owner's context: full
entry where the work lives, one-line pointer in the owner's register.

### 11.4 Working rules

- **Use the skills.** `spine-architect` before building;
  `spine-new-app`, `spine-new-type`, `spine-schema`, `spine-migration`,
  `spine-new-function`, `spine-public-app`, `spine-add-integration`,
  `spine-test` as relevant. A wrong or incomplete skill is a `G-###`
  entry.
- **Capture decisions.** Consequential choices go in
  `custom/decisions/` via `spine-decision-capture` — `owner: customer`.
- **Verify at each milestone:** typecheck after every type/function
  batch, run affected tests, exercise the UI path you just built —
  and write the evidence into `BUILD-LOG.md`.
- **When blocked:** prefer a conforming workaround + `G-###` entry over
  heroic deviation. If truly blocked on a framework deficiency, stop,
  record precisely what is missing and why, and flag it — that record
  is itself valuable output.
- **Docs are part of the change.** The app's instruction book,
  `AGENTS.md`, and the capture files stay honest as you go — not as a
  follow-up.

## 12. Definition of success

A business owner lands on a shared offer or a QR code and immediately
understands why Last Call exists — then creates an account, subscribes,
and publishes their own offer inside a minute. A customer taps a link
signed out, sees exactly what they'd get and what it costs, and claims
it in two taps. Under parallel load the last seat goes to exactly one
of them. Offers expire cleanly, storefronts live forever, strikes stay
private, suspensions lift themselves, and the whole thing runs on
records and primitives — no machinery built that the framework already
had. And a second developer — or a future Devin session — can read
`BUILD-LOG.md` and the gap registers and know what this build actually
cost, without you in the room.
