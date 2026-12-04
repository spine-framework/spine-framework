---
describes:
  commit: e271544
  version: "0.6.1"
  note: "point-in-time plan archived at 0.6.1; superseded by shipped work or the app sunset (0019)"
---

# Integration Broker — Implementation Plan

**Status:** Draft  
**Scope:** Core framework and all custom apps  
**Spine Way tier:** Core mechanism, custom adapters  

---

## 1. Executive summary

Build a single, core-owned **Integration Broker** that is the only gateway for external data into Spine and for Spine data out to external services. Custom apps do not write runtime records directly and do not hardcode credentials. They register adapters and types; the broker handles auth, routing, retry, rate limiting, logging, and persistence through `admin-data`.

The broker replaces ad-hoc custom functions such as `custom_funnel-signal.ts`, `custom_stitch-identity.ts`, and the Cortex `admin-data` shadow implementation.

---

## 2. Design decisions

| Decision | Rationale |
|---|---|
| **Adapters live in custom apps** | Core must not hardcode provider logic. Each app ships its own pure adapter functions. |
| **Outbound is an `action`** | Pipelines, timers, triggers, and AI agent tools already invoke `actions` by slug. This makes outbound a first-class stage. |
| **MCP goes through the broker** | The broker is the only gate into the garden. MCP tools that need external calls or record changes must use broker actions and `admin-data`. No direct `adminDb` access. |
| **One shared delivery table** | A single `webhook_deliveries` table with `direction` (`inbound` / `outbound`) keeps retries, scheduling, and observability unified. |
| **Runtime CRUD only through `admin-data`** | The broker is the only code that persists records. Custom adapters are pure transformation. |

---

## 3. Goals and non-goals

### Goals

- Provide one inbound webhook endpoint and one outbound action for all integrations.
- Support the requested scenarios OoB:
  - Spine marketing signals
  - Spine install signals
  - Stripe (checkout + transaction updates)
  - Kibo-commerce.com
  - Make.com
  - Existing Spine AI Agent logic
- Rate-limit inbound calls per API key.
- Retry failed inbound and outbound calls with configurable limits.
- Log every auth attempt, dispatch, handler result, and admin-data call to `logs`.
- Integrate retries with the scheduler (`timers` / `schedules` / `system-cron`).
- Enforce the Spine Way: no direct runtime DB CRUD from custom code.

### Non-goals

- Core will not ship provider-specific adapters (Stripe, Kibo, Make). Those belong to custom apps.
- The broker is not a full message queue. It uses the existing scheduler and a delivery ledger.
- The broker does not replace `admin-data`; it depends on it.

---

## 4. Architecture overview

```
┌─────────────────────────────────────────────────────────────────────┐
│                         CUSTOM APP                                  │
│  ┌─────────────┐  ┌──────────────┐  ┌─────────────────────────┐     │
│  │  types       │  │  webhook_    │  │  actions (outbound)     │     │
│  │  (design_    │  │  handlers    │  │                         │     │
│  │   schema)    │  │              │  │                         │     │
│  └──────┬──────┘  └──────┬───────┘  └────────────┬──────────────┘     │
│         │                │                       │                     │
│         └────────────────┴───────────────────────┘                     │
│                          │                                             │
│                          ▼                                             │
│            custom adapter functions (pure transforms)                  │
└─────────────────────────────────────────────────────────────────────┘
                                    │
                                    │ load by function_name
                                    │
┌───────────────────────────────────▼─────────────────────────────────┐
│                         CORE BROKER                                 │
│  ┌──────────────────┐  ┌──────────────────┐  ┌──────────────────┐    │
│  │ integration-     │  │ webhook-registry │  │ integration-     │    │
│  │ routes (inbound) │  │ (dynamic loader) │  │ outbound (action)  │    │
│  └────────┬─────────┘  └────────┬─────────┘  └────────┬─────────┘    │
│           │                     │                     │               │
│           ▼                     ▼                     ▼               │
│      ┌─────────────┐     ┌─────────────┐      ┌─────────────┐        │
│      │ api_keys      │     │ webhook_    │      │ integrations│        │
│      │ usage_logs    │     │ handlers    │      │             │        │
│      └─────────────┘     └─────────────┘      └─────────────┘        │
│                                                                       │
│      ┌──────────────────────────────────────────────────────┐        │
│      │ webhook_deliveries (retry ledger)                    │        │
│      └──────────────────────────────────────────────────────┘        │
│                                                                       │
│      ┌──────────────────────────────────────────────────────┐        │
│      │ emitLog / emitAudit -> logs                          │        │
│      └──────────────────────────────────────────────────────┘        │
│                                                                       │
│      ┌──────────────────────────────────────────────────────┐        │
│      │ admin-data (the only runtime CRUD surface)           │        │
│      └──────────────────────────────────────────────────────┘        │
└─────────────────────────────────────────────────────────────────────┘
```

---

## 5. Core schema changes

