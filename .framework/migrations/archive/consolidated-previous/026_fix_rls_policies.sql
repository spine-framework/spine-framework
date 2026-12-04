
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/026_fix_rls_policies.sql:module_header:module_header" type="module_header" identity="module_header" parent="none"]
-- CIL[DOC-MACRO purpose="Migration header for fixing RLS policies on threads and messages"]
-- CIL[DOC-RESPONSIBILITY responsibility="Declares the migration scope; contains no executable logic"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[\".framework/migrations/025_retype_threads_messages.sql\",\"custom/apps/portal/pages/ContentPage.tsx\",\"custom/apps/cortex/pages/operations/OperationsDashboard.tsx\",\".framework/functions/_shared/principal.ts\",\".framework/functions/_shared/schema-utils.ts\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="none" side_effects="none"]
-- CIL[DOC-MICRO logic_summary="Empty module header chunk; declares the migration scope for fixing threads and messages RLS policies to use current_actor_id and design_schema scope" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-AUDIENCE audience="installer"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: .framework/migrations/025_retype_threads_messages.sql, custom/apps/portal/pages/ContentPage.tsx, custom/apps/cortex/pages/operations/OperationsDashboard.tsx, .framework/functions/_shared/principal.ts, .framework/functions/_shared/schema-utils.ts, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/026_fix_rls_policies.sql:module_header:module_header"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/026_fix_rls_policies.sql:threads_access:policy" type="policy" identity="threads_access" parent="none"]
-- CIL[DOC-MACRO purpose="Define row-level access policy for threads"]
-- CIL[DOC-RESPONSIBILITY responsibility="Control read/write access to public.threads based on design_schema scope and accessible accounts"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[\".framework/functions/_shared/principal.ts\",\".framework/functions/_shared/schema-utils.ts\",\".framework/migrations/025_retype_threads_messages.sql\",\".framework/src/pages/admin/IntegrationsPage.tsx\",\".framework/src/pages/admin/TypeDetailPage.tsx\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="rls_policy_threads_access" errors="none_if_missing" side_effects="schema_alter"]
-- CIL[DOC-MICRO logic_summary="Drops and recreates the threads_access policy allowing platform scope or accounts accessible to the current actor plus a NULL actor bypass" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: .framework/functions/_shared/principal.ts, .framework/functions/_shared/schema-utils.ts, .framework/migrations/025_retype_threads_messages.sql, .framework/src/pages/admin/IntegrationsPage.tsx, .framework/src/pages/admin/TypeDetailPage.tsx, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
DROP POLICY IF EXISTS threads_access ON public.threads;
CREATE POLICY threads_access ON public.threads FOR ALL
  USING (
    design_schema->>'scope' = 'platform' AND public.current_actor_id() IS NOT NULL
    OR account_id IN (SELECT public.get_accessible_accounts(public.current_actor_id()))
    OR public.current_actor_id() IS NULL
  );
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/026_fix_rls_policies.sql:threads_access:policy"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/026_fix_rls_policies.sql:messages_access:policy" type="policy" identity="messages_access" parent="none"]
-- CIL[DOC-MACRO purpose="Define row-level access policy for messages"]
-- CIL[DOC-RESPONSIBILITY responsibility="Control read/write access to public.messages based on parent thread access, visibility, and support role membership"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[\".framework/functions/_shared/principal.ts\",\".framework/functions/_shared/schema-utils.ts\",\".framework/migrations/025_retype_threads_messages.sql\",\".framework/src/pages/admin/IntegrationsPage.tsx\",\".framework/src/pages/admin/TypeDetailPage.tsx\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="rls_policy_messages_access" errors="none_if_missing" side_effects="schema_alter"]
-- CIL[DOC-MICRO logic_summary="Drops and recreates messages_access policy allowing NULL actor, or accessible parent thread with external/null visibility, or internal messages for support/system roles" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: .framework/functions/_shared/principal.ts, .framework/functions/_shared/schema-utils.ts, .framework/migrations/025_retype_threads_messages.sql, .framework/src/pages/admin/IntegrationsPage.tsx, .framework/src/pages/admin/TypeDetailPage.tsx, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]

DROP POLICY IF EXISTS messages_access ON public.messages;
CREATE POLICY messages_access ON public.messages FOR ALL
  USING (
    EXISTS (
      SELECT 1 FROM public.threads t
      WHERE t.id = messages.thread_id
      AND (
        t.design_schema->>'scope' = 'platform' AND public.current_actor_id() IS NOT NULL
        OR t.account_id IN (SELECT public.get_accessible_accounts(public.current_actor_id()))
      )
    )
    AND (
      messages.visibility IS NULL
      OR messages.visibility = 'external'
      OR (
        messages.visibility = 'internal'
        AND EXISTS (
          SELECT 1 FROM public.people p
          JOIN public.roles r ON p.role_id = r.id
          WHERE p.id = public.current_actor_id()
          AND (r.slug IN ('support', 'support_admin') OR r.is_system = true)
        )
      )
    )
    OR public.current_actor_id() IS NULL
  );
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/026_fix_rls_policies.sql:messages_access:policy"]