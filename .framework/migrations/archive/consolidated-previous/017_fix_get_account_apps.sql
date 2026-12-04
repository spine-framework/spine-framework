
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/017_fix_get_account_apps.sql:module_header:module_header" type="module_header" identity="module_header" parent="none"]
-- CIL[DOC-MACRO purpose="Drop existing get_account_apps function before recreating with updated return type"]
-- CIL[DOC-RESPONSIBILITY responsibility="Safely remove the old function signature so the replacement can be created"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[\".framework/migrations/025_retype_threads_messages.sql\",\"custom/apps/cortex/functions/custom_cil-embeddings.ts\",\".framework/src/pages/admin/TypeDetailPage.tsx\",\".framework/functions/_shared/schema-utils.ts\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="none_if_missing" side_effects="drops_existing_function_if_present"]
-- CIL[DOC-MICRO logic_summary="Issues DROP FUNCTION IF EXISTS on the previous get_account_apps signature to clear the way for the new function definition" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-AUDIENCE audience="installer"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: .framework/migrations/025_retype_threads_messages.sql, custom/apps/cortex/functions/custom_cil-embeddings.ts, .framework/src/pages/admin/TypeDetailPage.tsx, .framework/functions/_shared/schema-utils.ts, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]

DROP FUNCTION IF EXISTS public.get_account_apps(uuid, boolean, boolean);

-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/017_fix_get_account_apps.sql:module_header:module_header"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/017_fix_get_account_apps.sql:get_account_apps:function" type="function" identity="get_account_apps" parent="none"]
-- CIL[DOC-MACRO purpose="Return all apps visible to an account including system and globally available apps"]
-- CIL[DOC-RESPONSIBILITY responsibility="Filter public.apps by ownership, system status, and global availability for the requesting account"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[\"custom/apps/portal/pages/ContentPage.tsx\",\"custom/apps/cortex/functions/custom_cil-embeddings.ts\",\"custom/apps/cortex/pages/operations/OperationsDashboard.tsx\",\".framework/migrations/015_simplify_apps_table.sql\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="TABLE of matching app records" errors="none_explicit" side_effects="none_read_only_query"]
-- CIL[DOC-MICRO logic_summary="Selects columns from public.apps where the app is active or inactive are included, and where the app is system-owned, owned by the account, or has a NULL owner for global availability" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: custom/apps/portal/pages/ContentPage.tsx, custom/apps/cortex/functions/custom_cil-embeddings.ts, custom/apps/cortex/pages/operations/OperationsDashboard.tsx, .framework/migrations/015_simplify_apps_table.sql, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
CREATE OR REPLACE FUNCTION public.get_account_apps(
  account_id uuid,
  include_system boolean DEFAULT true,
  include_inactive boolean DEFAULT false
)
RETURNS TABLE(
  id uuid,
  slug text,
  name text,
  description text,
  icon text,
  color text,
  version text,
  app_type text,
  source text,
  owner_account_id uuid,
  is_active boolean,
  is_system boolean,
  min_role text,
  config jsonb,
  nav_items jsonb,
  route_prefix text,
  renderer text,
  metadata jsonb,
  integration_deps jsonb,
  created_at timestamptz
)
LANGUAGE plpgsql
SECURITY DEFINER
AS $$
BEGIN
  RETURN QUERY
  SELECT
    a.id,
    a.slug,
    a.name,
    a.description,
    a.icon,
    a.color,
    a.version,
    a.app_type,
    a.source,
    a.owner_account_id,
    a.is_active,
    a.is_system,
    a.min_role,
    a.config,
    a.nav_items,
    a.route_prefix,
    a.renderer,
    a.metadata,
    a.integration_deps,
    a.created_at
  FROM public.apps a
  WHERE
    (include_inactive OR a.is_active = true)
    AND (
      a.is_system = true
      OR a.owner_account_id = get_account_apps.account_id
      OR a.owner_account_id IS NULL
    )
  ORDER BY
    a.is_system DESC,
    a.app_type,
    a.name;
END;
$$;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/017_fix_get_account_apps.sql:get_account_apps:function"]