Create a single migration, e.g. `.framework/migrations/051_integration_broker.sql`, that is idempotent (`IF NOT EXISTS`, `DROP ... IF EXISTS`, `ON CONFLICT DO NOTHING`).

### 5.1 Restore and augment `public.integrations`

Use the archived original table as the base, then add `app_id` and `slug` if missing.

| Column | Type | Purpose |
|---|---|---|
| `id` | uuid PK | |
| `app_id` | uuid | Owner app (nullable for platform integrations) |
| `account_id` | uuid | Tenant scope |
| `slug` | text unique per (app_id, account_id) | URL-safe identifier used in `?slug=` |
| `name` | text | Display name |
| `description` | text | |
| `integration_type` | text not null | Semantic category: `webhook`, `oauth`, `api`, `scheduled_sync` |
| `provider` | text | Provider name: `stripe`, `kibo`, `make`, `segment`, etc. |
| `version` | text | Provider API version |
| `config` | jsonb | Non-secret settings: endpoints, event filter, retry policy, mapping hints, env_mapping for credential bootstrap |
| `credentials` | jsonb | Secrets map keyed by field name. Each entry: `{ source: 'value' | 'env_var', value: string }`. `source='value'` means the secret is stored in this field; `source='env_var'` means `value` is the env var name and the secret is read from the environment at runtime. |
| `metadata` | jsonb | Custom app metadata |
| `is_active` | boolean | |
| `is_configured` | boolean | True when required credentials are present |
| `is_system` | boolean | Platform-owned integrations |
| `ownership` | text | `tenant` / `system` |
| `created_by` | uuid | |
| `created_at` / `updated_at` | timestamptz | |

Unique key: `(app_id, account_id, slug)`.

### 5.2 Restore and augment `public.api_keys`

| Column | Type | Purpose |
|---|---|---|
| `id` | uuid PK | |
| `integration_id` | uuid | The integration this key is for |
| `app_id` | uuid | Optional app scope |
| `account_id` | uuid | Tenant scope |
| `name` | text | Display name |
| `key_prefix` | text | First N chars for lookups / UI. Plaintext. |
| `key_hash` | text unique | Salted slow hash (bcrypt/argon2id) of the full key. Raw key is returned to the caller only on creation. |
| `key_type` | text | `inbound`, `outbound`, `internal`, `cli` |
| `permissions` | jsonb | Array of allowed operations |
| `scopes` | text[] | Machine-readable scope strings |
| `rate_limit` | integer | Requests per window (window defined in config) |
| `is_active` | boolean | |
| `expires_at` | timestamptz | |
| `is_internal` | boolean | Framework-only keys |
| `machine_type` | text | `service`, `user`, `cli` |
| `metadata` | jsonb | |
| `created_by` / `created_at` / `updated_at` | | |

**Default rate limit:** 100 requests per 60-second window per key. Admins can override via `api_keys.config.rate_limit_window_seconds` and `api_keys.rate_limit`. `api_keys.config` should carry `{ "rate_limit_window_seconds": 60 }` by default.

### 5.3 Restore and augment `public.webhook_handlers`

| Column | Type | Purpose |
|---|---|---|
| `id` | uuid PK | |
| `app_id` | uuid | Owning app |
| `account_id` | uuid | Tenant scope |
| `name` | text | Handler slug used for dispatch |
| `function_name` | text | Netlify function path, e.g. `custom_portal-marketing-inbound` |
| `description` | text | |
| `events` | text[] | Event types this handler accepts (e.g. `charge.succeeded`) |
| `is_active` | boolean | |
| `is_deleted` | boolean | Soft delete |
| `deleted_at` | timestamptz | |
| `created_at` / `updated_at` | timestamptz | |

Unique key: `(app_id, account_id, name)`.

### 5.4 New: `public.webhook_deliveries`

Single retry/delivery ledger for inbound and outbound.

| Column | Type | Purpose |
|---|---|---|
| `id` | uuid PK | |
| `direction` | text not null | `inbound` or `outbound` |
| `integration_id` | uuid | |
| `api_key_id` | uuid | Inbound key or outbound credential key |
| `handler_name` | text | For inbound dispatch |
| `action_slug` | text | For outbound action |
| `record_id` | uuid | Spine record associated with outbound call |
| `external_id` | text | Provider-side idempotency key |
| `payload` | jsonb | Stored request body or normalized webhook payload |
| `status` | text | `pending`, `processing`, `delivered`, `failed`, `cancelled` |
| `attempt_count` | integer | |
| `max_attempts` | integer | Computed from integration config |
| `next_attempt_at` | timestamptz | |
| `last_error` | text | |
| `response_status` | integer | |
| `response_body` | jsonb | |
| `duration_ms` | integer | |
| `created_at` / `updated_at` | timestamptz | |

Indexes:
- `(status, next_attempt_at)` for scheduler retry polling.
- `(integration_id, external_id)` for idempotency.
- `(account_id, created_at)` for account-level observability.

