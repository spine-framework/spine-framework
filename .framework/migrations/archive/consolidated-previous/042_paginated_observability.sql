-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/042_paginated_observability.sql:module_header:module_header" type="module_header" identity="module_header" parent="none"]
-- CIL[DOC-MACRO purpose="Add pagination and total-row support to observability list functions"]
-- CIL[DOC-RESPONSIBILITY responsibility="Extend get_trace_stats and get_business_outcomes with optional limit, offset, sort, and a total count column"]
-- CIL[DOC-CONTEXT module="observability" layer="database-migration" related_files="[\".framework/migrations/040_observability_metrics.sql\",\"custom/apps/workbench/functions/custom_workbench-observability.ts\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="Re-created public.get_trace_stats and public.get_business_outcomes functions" errors="none" side_effects="Replaces existing functions in the database"]
-- CIL[DOC-MICRO logic_summary="Uses a CTE to aggregate trace/business-outcome rows, adds COUNT(*) OVER() for the full result size, and applies LIMIT/OFFSET for paginated callers" notable_decisions=["Total is returned as a column on every row so callers only need one RPC","Sort option 'duration' orders traces by max root duration descending"]]
-- CIL[DOC-CONFIDENCE pass="first" score="0.95" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-AUDIENCE audience="developer"]

-- Add optional limit/offset/total support to get_trace_stats so the UI can paginate trace lists.
CREATE OR REPLACE FUNCTION public.get_trace_stats(
  p_account_id uuid,
  p_date_from timestamptz DEFAULT NULL,
  p_date_to timestamptz DEFAULT NULL,
  p_limit bigint DEFAULT NULL,
  p_offset bigint DEFAULT NULL,
  p_sort text DEFAULT 'started'
)
RETURNS TABLE (
  trace_id text,
  root_span_name text,
  started_at timestamptz,
  duration_ms numeric,
  span_count bigint,
  error_count bigint,
  outcome text,
  total bigint
)
LANGUAGE plpgsql
SECURITY INVOKER
AS $$
BEGIN
  RETURN QUERY
  WITH grouped AS (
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
  )
  SELECT
    g.*,
    COUNT(*) OVER() AS total
  FROM grouped g
  ORDER BY
    CASE WHEN p_sort = 'duration' THEN g.duration_ms END DESC NULLS LAST,
    g.started_at DESC
  LIMIT p_limit OFFSET p_offset;
END;
$$;

-- Add optional limit/offset/total support to get_business_outcomes.
CREATE OR REPLACE FUNCTION public.get_business_outcomes(
  p_account_id uuid,
  p_date_from timestamptz DEFAULT NULL,
  p_date_to timestamptz DEFAULT NULL,
  p_limit bigint DEFAULT NULL,
  p_offset bigint DEFAULT NULL
)
RETURNS TABLE (
  intent text,
  outcome text,
  count bigint,
  total bigint
)
LANGUAGE plpgsql
SECURITY INVOKER
AS $$
BEGIN
  RETURN QUERY
  WITH grouped AS (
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
  )
  SELECT
    g.*,
    COUNT(*) OVER() AS total
  FROM grouped g
  ORDER BY g.count DESC
  LIMIT p_limit OFFSET p_offset;
END;
$$;

-- Re-apply grants for the new signatures.
GRANT EXECUTE ON FUNCTION public.get_trace_stats(uuid, timestamptz, timestamptz, bigint, bigint, text) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_trace_stats(uuid, timestamptz, timestamptz, bigint, bigint, text) TO anon;
GRANT EXECUTE ON FUNCTION public.get_business_outcomes(uuid, timestamptz, timestamptz, bigint, bigint) TO authenticated;
GRANT EXECUTE ON FUNCTION public.get_business_outcomes(uuid, timestamptz, timestamptz, bigint, bigint) TO anon;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/042_paginated_observability.sql:module_header:module_header"]
