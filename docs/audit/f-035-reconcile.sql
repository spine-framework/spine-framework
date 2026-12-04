-- F-035 reconcile script: APPLIED 2026-10-26 to Supabase project jyanuujwuuxhklpusssy (Spine IA dev),
-- schema public. Parts A, B and C all ran via the Supabase MCP execute_sql tool and every post-check
-- passed: 9 cron functions present, send_email action = 1, transactional-email integration = 1,
-- ledger tail now reads 062_answeronce, 062_send_email, 063_answeronce, 064-068, 069.
-- Principle (agreed): the live database is the working reference (Demo mgkurpvwupxvwkujqjqc and
-- Answer Once civwbyzxmnxxtaokxzxq verified 2026-10-26 to carry all of these objects; AO's ledger
-- is the clean reference — Demo's own ledger is also missing 068 despite having the functions).
-- Align the ledger and repo to what is LIVE; add only what is explicitly approved.
--
-- `migrate` reads BOTH .framework/migrations and custom/migrations (sorted), so the ledger must
-- be judged against both. Seven files are unrecorded:
--   LIVE in final form (verified read-only 2026-10-26): 064, 065, 066, 067  -> PART A, ledger rows only.
--   NOT LIVE: 068 (all 9 cron functions missing), framework 062_send_email_action (no 'send_email'
--             actions row), custom 063_answeronce_transactional_email (no 'transactional-email'
--             integrations row; this DB has only generic-http and openai).
-- Already recorded and left alone: custom/migrations/062_answeronce_record_permissions.sql.
-- Note: two files share the prefix 062 (framework send_email vs custom answeronce); filenames differ,
-- so the unique ledger key does not collide, but migrate's sort order interleaves them.
--
-- Pick parts independently. Each part is its own transaction.
--   PART A: recommended now, zero schema/data change (ledger only).
--   PART B: needed for the 30-day log retention (cleanup_old_logs) and for system-cron to stop
--           failing on missing RPCs. Additive; schedules/timers/alerts have 0 rows so nothing fires.
--   PART C: only if you want the send_email action and the transactional-email integration seeded
--           (Answer Once email). Inert until RESEND_API_KEY is set. Not needed for Demo/AO to run today.

-- =====================================================================
-- PART A: record 064-067 as applied (their effects are already live)
-- =====================================================================
BEGIN;
INSERT INTO public._spine_migrations (filename) VALUES
  ('064_episode_leases.sql'),
  ('065_execution_tables_updated_at.sql'),
  ('066_episode_steal_thread_merge.sql'),
  ('067_episode_lease_stale_steal.sql')
ON CONFLICT (filename) DO NOTHING;
SELECT count(*) AS part_a_ledger_rows FROM public._spine_migrations WHERE filename IN
  ('064_episode_leases.sql','065_execution_tables_updated_at.sql',
   '066_episode_steal_thread_merge.sql','067_episode_lease_stale_steal.sql');   -- expect 4
COMMIT;

-- =====================================================================
-- PART B: 068_cron_schedule_timer_rpcs.sql (verbatim) + ledger row
-- =====================================================================
BEGIN;
-- Migration 068: bootstrap the RPCs system-cron expects
--
-- system-cron calls nine Postgres functions that were documented as
-- "bootstrapped by framework migrations" but never created — every tick
-- hard-failed on get_due_schedules with
--   "Could not find the function public.get_due_schedules(p_now) in the
--    schema cache"
-- This migration creates the missing RPCs against the existing
-- schedules / timers / schedule_executions / pipeline_executions / logs
-- tables.
--
-- Honest limits (the tables are half-designed — schedules has no
-- config/delegated_scopes columns and there is no cron-expression
-- evaluator in the DB):
--   * get_due_schedules returns delegated_scopes=NULL and config='{}'
--     (the cron handler already tolerates both).
--   * update_schedule_after_run reschedules only the every-N-minutes
--     cron form ('*/N * * * *'); anything else gets next_run_at=NULL so
--     a schedule can never re-fire every tick forever.
--   * update_timer_after_run reschedules when
--     config->>'interval_minutes' is a positive number, else NULL.

-- CIL[BEGIN stable_id="~/.framework/migrations/068_cron_schedule_timer_rpcs.sql:module:migration" type="migration" identity="cron-schedule-timer-rpcs" parent="~/.framework/migrations/068_cron_schedule_timer_rpcs.sql"]
-- CIL[DOC-MACRO purpose="Create the nine Postgres RPCs system-cron invokes for schedules, timers, threshold metrics and log cleanup"]
-- CIL[DOC-RESPONSIBILITY responsibility="Provide get_due_schedules, validate_schedule_creator, update_schedule_after_run, get_due_timers, update_timer_after_run, get_error_rate, get_latency_percentiles, get_pipeline_stats, cleanup_old_logs"]
-- CIL[DOC-CONTEXT module="system-cron" layer="schema" related_files=".framework/functions/system-cron.ts"]
-- CIL[DOC-CONTRACT inputs="timestamptz/uuid/bool/int params per function" outputs="setof rows or scalars matching the shapes system-cron reads" errors="none — SECURITY DEFINER, stable where read-only" side_effects="update_schedule_after_run/update_timer_after_run mutate schedule/timer rows; cleanup_old_logs deletes old logs"]
-- CIL[DOC-MICRO logic_summary="Simple SELECT/UPDATE/DELETE implementations; cron reschedule limited to '*/N * * * *', timers honor config->>'interval_minutes', everything else next_*=NULL to prevent infinite re-fire" notable_decisions="No speculative cron parser — a NULL next_run_at is a safe one-shot stop until the feature gets a real scheduler model"]
-- CIL[DOC-CONFIDENCE pass="first" score="0.9" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-AUDIENCE audience="system-admin"]
-- CIL[END stable_id="~/.framework/migrations/068_cron_schedule_timer_rpcs.sql:module:migration"]

-- ── schedules ─────────────────────────────────────────────────────────

CREATE OR REPLACE FUNCTION public.get_due_schedules(p_now timestamptz)
RETURNS TABLE (
  schedule_id uuid,
  action_id uuid,
  account_id uuid,
  machine_principal_id uuid,
  delegated_scopes jsonb,
  config jsonb
)
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT
    s.id,
    s.action_id,
    s.account_id,
    s.machine_principal_id,
    NULL::jsonb,
    '{}'::jsonb
  FROM public.schedules s
  WHERE s.is_active
    AND s.next_run_at IS NOT NULL
    AND s.next_run_at <= p_now
$$;

CREATE OR REPLACE FUNCTION public.validate_schedule_creator(p_schedule_id uuid)
RETURNS TABLE (is_valid boolean, error_message text)
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT
    EXISTS (
      SELECT 1 FROM public.schedules s
      WHERE s.id = p_schedule_id AND s.is_active
    ),
    CASE
      WHEN NOT EXISTS (SELECT 1 FROM public.schedules s WHERE s.id = p_schedule_id)
        THEN 'schedule not found'
      WHEN NOT EXISTS (SELECT 1 FROM public.schedules s WHERE s.id = p_schedule_id AND s.is_active)
        THEN 'schedule is not active'
      ELSE NULL
    END
$$;

CREATE OR REPLACE FUNCTION public.update_schedule_after_run(
  p_schedule_id uuid,
  p_success boolean,
  p_error_message text
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_cron text;
  v_minutes integer;
BEGIN
  SELECT cron_expression INTO v_cron FROM public.schedules WHERE id = p_schedule_id;

  -- Only the every-N-minutes form is reschedulable here; a full cron
  -- evaluator does not exist in the DB. Anything else becomes a
  -- one-shot (NULL next_run_at) rather than re-firing every tick.
  v_minutes := NULL;
  IF v_cron ~ '^\*/(\d+) \* \* \* \*$' THEN
    v_minutes := substring(v_cron FROM '^\*/(\d+)')::integer;
  END IF;

  UPDATE public.schedules
  SET
    last_run_at = now(),
    next_run_at = CASE
      WHEN v_minutes IS NOT NULL THEN now() + make_interval(mins => v_minutes)
      ELSE NULL
    END,
    updated_at = now()
  WHERE id = p_schedule_id;
END;
$$;

-- ── timers ────────────────────────────────────────────────────────────

CREATE OR REPLACE FUNCTION public.get_due_timers(p_now timestamptz)
RETURNS TABLE (
  timer_id uuid,
  pipeline_id uuid,
  account_id uuid,
  app_id uuid,
  name text,
  execution_count integer,
  created_by uuid
)
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT
    t.id,
    t.pipeline_id,
    t.account_id,
    t.app_id,
    t.name,
    COALESCE(t.execution_count, 0),
    t.created_by
  FROM public.timers t
  WHERE t.is_active
    AND t.pipeline_id IS NOT NULL
    AND t.next_execution IS NOT NULL
    AND t.next_execution <= p_now
$$;

CREATE OR REPLACE FUNCTION public.update_timer_after_run(
  p_timer_id uuid,
  p_success boolean,
  p_error_message text
)
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_interval numeric;
BEGIN
  SELECT CASE
    WHEN config->>'interval_minutes' ~ '^\d+(\.\d+)?$'
      THEN (config->>'interval_minutes')::numeric
    ELSE NULL
  END INTO v_interval
  FROM public.timers WHERE id = p_timer_id;

  UPDATE public.timers
  SET
    last_execution = now(),
    execution_count = COALESCE(execution_count, 0) + 1,
    success_count = COALESCE(success_count, 0) + CASE WHEN p_success THEN 1 ELSE 0 END,
    failure_count = COALESCE(failure_count, 0) + CASE WHEN p_success THEN 0 ELSE 1 END,
    next_execution = CASE
      WHEN v_interval IS NOT NULL AND v_interval > 0
        THEN now() + make_interval(mins => v_interval::double precision)
      ELSE NULL
    END,
    updated_at = now()
  WHERE id = p_timer_id;
END;
$$;

-- ── threshold metrics ─────────────────────────────────────────────────

CREATE OR REPLACE FUNCTION public.get_error_rate(p_window_minutes integer)
RETURNS TABLE (error_rate numeric)
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT CASE WHEN count(*) = 0 THEN 0
    ELSE round(count(*) FILTER (WHERE outcome = 'failure' OR level = 'error')::numeric * 100 / count(*), 2)
  END
  FROM public.logs
  WHERE created_at >= now() - make_interval(mins => p_window_minutes)
$$;

CREATE OR REPLACE FUNCTION public.get_latency_percentiles(p_window_minutes integer)
RETURNS TABLE (p50 numeric, p95 numeric, p99 numeric)
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT
    percentile_cont(0.50) WITHIN GROUP (ORDER BY duration_ms)::numeric,
    percentile_cont(0.95) WITHIN GROUP (ORDER BY duration_ms)::numeric,
    percentile_cont(0.99) WITHIN GROUP (ORDER BY duration_ms)::numeric
  FROM public.logs
  WHERE created_at >= now() - make_interval(mins => p_window_minutes)
    AND duration_ms IS NOT NULL
$$;

CREATE OR REPLACE FUNCTION public.get_pipeline_stats(p_window_minutes integer)
RETURNS TABLE (total_success bigint, total_failure bigint)
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT
    count(*) FILTER (WHERE status = 'completed'),
    count(*) FILTER (WHERE status = 'failed')
  FROM public.pipeline_executions
  WHERE created_at >= now() - make_interval(mins => p_window_minutes)
$$;

-- ── log retention ─────────────────────────────────────────────────────

CREATE OR REPLACE FUNCTION public.cleanup_old_logs(p_retention_days integer DEFAULT 90)
RETURNS TABLE (deleted_count bigint)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  RETURN QUERY
  WITH deleted AS (
    DELETE FROM public.logs
    WHERE created_at < now() - make_interval(days => p_retention_days)
    RETURNING 1
  )
  SELECT count(*) FROM deleted;
END;
$$;

INSERT INTO public._spine_migrations (filename) VALUES ('068_cron_schedule_timer_rpcs.sql')
ON CONFLICT (filename) DO NOTHING;
SELECT count(*) AS cron_functions_present FROM pg_proc
 WHERE pronamespace = 'public'::regnamespace AND proname IN
 ('get_due_schedules','validate_schedule_creator','update_schedule_after_run','get_due_timers',
  'update_timer_after_run','get_error_rate','get_latency_percentiles','get_pipeline_stats','cleanup_old_logs');  -- expect 9
COMMIT;

-- =====================================================================
-- PART C (OPTIONAL): framework 062_send_email_action + custom 063_answeronce_transactional_email
-- =====================================================================
BEGIN;
-- ----- .framework/migrations/062_send_email_action.sql (verbatim) -----
-- Seeds the send_email pipeline action. send_email resolves recipients
-- (literal emails, person UUIDs, 'role:<slug>', or entity handles
-- 'owner'/'watchers'/'self') and sends through an outbound integration
-- (default slug 'transactional-email', e.g. Resend). No-op when the
-- integration is not configured.

INSERT INTO public.actions (slug, name, description, handler, handler_module, ownership, is_system, is_active)
SELECT 'send_email', 'Send Email', 'Core pipeline stage: send email to resolved recipients via an outbound email integration.', 'send_email', 'functions', 'platform', true, true
WHERE NOT EXISTS (SELECT 1 FROM public.actions WHERE slug = 'send_email');

-- ----- custom/migrations/063_answeronce_transactional_email.sql (verbatim) -----
-- Migration 063: Answer Once transactional-email integration (Resend)
-- Seeds a global (account_id NULL, app_id NULL) integrations row so every
-- account resolves it via the null-account fallback in executeOutbound —
-- the same shape as the built-in openai / generic-http system integrations.
-- The row is active but inert until RESEND_API_KEY exists in the environment:
-- send_email skips on credential errors and invites.ts catches outbound
-- failures, so installs without a key see zero behavioral change.
-- Unique key (app_id, account_id, slug) cannot dedupe NULL rows, so
-- idempotency is enforced by the explicit WHERE NOT EXISTS guard.

INSERT INTO public.integrations
  (app_id, account_id, type_id, slug, name, description, provider,
   integration_type, version, config, credentials, metadata,
   is_active, is_system, is_configured, ownership)
SELECT
  NULL, NULL, NULL,
  'transactional-email',
  'Transactional Email (Resend)',
  'Outbound transactional email for invitations and notifications via Resend. Set RESEND_API_KEY (and optionally EMAIL_FROM) to activate.',
  'resend',
  'api',
  'v1',
  '{
    "outbound_adapter": "adapters/resend-outbound",
    "api_url": "https://api.resend.com/emails",
    "retry_policy": { "max_attempts": 3 },
    "templates": {
      "invite": {
        "subject": "You are invited to join {{account_name}}",
        "html": "<p>Hi {{to_name}},</p><p>You have been invited to join <strong>{{account_name}}</strong>.</p><p><a href=\"{{invite_url}}\">Accept your invitation</a></p><p>This link expires {{expires_at}}. If the button does not work, paste this into your browser:<br>{{invite_url}}</p>"
      },
      "ticket_reply": {
        "subject": "New reply on your support ticket",
        "html": "<p>{{record.data.author_name}} from support replied to your ticket:</p><blockquote style=\"border-left:3px solid #ccc;padding-left:12px;color:#444\">{{record.content}}</blockquote><p>Sign in to Answer Once to read the full thread and reply.</p>",
        "text": "{{record.data.author_name}} from support replied to your ticket:\n\n{{record.content}}\n\nSign in to Answer Once to read the full thread and reply."
      }
    }
  }'::jsonb,
  '{ "api_token": { "source": "env_var", "value": "RESEND_API_KEY" } }'::jsonb,
  '{}'::jsonb,
  true, false, true, 'system'
WHERE NOT EXISTS (
  SELECT 1 FROM public.integrations
  WHERE slug = 'transactional-email' AND account_id IS NULL AND app_id IS NULL
);

INSERT INTO public._spine_migrations (filename) VALUES
  ('062_send_email_action.sql'),
  ('063_answeronce_transactional_email.sql')
ON CONFLICT (filename) DO NOTHING;
SELECT (SELECT count(*) FROM public.actions WHERE slug = 'send_email') AS send_email_actions,       -- expect 1
       (SELECT count(*) FROM public.integrations WHERE slug = 'transactional-email') AS email_integrations;  -- expect 1
COMMIT;

-- Rollback notes:
--   Part A: DELETE FROM public._spine_migrations WHERE filename IN (<the four names>);
--   Part B: DROP FUNCTION public.get_due_schedules(timestamptz), public.validate_schedule_creator(uuid),
--     public.update_schedule_after_run(uuid, boolean, text), public.get_due_timers(timestamptz),
--     public.update_timer_after_run(uuid, boolean, text), public.get_error_rate(integer),
--     public.get_latency_percentiles(integer), public.get_pipeline_stats(integer),
--     public.cleanup_old_logs(integer); then delete the 068 ledger row.
--   Part C: DELETE FROM public.integrations WHERE slug = 'transactional-email' AND account_id IS NULL;
--     DELETE FROM public.actions WHERE slug = 'send_email' (only if no pipeline stage uses it); delete both ledger rows.