**Default retry policy:**
- `max_attempts`: 3
- Strategy: exponential backoff, base 30s, max delay 1 hour, with jitter.
- Stored in `integrations.config.retry_policy` as `{ "strategy": "exponential", "base_ms": 30000, "max_attempts": 3, "max_delay_ms": 3600000, "jitter": true }`. Admins can override per integration.

### 5.5 System types and integrations seeded by core

The migration should seed a small set of system-owned records in `public.types` and `public.integrations`:

- **Type `webhook_event`** — generic inbound payload capture used by the built-in generic adapter. Scope `account`, fields: `provider`, `event`, `payload` (json), `headers` (json).
- **Integration `openai`** — `provider = 'openai'`, `integration_type = 'api'`, `is_system = true`, `app_id = null`. Used by `agent-runner.ts` and embedding functions. Credentials store the API key; `config` stores base URL, model defaults.
- **Integration `anthropic`** — same pattern for Anthropic if needed.
- **Webhook handler `generic-webhook`** — `function_name = '.framework/functions/adapters/generic-webhook-inbound'`, `events = []` (accepts all), `is_system = true`.

### 5.6 Existing tables to keep or remove

- **`api_key_usage_logs`**: restore from archive; broker writes here on every inbound key use.
- **`integration_routes`**: currently unused and not referenced by core code. **Drop** in favor of `webhook_deliveries` and `webhook_handlers`.
- **`actions` / `schedules` / `timers`**: keep; broker outbound is an `action`, retries are driven by `schedules`/`timers`.
- **`logs`**: primary observability sink; broker uses `emitLog`/`emitAudit`.

---

## 6. Core function changes

### 6.1 `/.framework/functions/integrations.ts`

- Update CRUD to use the richer schema (`provider`, `integration_type`, `is_configured`, etc.).
- Enforce `app_id` / `account_id` scoping.
- On create/update, derive `is_configured` from whether required credentials are present.
- Surface in admin UI.

### 6.2 `/.framework/functions/api-keys.ts`

- Update CRUD to use the richer schema.
- Generate `key_prefix` and `key_hash` on create; return the raw key **only once**.
- Validate `integration_id` / `app_id` / `account_id` consistency.
- Surface in admin UI.

### 6.3 `/.framework/functions/integration-routes.ts` (inbound)

Rewrite to be the single inbound gateway.

Flow:

1. Extract `x-api-key` and `?slug=` / `?integration=`.
2. Look up `api_keys` by prefix, verify hashed value.
3. Check `is_active`, `expires_at`, and `rate_limit` against `api_key_usage_logs`.
4. Write usage log row.
5. Load `integrations` by slug and verify it matches the key's `integration_id`.
6. Verify provider signature if `credentials.signing_secret` is present.
7. Resolve `event` from payload (provider-specific; adapter may help, but broker can use `config.event_path`).
8. Find active `webhook_handler` matching `(app_id, account_id, name)` and `events`.
9. Load adapter function via `webhook-registry`.
10. Call adapter with restricted context: `{ payload, integration, apiKey, accountId, appId, event, logger }`.
11. Insert `webhook_deliveries` row.
12. On success, call `admin-data` create/update with a machine principal built from the API key.
13. On failure, update `webhook_deliveries` with `status = 'pending'`, increment `attempt_count`, set `next_attempt_at`.
14. Emit logs/audit at every step.

The adapter must **not** receive `ctx.db`, `adminDb`, or any direct DB accessor.

### 6.4 `/.framework/functions/_shared/webhook-registry.ts`

- Keep dynamic import pattern.
- Validate that the exported function follows the `AdapterResult` contract.
- Catch adapter errors and return structured `{ error }` so the broker can decide retry policy.

### 6.5 `/.framework/functions/_shared/webhook-registration.ts`

- Update to insert into `webhook_handlers` with `app_id` and enforce the new unique key.
- Provide `registerWebhookHandler`, `deregisterWebhookHandler`, `isHandlerRegistered`.

### 6.6 `/.framework/functions/integration-outbound.ts` (new action)

Outbound surface. Exposed both as a Netlify function and registered as an `action`.

Flow:

1. Load `integration` by slug from action `config.integration_slug`.
2. Load outbound `api_key` associated with the integration.
3. Optionally load the source record via `admin-data` if `config.record_id` is provided.
4. Resolve outbound adapter function (action `config.adapter` or default generic adapter).
5. Call adapter with `{ record, integration, apiKey, accountId, appId, actionConfig }`.
6. Execute HTTP request with timeout.
7. Insert `webhook_deliveries` row with `direction = 'outbound'`.
8. If failure and retries remain, schedule retry via `schedules` or `timers`.
9. If success and `config.update_record` is true, call `admin-data` update.
10. Emit logs/audit.

### 6.7 `/.framework/functions/system-cron.ts`

Add a retry pass:

- Query `webhook_deliveries` where `status = 'pending' AND next_attempt_at <= now()`.
- For `inbound`: re-run `integration-routes` replay logic (same payload, same integration).
- For `outbound`: re-run `integration-outbound`.
- Respect `attempt_count < max_attempts`; otherwise mark `failed` and emit alert.

