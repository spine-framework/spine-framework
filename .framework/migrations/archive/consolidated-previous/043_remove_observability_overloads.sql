-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/043_remove_observability_overloads.sql:module_header:module_header" type="module_header" identity="module_header" parent="none"]
-- CIL[DOC-MACRO purpose="Remove ambiguous old overloads of get_trace_stats and get_business_outcomes"]
-- CIL[DOC-RESPONSIBILITY responsibility="Drop the pre-pagination signatures so the new versions with optional pagination parameters are unambiguous"]
-- CIL[DOC-CONTEXT module="observability" layer="database-migration" related_files="[\".framework/migrations/042_paginated_observability.sql\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="Dropped old function overloads" errors="none" side_effects="Removes old 3-argument get_trace_stats and get_business_outcomes functions"]
-- CIL[DOC-MICRO logic_summary="CREATE OR REPLACE FUNCTION cannot change the signature, so the previous migration created overloaded functions. This migration drops the older 3-argument variants, leaving the new paginated versions with default parameter values." notable_decisions=[]]
-- CIL[DOC-CONFIDENCE pass="first" score="0.95" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-AUDIENCE audience="developer"]
-- Postgres created overloaded variants because CREATE OR REPLACE FUNCTION cannot change signatures.
-- Drop the old 3-argument versions so callers using three arguments resolve to the new paginated variants.
DROP FUNCTION IF EXISTS public.get_trace_stats(uuid, timestamptz, timestamptz);
DROP FUNCTION IF EXISTS public.get_business_outcomes(uuid, timestamptz, timestamptz);
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/043_remove_observability_overloads.sql:module_header:module_header"]
