-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/047_match_embeddings_kb.sql:match_embeddings_kb:file" type="file" identity="match_embeddings_kb" parent="~/.framework/migrations/archive/consolidated-previous/047_match_embeddings_kb.sql"]

-- Update match_embeddings to support item-type/document filtering and to
-- exclude revoked or unapproved embeddings.

CREATE OR REPLACE FUNCTION public.match_embeddings(
  query_embedding     vector(1536),
  match_count         int            DEFAULT 10,
  filter_account_ids  uuid[]         DEFAULT NULL,
  filter_vector_type  text           DEFAULT NULL,
  similarity_threshold float         DEFAULT 0.15,
  filter_item_types   text[]         DEFAULT NULL,
  filter_document_ids text[]         DEFAULT NULL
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
    AND (filter_item_types IS NULL OR e.metadata->>'item_type' = ANY(filter_item_types))
    AND (filter_document_ids IS NULL OR e.document_id = ANY(filter_document_ids))
    AND e.approved_at IS NOT NULL
    AND e.revoked_at IS NULL
    AND (1 - (e.embedding <=> query_embedding)) >= similarity_threshold
  ORDER BY e.embedding <=> query_embedding
  LIMIT match_count;
END
$$;

GRANT EXECUTE ON FUNCTION public.match_embeddings(
  vector(1536), int, uuid[], text, float, text[], text[]
) TO authenticated, service_role, anon;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/047_match_embeddings_kb.sql:match_embeddings_kb:file"]
