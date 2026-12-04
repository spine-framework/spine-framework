
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/005_auth_user_trigger.sql:module_header:module_header" type="module_header" identity="module_header" parent="none"]
-- CIL[DOC-MACRO purpose="File header marker for the auth user trigger migration"]
-- CIL[DOC-RESPONSIBILITY responsibility="Marks the start of the migration file; contains no executable code"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[\"custom/apps/cortex/pages/operations/OperationsDashboard.tsx\",\".framework/functions/_shared/principal.ts\",\".framework/migrations/025_retype_threads_messages.sql\",\".framework/src/pages/admin/TypeDetailPage.tsx\",\".framework/functions/_shared/schema-utils.ts\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="none" side_effects="none"]
-- CIL[DOC-MICRO logic_summary="Empty module header chunk; provides a boundary marker for the migration file" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-AUDIENCE audience="installer"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: custom/apps/cortex/pages/operations/OperationsDashboard.tsx, .framework/functions/_shared/principal.ts, .framework/migrations/025_retype_threads_messages.sql, .framework/src/pages/admin/TypeDetailPage.tsx, .framework/functions/_shared/schema-utils.ts, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]

-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/005_auth_user_trigger.sql:module_header:module_header"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/005_auth_user_trigger.sql:handle_new_auth_user:function" type="function" identity="handle_new_auth_user" parent="none"]
-- CIL[DOC-MACRO purpose="Create trigger function to sync new auth users to people records"]
-- CIL[DOC-RESPONSIBILITY responsibility="Resolve references, match stub records, bootstrap first user, or insert fallback people row"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[\"custom/apps/cortex/functions/custom_cil-embeddings.ts\",\"custom/apps/portal/pages/ContentPage.tsx\",\"custom/apps/cortex/pages/operations/OperationsDashboard.tsx\",\".framework/functions/_shared/principal.ts\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="NEW row returned; public.people updated or inserted" errors="raises warning if spine-system account or person type is missing" side_effects="selects, updates and inserts public.people rows"]
-- CIL[DOC-MICRO logic_summary="PL/pgSQL function resolves core references, updates invited or pending stubs, bootstraps first user as system_admin, and inserts a minimal active record with ON CONFLICT DO NOTHING" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: custom/apps/cortex/functions/custom_cil-embeddings.ts, custom/apps/portal/pages/ContentPage.tsx, custom/apps/cortex/pages/operations/OperationsDashboard.tsx, .framework/functions/_shared/principal.ts, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
CREATE OR REPLACE FUNCTION public.handle_new_auth_user()
RETURNS TRIGGER LANGUAGE plpgsql SECURITY DEFINER SET search_path = public AS $$
DECLARE
  v_account_id         uuid;
  v_type_id            uuid;
  v_role_id            uuid;
  v_is_first           boolean;
  v_design_schema      jsonb;
  v_validation_schema  jsonb;
  v_stub_id            uuid;
  v_stub_status        text;
BEGIN
  SELECT id INTO v_account_id FROM public.accounts WHERE slug = 'spine-system' LIMIT 1;
  SELECT id, design_schema, validation_schema
    INTO v_type_id, v_design_schema, v_validation_schema
  FROM public.types WHERE kind = 'person' AND slug = 'person' LIMIT 1;

  IF v_account_id IS NULL OR v_type_id IS NULL THEN
    RAISE WARNING 'handle_new_auth_user: spine-system account or person type not found — skipping';
    RETURN NEW;
  END IF;

  SELECT id, status
    INTO v_stub_id, v_stub_status
  FROM public.people
  WHERE email = NEW.email
    AND status IN ('invited', 'pending')
    AND auth_uid IS NULL
  LIMIT 1;

  IF v_stub_id IS NOT NULL THEN
    UPDATE public.people SET
      auth_uid   = NEW.id,
      full_name  = COALESCE(NEW.raw_user_meta_data->>'full_name', full_name, split_part(NEW.email, '@', 1)),
      status     = CASE WHEN v_stub_status = 'invited' THEN 'active' ELSE 'pending' END,
      updated_at = now()
    WHERE id = v_stub_id;

    RETURN NEW;
  END IF;

  SELECT NOT EXISTS (SELECT 1 FROM public.people LIMIT 1) INTO v_is_first;
  IF v_is_first THEN
    SELECT id INTO v_role_id FROM public.roles WHERE slug = 'system_admin' LIMIT 1;
  END IF;

  INSERT INTO public.people (
    id,
    auth_uid,
    email,
    full_name,
    account_id,
    type_id,
    role_id,
    status,
    is_active,
    design_schema,
    validation_schema
  ) VALUES (
    NEW.id,
    NEW.id,
    NEW.email,
    COALESCE(NEW.raw_user_meta_data->>'full_name', split_part(NEW.email, '@', 1)),
    v_account_id,
    v_type_id,
    v_role_id,
    'active',
    true,
    v_design_schema,
    COALESCE(v_validation_schema, '{}'::jsonb)
  )
  ON CONFLICT (id) DO NOTHING;

  RETURN NEW;
END;
$$;

-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/005_auth_user_trigger.sql:handle_new_auth_user:function"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/005_auth_user_trigger.sql:on_auth_user_created:trigger" type="trigger" identity="on_auth_user_created" parent="none"]
-- CIL[DOC-MACRO purpose="Attach AFTER INSERT trigger on auth.users"]
-- CIL[DOC-RESPONSIBILITY responsibility="Register the trigger that executes handle_new_auth_user for each new auth user"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[\".framework/src/components/ui/dialog.tsx\",\"custom/apps/portal/pages/ContentPage.tsx\",\".framework/functions/_shared/principal.ts\",\".framework/migrations/025_retype_threads_messages.sql\",\".framework/src/pages/admin/IntegrationsPage.tsx\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="trigger activation" errors="none" side_effects="creates trigger on auth.users"]
-- CIL[DOC-MICRO logic_summary="CREATE OR REPLACE TRIGGER on_auth_users AFTER INSERT fires handle_new_auth_user FOR EACH ROW" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: .framework/src/components/ui/dialog.tsx, custom/apps/portal/pages/ContentPage.tsx, .framework/functions/_shared/principal.ts, .framework/migrations/025_retype_threads_messages.sql, .framework/src/pages/admin/IntegrationsPage.tsx, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
CREATE OR REPLACE TRIGGER on_auth_user_created
  AFTER INSERT ON auth.users
  FOR EACH ROW EXECUTE FUNCTION public.handle_new_auth_user();
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/005_auth_user_trigger.sql:on_auth_user_created:trigger"]