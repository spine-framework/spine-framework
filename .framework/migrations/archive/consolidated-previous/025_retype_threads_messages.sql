
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/025_retype_threads_messages.sql:module_header:module_header" type="module_header" identity="module_header" parent="none"]
-- CIL[DOC-MACRO purpose="Migration header for retyping support/community threads and messages"]
-- CIL[DOC-RESPONSIBILITY responsibility="Declares the migration scope; contains no executable logic"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[\".framework/migrations/015_simplify_apps_table.sql\",\"custom/apps/cortex/pages/operations/OperationsDashboard.tsx\",\"custom/apps/portal/pages/ContentPage.tsx\",\".framework/src/components/ui/table-primitives.tsx\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="none" side_effects="none"]
-- CIL[DOC-MICRO logic_summary="Empty module header chunk; declares the migration scope for retyping existing threads and messages to support/community domain types" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-AUDIENCE audience="installer"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: .framework/migrations/015_simplify_apps_table.sql, custom/apps/cortex/pages/operations/OperationsDashboard.tsx, custom/apps/portal/pages/ContentPage.tsx, .framework/src/components/ui/table-primitives.tsx, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/025_retype_threads_messages.sql:module_header:module_header"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/025_retype_threads_messages.sql:tmp_first_type_id:function" type="function" identity="tmp_first_type_id" parent="none"]
-- CIL[DOC-MACRO purpose="Return the first active type id for a given slug"]
-- CIL[DOC-RESPONSIBILITY responsibility="Look up the first active public.types row matching the slug ordered by created_at"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[\".framework/src/pages/admin/TypeDetailPage.tsx\",\".framework/functions/_shared/schema-utils.ts\",\"custom/apps/cortex/pages/operations/OperationsDashboard.tsx\",\".framework/functions/_shared/principal.ts\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="uuid" errors="no_match_returns_null" side_effects="read-only query against public.types"]
-- CIL[DOC-MICRO logic_summary="Selects id from public.types where slug matches and is_active is true, ordered by created_at and limited to one row" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: .framework/src/pages/admin/TypeDetailPage.tsx, .framework/functions/_shared/schema-utils.ts, custom/apps/cortex/pages/operations/OperationsDashboard.tsx, .framework/functions/_shared/principal.ts, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
CREATE OR REPLACE FUNCTION public._tmp_first_type_id(p_slug text)
RETURNS uuid AS $$
  SELECT id FROM public.types WHERE slug = p_slug AND is_active = true ORDER BY created_at LIMIT 1;
$$ LANGUAGE sql STABLE;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/025_retype_threads_messages.sql:tmp_first_type_id:function"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/025_retype_threads_messages.sql:fix_generic_thread_message_scope:update" type="update" identity="fix_generic_thread_message_scope" parent="none"]
-- CIL[DOC-MACRO purpose="Set design_schema scope to account for generic thread and message types"]
-- CIL[DOC-RESPONSIBILITY responsibility="Ensure the generic thread and message types are scoped to account"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[\"custom/apps/portal/pages/ContentPage.tsx\",\"custom/apps/cortex/pages/operations/OperationsDashboard.tsx\",\"custom/apps/cortex/functions/custom_cil-embeddings.ts\",\".framework/src/pages/admin/TypeDetailPage.tsx\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="none" side_effects="updates design_schema on public.types rows for thread and message slugs"]
-- CIL[DOC-MICRO logic_summary="Uses jsonb_set to set design_schema->scope to account for active thread and message type rows where the scope is not already account" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: custom/apps/portal/pages/ContentPage.tsx, custom/apps/cortex/pages/operations/OperationsDashboard.tsx, custom/apps/cortex/functions/custom_cil-embeddings.ts, .framework/src/pages/admin/TypeDetailPage.tsx, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]


UPDATE public.types
SET design_schema = jsonb_set(
  COALESCE(design_schema, '{}'::jsonb),
  '{scope}',
  '"account"'
)
WHERE slug IN ('thread', 'message')
  AND is_active = true
  AND COALESCE(design_schema->>'scope', 'platform') != 'account';
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/025_retype_threads_messages.sql:fix_generic_thread_message_scope:update"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/025_retype_threads_messages.sql:deactivate_stale_community_reply:update" type="update" identity="deactivate_stale_community_reply" parent="none"]
-- CIL[DOC-MACRO purpose="Deactivate stale community_reply item type"]
-- CIL[DOC-RESPONSIBILITY responsibility="Mark any active community_reply item type as inactive to prevent shadowing the message type"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[\".framework/src/pages/admin/TypeDetailPage.tsx\",\"custom/apps/cortex/pages/operations/OperationsDashboard.tsx\",\".framework/functions/_shared/schema-utils.ts\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="none" side_effects="sets is_active=false on matching public.types rows"]
-- CIL[DOC-MICRO logic_summary="Updates public.types set is_active=false where slug is community_reply, kind is item, and is_active is true" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: .framework/src/pages/admin/TypeDetailPage.tsx, custom/apps/cortex/pages/operations/OperationsDashboard.tsx, .framework/functions/_shared/schema-utils.ts, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]

UPDATE public.types
SET is_active = false
WHERE slug = 'community_reply'
  AND kind = 'item'
  AND is_active = true;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/025_retype_threads_messages.sql:deactivate_stale_community_reply:update"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/025_retype_threads_messages.sql:create_domain_types:do" type="do" identity="create_domain_types" parent="none"]
-- CIL[DOC-MACRO purpose="Create support and community thread/message domain types"]
-- CIL[DOC-RESPONSIBILITY responsibility="Ensure support_thread, support_reply, community_thread, and community_reply types exist with correct kind, scope, and permissions"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[\"custom/apps/portal/pages/ContentPage.tsx\",\"custom/apps/cortex/pages/operations/OperationsDashboard.tsx\",\".framework/src/pages/admin/TypeDetailPage.tsx\",\".framework/src/components/ui/dialog.tsx\",\".framework/src/pages/admin/RolesPage.tsx\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="four domain types inserted or unchanged" errors="existing_type_ignored" side_effects="inserts rows into public.types"]
-- CIL[DOC-MICRO logic_summary="Uses a DO block to resolve an owner app_id then conditionally inserts four domain types with record_permissions and scope set to account or platform" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: custom/apps/portal/pages/ContentPage.tsx, custom/apps/cortex/pages/operations/OperationsDashboard.tsx, .framework/src/pages/admin/TypeDetailPage.tsx, .framework/src/components/ui/dialog.tsx, .framework/src/pages/admin/RolesPage.tsx, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]

DO $$
DECLARE
  v_owner_app_id uuid;
BEGIN
  SELECT app_id INTO v_owner_app_id
  FROM public.types
  WHERE slug IN ('support_ticket', 'community_post')
    AND is_active = true
  LIMIT 1;

  IF v_owner_app_id IS NULL THEN
    SELECT id INTO v_owner_app_id FROM public.apps WHERE slug = 'portal' AND is_active = true LIMIT 1;
  END IF;

  IF v_owner_app_id IS NULL THEN
    SELECT id INTO v_owner_app_id FROM public.apps WHERE is_active = true LIMIT 1;
  END IF;


  IF NOT EXISTS (SELECT 1 FROM public.types WHERE slug = 'support_thread' AND kind = 'thread' AND is_active = true) THEN
    INSERT INTO public.types (id, app_id, kind, slug, name, description, icon, color, ownership, is_active, validation_schema, design_schema)
    VALUES (
      gen_random_uuid(),
      v_owner_app_id,
      'thread',
      'support_thread',
      'Support Thread',
      'Customer-visible conversation thread attached to a support ticket',
      'message-square',
      '#EF4444',
      'tenant',
      true,
      '{}'::jsonb,
      jsonb_build_object(
        'scope', 'account',
        'record_permissions', jsonb_build_object(
          'system_admin', ARRAY['create', 'read', 'update', 'delete'],
          'support_admin', ARRAY['create', 'read', 'update'],
          'support', ARRAY['create', 'read', 'update'],
          'member_admin', ARRAY['create', 'read', 'update'],
          'member', ARRAY['create', 'read', 'update']
        )
      )
    );
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.types WHERE slug = 'support_reply' AND kind = 'message' AND is_active = true) THEN
    INSERT INTO public.types (id, app_id, kind, slug, name, description, icon, color, ownership, is_active, validation_schema, design_schema)
    VALUES (
      gen_random_uuid(),
      v_owner_app_id,
      'message',
      'support_reply',
      'Support Reply',
      'Customer or agent message within a support thread',
      'message-circle',
      '#EF4444',
      'tenant',
      true,
      '{}'::jsonb,
      jsonb_build_object(
        'scope', 'account',
        'record_permissions', jsonb_build_object(
          'system_admin', ARRAY['create', 'read', 'update', 'delete'],
          'support_admin', ARRAY['create', 'read', 'update'],
          'support', ARRAY['create', 'read', 'update'],
          'member_admin', ARRAY['create', 'read', 'update'],
          'member', ARRAY['create', 'read', 'update']
        )
      )
    );
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.types WHERE slug = 'community_thread' AND kind = 'thread' AND is_active = true) THEN
    INSERT INTO public.types (id, app_id, kind, slug, name, description, icon, color, ownership, is_active, validation_schema, design_schema)
    VALUES (
      gen_random_uuid(),
      v_owner_app_id,
      'thread',
      'community_thread',
      'Community Thread',
      'Public discussion thread attached to a community post',
      'users',
      '#6366F1',
      'tenant',
      true,
      '{}'::jsonb,
      jsonb_build_object(
        'scope', 'platform',
        'record_permissions', jsonb_build_object(
          'system_admin', ARRAY['create', 'read', 'update', 'delete'],
          'support_admin', ARRAY['create', 'read', 'update'],
          'support', ARRAY['create', 'read', 'update'],
          'member_admin', ARRAY['create', 'read', 'update'],
          'member', ARRAY['create', 'read', 'update']
        )
      )
    );
  END IF;

  IF NOT EXISTS (SELECT 1 FROM public.types WHERE slug = 'community_reply' AND kind = 'message' AND is_active = true) THEN
    INSERT INTO public.types (id, app_id, kind, slug, name, description, icon, color, ownership, is_active, validation_schema, design_schema)
    VALUES (
      gen_random_uuid(),
      v_owner_app_id,
      'message',
      'community_reply',
      'Community Reply',
      'Public reply within a community thread',
      'message-circle',
      '#22C55E',
      'tenant',
      true,
      '{}'::jsonb,
      jsonb_build_object(
        'scope', 'platform',
        'record_permissions', jsonb_build_object(
          'system_admin', ARRAY['create', 'read', 'update', 'delete'],
          'support_admin', ARRAY['create', 'read', 'update'],
          'support', ARRAY['create', 'read', 'update'],
          'member_admin', ARRAY['create', 'read', 'update'],
          'member', ARRAY['create', 'read', 'update']
        )
      )
    );
  END IF;
END $$;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/025_retype_threads_messages.sql:create_domain_types:do"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/025_retype_threads_messages.sql:retype_support_threads:update" type="update" identity="retype_support_threads" parent="none"]
-- CIL[DOC-MACRO purpose="Retype threads attached to support tickets as support_thread"]
-- CIL[DOC-RESPONSIBILITY responsibility="Update thread type_id, design_schema, and validation_schema for support threads"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="retyped support threads" errors="none_explicit" side_effects="updates public.threads rows"]
-- CIL[DOC-MICRO logic_summary="Updates public.threads joined to support_ticket items to use the support_thread type_id and inherit its schemas while preserving the original scope" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]

UPDATE public.threads t
SET
  type_id = public._tmp_first_type_id('support_thread'),
  design_schema = jsonb_set(
    (SELECT design_schema FROM public.types WHERE id = public._tmp_first_type_id('support_thread')),
    '{scope}',
    COALESCE(t.design_schema->'scope', '"account"')::jsonb
  ),
  validation_schema = (SELECT validation_schema FROM public.types WHERE id = public._tmp_first_type_id('support_thread'))
FROM public.items i
WHERE t.target_type = 'items'
  AND t.target_id = i.id
  AND i.type_id = public._tmp_first_type_id('support_ticket')
  AND t.type_id != public._tmp_first_type_id('support_thread');
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/025_retype_threads_messages.sql:retype_support_threads:update"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/025_retype_threads_messages.sql:retype_community_threads:update" type="update" identity="retype_community_threads" parent="none"]
-- CIL[DOC-MACRO purpose="Retype threads attached to community posts as community_thread"]
-- CIL[DOC-RESPONSIBILITY responsibility="Update thread type_id, design_schema, and validation_schema for community threads"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="retyped community threads" errors="none_explicit" side_effects="updates public.threads rows"]
-- CIL[DOC-MICRO logic_summary="Updates public.threads joined to community_post items to use the community_thread type_id and inherit its schemas while preserving the original scope" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]

UPDATE public.threads t
SET
  type_id = public._tmp_first_type_id('community_thread'),
  design_schema = jsonb_set(
    (SELECT design_schema FROM public.types WHERE id = public._tmp_first_type_id('community_thread')),
    '{scope}',
    COALESCE(t.design_schema->'scope', '"platform"')::jsonb
  ),
  validation_schema = (SELECT validation_schema FROM public.types WHERE id = public._tmp_first_type_id('community_thread'))
FROM public.items i
WHERE t.target_type = 'items'
  AND t.target_id = i.id
  AND i.type_id = public._tmp_first_type_id('community_post')
  AND t.type_id != public._tmp_first_type_id('community_thread');
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/025_retype_threads_messages.sql:retype_community_threads:update"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/025_retype_threads_messages.sql:retype_support_messages:update" type="update" identity="retype_support_messages" parent="none"]
-- CIL[DOC-MACRO purpose="Retype messages in support threads as support_reply"]
-- CIL[DOC-RESPONSIBILITY responsibility="Update message type_id, design_schema, and validation_schema for support messages"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="retyped support messages" errors="none_explicit" side_effects="updates public.messages rows"]
-- CIL[DOC-MICRO logic_summary="Updates public.messages joined to support_thread threads to use the support_reply type_id and inherit its schemas while preserving the original scope" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]

UPDATE public.messages m
SET
  type_id = public._tmp_first_type_id('support_reply'),
  design_schema = jsonb_set(
    (SELECT design_schema FROM public.types WHERE id = public._tmp_first_type_id('support_reply')),
    '{scope}',
    COALESCE(t.design_schema->'scope', '"account"')::jsonb
  ),
  validation_schema = (SELECT validation_schema FROM public.types WHERE id = public._tmp_first_type_id('support_reply'))
FROM public.threads t
WHERE m.thread_id = t.id
  AND t.type_id = public._tmp_first_type_id('support_thread')
  AND m.type_id != public._tmp_first_type_id('support_reply');
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/025_retype_threads_messages.sql:retype_support_messages:update"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/025_retype_threads_messages.sql:retype_community_messages:update" type="update" identity="retype_community_messages" parent="none"]
-- CIL[DOC-MACRO purpose="Retype messages in community threads as community_reply"]
-- CIL[DOC-RESPONSIBILITY responsibility="Update message type_id, design_schema, and validation_schema for community messages"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="retyped community messages" errors="none_explicit" side_effects="updates public.messages rows"]
-- CIL[DOC-MICRO logic_summary="Updates public.messages joined to community_thread threads to use the community_reply type_id and inherit its schemas while preserving the original scope" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]

UPDATE public.messages m
SET
  type_id = public._tmp_first_type_id('community_reply'),
  design_schema = jsonb_set(
    (SELECT design_schema FROM public.types WHERE id = public._tmp_first_type_id('community_reply')),
    '{scope}',
    COALESCE(t.design_schema->'scope', '"platform"')::jsonb
  ),
  validation_schema = (SELECT validation_schema FROM public.types WHERE id = public._tmp_first_type_id('community_reply'))
FROM public.threads t
WHERE m.thread_id = t.id
  AND t.type_id = public._tmp_first_type_id('community_thread')
  AND m.type_id != public._tmp_first_type_id('community_reply');
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/025_retype_threads_messages.sql:retype_community_messages:update"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/025_retype_threads_messages.sql:drop_tmp_first_type_id:drop" type="drop" identity="drop_tmp_first_type_id" parent="none"]
-- CIL[DOC-MACRO purpose="Drop temporary helper function"]
-- CIL[DOC-RESPONSIBILITY responsibility="Remove the _tmp_first_type_id helper function created earlier in this migration"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="none_if_missing" side_effects="drops public._tmp_first_type_id(text)"]
-- CIL[DOC-MICRO logic_summary="Issues DROP FUNCTION IF EXISTS on public._tmp_first_type_id(text) to clean up the temporary helper" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]

DROP FUNCTION IF EXISTS public._tmp_first_type_id(text);
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/025_retype_threads_messages.sql:drop_tmp_first_type_id:drop"]