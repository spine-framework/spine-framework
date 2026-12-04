
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/006_fix_current_actor_id.sql:module_header:module_header" type="module_header" identity="module_header" parent="none"]
-- CIL[DOC-MACRO purpose="File header marker for the current_actor_id fix migration"]
-- CIL[DOC-RESPONSIBILITY responsibility="Marks the start of the migration file; contains no executable code"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[\".framework/migrations/015_simplify_apps_table.sql\",\"custom/apps/cortex/pages/operations/OperationsDashboard.tsx\",\".framework/src/components/ui/table-primitives.tsx\",\".framework/functions/_shared/principal.ts\",\".framework/migrations/025_retype_threads_messages.sql\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="none" side_effects="none"]
-- CIL[DOC-MICRO logic_summary="Empty module header chunk; provides a boundary marker for the migration file" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-AUDIENCE audience="installer"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: .framework/migrations/015_simplify_apps_table.sql, custom/apps/cortex/pages/operations/OperationsDashboard.tsx, .framework/src/components/ui/table-primitives.tsx, .framework/functions/_shared/principal.ts, .framework/migrations/025_retype_threads_messages.sql, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]

-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/006_fix_current_actor_id.sql:module_header:module_header"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/006_fix_current_actor_id.sql:current_actor_id:function" type="function" identity="current_actor_id" parent="none"]
-- CIL[DOC-MACRO purpose="Resolve the active person ID for the current auth user"]
-- CIL[DOC-RESPONSIBILITY responsibility="Return the internal people.id matching auth.uid, or NULL if none"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[\".framework/functions/_shared/principal.ts\",\"custom/apps/cortex/pages/operations/OperationsDashboard.tsx\",\".framework/functions/_shared/schema-utils.ts\",\".framework/migrations/025_retype_threads_messages.sql\",\".framework/src/pages/admin/TypeDetailPage.tsx\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="uuid person id or NULL" errors="none" side_effects="none; read-only query against public.people"]
-- CIL[DOC-MICRO logic_summary="PL/pgSQL function reads auth.uid(), then selects active people row by auth_uid with LIMIT 1" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: .framework/functions/_shared/principal.ts, custom/apps/cortex/pages/operations/OperationsDashboard.tsx, .framework/functions/_shared/schema-utils.ts, .framework/migrations/025_retype_threads_messages.sql, .framework/src/pages/admin/TypeDetailPage.tsx, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
CREATE OR REPLACE FUNCTION public.current_actor_id()
RETURNS uuid AS $$
DECLARE
  v_auth_id UUID;
  v_person_id UUID;
BEGIN
  v_auth_id := auth.uid();

  SELECT p.id INTO v_person_id
  FROM public.people p
  WHERE p.auth_uid = v_auth_id AND p.is_active = true
  LIMIT 1;

  RETURN v_person_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER STABLE;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/006_fix_current_actor_id.sql:current_actor_id:function"]