### 6.8 `/.framework/functions/admin-data.ts`

- Remove hardcoded Workbench lineage from `admin-data` (move to app-specific triggers/pipelines).
- Ensure it can be invoked in-process by the broker with a machine principal.
- Keep trigger engine firing (`fireCreateTriggers`, etc.).

### 6.9 `/.framework/functions/pipeline-runner.ts` and `agent-runner.ts`

- Ensure `integration-outbound` action can be invoked as a pipeline stage.
- Ensure AI agent tool calls can dispatch to the broker action when external calls are needed.

---

### 6.10 Admin UI additions

Add an **Integration Broker** section to the admin sidebar. The section contains three pages:

1. **Integrations**
   - List integrations per account with provider, type, configured status, active status.
   - Create/edit/delete integration. Admins enter `config` and `credentials` through form fields derived from a provider schema.
   - Each secret credential has a toggle: **Paste value** (`source: 'value'`) or **Environment variable** (`source: 'env_var'`). When env var is selected, the input stores the variable name; the runtime resolver reads `process.env[NAME]`. The UI masks the resolved value and shows which source is active.
2. **API Keys**
   - List/create/revoke machine keys scoped to an integration.
   - Show `key_prefix`, `key_type`, `rate_limit`, `expires_at`, `scopes`.
   - On creation, reveal the raw key exactly once.
3. **Deliveries**
   - List `webhook_deliveries` filtered by direction, integration, status, date range.
   - Show attempt count, next retry, response status, last error, payload preview.
   - Manual retry button for failed deliveries.

All three pages read from the broker tables directly via `/api/integrations`, `/api/api-keys`, and a new `/api/integration-deliveries` endpoint.

### 6.11 Built-in generic adapter

`.framework/functions/adapters/generic-webhook-inbound.ts` (or equivalent location) implements the fallback inbound adapter. It accepts any payload and returns a `webhook_event` record with the raw payload, provider, and event metadata. This gives admins a zero-code way to capture webhooks for debugging or later transformation. The handler is registered as a system `webhook_handler` named `generic-webhook`.

### 6.12 Core LLM integrations (`openai`, `anthropic`)

Core functions that call external LLM APIs must source credentials from the broker surface. The same rule applies to all integrations.

1. Seed a system `openai` integration and optionally an `anthropic` integration in `051_integration_broker.sql`.
2. Add a core helper, e.g. `resolveCredentials(ctx, integration, fieldName)`, that:
   - Reads `integrations.credentials[fieldName]`.
   - If `source === 'env_var'`, reads `process.env[credentials[fieldName].value]` at runtime.
   - If `source === 'value'`, returns `credentials[fieldName].value` directly.
   - Emits an audit log with the credential `source` (not the secret value) so the delivery record shows which integration and credential were used.
   - If the credential is missing from both DB and env, fails with a clear, auditable error.
3. Update `agent-runner.ts` to load the LLM integration + API key through `resolveCredentials`.
4. Later, update `embeddings.ts`, `kb.ts`, `cil-embeddings.ts`, `cil-graph.ts`, `cil-doc.ts`, and `cil-agent.ts` to use the same helper.
5. If an integration credential is missing from both DB and env, fail with a clear, auditable error.

This keeps env-based bootstrap available while making the DB the source of truth, ensuring every key is recorded and auditable.

## 7. Custom app contract

### 7.1 What a custom app seeds

In `custom/apps/<slug>/seed/`:

- `types.json` — record types the adapter produces (with full `design_schema`).
- `integrations.json` — default integration rows (credentials empty).
- `webhook_handlers.json` — adapter registrations.
- `actions.json` — outbound actions that wrap provider calls.
- `pipelines.json` / `triggers.json` — business logic after records are created.

All seeds must be account-aware and idempotent.

### 7.2 Inbound adapter contract

File path: `custom/apps/<slug>/functions/custom_<slug>-<provider>-inbound.ts`

Required export:

```ts
export async function adapt(
  payload: unknown,
  ctx: InboundAdapterContext
): Promise<AdapterResult>
```

`InboundAdapterContext`:

- `integration`: full `public.integrations` row
- `apiKey`: full `public.api_keys` row
- `accountId`: uuid
- `appId`: uuid
- `event`: string | null
- `logger`: `{ info, warn, error }`

`AdapterResult`:

- `type_slug`: string — must exist in `public.types`
- `data`: Record<string, unknown> — must match the type's `design_schema`
- `title?`: string
- `status?`: string
- `thread?`: { title, data }
- `links?`: Array<{ target_type, target_id, relation }>
- `external_id?`: string — idempotency key stored in `webhook_deliveries`
- `error?`: string — non-retryable; broker marks failed immediately
- `retryable?`: boolean — if true, broker may retry even when adapter returns an error

Rules:

