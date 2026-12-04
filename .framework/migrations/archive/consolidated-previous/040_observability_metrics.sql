-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/040_observability_metrics.sql:observability_metrics:file" type="file" identity="observability_metrics" parent="~/.framework/migrations/archive/consolidated-previous/040_observability_metrics.sql"]
-- Migration: add SQL aggregation functions for traces and derived metrics.

CREATE OR REPLACE FUNCTION public.get_trace_tree(
  p_account_id uuid,
  p_trace_id text
)
RETURNS TABLE (
  span_id text,
  parent_span_id text,
  span_name text,
  kind text,
  level text,
  source text,
  started_at timestamptz,
  ended_at timestamptz,
  duration_ms numeric,
  status text,
  outcome text,
  message text,
  metadata jsonb
)
LANGUAGE plpgsql
SECURITY INVOKER
AS $$
BEGIN
  RETURN QUERY
  SELECT
    l.span_id,
    l.parent_span_id,
    l.span_name,
    l.kind,
    l.level,
    l.source,
    l.started_at,
    l.ended_at,
    l.duration_ms,
    CASE
      WHEN l.level ILIKE '%error%' OR l.outcome = 'failure' THEN 'error'
      ELSE 'ok'
    END AS status,
    l.outcome,
    l.message,
    COALESCE(to_jsonb(l.metadata), '{}'::jsonb) AS metadata
  FROM public.logs l
  WHERE l.account_id = p_account_id
    AND l.trace_id = p_trace_id
  ORDER BY l.started_at ASC, l.span_name ASC;
END;
$$;

CREATE OR REPLACE FUNCTION public.get_trace_stats(
  p_account_id uuid,
  p_date_from timestamptz DEFAULT NULL,
  p_date_to timestamptz DEFAULT NULL
)
RETURNS TABLE (
  trace_id text,
  root_span_name text,
  started_at timestamptz,
  duration_ms numeric,
  span_count bigint,
  error_count bigint,
  outcome text
)
LANGUAGE plpgsql
SECURITY INVOKER
AS $$
BEGIN
  RETURN QUERY
  SELECT
    l.trace_id,
    MAX(l.span_name) FILTER (WHERE l.parent_span_id IS NULL) AS root_span_name,
    MIN(l.started_at) AS started_at,
    MAX(l.duration_ms) FILTER (WHERE l.parent_span_id IS NULL) AS duration_ms,
    COUNT(*) AS span_count,
    COUNT(*) FILTER (WHERE l.level ILIKE '%error%' OR l.outcome = 'failure') AS error_count,
    MAX(l.outcome) AS outcome
  FROM public.logs l
  WHERE l.account_id = p_account_id
    AND l.trace_id IS NOT NULL
    AND (p_date_from IS NULL OR l.started_at >= p_date_from)
    AND (p_date_to IS NULL OR l.started_at <= p_date_to)
  GROUP BY l.trace_id
  ORDER BY started_at DESC;
END;
$$;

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
BEGIN
  IF p_metric_name = 'request_count' THEN
    RETURN QUERY
    SELECT
      date_trunc(p_granularity, l.started_at) AS bucket,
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
      date_trunc(p_granularity, l.started_at) AS bucket,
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
      date_trunc(p_granularity, l.started_at) AS bucket,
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
      date_trunc(p_granularity, l.started_at) AS bucket,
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
      date_trunc(p_granularity, l.started_at) AS bucket,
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
      date_trunc(p_granularity, l.started_at) AS bucket,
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

CREATE OR REPLACE FUNCTION public.get_business_outcomes(
  p_account_id uuid,
  p_date_from timestamptz DEFAULT NULL,
  p_date_to timestamptz DEFAULT NULL
)
RETURNS TABLE (
  intent text,
  outcome text,
  count bigint
)
LANGUAGE plpgsql
SECURITY INVOKER
AS $$
BEGIN
  RETURN QUERY
  SELECT
    l.span_name AS intent,
    l.outcome,
    COUNT(*) AS count
  FROM public.logs l
  WHERE l.account_id = p_account_id
    AND l.event_category = 'business_outcome'
    AND (p_date_from IS NULL OR l.started_at >= p_date_from)
    AND (p_date_to IS NULL OR l.started_at <= p_date_to)
  GROUP BY l.span_name, l.outcome
  ORDER BY count DESC;
END;
$$;

-- Ensure functions are callable from the authenticated role used by supabase-js.
GRANT EXECUTE ON FUNCTION public.get_trace_tree(uuid, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_trace_stats(uuid, timestamptz, timestamptz) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_metric_series(uuid, text, text, timestamptz, timestamptz) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_business_outcomes(uuid, timestamptz, timestamptz) TO authenticated;

GRANT EXECUTE ON FUNCTION public.get_trace_tree(uuid, text) TO anon;
GRANT EXECUTE ON FUNCTION public.get_trace_stats(uuid, timestamptz, timestamptz) TO anon;
GRANT EXECUTE ON FUNCTION public.get_metric_series(uuid, text, text, timestamptz, timestamptz) TO anon;
GRANT EXECUTE ON FUNCTION public.get_business_outcomes(uuid, timestamptz, timestamptz) TO anon;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/040_observability_metrics.sql:observability_metrics:file"]
