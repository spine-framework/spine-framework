
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/015_simplify_apps_table.sql:module_header:module_header" type="module_header" identity="module_header" parent="none"]
-- CIL[DOC-MACRO purpose="Simplify apps table migration module header"]
-- CIL[DOC-RESPONSIBILITY responsibility="Serves as a file marker for the app manifest migration"]
-- CIL[DOC-CONTEXT module="migrations/simplify_apps_table" layer="data" related_files="[\"custom/apps/cortex/pages/operations/OperationsDashboard.tsx\",\"custom/apps/portal/pages/ContentPage.tsx\",\".framework/migrations/025_retype_threads_messages.sql\",\"custom/apps/cortex/functions/custom_cil-embeddings.ts\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="none" side_effects="none"]
-- CIL[DOC-MICRO logic_summary="No executable logic; declares the migration scope for simplifying app_definitions and creating app_installations" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-AUDIENCE audience="installer"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: custom/apps/cortex/pages/operations/OperationsDashboard.tsx, custom/apps/portal/pages/ContentPage.tsx, .framework/migrations/025_retype_threads_messages.sql, custom/apps/cortex/functions/custom_cil-embeddings.ts, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/015_simplify_apps_table.sql:module_header:module_header"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/015_simplify_apps_table.sql:app_definitions:alter" type="alter" identity="app_definitions" parent="none"]
-- CIL[DOC-MACRO purpose="Add manifest and role columns to app_definitions"]
-- CIL[DOC-RESPONSIBILITY responsibility="Extends app_definitions with manifest_path, config_source, and required_roles columns"]
-- CIL[DOC-CONTEXT module="migrations/simplify_apps_table" layer="data" related_files="[\"custom/apps/portal/pages/ContentPage.tsx\",\".framework/src/pages/admin/RolesPage.tsx\",\"custom/apps/cortex/pages/operations/OperationsDashboard.tsx\",\"custom/apps/cortex/functions/custom_cil-embeddings.ts\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="Altered public.app_definitions table" errors="Column already exists ignored" side_effects="Adds three columns to public.app_definitions"]
-- CIL[DOC-MICRO logic_summary="Uses ALTER TABLE ADD COLUMN IF NOT EXISTS to add manifest_path TEXT, config_source VARCHAR(20), and a JSONB required_roles array defaulting to empty" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: custom/apps/portal/pages/ContentPage.tsx, .framework/src/pages/admin/RolesPage.tsx, custom/apps/cortex/pages/operations/OperationsDashboard.tsx, custom/apps/cortex/functions/custom_cil-embeddings.ts, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.app_definitions
  ADD COLUMN IF NOT EXISTS manifest_path TEXT,
  ADD COLUMN IF NOT EXISTS config_source VARCHAR(20) DEFAULT 'database',
  ADD COLUMN IF NOT EXISTS required_roles JSONB DEFAULT '[]'::jsonb;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/015_simplify_apps_table.sql:app_definitions:alter"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/015_simplify_apps_table.sql:app_definitions_required_roles:update" type="update" identity="app_definitions_required_roles" parent="none"]
-- CIL[DOC-MACRO purpose="Backfill required_roles from min_role values"]
-- CIL[DOC-RESPONSIBILITY responsibility="Migrates existing min_role values into the required_roles JSONB array"]
-- CIL[DOC-CONTEXT module="migrations/simplify_apps_table" layer="data" related_files="[\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="Updated required_roles column" errors="None expected" side_effects="Updates required_roles where it is empty or null"]
-- CIL[DOC-MICRO logic_summary="Uses CASE with jsonb_build_array to convert min_role into a single-element array or empty array when null, filtering to rows needing update" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
UPDATE public.app_definitions
SET required_roles = CASE 
  WHEN min_role IS NOT NULL THEN jsonb_build_array(min_role)
  ELSE '[]'::jsonb
END
WHERE required_roles = '[]'::jsonb OR required_roles IS NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/015_simplify_apps_table.sql:app_definitions_required_roles:update"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/015_simplify_apps_table.sql:app_definitions_manifest_path:update" type="update" identity="app_definitions_manifest_path" parent="none"]
-- CIL[DOC-MACRO purpose="Backfill manifest_path for known app slugs"]
-- CIL[DOC-RESPONSIBILITY responsibility="Sets manifest_path and config_source for built-in apps"]
-- CIL[DOC-CONTEXT module="migrations/simplify_apps_table" layer="data" related_files="[\"custom/apps/cortex/pages/operations/OperationsDashboard.tsx\",\"custom/apps/portal/pages/ContentPage.tsx\",\".framework/src/pages/admin/TypeDetailPage.tsx\",\"custom/apps/cortex/functions/custom_cil-embeddings.ts\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="Updated manifest_path and config_source" errors="None expected" side_effects="Updates manifest_path and config_source for cortex, customer-portal, admin, and leaves others null"]
-- CIL[DOC-MICRO logic_summary="Uses CASE to map known app slugs to manifest paths and sets config_source to manifest for all rows where manifest_path was null" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: custom/apps/cortex/pages/operations/OperationsDashboard.tsx, custom/apps/portal/pages/ContentPage.tsx, .framework/src/pages/admin/TypeDetailPage.tsx, custom/apps/cortex/functions/custom_cil-embeddings.ts, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
UPDATE public.app_definitions
SET manifest_path = CASE slug
  WHEN 'cortex' THEN 'custom/apps/cortex/manifest.json'
  WHEN 'customer-portal' THEN 'custom/apps/customer-portal/manifest.json'
  WHEN 'admin' THEN '.framework/src/apps/admin/manifest.json'
  ELSE NULL
END,
config_source = 'manifest'
WHERE manifest_path IS NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/015_simplify_apps_table.sql:app_definitions_manifest_path:update"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/015_simplify_apps_table.sql:app_installations:table" type="table" identity="app_installations" parent="none"]
-- CIL[DOC-MACRO purpose="Create app_installations table"]
-- CIL[DOC-RESPONSIBILITY responsibility="Defines the app_installations table to associate accounts with enabled apps"]
-- CIL[DOC-CONTEXT module="migrations/simplify_apps_table" layer="data" related_files="[\".framework/src/pages/admin/TypeDetailPage.tsx\",\".framework/src/components/ui/dialog.tsx\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="public.app_installations table" errors="Table already exists ignored" side_effects="Creates public.app_installations table with constraints"]
-- CIL[DOC-MICRO logic_summary="Creates a table with UUID primary key, foreign key to accounts, app_slug, is_enabled flags, timestamps, and unique account/app slug constraint" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: .framework/src/pages/admin/TypeDetailPage.tsx, .framework/src/components/ui/dialog.tsx, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
CREATE TABLE IF NOT EXISTS public.app_installations (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  account_id UUID REFERENCES public.accounts(id) ON DELETE CASCADE,
  app_slug VARCHAR(255) NOT NULL,
  is_enabled BOOLEAN DEFAULT true,
  installed_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now(),
  
  UNIQUE(account_id, app_slug)
);
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/015_simplify_apps_table.sql:app_installations:table"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/015_simplify_apps_table.sql:idx_app_installations_account:index" type="index" identity="idx_app_installations_account" parent="none"]
-- CIL[DOC-MACRO purpose="Create partial index on app_installations account_id"]
-- CIL[DOC-RESPONSIBILITY responsibility="Indexes app_installations by account_id for enabled rows only"]
-- CIL[DOC-CONTEXT module="migrations/simplify_apps_table" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="idx_app_installations_account index" errors="Index already exists ignored" side_effects="Creates partial B-tree index on account_id where is_enabled is true"]
-- CIL[DOC-MICRO logic_summary="Creates a partial index on app_installations(account_id) filtered to rows where is_enabled equals true" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
CREATE INDEX IF NOT EXISTS idx_app_installations_account 
  ON public.app_installations(account_id) 
  WHERE is_enabled = true;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/015_simplify_apps_table.sql:idx_app_installations_account:index"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/015_simplify_apps_table.sql:idx_app_installations_slug:index" type="index" identity="idx_app_installations_slug" parent="none"]
-- CIL[DOC-MACRO purpose="Create partial index on app_installations app_slug"]
-- CIL[DOC-RESPONSIBILITY responsibility="Indexes app_installations by app_slug for enabled rows only"]
-- CIL[DOC-CONTEXT module="migrations/simplify_apps_table" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="idx_app_installations_slug index" errors="Index already exists ignored" side_effects="Creates partial B-tree index on app_slug where is_enabled is true"]
-- CIL[DOC-MICRO logic_summary="Creates a partial index on app_installations(app_slug) filtered to rows where is_enabled equals true" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
CREATE INDEX IF NOT EXISTS idx_app_installations_slug 
  ON public.app_installations(app_slug) 
  WHERE is_enabled = true;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/015_simplify_apps_table.sql:idx_app_installations_slug:index"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/015_simplify_apps_table.sql:app_installations_insert:insert" type="insert" identity="app_installations_insert" parent="none"]
-- CIL[DOC-MACRO purpose="Seed app_installations from accounts and app_definitions"]
-- CIL[DOC-RESPONSIBILITY responsibility="Populates app_installations with one row per account and active or system app"]
-- CIL[DOC-CONTEXT module="migrations/simplify_apps_table" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="Rows in public.app_installations" errors="Conflict on (account_id, app_slug) ignored" side_effects="Inserts rows into public.app_installations"]
-- CIL[DOC-MICRO logic_summary="Cross joins accounts with app_definitions that are system or active, then inserts account_id, app_slug, and is_enabled while ignoring conflicts" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
INSERT INTO public.app_installations (account_id, app_slug, is_enabled)
SELECT 
  a.id as account_id,
  ad.slug as app_slug,
  ad.is_active as is_enabled
FROM public.accounts a
CROSS JOIN public.app_definitions ad
WHERE ad.is_system = true OR ad.is_active = true
ON CONFLICT (account_id, app_slug) DO NOTHING;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/015_simplify_apps_table.sql:app_installations_insert:insert"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/015_simplify_apps_table.sql:app_installations_rls:alter" type="alter" identity="app_installations_rls" parent="none"]
-- CIL[DOC-MACRO purpose="Enable row level security on app_installations"]
-- CIL[DOC-RESPONSIBILITY responsibility="Turns on RLS for the app_installations table"]
-- CIL[DOC-CONTEXT module="migrations/simplify_apps_table" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="RLS enabled table" errors="None expected" side_effects="Enables row level security on public.app_installations"]
-- CIL[DOC-MICRO logic_summary="Executes ALTER TABLE ENABLE ROW LEVEL SECURITY on the app_installations table" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.app_installations ENABLE ROW LEVEL SECURITY;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/015_simplify_apps_table.sql:app_installations_rls:alter"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/015_simplify_apps_table.sql:app_installations_select:policy" type="policy" identity="app_installations_select" parent="none"]
-- CIL[DOC-MACRO purpose="Define select policy for app_installations"]
-- CIL[DOC-RESPONSIBILITY responsibility="Grants select access to members of the account or system admins"]
-- CIL[DOC-CONTEXT module="migrations/simplify_apps_table" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="Row-level access decision" errors="None expected" side_effects="Creates a SELECT policy on public.app_installations"]
-- CIL[DOC-MICRO logic_summary="Creates a SELECT policy allowing authenticated users who are members of the account or are system_admin to read rows" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
CREATE POLICY app_installations_select ON public.app_installations
  FOR SELECT
  TO authenticated
  USING (
    account_id IN (
      SELECT account_id FROM public.memberships 
      WHERE user_id = auth.uid()
    )
    OR (SELECT raw_user_meta_data->>'role' FROM auth.users WHERE id = auth.uid()) = 'system_admin'
  );
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/015_simplify_apps_table.sql:app_installations_select:policy"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/015_simplify_apps_table.sql:app_installations_admin:policy" type="policy" identity="app_installations_admin" parent="none"]
-- CIL[DOC-MACRO purpose="Define admin policy for app_installations"]
-- CIL[DOC-RESPONSIBILITY responsibility="Grants full access to system_admin role on app_installations"]
-- CIL[DOC-CONTEXT module="migrations/simplify_apps_table" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="Row-level access decision" errors="None expected" side_effects="Creates an ALL policy for system_admin on public.app_installations"]
-- CIL[DOC-MICRO logic_summary="Creates an ALL policy restricting write access to authenticated users whose auth.users role is system_admin" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
CREATE POLICY app_installations_admin ON public.app_installations
  FOR ALL
  TO authenticated
  USING ((SELECT raw_user_meta_data->>'role' FROM auth.users WHERE id = auth.uid()) = 'system_admin')
  WITH CHECK ((SELECT raw_user_meta_data->>'role' FROM auth.users WHERE id = auth.uid()) = 'system_admin');
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/015_simplify_apps_table.sql:app_installations_admin:policy"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/015_simplify_apps_table.sql:app_installations_service:policy" type="policy" identity="app_installations_service" parent="none"]
-- CIL[DOC-MACRO purpose="Define service role policy for app_installations"]
-- CIL[DOC-RESPONSIBILITY responsibility="Grants unrestricted access to the service_role on app_installations"]
-- CIL[DOC-CONTEXT module="migrations/simplify_apps_table" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="Row-level access decision" errors="None expected" side_effects="Creates an ALL policy for service_role on public.app_installations"]
-- CIL[DOC-MICRO logic_summary="Creates an ALL policy allowing the service_role to read and write all app_installations rows" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
CREATE POLICY app_installations_service ON public.app_installations
  FOR ALL
  TO service_role
  USING (true)
  WITH CHECK (true);
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/015_simplify_apps_table.sql:app_installations_service:policy"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/015_simplify_apps_table.sql:drop_app_installations_updated_at:trigger" type="trigger" identity="drop_app_installations_updated_at" parent="none"]
-- CIL[DOC-MACRO purpose="Drop existing updated_at trigger before recreation"]
-- CIL[DOC-RESPONSIBILITY responsibility="Removes the previous updated_at trigger to avoid duplicate trigger errors"]
-- CIL[DOC-CONTEXT module="migrations/simplify_apps_table" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="No trigger" errors="Trigger not exists ignored" side_effects="Drops app_installations_updated_at trigger if it exists"]
-- CIL[DOC-MICRO logic_summary="Uses DROP TRIGGER IF EXISTS to safely remove the existing updated_at trigger before recreating it" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
DROP TRIGGER IF EXISTS app_installations_updated_at ON public.app_installations;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/015_simplify_apps_table.sql:drop_app_installations_updated_at:trigger"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/015_simplify_apps_table.sql:app_installations_updated_at:trigger" type="trigger" identity="app_installations_updated_at" parent="none"]
-- CIL[DOC-MACRO purpose="Create updated_at trigger on app_installations"]
-- CIL[DOC-RESPONSIBILITY responsibility="Maintains updated_at timestamp on row updates"]
-- CIL[DOC-CONTEXT module="migrations/simplify_apps_table" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="updated_at set to current timestamp" errors="None expected" side_effects="Creates a trigger that fires set_updated_at before each update"]
-- CIL[DOC-MICRO logic_summary="Creates a BEFORE UPDATE trigger for each row that executes public.set_updated_at to refresh updated_at" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="external_symbols_unknown;reviewed_in_second_pass"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
CREATE TRIGGER app_installations_updated_at
  BEFORE UPDATE ON public.app_installations
  FOR EACH ROW
  EXECUTE FUNCTION public.set_updated_at();
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/015_simplify_apps_table.sql:app_installations_updated_at:trigger"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/015_simplify_apps_table.sql:get_app_manifest:function" type="function" identity="get_app_manifest" parent="none"]
-- CIL[DOC-MACRO purpose="Return manifest metadata for a given app slug"]
-- CIL[DOC-RESPONSIBILITY responsibility="Provides a function to look up app manifest path and source"]
-- CIL[DOC-CONTEXT module="migrations/simplify_apps_table" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="JSONB with source, path, and note" errors="Returns NULL when manifest_path is NULL" side_effects="Reads public.app_definitions"]
-- CIL[DOC-MICRO logic_summary="Looks up manifest_path for the app slug and returns a JSONB object describing manifest source and path" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
CREATE OR REPLACE FUNCTION public.get_app_manifest(app_slug TEXT)
RETURNS JSONB AS $$
DECLARE
  manifest_path TEXT;
  manifest_content TEXT;
BEGIN
  SELECT ad.manifest_path INTO manifest_path
  FROM public.app_definitions ad
  WHERE ad.slug = app_slug;
  
  IF manifest_path IS NULL THEN
    RETURN NULL;
  END IF;
  
  RETURN jsonb_build_object(
    'source', 'manifest',
    'path', manifest_path,
    'note', 'Manifest content loaded by application layer'
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/015_simplify_apps_table.sql:get_app_manifest:function"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/015_simplify_apps_table.sql:app_definitions_simplified:view" type="view" identity="app_definitions_simplified" parent="none"]
-- CIL[DOC-MACRO purpose="Create simplified view of app_definitions"]
-- CIL[DOC-RESPONSIBILITY responsibility="Exposes a transitional view of app_definitions with selected columns"]
-- CIL[DOC-CONTEXT module="migrations/simplify_apps_table" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="View rows with id, slug, manifest_path, config_source, required_roles, and metadata" errors="None expected" side_effects="Creates or replaces public.app_definitions_simplified view"]
-- CIL[DOC-MICRO logic_summary="Creates a view selecting a subset of app_definitions columns including new manifest_path, config_source, and required_roles" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
CREATE OR REPLACE VIEW public.app_definitions_simplified AS
SELECT 
  id,
  slug,
  manifest_path,
  config_source,
  required_roles,
  is_active,
  is_system,
  ownership,
  pack_id,
  account_id,
  created_at,
  updated_at
FROM public.app_definitions;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/015_simplify_apps_table.sql:app_definitions_simplified:view"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/015_simplify_apps_table.sql:app_definitions_simplified_comment:comment" type="comment" identity="app_definitions_simplified_comment" parent="none"]
-- CIL[DOC-MACRO purpose="Add comment to app_definitions_simplified view"]
-- CIL[DOC-RESPONSIBILITY responsibility="Documents the simplified view as temporary during the migration"]
-- CIL[DOC-CONTEXT module="migrations/simplify_apps_table" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="Comment on view" errors="None expected" side_effects="Attaches a descriptive comment to the view"]
-- CIL[DOC-MICRO logic_summary="Executes COMMENT ON VIEW to describe the transitional simplified structure during the manifest migration" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
COMMENT ON VIEW public.app_definitions_simplified IS 
'Temporary view showing the simplified app_definitions structure during migration. Full table will be renamed to app_installations after all code is updated.';
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/015_simplify_apps_table.sql:app_definitions_simplified_comment:comment"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/015_simplify_apps_table.sql:app_definitions_comment:comment" type="comment" identity="app_definitions_comment" parent="none"]
-- CIL[DOC-MACRO purpose="Add comment to app_definitions table"]
-- CIL[DOC-RESPONSIBILITY responsibility="Documents the transitional state of app_definitions before rename"]
-- CIL[DOC-CONTEXT module="migrations/simplify_apps_table" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="Comment on table" errors="None expected" side_effects="Attaches a descriptive comment to the table"]
-- CIL[DOC-MICRO logic_summary="Executes COMMENT ON TABLE to document the planned rename to app_installations and metadata move to manifest files" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
COMMENT ON TABLE public.app_definitions IS 
'Transitional table during manifest migration. Will be renamed to app_installations with only: account_id, app_slug, is_enabled, installed_at. All metadata moves to manifest.json files.';



-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/015_simplify_apps_table.sql:app_definitions_comment:comment"]