- Adapters are **pure transforms**.
- No `adminDb`, `ctx.db`, or direct SQL.
- No hardcoded secrets.
- No creating runtime records.

### 7.3 Outbound adapter contract

File path: `custom/apps/<slug>/functions/custom_<slug>-<provider>-outbound.ts`

Required export:

```ts
export async function buildRequest(
  record: unknown,
  ctx: OutboundAdapterContext
): Promise<OutboundRequest>
```

`OutboundAdapterContext`:

- `integration`: full `public.integrations` row
- `apiKey`: full `public.api_keys` row
- `accountId`: uuid
- `appId`: uuid
- `actionConfig`: jsonb from the `action` row

`OutboundRequest`:

- `url`: string
- `method`: `GET` | `POST` | `PUT` | `PATCH` | `DELETE`
- `headers?`: Record<string, string>
- `body?`: unknown
- `external_id?`: string — idempotency key

The broker performs the actual HTTP call, logs it, and handles retries.

### 7.4 What custom apps must stop doing

- Delete `custom_xxx-signal.ts` wrappers that insert `items` directly.
- Delete the Cortex `admin-data` shadow implementation.
- Stop using `adminDb` in MCP tools to create/update runtime records.
- Stop hardcoding provider credentials in source files. Env vars may be used as a bootstrap source for system integrations, but the active value must be recorded in `integrations.credentials` or `api_keys.key_hash` and never checked into the repo.

---

## 8. Scenario mapping

| Scenario | Direction | Integration | Handler / Action | Record types | Notes |
|---|---|---|---|---|---|
| Spine marketing signals | Inbound | `spine-marketing` | `custom_portal-marketing-inbound` | `marketing_touch` | Trigger/pipeline creates `funnel_signal`. |
| Spine install signals | Inbound | `spine-install` | `custom_portal-install-inbound` | `spine_instance`, `funnel_signal` | Replaces `custom_stitch-identity.ts` and `custom_anonymous-sessions.ts`. |
| Stripe — checkout | Inbound | `stripe` | `custom_portal-stripe-inbound` or `custom_cortex-stripe-inbound` | `payment_event` | Verify signature from `credentials.signing_secret`. |
| Stripe — transaction updates | Inbound | `stripe` | same | `payment_event` | Filter by `events` array. |
| Kibo-commerce.com | Inbound + outbound | `kibo` | `custom_cortex-kibo-inbound`, `custom_cortex-kibo-outbound` | `order`, `customer`, `product` | App defines types and mapping. |
| Make.com | Inbound + outbound | `make` | `custom_cortex-make-inbound`, `custom_cortex-make-outbound` | `make_scenario_run` | Inbound: Make calls Spine. Outbound: Spine triggers Make scenario. |
| Spine AI Agent | Outbound | varies per tool | `integration-outbound` action | N/A | Agent tool calls broker action instead of direct HTTP; broker returns result to agent. |

---

## 9. Security and Spine Way compliance

| Requirement | Implementation |
|---|---|
| Broker is the only gate | All external-facing endpoints route through `integration-routes` (inbound) and `integration-outbound` (outbound). |
| `admin-data` is the only runtime CRUD surface | Broker calls `admin-data` in-process. Custom adapters never receive DB access. |
| Credentials in DB / env | `integrations.credentials` stores secrets or env var references (`source: 'value' | 'env_var'`). `api_keys.key_hash` stores hashed inbound keys. `config` is non-secret. Developers choose per credential whether to paste the value or reference an env var. |
| RLS | `api_keys`, `integrations`, `webhook_handlers`, `webhook_deliveries` have tenant-scoped policies. |
| Audit logging | `emitLog` / `emitAudit` on every step. Each log entry sets `source_type = 'integration'`, `source_id = integration_id`, and includes `api_key_id`, `handler_name`, `action_slug`, and `webhook_delivery_id` in `metadata`. `api_key_usage_logs` tracks key usage; `webhook_deliveries` tracks delivery lifecycle. |
| Rate limiting | `api_keys.rate_limit` + `api_key_usage_logs` window check. |
| Retry limits | `webhook_deliveries.attempt_count`, `max_attempts`, `next_attempt_at`. |
| Idempotency | `webhook_deliveries.external_id` + integration-scoped uniqueness. |
| MCP compliance | MCP tools call broker actions or `admin-data`; no direct `adminDb` writes. |

---

## 10. Rollout plan

### Phase 1 — Schema and core broker (no custom changes)

1. Create `051_integration_broker.sql` restoring/augmenting `api_keys`, `integrations`, `webhook_handlers`, adding `webhook_deliveries`, dropping `integration_routes`.
2. Update `integrations.ts` and `api-keys.ts` CRUD.
3. Rewrite `integration-routes.ts` for inbound.
4. Create `integration-outbound.ts` action.
5. Update `webhook-registry.ts` and `webhook-registration.ts` to enforce the new contract.
6. Update `system-cron.ts` for retry polling.
7. Write unit/integration tests that exercise inbound and outbound flows with a test adapter.

