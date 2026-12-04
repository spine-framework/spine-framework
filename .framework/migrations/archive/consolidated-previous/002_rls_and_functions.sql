


















































-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:get_accessible_accounts:function" type="function" identity="get_accessible_accounts" parent="none"]
-- CIL[DOC-MACRO purpose="Get accounts accessible to actor"]
-- CIL[DOC-RESPONSIBILITY responsibility="Account access control logic"]
-- CIL[DOC-CONTEXT module="authorization" layer="security" related_files="[\"custom/apps/cortex/functions/custom_cil-embeddings.ts\",\".framework/src/pages/admin/RolesPage.tsx\",\"custom/apps/portal/pages/ContentPage.tsx\",\"custom/apps/cortex/pages/operations/OperationsDashboard.tsx\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="TABLE of account_id UUID" errors="none" side_effects="none"]
-- CIL[DOC-MICRO logic_summary="Returns all accounts for system_admin, otherwise recursive account tree" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: security. Direct callers: 0. Direct calls: 0. Related files: custom/apps/cortex/functions/custom_cil-embeddings.ts, .framework/src/pages/admin/RolesPage.tsx, custom/apps/portal/pages/ContentPage.tsx, custom/apps/cortex/pages/operations/OperationsDashboard.tsx, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
CREATE OR REPLACE FUNCTION public.get_accessible_accounts(actor_id uuid)
RETURNS TABLE (account_id uuid) AS $$
BEGIN
  IF EXISTS (
    SELECT 1 FROM public.people p
    JOIN public.roles r ON p.role_id = r.id
    WHERE p.id = actor_id AND r.slug = 'system_admin'
  ) THEN
    RETURN QUERY SELECT a.id FROM public.accounts a;
    RETURN;
  END IF;
  RETURN QUERY
  WITH RECURSIVE account_tree AS (
    SELECT p.account_id as id FROM public.people p WHERE p.id = actor_id
    UNION ALL
    SELECT ap.descendant_id
    FROM public.account_paths ap
    JOIN account_tree at ON ap.ancestor_id = at.id
  )
  SELECT id FROM account_tree;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:get_accessible_accounts:function"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:current_actor_id:function" type="function" identity="current_actor_id" parent="none"]
-- CIL[DOC-MACRO purpose="Get current authenticated person ID"]
-- CIL[DOC-RESPONSIBILITY responsibility="Auth context resolution"]
-- CIL[DOC-CONTEXT module="authorization" layer="security" related_files="[\".framework/functions/_shared/schema-utils.ts\",\".framework/migrations/025_retype_threads_messages.sql\",\".framework/src/pages/admin/RolesPage.tsx\",\".framework/functions/_shared/principal.ts\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="UUID person_id" errors="none" side_effects="none"]
-- CIL[DOC-MICRO logic_summary="Maps auth.uid() to active person record" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: security. Direct callers: 0. Direct calls: 0. Related files: .framework/functions/_shared/schema-utils.ts, .framework/migrations/025_retype_threads_messages.sql, .framework/src/pages/admin/RolesPage.tsx, .framework/functions/_shared/principal.ts, \."]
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
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:current_actor_id:function"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:person_is_system_admin:function" type="function" identity="person_is_system_admin" parent="none"]
-- CIL[DOC-MACRO purpose="Check if person has system_admin role"]
-- CIL[DOC-RESPONSIBILITY responsibility="Role-based access verification"]
-- CIL[DOC-CONTEXT module="authorization" layer="security" related_files="[\".framework/src/pages/admin/RolesPage.tsx\",\".framework/migrations/025_retype_threads_messages.sql\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="boolean" errors="none" side_effects="none"]
-- CIL[DOC-MICRO logic_summary="Checks person-roles join for system_admin slug" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: security. Direct callers: 0. Direct calls: 0. Related files: .framework/src/pages/admin/RolesPage.tsx, .framework/migrations/025_retype_threads_messages.sql, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
CREATE OR REPLACE FUNCTION public.person_is_system_admin(person_uuid uuid)
RETURNS boolean AS $$
BEGIN
  RETURN EXISTS (
    SELECT 1 FROM public.people p
    JOIN public.roles r ON p.role_id = r.id
    WHERE p.id = person_uuid AND r.slug = 'system_admin'
  );
END;
$$ LANGUAGE plpgsql STABLE;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:person_is_system_admin:function"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:update_account_paths:function" type="function" identity="update_account_paths" parent="none"]
-- CIL[DOC-MACRO purpose="Maintain account hierarchy paths"]
-- CIL[DOC-RESPONSIBILITY responsibility="Account tree integrity"]
-- CIL[DOC-CONTEXT module="account_management" layer="data" related_files="[\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="TRIGGER result" errors="none" side_effects="Updates account_paths table"]
-- CIL[DOC-MICRO logic_summary="Handles INSERT/UPDATE/DELETE of account hierarchy" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
CREATE OR REPLACE FUNCTION public.update_account_paths()
RETURNS TRIGGER AS $$
BEGIN
  IF TG_OP = 'INSERT' THEN
    IF NEW.parent_id IS NOT NULL THEN
      INSERT INTO public.account_paths (ancestor_id, descendant_id, depth)
      SELECT ancestor_id, NEW.id, depth + 1 FROM public.account_paths WHERE descendant_id = NEW.parent_id;
      INSERT INTO public.account_paths (ancestor_id, descendant_id, depth) VALUES (NEW.parent_id, NEW.id, 1);
    END IF;
    RETURN NEW;
  END IF;
  IF TG_OP = 'UPDATE' AND OLD.parent_id IS DISTINCT FROM NEW.parent_id THEN
    DELETE FROM public.account_paths WHERE descendant_id = NEW.id;
    IF NEW.parent_id IS NOT NULL THEN
      INSERT INTO public.account_paths (ancestor_id, descendant_id, depth)
      SELECT ancestor_id, NEW.id, depth + 1 FROM public.account_paths WHERE descendant_id = NEW.parent_id;
      INSERT INTO public.account_paths (ancestor_id, descendant_id, depth) VALUES (NEW.parent_id, NEW.id, 1);
    END IF;
    RETURN NEW;
  END IF;
  IF TG_OP = 'DELETE' THEN
    DELETE FROM public.account_paths WHERE descendant_id = OLD.id;
    RETURN OLD;
  END IF;
  RETURN NULL;
END;
$$ LANGUAGE plpgsql;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:update_account_paths:function"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:account_paths_trigger:trigger" type="trigger" identity="account_paths_trigger" parent="none"]
-- CIL[DOC-MACRO purpose="Trigger for account path maintenance"]
-- CIL[DOC-RESPONSIBILITY responsibility="Account hierarchy automation"]
-- CIL[DOC-CONTEXT module="account_management" layer="data" related_files="[\".framework/src/pages/admin/TypeDetailPage.tsx\",\".framework/functions/_shared/principal.ts\",\"custom/apps/cortex/pages/operations/OperationsDashboard.tsx\",\".framework/functions/_shared/schema-utils.ts\",\"custom/apps/portal/pages/ContentPage.tsx\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="none" side_effects="Creates trigger"]
-- CIL[DOC-MICRO logic_summary="Drops and recreates account_paths trigger" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: .framework/src/pages/admin/TypeDetailPage.tsx, .framework/functions/_shared/principal.ts, custom/apps/cortex/pages/operations/OperationsDashboard.tsx, .framework/functions/_shared/schema-utils.ts, custom/apps/portal/pages/ContentPage.tsx, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
DROP TRIGGER IF EXISTS account_paths_trigger ON public.accounts;
CREATE TRIGGER account_paths_trigger
AFTER INSERT OR UPDATE OR DELETE ON public.accounts
FOR EACH ROW EXECUTE FUNCTION public.update_account_paths();
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:account_paths_trigger:trigger"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:set_updated_at:function" type="function" identity="set_updated_at" parent="none"]
-- CIL[DOC-MACRO purpose="Auto-set updated_at timestamp"]
-- CIL[DOC-RESPONSIBILITY responsibility="Timestamp maintenance"]
-- CIL[DOC-CONTEXT module="audit" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="TRIGGER result" errors="none" side_effects="Updates updated_at field"]
-- CIL[DOC-MICRO logic_summary="Sets NEW.updated_at to current timestamp" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
CREATE OR REPLACE FUNCTION public.set_updated_at()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = now();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:set_updated_at:function"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:accounts_fks:foreign_keys" type="foreign_keys" identity="accounts_fks" parent="none"]
-- CIL[DOC-MACRO purpose="Add foreign key constraints to accounts"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates FK constraints for accounts table relationships" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.accounts ADD CONSTRAINT fk_accounts_parent 
  FOREIGN KEY (parent_id) REFERENCES public.accounts(id) ON DELETE SET NULL;
ALTER TABLE public.accounts ADD CONSTRAINT fk_accounts_type 
  FOREIGN KEY (type_id) REFERENCES public.types(id) ON DELETE RESTRICT;
ALTER TABLE public.accounts ADD CONSTRAINT fk_accounts_app 
  FOREIGN KEY (app_id) REFERENCES public.apps(id) ON DELETE SET NULL;
ALTER TABLE public.accounts ADD CONSTRAINT fk_accounts_created_by 
  FOREIGN KEY (created_by) REFERENCES public.people(id) ON DELETE SET NULL;
ALTER TABLE public.accounts ADD CONSTRAINT fk_accounts_updated_by 
  FOREIGN KEY (updated_by) REFERENCES public.people(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:accounts_fks:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:people_fks:foreign_keys" type="foreign_keys" identity="people_fks" parent="none"]
-- CIL[DOC-MACRO purpose="Add foreign key constraints to people"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates FK constraints for people table relationships" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.people ADD CONSTRAINT people_account_id_fkey 
  FOREIGN KEY (account_id) REFERENCES public.accounts(id) ON DELETE CASCADE;
ALTER TABLE public.people ADD CONSTRAINT people_app_id_fkey 
  FOREIGN KEY (app_id) REFERENCES public.apps(id) ON DELETE SET NULL;
ALTER TABLE public.people ADD CONSTRAINT people_role_id_fkey 
  FOREIGN KEY (role_id) REFERENCES public.roles(id) ON DELETE SET NULL;
ALTER TABLE public.people ADD CONSTRAINT people_type_id_fkey 
  FOREIGN KEY (type_id) REFERENCES public.types(id) ON DELETE RESTRICT;
ALTER TABLE public.people ADD CONSTRAINT people_created_by_fkey 
  FOREIGN KEY (created_by) REFERENCES public.people(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:people_fks:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:types_fks:foreign_keys" type="foreign_keys" identity="types_fks" parent="none"]
-- CIL[DOC-MACRO purpose="Add foreign key constraints to types"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates FK constraints for types table relationships" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.types ADD CONSTRAINT fk_types_app 
  FOREIGN KEY (app_id) REFERENCES public.apps(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:types_fks:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:apps_fks:foreign_keys" type="foreign_keys" identity="apps_fks" parent="none"]
-- CIL[DOC-MACRO purpose="Add foreign key constraints to apps"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates FK constraints for apps table relationships" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.apps ADD CONSTRAINT fk_apps_account 
  FOREIGN KEY (account_id) REFERENCES public.accounts(id) ON DELETE SET NULL;
ALTER TABLE public.apps ADD CONSTRAINT fk_apps_owner_account 
  FOREIGN KEY (owner_account_id) REFERENCES public.accounts(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:apps_fks:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:roles_fks:foreign_keys" type="foreign_keys" identity="roles_fks" parent="none"]
-- CIL[DOC-MACRO purpose="Add foreign key constraints to roles"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates FK constraints for roles table relationships" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.roles ADD CONSTRAINT fk_roles_app 
  FOREIGN KEY (app_id) REFERENCES public.apps(id) ON DELETE CASCADE;
ALTER TABLE public.roles ADD CONSTRAINT fk_roles_account 
  FOREIGN KEY (account_id) REFERENCES public.accounts(id) ON DELETE CASCADE;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:roles_fks:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:items_fks:foreign_keys" type="foreign_keys" identity="items_fks" parent="none"]
-- CIL[DOC-MACRO purpose="Add foreign key constraints to items"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates FK constraints for items table relationships" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.items ADD CONSTRAINT fk_items_type 
  FOREIGN KEY (type_id) REFERENCES public.types(id) ON DELETE RESTRICT;
ALTER TABLE public.items ADD CONSTRAINT fk_items_account 
  FOREIGN KEY (account_id) REFERENCES public.accounts(id) ON DELETE CASCADE;
ALTER TABLE public.items ADD CONSTRAINT fk_items_app 
  FOREIGN KEY (app_id) REFERENCES public.apps(id) ON DELETE SET NULL;
ALTER TABLE public.items ADD CONSTRAINT fk_items_created_by 
  FOREIGN KEY (created_by) REFERENCES public.people(id) ON DELETE SET NULL;
ALTER TABLE public.items ADD CONSTRAINT fk_items_updated_by 
  FOREIGN KEY (updated_by) REFERENCES public.people(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:items_fks:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:threads_fks:foreign_keys" type="foreign_keys" identity="threads_fks" parent="none"]
-- CIL[DOC-MACRO purpose="Add foreign key constraints to threads"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates FK constraints for threads table relationships" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.threads ADD CONSTRAINT fk_threads_type 
  FOREIGN KEY (type_id) REFERENCES public.types(id) ON DELETE RESTRICT;
ALTER TABLE public.threads ADD CONSTRAINT fk_threads_account 
  FOREIGN KEY (account_id) REFERENCES public.accounts(id) ON DELETE CASCADE;
ALTER TABLE public.threads ADD CONSTRAINT fk_threads_created_by 
  FOREIGN KEY (created_by) REFERENCES public.people(id) ON DELETE SET NULL;
ALTER TABLE public.threads ADD CONSTRAINT fk_threads_updated_by 
  FOREIGN KEY (updated_by) REFERENCES public.people(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:threads_fks:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:messages_fks:foreign_keys" type="foreign_keys" identity="messages_fks" parent="none"]
-- CIL[DOC-MACRO purpose="Add foreign key constraints to messages"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates FK constraints for messages table relationships" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.messages ADD CONSTRAINT fk_messages_type 
  FOREIGN KEY (type_id) REFERENCES public.types(id) ON DELETE RESTRICT;
ALTER TABLE public.messages ADD CONSTRAINT fk_messages_account 
  FOREIGN KEY (account_id) REFERENCES public.accounts(id) ON DELETE CASCADE;
ALTER TABLE public.messages ADD CONSTRAINT fk_messages_thread 
  FOREIGN KEY (thread_id) REFERENCES public.threads(id) ON DELETE CASCADE;
ALTER TABLE public.messages ADD CONSTRAINT fk_messages_created_by 
  FOREIGN KEY (created_by) REFERENCES public.people(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:messages_fks:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:prompt_configs_fks:foreign_keys" type="foreign_keys" identity="prompt_configs_fks" parent="none"]
-- CIL[DOC-MACRO purpose="Add foreign key constraints to prompt_configs"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates FK constraints for prompt_configs table relationships" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.prompt_configs ADD CONSTRAINT fk_prompt_configs_type 
  FOREIGN KEY (type_id) REFERENCES public.types(id) ON DELETE RESTRICT;
ALTER TABLE public.prompt_configs ADD CONSTRAINT fk_prompt_configs_account 
  FOREIGN KEY (account_id) REFERENCES public.accounts(id) ON DELETE CASCADE;
ALTER TABLE public.prompt_configs ADD CONSTRAINT fk_prompt_configs_app 
  FOREIGN KEY (app_id) REFERENCES public.apps(id) ON DELETE SET NULL;
ALTER TABLE public.prompt_configs ADD CONSTRAINT fk_prompt_configs_created_by 
  FOREIGN KEY (created_by) REFERENCES public.people(id) ON DELETE SET NULL;
ALTER TABLE public.prompt_configs ADD CONSTRAINT fk_prompt_configs_updated_by 
  FOREIGN KEY (updated_by) REFERENCES public.people(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:prompt_configs_fks:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:pipeline_executions_fks:foreign_keys" type="foreign_keys" identity="pipeline_executions_fks" parent="none"]
-- CIL[DOC-MACRO purpose="Add foreign key constraints to pipeline_executions"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates FK constraints for pipeline_executions table relationships" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.pipeline_executions ADD CONSTRAINT fk_pipeline_executions_pipeline 
  FOREIGN KEY (pipeline_id) REFERENCES public.pipelines(id) ON DELETE CASCADE;
ALTER TABLE public.pipeline_executions ADD CONSTRAINT fk_pipeline_executions_account 
  FOREIGN KEY (account_id) REFERENCES public.accounts(id) ON DELETE CASCADE;
ALTER TABLE public.pipeline_executions ADD CONSTRAINT fk_pipeline_executions_app 
  FOREIGN KEY (app_id) REFERENCES public.apps(id) ON DELETE SET NULL;
ALTER TABLE public.pipeline_executions ADD CONSTRAINT fk_pipeline_executions_created_by 
  FOREIGN KEY (created_by) REFERENCES public.people(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:pipeline_executions_fks:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:test_runs_fks:foreign_keys" type="foreign_keys" identity="test_runs_fks" parent="none"]
-- CIL[DOC-MACRO purpose="Add foreign key constraints to test_runs"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates FK constraints for test_runs table relationships" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.test_runs ADD CONSTRAINT fk_test_runs_pipeline_execution 
  FOREIGN KEY (pipeline_execution_id) REFERENCES public.pipeline_executions(id) ON DELETE CASCADE;
ALTER TABLE public.test_runs ADD CONSTRAINT fk_test_runs_account 
  FOREIGN KEY (account_id) REFERENCES public.accounts(id) ON DELETE CASCADE;
ALTER TABLE public.test_runs ADD CONSTRAINT fk_test_runs_app 
  FOREIGN KEY (app_id) REFERENCES public.apps(id) ON DELETE SET NULL;
ALTER TABLE public.test_runs ADD CONSTRAINT fk_test_runs_created_by 
  FOREIGN KEY (created_by) REFERENCES public.people(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:test_runs_fks:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:invites_fks:foreign_keys" type="foreign_keys" identity="invites_fks" parent="none"]
-- CIL[DOC-MACRO purpose="Add foreign key constraints to invites"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates FK constraints for invites table relationships" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.invites ADD CONSTRAINT fk_invites_type 
  FOREIGN KEY (type_id) REFERENCES public.types(id) ON DELETE RESTRICT;
ALTER TABLE public.invites ADD CONSTRAINT fk_invites_account 
  FOREIGN KEY (account_id) REFERENCES public.accounts(id) ON DELETE CASCADE;
ALTER TABLE public.invites ADD CONSTRAINT fk_invites_app 
  FOREIGN KEY (app_id) REFERENCES public.apps(id) ON DELETE SET NULL;
ALTER TABLE public.invites ADD CONSTRAINT fk_invites_created_by 
  FOREIGN KEY (created_by) REFERENCES public.people(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:invites_fks:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:api_keys_fks:foreign_keys" type="foreign_keys" identity="api_keys_fks" parent="none"]
-- CIL[DOC-MACRO purpose="Add foreign key constraints to api_keys"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates FK constraints for api_keys table relationships" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.api_keys ADD CONSTRAINT fk_api_keys_type 
  FOREIGN KEY (type_id) REFERENCES public.types(id) ON DELETE RESTRICT;
ALTER TABLE public.api_keys ADD CONSTRAINT fk_api_keys_account 
  FOREIGN KEY (account_id) REFERENCES public.accounts(id) ON DELETE CASCADE;
ALTER TABLE public.api_keys ADD CONSTRAINT fk_api_keys_app 
  FOREIGN KEY (app_id) REFERENCES public.apps(id) ON DELETE SET NULL;
ALTER TABLE public.api_keys ADD CONSTRAINT fk_api_keys_created_by 
  FOREIGN KEY (created_by) REFERENCES public.people(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:api_keys_fks:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:integrations_fks:foreign_keys" type="foreign_keys" identity="integrations_fks" parent="none"]
-- CIL[DOC-MACRO purpose="Add foreign key constraints to integrations"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates FK constraints for integrations table relationships" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.integrations ADD CONSTRAINT fk_integrations_type 
  FOREIGN KEY (type_id) REFERENCES public.types(id) ON DELETE RESTRICT;
ALTER TABLE public.integrations ADD CONSTRAINT fk_integrations_account 
  FOREIGN KEY (account_id) REFERENCES public.accounts(id) ON DELETE CASCADE;
ALTER TABLE public.integrations ADD CONSTRAINT fk_integrations_app 
  FOREIGN KEY (app_id) REFERENCES public.apps(id) ON DELETE SET NULL;
ALTER TABLE public.integrations ADD CONSTRAINT fk_integrations_created_by 
  FOREIGN KEY (created_by) REFERENCES public.people(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:integrations_fks:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:ai_agents_fks:foreign_keys" type="foreign_keys" identity="ai_agents_fks" parent="none"]
-- CIL[DOC-MACRO purpose="Add foreign key constraints to ai_agents"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates FK constraints for ai_agents table relationships" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.ai_agents ADD CONSTRAINT fk_ai_agents_type 
  FOREIGN KEY (type_id) REFERENCES public.types(id) ON DELETE RESTRICT;
ALTER TABLE public.ai_agents ADD CONSTRAINT fk_ai_agents_account 
  FOREIGN KEY (account_id) REFERENCES public.accounts(id) ON DELETE CASCADE;
ALTER TABLE public.ai_agents ADD CONSTRAINT fk_ai_agents_app 
  FOREIGN KEY (app_id) REFERENCES public.apps(id) ON DELETE SET NULL;
ALTER TABLE public.ai_agents ADD CONSTRAINT fk_ai_agents_created_by 
  FOREIGN KEY (created_by) REFERENCES public.people(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:ai_agents_fks:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:item_progress_fks:foreign_keys" type="foreign_keys" identity="item_progress_fks" parent="none"]
-- CIL[DOC-MACRO purpose="Add foreign key constraints to item_progress"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates FK constraints for item_progress table relationships" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.item_progress ADD CONSTRAINT fk_item_progress_item 
  FOREIGN KEY (item_id) REFERENCES public.items(id) ON DELETE CASCADE;
ALTER TABLE public.item_progress ADD CONSTRAINT fk_item_progress_account 
  FOREIGN KEY (account_id) REFERENCES public.accounts(id) ON DELETE CASCADE;
ALTER TABLE public.item_progress ADD CONSTRAINT fk_item_progress_app 
  FOREIGN KEY (app_id) REFERENCES public.apps(id) ON DELETE SET NULL;
ALTER TABLE public.item_progress ADD CONSTRAINT fk_item_progress_created_by 
  FOREIGN KEY (created_by) REFERENCES public.people(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:item_progress_fks:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:logs_fks:foreign_keys" type="foreign_keys" identity="logs_fks" parent="none"]
-- CIL[DOC-MACRO purpose="Add foreign key constraints to logs"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates FK constraints for logs table relationships" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.logs ADD CONSTRAINT fk_logs_type 
  FOREIGN KEY (type_id) REFERENCES public.types(id) ON DELETE RESTRICT;
ALTER TABLE public.logs ADD CONSTRAINT fk_logs_account 
  FOREIGN KEY (account_id) REFERENCES public.accounts(id) ON DELETE CASCADE;
ALTER TABLE public.logs ADD CONSTRAINT fk_logs_app 
  FOREIGN KEY (app_id) REFERENCES public.apps(id) ON DELETE SET NULL;
ALTER TABLE public.logs ADD CONSTRAINT fk_logs_created_by 
  FOREIGN KEY (created_by) REFERENCES public.people(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:logs_fks:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:observability_fks:foreign_keys" type="foreign_keys" identity="observability_fks" parent="none"]
-- CIL[DOC-MACRO purpose="Add foreign key constraints to observability"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates FK constraints for observability table relationships" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.observability ADD CONSTRAINT fk_observability_type 
  FOREIGN KEY (type_id) REFERENCES public.types(id) ON DELETE RESTRICT;
ALTER TABLE public.observability ADD CONSTRAINT fk_observability_account 
  FOREIGN KEY (account_id) REFERENCES public.accounts(id) ON DELETE CASCADE;
ALTER TABLE public.observability ADD CONSTRAINT fk_observability_app 
  FOREIGN KEY (app_id) REFERENCES public.apps(id) ON DELETE SET NULL;
ALTER TABLE public.observability ADD CONSTRAINT fk_observability_created_by 
  FOREIGN KEY (created_by) REFERENCES public.people(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:observability_fks:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:timers_fks:foreign_keys" type="foreign_keys" identity="timers_fks" parent="none"]
-- CIL[DOC-MACRO purpose="Add foreign key constraints to timers"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates FK constraints for timers table relationships" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.timers ADD CONSTRAINT fk_timers_type 
  FOREIGN KEY (type_id) REFERENCES public.types(id) ON DELETE RESTRICT;
ALTER TABLE public.timers ADD CONSTRAINT fk_timers_account 
  FOREIGN KEY (account_id) REFERENCES public.accounts(id) ON DELETE CASCADE;
ALTER TABLE public.timers ADD CONSTRAINT fk_timers_app 
  FOREIGN KEY (app_id) REFERENCES public.apps(id) ON DELETE SET NULL;
ALTER TABLE public.timers ADD CONSTRAINT fk_timers_created_by 
  FOREIGN KEY (created_by) REFERENCES public.people(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:timers_fks:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:triggers_fks:foreign_keys" type="foreign_keys" identity="triggers_fks" parent="none"]
-- CIL[DOC-MACRO purpose="Add foreign key constraints to triggers"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates FK constraints for triggers table relationships" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.triggers ADD CONSTRAINT fk_triggers_type 
  FOREIGN KEY (type_id) REFERENCES public.types(id) ON DELETE RESTRICT;
ALTER TABLE public.triggers ADD CONSTRAINT fk_triggers_account 
  FOREIGN KEY (account_id) REFERENCES public.accounts(id) ON DELETE CASCADE;
ALTER TABLE public.triggers ADD CONSTRAINT fk_triggers_app 
  FOREIGN KEY (app_id) REFERENCES public.apps(id) ON DELETE SET NULL;
ALTER TABLE public.triggers ADD CONSTRAINT fk_triggers_created_by 
  FOREIGN KEY (created_by) REFERENCES public.people(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:triggers_fks:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:roles_fks:foreign_keys" type="foreign_keys" identity="roles_fks" parent="none"]
-- CIL[DOC-MACRO purpose="Add foreign key constraints to roles"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates FK constraints for roles table relationships" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.roles ADD CONSTRAINT fk_roles_type 
  FOREIGN KEY (type_id) REFERENCES public.types(id) ON DELETE RESTRICT;
ALTER TABLE public.roles ADD CONSTRAINT fk_roles_created_by 
  FOREIGN KEY (created_by) REFERENCES public.people(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:roles_fks:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:pipelines_fks:foreign_keys" type="foreign_keys" identity="pipelines_fks" parent="none"]
-- CIL[DOC-MACRO purpose="Add foreign key constraints to pipelines"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates FK constraints for pipelines table relationships" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.pipelines ADD CONSTRAINT fk_pipelines_type 
  FOREIGN KEY (type_id) REFERENCES public.types(id) ON DELETE RESTRICT;
ALTER TABLE public.pipelines ADD CONSTRAINT fk_pipelines_account 
  FOREIGN KEY (account_id) REFERENCES public.accounts(id) ON DELETE CASCADE;
ALTER TABLE public.pipelines ADD CONSTRAINT fk_pipelines_app 
  FOREIGN KEY (app_id) REFERENCES public.apps(id) ON DELETE SET NULL;
ALTER TABLE public.pipelines ADD CONSTRAINT fk_pipelines_created_by 
  FOREIGN KEY (created_by) REFERENCES public.people(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:pipelines_fks:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:people_roles_fks:foreign_keys" type="foreign_keys" identity="people_roles_fks" parent="none"]
-- CIL[DOC-MACRO purpose="Add foreign key constraints to people_roles"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates FK constraints for people_roles relationships" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.people ADD CONSTRAINT people_role_id_fkey 
  FOREIGN KEY (role_id) REFERENCES public.roles(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:people_roles_fks:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:accounts_fks_extra:foreign_keys" type="foreign_keys" identity="accounts_fks_extra" parent="none"]
-- CIL[DOC-MACRO purpose="Add extra foreign key constraints to accounts"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates additional FK constraints for accounts table" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.accounts ADD CONSTRAINT accounts_app_id_fkey 
  FOREIGN KEY (app_id) REFERENCES public.apps(id) ON DELETE SET NULL;
ALTER TABLE public.accounts ADD CONSTRAINT accounts_type_id_fkey 
  FOREIGN KEY (type_id) REFERENCES public.types(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:accounts_fks_extra:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:people_fks_extra:foreign_keys" type="foreign_keys" identity="people_fks_extra" parent="none"]
-- CIL[DOC-MACRO purpose="Add extra foreign key constraints to people"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates additional FK constraints for people table" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.people ADD CONSTRAINT people_app_id_fkey 
  FOREIGN KEY (app_id) REFERENCES public.apps(id) ON DELETE SET NULL;
ALTER TABLE public.people ADD CONSTRAINT people_type_id_fkey 
  FOREIGN KEY (type_id) REFERENCES public.types(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:people_fks_extra:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:types_fks_extra:foreign_keys" type="foreign_keys" identity="types_fks_extra" parent="none"]
-- CIL[DOC-MACRO purpose="Add extra foreign key constraints to types"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates additional FK constraints for types table" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.types ADD CONSTRAINT types_app_id_fkey 
  FOREIGN KEY (app_id) REFERENCES public.apps(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:types_fks_extra:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:apps_fks_extra:foreign_keys" type="foreign_keys" identity="apps_fks_extra" parent="none"]
-- CIL[DOC-MACRO purpose="Add extra foreign key constraints to apps"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates additional FK constraints for apps table" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.apps ADD CONSTRAINT apps_account_id_fkey 
  FOREIGN KEY (account_id) REFERENCES public.accounts(id) ON DELETE SET NULL;
ALTER TABLE public.apps ADD CONSTRAINT apps_owner_account_id_fkey 
  FOREIGN KEY (owner_account_id) REFERENCES public.accounts(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:apps_fks_extra:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:items_fks_extra:foreign_keys" type="foreign_keys" identity="items_fks_extra" parent="none"]
-- CIL[DOC-MACRO purpose="Add extra foreign key constraints to items"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates additional FK constraints for items table" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.items ADD CONSTRAINT items_created_by_fkey 
  FOREIGN KEY (created_by) REFERENCES public.people(id) ON DELETE SET NULL;
ALTER TABLE public.items ADD CONSTRAINT items_updated_by_fkey 
  FOREIGN KEY (updated_by) REFERENCES public.people(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:items_fks_extra:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:threads_fks_extra:foreign_keys" type="foreign_keys" identity="threads_fks_extra" parent="none"]
-- CIL[DOC-MACRO purpose="Add extra foreign key constraints to threads"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates additional FK constraints for threads table" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.threads ADD CONSTRAINT threads_created_by_fkey 
  FOREIGN KEY (created_by) REFERENCES public.people(id) ON DELETE SET NULL;
ALTER TABLE public.threads ADD CONSTRAINT threads_updated_by_fkey 
  FOREIGN KEY (updated_by) REFERENCES public.people(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:threads_fks_extra:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:messages_fks_extra:foreign_keys" type="foreign_keys" identity="messages_fks_extra" parent="none"]
-- CIL[DOC-MACRO purpose="Add extra foreign key constraints to messages"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates additional FK constraints for messages table" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.messages ADD CONSTRAINT messages_created_by_fkey 
  FOREIGN KEY (created_by) REFERENCES public.people(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:messages_fks_extra:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:prompt_configs_fks_extra:foreign_keys" type="foreign_keys" identity="prompt_configs_fks_extra" parent="none"]
-- CIL[DOC-MACRO purpose="Add extra foreign key constraints to prompt_configs"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates additional FK constraints for prompt_configs table" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.prompt_configs ADD CONSTRAINT prompt_configs_created_by_fkey 
  FOREIGN KEY (created_by) REFERENCES public.people(id) ON DELETE SET NULL;
ALTER TABLE public.prompt_configs ADD CONSTRAINT prompt_configs_updated_by_fkey 
  FOREIGN KEY (updated_by) REFERENCES public.people(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:prompt_configs_fks_extra:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:pipeline_executions_fks_extra:foreign_keys" type="foreign_keys" identity="pipeline_executions_fks_extra" parent="none"]
-- CIL[DOC-MACRO purpose="Add extra foreign key constraints to pipeline_executions"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates additional FK constraints for pipeline_executions table" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.pipeline_executions ADD CONSTRAINT pipeline_executions_created_by_fkey 
  FOREIGN KEY (created_by) REFERENCES public.people(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:pipeline_executions_fks_extra:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:test_runs_fks_extra:foreign_keys" type="foreign_keys" identity="test_runs_fks_extra" parent="none"]
-- CIL[DOC-MACRO purpose="Add extra foreign key constraints to test_runs"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates additional FK constraints for test_runs table" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.test_runs ADD CONSTRAINT test_runs_created_by_fkey 
  FOREIGN KEY (created_by) REFERENCES public.people(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:test_runs_fks_extra:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:invites_fks_extra:foreign_keys" type="foreign_keys" identity="invites_fks_extra" parent="none"]
-- CIL[DOC-MACRO purpose="Add extra foreign key constraints to invites"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates additional FK constraints for invites table" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.invites ADD CONSTRAINT invites_created_by_fkey 
  FOREIGN KEY (created_by) REFERENCES public.people(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:invites_fks_extra:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:api_keys_fks_extra:foreign_keys" type="foreign_keys" identity="api_keys_fks_extra" parent="none"]
-- CIL[DOC-MACRO purpose="Add extra foreign key constraints to api_keys"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates additional FK constraints for api_keys table" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.api_keys ADD CONSTRAINT api_keys_created_by_fkey 
  FOREIGN KEY (created_by) REFERENCES public.people(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:api_keys_fks_extra:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:integrations_fks_extra:foreign_keys" type="foreign_keys" identity="integrations_fks_extra" parent="none"]
-- CIL[DOC-MACRO purpose="Add extra foreign key constraints to integrations"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates additional FK constraints for integrations table" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.integrations ADD CONSTRAINT integrations_created_by_fkey 
  FOREIGN KEY (created_by) REFERENCES public.people(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:integrations_fks_extra:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:ai_agents_fks_extra:foreign_keys" type="foreign_keys" identity="ai_agents_fks_extra" parent="none"]
-- CIL[DOC-MACRO purpose="Add extra foreign key constraints to ai_agents"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates additional FK constraints for ai_agents table" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.ai_agents ADD CONSTRAINT ai_agents_created_by_fkey 
  FOREIGN KEY (created_by) REFERENCES public.people(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:ai_agents_fks_extra:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:item_progress_fks_extra:foreign_keys" type="foreign_keys" identity="item_progress_fks_extra" parent="none"]
-- CIL[DOC-MACRO purpose="Add extra foreign key constraints to item_progress"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates additional FK constraints for item_progress table" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.item_progress ADD CONSTRAINT item_progress_created_by_fkey 
  FOREIGN KEY (created_by) REFERENCES public.people(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:item_progress_fks_extra:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:logs_fks_extra:foreign_keys" type="foreign_keys" identity="logs_fks_extra" parent="none"]
-- CIL[DOC-MACRO purpose="Add extra foreign key constraints to logs"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates additional FK constraints for logs table" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.logs ADD CONSTRAINT logs_created_by_fkey 
  FOREIGN KEY (created_by) REFERENCES public.people(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:logs_fks_extra:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:observability_fks_extra:foreign_keys" type="foreign_keys" identity="observability_fks_extra" parent="none"]
-- CIL[DOC-MACRO purpose="Add extra foreign key constraints to observability"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates additional FK constraints for observability table" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.observability ADD CONSTRAINT observability_created_by_fkey 
  FOREIGN KEY (created_by) REFERENCES public.people(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:observability_fks_extra:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:timers_fks_extra:foreign_keys" type="foreign_keys" identity="timers_fks_extra" parent="none"]
-- CIL[DOC-MACRO purpose="Add extra foreign key constraints to timers"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates additional FK constraints for timers table" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.timers ADD CONSTRAINT timers_created_by_fkey 
  FOREIGN KEY (created_by) REFERENCES public.people(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:timers_fks_extra:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:triggers_fks_extra:foreign_keys" type="foreign_keys" identity="triggers_fks_extra" parent="none"]
-- CIL[DOC-MACRO purpose="Add extra foreign key constraints to triggers"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates additional FK constraints for triggers table" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.triggers ADD CONSTRAINT triggers_created_by_fkey 
  FOREIGN KEY (created_by) REFERENCES public.people(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:triggers_fks_extra:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:roles_fks_extra:foreign_keys" type="foreign_keys" identity="roles_fks_extra" parent="none"]
-- CIL[DOC-MACRO purpose="Add extra foreign key constraints to roles"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates additional FK constraints for roles table" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.roles ADD CONSTRAINT roles_created_by_fkey 
  FOREIGN KEY (created_by) REFERENCES public.people(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:roles_fks_extra:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:pipelines_fks_extra:foreign_keys" type="foreign_keys" identity="pipelines_fks_extra" parent="none"]
-- CIL[DOC-MACRO purpose="Add extra foreign key constraints to pipelines"]
-- CIL[DOC-RESPONSIBILITY responsibility="Data integrity enforcement"]
-- CIL[DOC-CONTEXT module="schema" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="constraint violations" side_effects="Modifies schema"]
-- CIL[DOC-MICRO logic_summary="Creates additional FK constraints for pipelines table" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
ALTER TABLE public.pipelines ADD CONSTRAINT pipelines_created_by_fkey 
  FOREIGN KEY (created_by) REFERENCES public.people(id) ON DELETE SET NULL;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:pipelines_fks_extra:foreign_keys"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:triggers_set_updated_at:triggers" type="triggers" identity="triggers_set_updated_at" parent="none"]
-- CIL[DOC-MACRO purpose="Create updated_at triggers for all tables"]
-- CIL[DOC-RESPONSIBILITY responsibility="Timestamp automation"]
-- CIL[DOC-CONTEXT module="audit" layer="data" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="none" side_effects="Creates triggers"]
-- CIL[DOC-MICRO logic_summary="Drops and recreates updated_at triggers for all tables" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: data. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
DROP TRIGGER IF EXISTS set_updated_at_accounts ON public.accounts;
CREATE TRIGGER set_updated_at_accounts
BEFORE UPDATE ON public.accounts
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

DROP TRIGGER IF EXISTS set_updated_at_people ON public.people;
CREATE TRIGGER set_updated_at_people
BEFORE UPDATE ON public.people
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

DROP TRIGGER IF EXISTS set_updated_at_types ON public.types;
CREATE TRIGGER set_updated_at_types
BEFORE UPDATE ON public.types
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

DROP TRIGGER IF EXISTS set_updated_at_apps ON public.apps;
CREATE TRIGGER set_updated_at_apps
BEFORE UPDATE ON public.apps
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

DROP TRIGGER IF EXISTS set_updated_at_items ON public.items;
CREATE TRIGGER set_updated_at_items
BEFORE UPDATE ON public.items
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

DROP TRIGGER IF EXISTS set_updated_at_threads ON public.threads;
CREATE TRIGGER set_updated_at_threads
BEFORE UPDATE ON public.threads
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

DROP TRIGGER IF EXISTS set_updated_at_messages ON public.messages;
CREATE TRIGGER set_updated_at_messages
BEFORE UPDATE ON public.messages
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

DROP TRIGGER IF EXISTS set_updated_at_prompt_configs ON public.prompt_configs;
CREATE TRIGGER set_updated_at_prompt_configs
BEFORE UPDATE ON public.prompt_configs
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

DROP TRIGGER IF EXISTS set_updated_at_pipeline_executions ON public.pipeline_executions;
CREATE TRIGGER set_updated_at_pipeline_executions
BEFORE UPDATE ON public.pipeline_executions
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

DROP TRIGGER IF EXISTS set_updated_at_test_runs ON public.test_runs;
CREATE TRIGGER set_updated_at_test_runs
BEFORE UPDATE ON public.test_runs
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

DROP TRIGGER IF EXISTS set_updated_at_invites ON public.invites;
CREATE TRIGGER set_updated_at_invites
BEFORE UPDATE ON public.invites
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

DROP TRIGGER IF EXISTS set_updated_at_api_keys ON public.api_keys;
CREATE TRIGGER set_updated_at_api_keys
BEFORE UPDATE ON public.api_keys
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

DROP TRIGGER IF EXISTS set_updated_at_integrations ON public.integrations;
CREATE TRIGGER set_updated_at_integrations
BEFORE UPDATE ON public.integrations
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

DROP TRIGGER IF EXISTS set_updated_at_ai_agents ON public.ai_agents;
CREATE TRIGGER set_updated_at_ai_agents
BEFORE UPDATE ON public.ai_agents
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

DROP TRIGGER IF EXISTS set_updated_at_item_progress ON public.item_progress;
CREATE TRIGGER set_updated_at_item_progress
BEFORE UPDATE ON public.item_progress
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

DROP TRIGGER IF EXISTS set_updated_at_logs ON public.logs;
CREATE TRIGGER set_updated_at_logs
BEFORE UPDATE ON public.logs
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

DROP TRIGGER IF EXISTS set_updated_at_observability ON public.observability;
CREATE TRIGGER set_updated_at_observability
BEFORE UPDATE ON public.observability
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

DROP TRIGGER IF EXISTS set_updated_at_timers ON public.timers;
CREATE TRIGGER set_updated_at_timers
BEFORE UPDATE ON public.timers
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

DROP TRIGGER IF EXISTS set_updated_at_triggers ON public.triggers;
CREATE TRIGGER set_updated_at_triggers
BEFORE UPDATE ON public.triggers
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

DROP TRIGGER IF EXISTS set_updated_at_roles ON public.roles;
CREATE TRIGGER set_updated_at_roles
BEFORE UPDATE ON public.roles
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

DROP TRIGGER IF EXISTS set_updated_at_pipelines ON public.pipelines;
CREATE TRIGGER set_updated_at_pipelines
BEFORE UPDATE ON public.pipelines
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

DROP TRIGGER IF EXISTS set_updated_at_account_paths ON public.account_paths;
CREATE TRIGGER set_updated_at_account_paths
BEFORE UPDATE ON public.account_paths
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();

DROP TRIGGER IF EXISTS set_updated_at_people_roles ON public.people_roles;
CREATE TRIGGER set_updated_at_people_roles
BEFORE UPDATE ON public.people_roles
FOR EACH ROW EXECUTE FUNCTION public.set_updated_at();
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/002_rls_and_functions.sql:triggers_set_updated_at:triggers"]