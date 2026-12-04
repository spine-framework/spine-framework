
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/018_apps_required_roles.sql:module_header:module_header" type="module_header" identity="module_header" parent="none"]
-- CIL[DOC-MACRO purpose="Add required_roles jsonb column to apps table"]
-- CIL[DOC-RESPONSIBILITY responsibility="Extend apps table schema with a required_roles array"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[\".framework/migrations/015_simplify_apps_table.sql\",\"custom/apps/cortex/functions/custom_cil-embeddings.ts\",\"custom/apps/portal/pages/ContentPage.tsx\",\"custom/apps/cortex/pages/operations/OperationsDashboard.tsx\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="apps table with required_roles column" errors="none_if_column_exists" side_effects="schema_alter"]
-- CIL[DOC-MICRO logic_summary="Alters public.apps to add required_roles as a jsonb array defaulting to an empty array" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-AUDIENCE audience="installer"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: .framework/migrations/015_simplify_apps_table.sql, custom/apps/cortex/functions/custom_cil-embeddings.ts, custom/apps/portal/pages/ContentPage.tsx, custom/apps/cortex/pages/operations/OperationsDashboard.tsx, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]

ALTER TABLE public.apps
  ADD COLUMN IF NOT EXISTS required_roles jsonb DEFAULT '[]'::jsonb;

-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/018_apps_required_roles.sql:module_header:module_header"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/018_apps_required_roles.sql:backfill_required_roles:update" type="update" identity="backfill_required_roles" parent="none"]
-- CIL[DOC-MACRO purpose="Backfill required_roles from existing min_role values"]
-- CIL[DOC-RESPONSIBILITY responsibility="Populate required_roles array for existing apps with a defined min_role"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="updated apps rows with required_roles" errors="none_explicit" side_effects="updates_existing_rows"]
-- CIL[DOC-MICRO logic_summary="Updates apps rows where min_role is set and required_roles is empty or null, copying min_role into a single-element jsonb array" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
UPDATE public.apps
SET required_roles = jsonb_build_array(min_role)
WHERE min_role IS NOT NULL
  AND (required_roles = '[]'::jsonb OR required_roles IS NULL);
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/018_apps_required_roles.sql:backfill_required_roles:update"]