### Phase 2 — Remove core/custom boundary violations

1. Remove the Cortex `functions/admin-data.ts` shadow.
2. Remove or deprecate `custom_funnel-signal.ts`, `custom_stitch-identity.ts`, `custom_anonymous-sessions.ts`.
3. Replace them with broker-backed adapters in `custom/apps/portal/`.
4. Add `integrations`, `webhook_handlers`, `types`, `actions` seeds to `portal`.

### Phase 3 — Provider adapters

1. Add `custom_cortex-stripe-inbound`, `custom_cortex-kibo-inbound/outbound`, `custom_cortex-make-inbound/outbound`.
2. Seed corresponding types, integrations, webhook handlers, actions, and pipelines.
3. Add Stripe webhook signature verification as an optional core helper if reusable.

### Phase 4 — AI agent wiring

1. Identify every AI agent tool that currently makes an external HTTP call.
2. Convert each to call the `integration-outbound` action or a provider-specific outbound action.
3. Update `agent-runner.ts` to resolve broker actions.

### Phase 5 — MCP cleanup

1. Audit all MCP tools for direct `adminDb` usage on runtime records.
2. Convert them to use `admin-data` for reads/writes and broker actions for external calls.
3. Add MCP-specific rate-limit/permission checks if not already present.

### Phase 6 — Admin UI and observability

1. Restore `IntegrationsPage` and `APIKeysPage`.
2. Add `DeliveriesPage` showing `webhook_deliveries` status, retries, and response bodies.
3. Add filter by integration, direction, status.

### Phase 7 — Migration of live data

1. If production has rows in the simplified `api_keys` / `integrations`, write a data migration that moves `config` blobs into the richer columns where possible.
2. Mark legacy direct-DB custom functions as deprecated and remove after cutover.

---

## 11. Risks and mitigations

| Risk | Mitigation |
|---|---|
| Active schema/code mismatch is large | Phase 1 focuses only on core; do not touch custom apps until core tests pass. |
| Adapters may still try to use `adminDb` | Enforce at code review; provide lint rule or runtime context that omits DB accessors. |
| Retry scheduler becomes noisy | Cap `max_attempts` per integration config; alert after final failure; use exponential backoff with jitter. |
| Secrets in `credentials` jsonb | Consider encryption at application layer before storing; at minimum, never log `credentials`. |
| Rate-limit window logic | Keep it simple: count `api_key_usage_logs` rows in the last N minutes. Upgrade to Redis/counter if needed later. |
| Multiple apps want the same handler name | Enforce unique key `(app_id, account_id, name)`. Apps namespace their handlers by slug. |
| Existing custom `admin-data` callers break | Coordinate Phase 2 with testing in a staging tenant. |

---

## 12. Acceptance criteria

- [ ] Inbound webhook call with a valid API key creates a record via `admin-data` and logs every step.
- [ ] Inbound webhook call with an invalid or expired key is rejected and logged.
- [ ] Rate-limited key is rejected after threshold.
- [ ] Failed inbound adapter is retried up to `max_attempts` and then marked `failed`.
- [ ] Outbound action executes an HTTP request, logs request/response, and retries on failure.
- [ ] Custom adapter never imports `adminDb` or `ctx.db`.
- [ ] `custom_funnel-signal.ts`, `custom_stitch-identity.ts`, and Cortex `admin-data.ts` are removed or deprecated.
- [ ] Stripe, Kibo, Make, marketing, and install scenarios have working seeds and adapters.
- [ ] AI agent external tool calls go through broker actions.
- [ ] MCP tools do not perform direct runtime DB CRUD.
- [ ] Admin UI shows integrations, API keys, and delivery status.

---

## 13. Test plan

Use the repo's existing test framework (e.g. Vitest/Jest) and existing Supabase test fixtures. All new core code must be unit tested; inbound/outbound flows must be integration tested end-to-end with the actual `integration-routes` and `integration-outbound` functions.

### 13.1 Unit tests

| Test | What to assert |
|---|---|
| `resolveCredentials` — value source | Returns stored secret when `source === 'value'`. |
| `resolveCredentials` — env source | Returns `process.env[envName]` when `source === 'env_var'`. Logs `source: 'env_var'`. |
| `resolveCredentials` — missing | Throws clear, auditable error and emits a log when neither DB nor env has the credential. |
| API key validation — valid | Matching prefix and hash succeeds; usage log row inserted. |
| API key validation — invalid prefix | Returns 401 and logs rejection. No usage log with `success=true`. |
| API key validation — expired | Expired `expires_at` returns 401 and logs rejection. |
| API key validation — rate limit | After 100 requests in 60s, 101st request returns 429 and logs rejection. |
| Integration resolution by slug | `?slug=stripe` resolves the correct `app_id`/`account_id`-scoped integration. |
| Handler dispatch contract | `webhook-registry` loads adapter, calls `adapt()`, and returns `AdapterResult` shape. |
| Handler dispatch — missing export | Returns structured error; broker marks delivery `failed` (non-retryable). |
| Retry scheduling | Given `attempt_count=1`, `next_attempt_at` is computed as ~60s later with jitter. |
| Retry exhaustion | After 3 failed attempts, status becomes `failed`; no further `next_attempt_at`. |

