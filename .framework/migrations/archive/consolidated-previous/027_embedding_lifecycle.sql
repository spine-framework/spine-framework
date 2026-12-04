
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/027_embedding_lifecycle.sql:module_header:module_header" type="module_header" identity="module_header" parent="none"]
-- CIL[DOC-MACRO purpose="Add lifecycle columns and a partial index to the embeddings table"]
-- CIL[DOC-RESPONSIBILITY responsibility="Owns schema changes for embedding lifecycle tracking"]
-- CIL[DOC-CONTEXT module="embedding lifecycle migration" layer="database" related_files="[\"custom/apps/cortex/functions/custom_cil-embeddings.ts\",\"custom/apps/portal/pages/ContentPage.tsx\",\"custom/apps/cortex/pages/operations/OperationsDashboard.tsx\",\".framework/migrations/015_simplify_apps_table.sql\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="migration syntax errors" side_effects="alters public.embeddings and creates embeddings_active_idx"]
-- CIL[DOC-MICRO logic_summary="Adds approved_at, revoked_at, content_hash columns plus a partial index on active embeddings" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-AUDIENCE audience="installer"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: custom/apps/cortex/functions/custom_cil-embeddings.ts, custom/apps/portal/pages/ContentPage.tsx, custom/apps/cortex/pages/operations/OperationsDashboard.tsx, .framework/migrations/015_simplify_apps_table.sql, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]

ALTER TABLE public.embeddings
  ADD COLUMN IF NOT EXISTS approved_at  timestamptz DEFAULT now(),
  ADD COLUMN IF NOT EXISTS revoked_at   timestamptz DEFAULT NULL,
  ADD COLUMN IF NOT EXISTS content_hash text        DEFAULT NULL;

CREATE INDEX IF NOT EXISTS embeddings_active_idx
  ON public.embeddings (account_id, document_id)
  WHERE approved_at IS NOT NULL AND revoked_at IS NULL;


-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/027_embedding_lifecycle.sql:module_header:module_header"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/027_embedding_lifecycle.sql:revoke_embeddings_for_item:function" type="function" identity="revoke_embeddings_for_item" parent="none"]
-- CIL[DOC-MACRO purpose="Revoke all active embeddings for a given item"]
-- CIL[DOC-RESPONSIBILITY responsibility="Set revoked_at on embeddings for the supplied item_id"]
-- CIL[DOC-CONTEXT module="embedding lifecycle migration" layer="database" related_files="[\".framework/migrations/015_simplify_apps_table.sql\",\"custom/apps/cortex/functions/custom_cil-embeddings.ts\",\".framework/src/pages/admin/TypeDetailPage.tsx\",\".framework/functions/_shared/principal.ts\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="integer count of revoked rows" errors="none" side_effects="Updates revoked_at on public.embeddings for matching rows"]
-- CIL[DOC-MICRO logic_summary="UPDATE embeddings SET revoked_at = now() WHERE document_id = p_item_id::text AND revoked_at IS NULL, then returns ROW_COUNT" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: .framework/migrations/015_simplify_apps_table.sql, custom/apps/cortex/functions/custom_cil-embeddings.ts, .framework/src/pages/admin/TypeDetailPage.tsx, .framework/functions/_shared/principal.ts, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
CREATE OR REPLACE FUNCTION public.revoke_embeddings_for_item(p_item_id uuid)
RETURNS integer
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_count integer;
BEGIN
  UPDATE public.embeddings
  SET    revoked_at = now()
  WHERE  document_id = p_item_id::text
  AND    revoked_at  IS NULL;

  GET DIAGNOSTICS v_count = ROW_COUNT;
  RETURN v_count;
END;
$$;

-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/027_embedding_lifecycle.sql:revoke_embeddings_for_item:function"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/027_embedding_lifecycle.sql:approve_embeddings_for_item:function" type="function" identity="approve_embeddings_for_item" parent="none"]
-- CIL[DOC-MACRO purpose="Approve and clear revocation for all embeddings of an item"]
-- CIL[DOC-RESPONSIBILITY responsibility="Set approved_at and clear revoked_at for the supplied item_id"]
-- CIL[DOC-CONTEXT module="embedding lifecycle migration" layer="database" related_files="[\"custom/apps/portal/pages/ContentPage.tsx\",\"custom/apps/cortex/functions/custom_cil-embeddings.ts\",\".framework/functions/_shared/principal.ts\",\"custom/apps/cortex/pages/operations/OperationsDashboard.tsx\",\".framework/src/pages/admin/TypeDetailPage.tsx\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="integer count of updated rows" errors="none" side_effects="Updates approved_at and revoked_at on public.embeddings"]
-- CIL[DOC-MICRO logic_summary="UPDATE embeddings SET approved_at = now(), revoked_at = NULL WHERE document_id = p_item_id::text, then returns ROW_COUNT" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: custom/apps/portal/pages/ContentPage.tsx, custom/apps/cortex/functions/custom_cil-embeddings.ts, .framework/functions/_shared/principal.ts, custom/apps/cortex/pages/operations/OperationsDashboard.tsx, .framework/src/pages/admin/TypeDetailPage.tsx, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
CREATE OR REPLACE FUNCTION public.approve_embeddings_for_item(p_item_id uuid)
RETURNS integer
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
DECLARE
  v_count integer;
BEGIN
  UPDATE public.embeddings
  SET    approved_at = now(),
         revoked_at  = NULL
  WHERE  document_id = p_item_id::text;

  GET DIAGNOSTICS v_count = ROW_COUNT;
  RETURN v_count;
END;
$$;

-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/027_embedding_lifecycle.sql:approve_embeddings_for_item:function"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/027_embedding_lifecycle.sql:helper_grants:standalone" type="standalone" identity="helper_grants" parent="none"]
-- CIL[DOC-MACRO purpose="Grant execute on lifecycle helper functions to service_role"]
-- CIL[DOC-RESPONSIBILITY responsibility="Authorizes service_role to call revoke and approve helper functions"]
-- CIL[DOC-CONTEXT module="embedding lifecycle migration" layer="database" related_files="[\"custom/apps/cortex/functions/custom_cil-embeddings.ts\",\".framework/migrations/025_retype_threads_messages.sql\",\"custom/apps/portal/pages/ContentPage.tsx\",\".framework/functions/_shared/principal.ts\",\".framework/functions/_shared/schema-utils.ts\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="none" side_effects="Grants execute permissions on helper functions in PostgreSQL"]
-- CIL[DOC-MICRO logic_summary="Issues GRANT EXECUTE on revoke_embeddings_for_item and approve_embeddings_for_item to service_role" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: custom/apps/cortex/functions/custom_cil-embeddings.ts, .framework/migrations/025_retype_threads_messages.sql, custom/apps/portal/pages/ContentPage.tsx, .framework/functions/_shared/principal.ts, .framework/functions/_shared/schema-utils.ts, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
GRANT EXECUTE ON FUNCTION public.revoke_embeddings_for_item(uuid) TO service_role;
GRANT EXECUTE ON FUNCTION public.approve_embeddings_for_item(uuid) TO service_role;


-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/027_embedding_lifecycle.sql:helper_grants:standalone"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/027_embedding_lifecycle.sql:sync_item_embeddings:function" type="function" identity="sync_item_embeddings" parent="none"]
-- CIL[DOC-MACRO purpose="Synchronize embedding approval with item status changes"]
-- CIL[DOC-RESPONSIBILITY responsibility="Trigger function that approves or revokes embeddings based on item status"]
-- CIL[DOC-CONTEXT module="embedding lifecycle migration" layer="database" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="NEW row" errors="none" side_effects="Calls approve_embeddings_for_item or revoke_embeddings_for_item"]
-- CIL[DOC-MICRO logic_summary="If status changed to published, approve embeddings; otherwise revoke embeddings; returns NEW" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
CREATE OR REPLACE FUNCTION public.sync_item_embeddings()
RETURNS TRIGGER
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  IF OLD.status IS NOT DISTINCT FROM NEW.status THEN
    RETURN NEW;
  END IF;

  IF NEW.status = 'published' THEN
    PERFORM public.approve_embeddings_for_item(NEW.id);
  ELSE
    PERFORM public.revoke_embeddings_for_item(NEW.id);
  END IF;

  RETURN NEW;
END;
$$;

-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/027_embedding_lifecycle.sql:sync_item_embeddings:function"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/027_embedding_lifecycle.sql:items_embedding_sync_trigger:trigger" type="trigger" identity="items_embedding_sync_trigger" parent="none"]
-- CIL[DOC-MACRO purpose="Attach sync_item_embeddings trigger to the items table"]
-- CIL[DOC-RESPONSIBILITY responsibility="Defines the trigger that fires after status updates on public.items"]
-- CIL[DOC-CONTEXT module="embedding lifecycle migration" layer="database" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="none" side_effects="Creates AFTER UPDATE OF status trigger on public.items"]
-- CIL[DOC-MICRO logic_summary="Drops existing trigger if any and creates items_embedding_sync after each status update" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
DROP TRIGGER IF EXISTS items_embedding_sync ON public.items;
CREATE TRIGGER items_embedding_sync
  AFTER UPDATE OF status ON public.items
  FOR EACH ROW
  EXECUTE FUNCTION public.sync_item_embeddings();

-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/027_embedding_lifecycle.sql:items_embedding_sync_trigger:trigger"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/027_embedding_lifecycle.sql:match_embeddings:function" type="function" identity="match_embeddings" parent="none"]
-- CIL[DOC-MACRO purpose="Search embeddings by vector similarity with lifecycle and type filters"]
-- CIL[DOC-RESPONSIBILITY responsibility="Return ranked embedding matches filtered by approval state, vector type, and item type"]
-- CIL[DOC-CONTEXT module="embedding lifecycle migration" layer="database" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="TABLE of approved embedding matches" errors="none_explicit" side_effects="Read-only vector similarity query against public.embeddings"]
-- CIL[DOC-MICRO logic_summary="Computes cosine similarity and filters on approved_at, revoked_at, account, vector type, item type, and similarity threshold" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]

CREATE OR REPLACE FUNCTION public.match_embeddings(
  query_embedding      vector(1536),
  match_count          int            DEFAULT 10,
  filter_account_ids   uuid[]         DEFAULT NULL,
  filter_vector_type   text           DEFAULT NULL,
  similarity_threshold float          DEFAULT 0.15,
  filter_item_types    text[]         DEFAULT NULL
)
RETURNS TABLE (
  id           uuid,
  document_id  text,
  content      text,
  metadata     jsonb,
  account_id   uuid,
  similarity   float
)
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public
AS $$
BEGIN
  RETURN QUERY
  SELECT
    e.id,
    e.document_id,
    e.content,
    e.metadata,
    e.account_id,
    1 - (e.embedding <=> query_embedding) AS similarity
  FROM public.embeddings e
  WHERE
    e.approved_at IS NOT NULL
    AND e.revoked_at  IS NULL

    AND (filter_account_ids IS NULL OR e.account_id = ANY(filter_account_ids))

    AND (filter_vector_type IS NULL OR e.metadata->>'vector_type' = filter_vector_type)

    AND (filter_item_types IS NULL OR e.metadata->>'item_type' = ANY(filter_item_types))

    AND (1 - (e.embedding <=> query_embedding)) >= similarity_threshold

  ORDER BY e.embedding <=> query_embedding
  LIMIT match_count;
END;
$$;

GRANT EXECUTE ON FUNCTION public.match_embeddings(vector, int, uuid[], text, float, text[]) TO authenticated;
GRANT EXECUTE ON FUNCTION public.match_embeddings(vector, int, uuid[], text, float, text[]) TO service_role;
GRANT EXECUTE ON FUNCTION public.match_embeddings(vector, int, uuid[], text, float, text[]) TO anon;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/027_embedding_lifecycle.sql:match_embeddings:function"]