
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/023_match_embeddings_rpc.sql:module_header:module_header" type="module_header" identity="module_header" parent="none"]
-- CIL[DOC-MACRO purpose="Migration header for match_embeddings RPC and HNSW index"]
-- CIL[DOC-RESPONSIBILITY responsibility="Declares the migration scope; contains no executable logic"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[\".framework/migrations/015_simplify_apps_table.sql\",\"custom/apps/cortex/pages/operations/OperationsDashboard.tsx\",\"custom/apps/portal/pages/ContentPage.tsx\",\".framework/src/components/ui/table-primitives.tsx\",\".framework/src/pages/admin/TypeDetailPage.tsx\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="none" side_effects="none"]
-- CIL[DOC-MICRO logic_summary="Empty module header chunk; declares the migration scope for adding the match_embeddings vector similarity RPC and optional HNSW index" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-AUDIENCE audience="installer"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: .framework/migrations/015_simplify_apps_table.sql, custom/apps/cortex/pages/operations/OperationsDashboard.tsx, custom/apps/portal/pages/ContentPage.tsx, .framework/src/components/ui/table-primitives.tsx, .framework/src/pages/admin/TypeDetailPage.tsx, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/023_match_embeddings_rpc.sql:module_header:module_header"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/023_match_embeddings_rpc.sql:create_hnsw_index:index" type="index" identity="create_hnsw_index" parent="none"]
-- CIL[DOC-MACRO purpose="Create HNSW index on embeddings.embedding for fast approximate nearest-neighbour search"]
-- CIL[DOC-RESPONSIBILITY responsibility="Conditionally create the embeddings_embedding_hnsw_idx HNSW index using cosine distance operator"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[\".framework/functions/_shared/principal.ts\",\".framework/functions/_shared/schema-utils.ts\",\".framework/src/components/ui/dialog.tsx\",\"custom/apps/portal/pages/ContentPage.tsx\",\".framework/migrations/015_simplify_apps_table.sql\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="index_embeddings_embedding_hnsw_idx" errors="existing_index_ignored" side_effects="schema_alter"]
-- CIL[DOC-MICRO logic_summary="Uses a DO block to check pg_indexes and execute CREATE INDEX with hnsw vector_cosine_ops, m=16, ef_construction=64 only when the index is missing" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: .framework/functions/_shared/principal.ts, .framework/functions/_shared/schema-utils.ts, .framework/src/components/ui/dialog.tsx, custom/apps/portal/pages/ContentPage.tsx, .framework/migrations/015_simplify_apps_table.sql, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
DO $$
BEGIN
  IF NOT EXISTS (
    SELECT 1 FROM pg_indexes
    WHERE schemaname = 'public'
      AND tablename  = 'embeddings'
      AND indexname  = 'embeddings_embedding_hnsw_idx'
  ) THEN
    EXECUTE 'CREATE INDEX embeddings_embedding_hnsw_idx
             ON public.embeddings
             USING hnsw (embedding vector_cosine_ops)
             WITH (m = 16, ef_construction = 64)';
  END IF;
END
$$;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/023_match_embeddings_rpc.sql:create_hnsw_index:index"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/023_match_embeddings_rpc.sql:match_embeddings:function" type="function" identity="match_embeddings" parent="none"]
-- CIL[DOC-MACRO purpose="Return embedding rows ranked by cosine similarity to a query vector"]
-- CIL[DOC-RESPONSIBILITY responsibility="Perform vector similarity search over public.embeddings with optional account, vector_type, and similarity threshold filters"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[\"custom/apps/cortex/functions/custom_cil-embeddings.ts\",\"custom/apps/portal/pages/ContentPage.tsx\",\"custom/apps/cortex/pages/operations/OperationsDashboard.tsx\",\".framework/src/components/ui/table-primitives.tsx\",\".framework/src/pages/admin/RolesPage.tsx\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="TABLE of embedding matches" errors="none_explicit" side_effects="Read-only vector similarity query against public.embeddings"]
-- CIL[DOC-MICRO logic_summary="Computes cosine similarity as 1 - cosine distance, filters by account, vector_type, and similarity threshold, orders ascending distance, and limits to match_count" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: custom/apps/cortex/functions/custom_cil-embeddings.ts, custom/apps/portal/pages/ContentPage.tsx, custom/apps/cortex/pages/operations/OperationsDashboard.tsx, .framework/src/components/ui/table-primitives.tsx, .framework/src/pages/admin/RolesPage.tsx, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]

CREATE OR REPLACE FUNCTION public.match_embeddings(
  query_embedding     vector(1536),
  match_count         int            DEFAULT 10,
  filter_account_ids  uuid[]         DEFAULT NULL,
  filter_vector_type  text           DEFAULT NULL,
  similarity_threshold float         DEFAULT 0.15
)
RETURNS TABLE (
  id              uuid,
  document_id     text,
  content         text,
  metadata        jsonb,
  account_id      uuid,
  similarity      float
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
    (filter_account_ids IS NULL OR e.account_id = ANY(filter_account_ids))
    AND (filter_vector_type IS NULL OR e.metadata->>'vector_type' = filter_vector_type)
    AND (1 - (e.embedding <=> query_embedding)) >= similarity_threshold
  ORDER BY e.embedding <=> query_embedding
  LIMIT match_count;
END
$$;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/023_match_embeddings_rpc.sql:match_embeddings:function"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/023_match_embeddings_rpc.sql:match_embeddings_grants:grant" type="grant" identity="match_embeddings_grants" parent="none"]
-- CIL[DOC-MACRO purpose="Grant execute permission on match_embeddings to authenticated, service_role, and anon roles"]
-- CIL[DOC-RESPONSIBILITY responsibility="Authorize the authenticated, service_role, and anon Postgres roles to call public.match_embeddings"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[\"custom/apps/portal/pages/ContentPage.tsx\",\".framework/functions/_shared/principal.ts\",\"custom/apps/cortex/functions/custom_cil-embeddings.ts\",\"custom/apps/cortex/pages/operations/OperationsDashboard.tsx\",\".framework/src/components/ui/table-primitives.tsx\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="none" side_effects="grants_execute_privilege_on_match_embeddings"]
-- CIL[DOC-MICRO logic_summary="Issues three GRANT EXECUTE statements for public.match_embeddings to authenticated, service_role, and anon roles" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: custom/apps/portal/pages/ContentPage.tsx, .framework/functions/_shared/principal.ts, custom/apps/cortex/functions/custom_cil-embeddings.ts, custom/apps/cortex/pages/operations/OperationsDashboard.tsx, .framework/src/components/ui/table-primitives.tsx, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]

GRANT EXECUTE ON FUNCTION public.match_embeddings(vector, int, uuid[], text, float) TO authenticated;
GRANT EXECUTE ON FUNCTION public.match_embeddings(vector, int, uuid[], text, float) TO service_role;
GRANT EXECUTE ON FUNCTION public.match_embeddings(vector, int, uuid[], text, float) TO anon;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/023_match_embeddings_rpc.sql:match_embeddings_grants:grant"]