### 13.2 Integration tests — inbound flow

For each test, seed:

- A test account.
- A test app with a type (e.g. `webhook_event` or `payment_event`).
- An `integration` row with `provider=test`, `slug=test-webhook`.
- An `api_key` row with a generated raw key and valid hash.
- A `webhook_handler` row pointing to a test adapter function.

| Scenario | Steps | Expected outcome |
|---|---|---|
| Successful inbound webhook | POST `/.netlify/functions/integration-routes?slug=test-webhook` with valid `x-api-key`. | 200/202; record created via `admin-data`; `webhook_deliveries.status = 'delivered'`; logs for auth, dispatch, admin-data. |
| Invalid API key | Same POST with bad key. | 401; no record created; `api_key_usage_logs` row with `success=false`. |
| Expired API key | POST with key where `expires_at` is in the past. | 401; rejection logged. |
| Rate-limited key | Fire 101 requests in 60s. | First 100 succeed (or 202); 101st returns 429; usage log shows the blocked call. |
| Invalid provider signature | POST with `config.signature_header` configured and wrong signature. | 400; no record; delivery status `failed`. |
| Adapter returns non-retryable error | Adapter returns `{ error: 'bad payload' }`. | Delivery status `failed`; no retry scheduled. |
| Adapter throws / retryable | Adapter throws. | `status = 'pending'`, `attempt_count = 1`, `next_attempt_at` in future; `system-cron` retry picks it up. |
| Retry exhaustion | Adapter fails 3 times. | After 3rd attempt, `status = 'failed'`; alert log emitted. |
| Idempotency | Same `external_id` sent twice. | Second request resolves to existing delivery; no duplicate record. |

### 13.3 Integration tests — outbound flow

Seed:

- A test `action` row with `handler = 'integration-outbound'` and `config.integration_slug`.
- An `integration` row with `provider=test-outbound`.
- An outbound `api_key`.
- A source record (e.g. an `item`).

| Scenario | Steps | Expected outcome |
|---|---|---|
| Successful outbound call | Trigger pipeline/action; adapter builds request; external server returns 200. | Record updated if configured; `webhook_deliveries.status = 'delivered'`; `outbound_requests` log present. |
| Outbound timeout/5xx | External server returns 500. | Delivery status `pending`; retry scheduled up to `max_attempts`. |
| Missing outbound credential | Credential absent from DB and env. | Clear error; status `failed`; no external call attempted. |
| Env-var credential | `source='env_var'` with env set. | Call succeeds; audit log shows `source: 'env_var'`. |
| Outbound via pipeline stage | Pipeline calls `integration-outbound` action. | Same success path as direct action trigger. |
| Outbound via AI agent tool | Agent tool invokes broker action. | External call executed; result returned to agent. |

### 13.4 Schema and RLS tests

| Test | What to assert |
|---|---|
| Multi-tenant handler names | Account A can register `stripe`; account B can also register `stripe` under the same app. Unique key `(app_id, account_id, name)` allows this. |
| RLS isolation | Querying `integrations`, `api_keys`, or `webhook_deliveries` from a different account returns no rows. |
| Unique API key hash | Two keys cannot have the same `key_hash`. |
| Soft-deleted handler | `is_deleted=true` handlers are not dispatched. |

### 13.5 Admin UI tests

| Test | What to assert |
|---|---|
| Create integration | Form submits; row created with `provider`, `slug`, `config`. |
| Credential toggle | Selecting **Environment variable** stores `source: 'env_var'` and `value: 'VAR_NAME'`. |
| Create API key | Clicking create reveals raw key once; DB stores `key_prefix` + `key_hash`. |
| Revoke API key | Setting `is_active=false` rejects subsequent requests. |
| Deliveries page | Filter by direction, status, integration; manual retry button re-queues a failed delivery. |

### 13.6 Custom-app contract tests

| Test | What to assert |
|---|---|
| Sample adapter purity | A sample inbound adapter does not import `adminDb` or `ctx.db`. Lint or static check preferred. |
| Adapter result shape | Invalid `AdapterResult` (e.g. missing `type_slug`) is rejected by the broker and returns 400. |
| Outbound adapter shape | `buildRequest` returns `{ url, method, headers?, body? }`; missing required fields rejected. |

### 13.7 Regression / replacement tests

| Test | What to assert |
|---|---|
| Marketing signal parity | A POST that previously hit `custom_funnel-signal.ts` now hits `integration-routes` and creates the same `funnel_signal` record. |
| Install signal parity | A POST that previously hit `custom_stitch-identity.ts` now creates the same `spine_instance` / `funnel_signal` records. |
| Cortex admin-data shadow removed | `custom/apps/cortex/functions/admin-data.ts` no longer exists; existing callers use the broker or `/api/admin-data`. |
| MCP no direct DB writes | MCP tools that previously wrote runtime records now call broker actions or `/api/admin-data`. |

