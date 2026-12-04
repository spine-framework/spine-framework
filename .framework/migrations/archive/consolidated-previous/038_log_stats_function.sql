-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/038_log_stats_function.sql:log_stats_function:file" type="file" identity="log_stats_function" parent="~/.framework/migrations/archive/consolidated-previous/038_log_stats_function.sql"]
-- Migration: add a DB function for query-based log stats and filter options.
-- This avoids pulling large result sets into the API just to count records.

CREATE OR REPLACE FUNCTION public.get_log_stats(
  p_account_id uuid,
  p_level text DEFAULT NULL,
  p_source text DEFAULT NULL,
  p_source_type text DEFAULT NULL,
  p_source_id text DEFAULT NULL,
  p_person_id text DEFAULT NULL,
  p_query text DEFAULT NULL,
  p_date_from timestamptz DEFAULT NULL,
  p_date_to timestamptz DEFAULT NULL
)
RETURNS TABLE (
  total bigint,
  error_count bigint,
  user_action_count bigint,
  event_type_count bigint,
  levels text[],
  sources text[],
  source_types text[]
)
LANGUAGE plpgsql
SECURITY INVOKER
AS $$
DECLARE
  v_total bigint;
  v_error_count bigint;
  v_user_action_count bigint;
  v_event_type_count bigint;
  v_levels text[];
  v_sources text[];
  v_source_types text[];
BEGIN
  SELECT
    count(*),
    count(*) FILTER (WHERE level ILIKE '%error%'),
    count(*) FILTER (WHERE person_id IS NOT NULL),
    count(DISTINCT level)
  INTO v_total, v_error_count, v_user_action_count, v_event_type_count
  FROM public.logs
  WHERE account_id = p_account_id
    AND (p_level IS NULL OR level = p_level)
    AND (p_source IS NULL OR source = p_source)
    AND (p_source_type IS NULL OR source_type = p_source_type)
    AND (p_source_id IS NULL OR source_id = p_source_id::uuid)
    AND (p_person_id IS NULL OR person_id = p_person_id::uuid)
    AND (p_query IS NULL OR message ILIKE '%' || p_query || '%')
    AND (p_date_from IS NULL OR created_at >= p_date_from)
    AND (p_date_to IS NULL OR created_at <= p_date_to);

  SELECT
    coalesce(array_agg(DISTINCT level ORDER BY level) FILTER (WHERE level IS NOT NULL), ARRAY[]::text[]),
    coalesce(array_agg(DISTINCT source ORDER BY source) FILTER (WHERE source IS NOT NULL), ARRAY[]::text[]),
    coalesce(array_agg(DISTINCT source_type ORDER BY source_type) FILTER (WHERE source_type IS NOT NULL), ARRAY[]::text[])
  INTO v_levels, v_sources, v_source_types
  FROM public.logs
  WHERE account_id = p_account_id;

  RETURN QUERY SELECT v_total, v_error_count, v_user_action_count, v_event_type_count, v_levels, v_sources, v_source_types;
END;
$$;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/038_log_stats_function.sql:log_stats_function:file"]
