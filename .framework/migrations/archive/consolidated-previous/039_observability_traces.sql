-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/039_observability_traces.sql:observability_traces:file" type="file" identity="observability_traces" parent="~/.framework/migrations/archive/consolidated-previous/039_observability_traces.sql"]
-- Migration: extend public.logs to store W3C Trace Context and span records.
-- Logs become the unified runtime evidence table: events, audit records, and spans.

ALTER TABLE public.logs
  ADD COLUMN IF NOT EXISTS trace_id text,
  ADD COLUMN IF NOT EXISTS span_id text,
  ADD COLUMN IF NOT EXISTS parent_span_id text,
  ADD COLUMN IF NOT EXISTS trace_flags smallint,
  ADD COLUMN IF NOT EXISTS tracestate text,
  ADD COLUMN IF NOT EXISTS span_name text,
  ADD COLUMN IF NOT EXISTS started_at timestamptz,
  ADD COLUMN IF NOT EXISTS ended_at timestamptz,
  ADD COLUMN IF NOT EXISTS duration_ms numeric,
  ADD COLUMN IF NOT EXISTS sampled boolean DEFAULT true,
  ADD COLUMN IF NOT EXISTS kind text,
  ADD COLUMN IF NOT EXISTS outcome text,
  ADD COLUMN IF NOT EXISTS event_category text;

CREATE INDEX IF NOT EXISTS idx_logs_trace_id ON public.logs (trace_id);
CREATE INDEX IF NOT EXISTS idx_logs_span_id ON public.logs (span_id);
CREATE INDEX IF NOT EXISTS idx_logs_parent_span_id ON public.logs (parent_span_id);
CREATE INDEX IF NOT EXISTS idx_logs_started_at ON public.logs (started_at);
CREATE INDEX IF NOT EXISTS idx_logs_account_started_at ON public.logs (account_id, started_at);
CREATE INDEX IF NOT EXISTS idx_logs_account_trace ON public.logs (account_id, trace_id);

-- Add a lightweight check to keep trace IDs valid hex length where present.
ALTER TABLE public.logs
  ADD CONSTRAINT chk_trace_id_hex CHECK (trace_id IS NULL OR trace_id ~ '^[0-9a-f]{32}$'),
  ADD CONSTRAINT chk_span_id_hex CHECK (span_id IS NULL OR span_id ~ '^[0-9a-f]{16}$'),
  ADD CONSTRAINT chk_parent_span_id_hex CHECK (parent_span_id IS NULL OR parent_span_id ~ '^[0-9a-f]{16}$');
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/039_observability_traces.sql:observability_traces:file"]