### 13.8 Performance / load tests

| Test | What to assert |
|---|---|
| Rate limit under load | 1,000 concurrent requests do not crash; over-limit requests return 429 quickly. |
| Retry scheduler under load | 10,000 pending `webhook_deliveries` rows are processed by `system-cron` without OOM or duplicate retries. |

### 13.9 Test fixtures and helpers

Add shared test helpers:

- `createTestIntegration({ provider, slug, config, credentials })`
- `createTestApiKey({ integrationId, rateLimit, expiresAt })`
- `createTestWebhookHandler({ appId, name, functionName, events })`
- `callInboundWebhook({ slug, apiKey, body, headers })`
- `callOutboundAction({ actionSlug, recordId })`
- `waitForDeliveryStatus({ deliveryId, status, timeout })`

### 13.10 Test data cleanup

- Use transactions or test account isolation where possible.
- Mark test rows with `is_system=false` and a known test `account_id` for easy teardown.
- Never use production credentials in tests; use `source='value'` with fake tokens or `source='env_var'` pointing to test env vars.

---

## 14. Decision log

Decisions captured from review so they do not need to be revisited.

| Topic | Decision | Rationale |
|---|---|---|
| **API key storage** | Store `key_prefix` plaintext and `key_hash` as a salted slow hash (bcrypt/argon2id). The raw key is returned only once on creation. | Hashing is safer than encrypted plaintext and avoids key-management overhead. HMAC is for signed tokens, not random API keys. Lookup by prefix is standard. |
| **Rate limits** | Default: 100 requests per 60-second window per API key. Admins override via `api_keys.rate_limit` and `api_keys.config.rate_limit_window_seconds`. | Simple, predictable, and configurable per key. Can be tightened later with a counter service. |
| **Retry policy** | Default: 3 attempts, exponential backoff, base 30s, max delay 1 hour, with jitter. Stored in `integrations.config.retry_policy`; admins override per integration. | Gives reliability without hammering external services. Policy is data-driven so it can be tuned in the admin UI. |
| **Admin UI** | Add an **Integration Broker** section to the admin sidebar with **Integrations**, **API Keys**, and **Deliveries** pages. | Operators need visibility into connections, credentials, and delivery status. |
| **Logging** | Every broker interaction is logged. `logs.source_type = 'integration'`, `logs.source_id = integration_id`, and `metadata` includes `api_key_id`, `handler_name`, `action_slug`, `webhook_delivery_id`. | Admin Data already logs runtime interactions; broker interactions are just another category of runtime activity. |
| **Outbound adapter location** | Adapters live in `custom/apps/<slug>/functions/` alongside the app that owns them. | Keeps adapter ownership aligned with the app that ships the record types. |
| **Built-in generic adapter** | Yes. `.framework` ships a generic pass-through adapter that creates a `webhook_event` item for debugging and ad-hoc capture. | Core provides the generic mechanism; custom apps do not need to write a handler for every raw payload. |
| **Encryption of credentials** | Deferred to a later phase. The schema stores secrets in `integrations.credentials` and `api_keys.key_hash`; they are never logged, but not application-encrypted yet. | Documented and scoped for a future hardening pass. |
| **Credential source** | Each credential in `integrations.credentials` has a `source` toggle: `'value'` (paste the secret) or `'env_var'` (store the env var name). Runtime resolves the secret accordingly. This applies to all integrations, including `openai` and `anthropic`. | Admins choose per secret whether it lives in the DB or the environment. The DB is still the source of truth for *which* secret/reference to use. |

## 14. Remaining open questions

All design questions have been resolved. See §13 Decision log.

**Confirmed migration prefix:** `51_*` — e.g. `.framework/migrations/051_integration_broker.sql`.

**Deferred work:**
- Application-level encryption of `integrations.credentials` and `api_keys.key_hash` is out of scope for Phase 1. It is recorded as a future hardening item.

---

## 15. Related files

- `.framework/migrations/001_schema.sql` (current simplified schema)
- `.framework/migrations/archive/001_schema_original.sql` (richer original schema)
- `.framework/migrations/archive/014_webhook_registry.sql`
- `.framework/functions/integration-routes.ts`
- `.framework/functions/api-keys.ts`
- `.framework/functions/integrations.ts`
- `.framework/functions/_shared/webhook-registry.ts`
- `.framework/functions/_shared/webhook-registration.ts`
- `.framework/functions/admin-data.ts`
- `.framework/functions/_shared/audit.ts`
- `.framework/functions/pipeline-runner.ts`
- `.framework/functions/agent-runner.ts`
- `custom/apps/portal/functions/custom_funnel-signal.ts`
- `custom/apps/portal/functions/custom_stitch-identity.ts`
- `custom/apps/cortex/functions/admin-data.ts`
