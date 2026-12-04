-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/041_fix_metric_granularity.sql:module_header:module_header" type="module_header" identity="module_header" parent="none"]
-- CIL[DOC-MACRO purpose="Fix get_metric_series to accept human-readable interval granularities"]
-- CIL[DOC-RESPONSIBILITY responsibility="Replace date_trunc with date_bin so '1 hour', '1 day', '7 days', and '30 days' are valid bucket strides"]
-- CIL[DOC-CONTEXT module="observability" layer="database-migration" related_files="[\".framework/migrations/040_observability_metrics.sql\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="Re-created public.get_metric_series function" errors="none" side_effects="Replaces existing function in the database"]
-- CIL[DOC-MICRO logic_summary="Creates or replaces get_metric_series, casts p_granularity to interval, and uses date_bin with a fixed UTC origin for all metric series" notable_decisions=["Uses date_bin instead of mapping strings to date_trunc units"]]
-- CIL[DOC-CONFIDENCE pass="first" score="0.95" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-AUDIENCE audience="developer"]
-- Fix get_metric_series to accept human-readable granularities such as '1 hour', '1 day', '7 days', '30 days'.
-- date_trunc does not accept interval-style strings, so use date_bin with a fixed UTC origin instead.

CREATE OR REPLACE FUNCTION public.get_metric_series(
  p_account_id uuid,
  p_metric_name text,
  p_granularity text DEFAULT '1 hour',
  p_date_from timestamptz DEFAULT NULL,
  p_date_to timestamptz DEFAULT NULL
)
RETURNS TABLE (
  bucket timestamptz,
  value numeric
)
LANGUAGE plpgsql
SECURITY INVOKER
AS $$
DECLARE
  v_stride interval;
  v_origin timestamptz := '2000-01-01 00:00:00+00'::timestamptz;
BEGIN
  v_stride := p_granularity::interval;

  IF p_metric_name = 'request_count' THEN
    RETURN QUERY
    SELECT
      date_bin(v_stride, l.started_at, v_origin) AS bucket,
      COUNT(*)::numeric AS value
    FROM public.logs l
    WHERE l.account_id = p_account_id
      AND l.span_name = 'request'
      AND (p_date_from IS NULL OR l.started_at >= p_date_from)
      AND (p_date_to IS NULL OR l.started_at <= p_date_to)
    GROUP BY bucket
    ORDER BY bucket;

  ELSIF p_metric_name = 'error_rate' THEN
    RETURN QUERY
    SELECT
      date_bin(v_stride, l.started_at, v_origin) AS bucket,
      CASE WHEN COUNT(*) > 0 THEN
        (COUNT(*) FILTER (WHERE l.level ILIKE '%error%' OR l.outcome = 'failure')::numeric / COUNT(*)::numeric)
      ELSE 0 END AS value
    FROM public.logs l
    WHERE l.account_id = p_account_id
      AND l.trace_id IS NOT NULL
      AND (p_date_from IS NULL OR l.started_at >= p_date_from)
      AND (p_date_to IS NULL OR l.started_at <= p_date_to)
    GROUP BY bucket
    ORDER BY bucket;

  ELSIF p_metric_name = 'avg_handler_duration' THEN
    RETURN QUERY
    SELECT
      date_bin(v_stride, l.started_at, v_origin) AS bucket,
      AVG(l.duration_ms) AS value
    FROM public.logs l
    WHERE l.account_id = p_account_id
      AND l.span_name = 'request'
      AND l.duration_ms IS NOT NULL
      AND (p_date_from IS NULL OR l.started_at >= p_date_from)
      AND (p_date_to IS NULL OR l.started_at <= p_date_to)
    GROUP BY bucket
    ORDER BY bucket;

  ELSIF p_metric_name = 'agent_tool_count' THEN
    RETURN QUERY
    SELECT
      date_bin(v_stride, l.started_at, v_origin) AS bucket,
      COUNT(*)::numeric AS value
    FROM public.logs l
    WHERE l.account_id = p_account_id
      AND l.span_name = 'agent.tool'
      AND (p_date_from IS NULL OR l.started_at >= p_date_from)
      AND (p_date_to IS NULL OR l.started_at <= p_date_to)
    GROUP BY bucket
    ORDER BY bucket;

  ELSIF p_metric_name = 'pipeline_failure_rate' THEN
    RETURN QUERY
    SELECT
      date_bin(v_stride, l.started_at, v_origin) AS bucket,
      CASE WHEN COUNT(*) > 0 THEN
        (COUNT(*) FILTER (WHERE l.span_name LIKE 'pipeline%' AND (l.level ILIKE '%error%' OR l.outcome = 'failure'))::numeric / NULLIF(COUNT(*) FILTER (WHERE l.span_name LIKE 'pipeline%'), 0))
      ELSE 0 END AS value
    FROM public.logs l
    WHERE l.account_id = p_account_id
      AND (p_date_from IS NULL OR l.started_at >= p_date_from)
      AND (p_date_to IS NULL OR l.started_at <= p_date_to)
    GROUP BY bucket
    ORDER BY bucket;

  ELSE
    RETURN QUERY
    SELECT
      date_bin(v_stride, l.started_at, v_origin) AS bucket,
      COUNT(*)::numeric AS value
    FROM public.logs l
    WHERE l.account_id = p_account_id
      AND l.span_name = p_metric_name
      AND (p_date_from IS NULL OR l.started_at >= p_date_from)
      AND (p_date_to IS NULL OR l.started_at <= p_date_to)
    GROUP BY bucket
    ORDER BY bucket;
  END IF;
END;
$$;

-- Re-apply grants in case they were not preserved by CREATE OR REPLACE FUNCTION in older Postgres versions.
GRANT EXECUTE ON FUNCTION public.get_metric_series(uuid, text, text, timestamptz, timestamptz) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_metric_series(uuid, text, text, timestamptz, timestamptz) TO anon;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/041_fix_metric_granularity.sql:module_header:module_header"]
