
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/021_app_domains.sql:module_header:module_header" type="module_header" identity="module_header" parent="none"]
-- CIL[DOC-MACRO purpose="Migration header for app domain scoping"]
-- CIL[DOC-RESPONSIBILITY responsibility="Marks the start of the migration file; contains no executable logic"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[\"custom/apps/cortex/pages/operations/OperationsDashboard.tsx\",\"custom/apps/portal/pages/ContentPage.tsx\",\".framework/migrations/025_retype_threads_messages.sql\",\".framework/src/pages/admin/TypeDetailPage.tsx\",\"custom/apps/cortex/functions/custom_cil-embeddings.ts\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="none" side_effects="none"]
-- CIL[DOC-MICRO logic_summary="Empty module header chunk; declares the migration scope for adding preview/prod domain columns to apps and updating get_account_apps" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-AUDIENCE audience="installer"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: custom/apps/cortex/pages/operations/OperationsDashboard.tsx, custom/apps/portal/pages/ContentPage.tsx, .framework/migrations/025_retype_threads_messages.sql, .framework/src/pages/admin/TypeDetailPage.tsx, custom/apps/cortex/functions/custom_cil-embeddings.ts, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/021_app_domains.sql:module_header:module_header"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/021_app_domains.sql:apps:alter" type="alter" identity="apps" parent="none"]
-- CIL[DOC-MACRO purpose="Add preview_domain and prod_domain columns to apps table"]
-- CIL[DOC-RESPONSIBILITY responsibility="Extend public.apps with preview and production hostname columns"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[\"custom/apps/portal/pages/ContentPage.tsx\",\"custom/apps/cortex/pages/operations/OperationsDashboard.tsx\",\"custom/apps/cortex/functions/custom_cil-embeddings.ts\",\".framework/src/pages/admin/RolesPage.tsx\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="public.apps with preview_domain and prod_domain columns" errors="column_already_exists_ignored" side_effects="schema_alter"]
-- CIL[DOC-MICRO logic_summary="Uses ALTER TABLE ADD COLUMN IF NOT EXISTS to add preview_domain text and prod_domain text to public.apps" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: custom/apps/portal/pages/ContentPage.tsx, custom/apps/cortex/pages/operations/OperationsDashboard.tsx, custom/apps/cortex/functions/custom_cil-embeddings.ts, .framework/src/pages/admin/RolesPage.tsx, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.apps
  ADD COLUMN IF NOT EXISTS preview_domain text,
  ADD COLUMN IF NOT EXISTS prod_domain text;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/021_app_domains.sql:apps:alter"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/021_app_domains.sql:drop_get_account_apps:drop" type="drop" identity="drop_get_account_apps" parent="none"]
-- CIL[DOC-MACRO purpose="Drop legacy get_account_apps signature before recreation"]
-- CIL[DOC-RESPONSIBILITY responsibility="Remove the old get_account_apps overload to avoid duplicate function errors"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[\".framework/migrations/025_retype_threads_messages.sql\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="none_if_missing" side_effects="drops_existing_function_if_present"]
-- CIL[DOC-MICRO logic_summary="Issues DROP FUNCTION IF EXISTS on the get_account_apps(uuid, boolean, boolean, text[], boolean) signature" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: .framework/migrations/025_retype_threads_messages.sql, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
DROP FUNCTION IF EXISTS public.get_account_apps(uuid, boolean, boolean, text[], boolean);
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/021_app_domains.sql:drop_get_account_apps:drop"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/021_app_domains.sql:get_account_apps:function" type="function" identity="get_account_apps" parent="none"]
-- CIL[DOC-MACRO purpose="Return apps visible to an account with optional role-based filtering and domain scoping"]
-- CIL[DOC-RESPONSIBILITY responsibility="Filter public.apps by ownership, active status, role permissions, and return preview/prod domain fields for the requesting account"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[\"custom/apps/portal/pages/ContentPage.tsx\",\"custom/apps/cortex/functions/custom_cil-embeddings.ts\",\"custom/apps/cortex/pages/operations/OperationsDashboard.tsx\",\".framework/functions/_shared/principal.ts\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="TABLE of app columns including preview_domain and prod_domain" errors="none_explicit" side_effects="Read-only query against public.apps"]
-- CIL[DOC-MICRO logic_summary="Selects app columns filtered by active, ownership, and role requirements, returning preview/prod domain columns; system_admin bypasses checks and legacy min_role serves as required_roles fallback" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: custom/apps/portal/pages/ContentPage.tsx, custom/apps/cortex/functions/custom_cil-embeddings.ts, custom/apps/cortex/pages/operations/OperationsDashboard.tsx, .framework/functions/_shared/principal.ts, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
CREATE OR REPLACE FUNCTION public.get_account_apps(
  account_id        uuid,
  include_system    boolean  DEFAULT true,
  include_inactive  boolean  DEFAULT false,
  user_role_slugs   text[]   DEFAULT NULL,
  is_system_admin   boolean  DEFAULT false
)
RETURNS TABLE(
  id                uuid,
  slug              text,
  name              text,
  description       text,
  icon              text,
  color             text,
  version           text,
  app_type          text,
  source            text,
  owner_account_id  uuid,
  is_active         boolean,
  is_system         boolean,
  min_role          text,
  required_roles    jsonb,
  preview_domain    text,
  prod_domain       text,
  config            jsonb,
  nav_items         jsonb,
  route_prefix      text,
  renderer          text,
  metadata          jsonb,
  integration_deps  jsonb,
  created_at        timestamptz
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
    a.required_roles,
    a.preview_domain,
    a.prod_domain,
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
    AND (
      user_role_slugs IS NULL
      OR is_system_admin
      OR (
        (a.required_roles IS NULL OR a.required_roles = '[]'::jsonb)
        AND a.min_role IS NULL
      )
      OR (
        a.required_roles IS NOT NULL
        AND a.required_roles != '[]'::jsonb
        AND EXISTS (
          SELECT 1
          FROM jsonb_array_elements_text(a.required_roles) AS rr(role_slug)
          WHERE rr.role_slug = ANY(user_role_slugs)
        )
      )
      OR (
        (a.required_roles IS NULL OR a.required_roles = '[]'::jsonb)
        AND a.min_role IS NOT NULL
        AND a.min_role = ANY(user_role_slugs)
      )
    )
  ORDER BY
    a.is_system DESC,
    a.app_type,
    a.name;
END;
$$;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/021_app_domains.sql:get_account_apps:function"]