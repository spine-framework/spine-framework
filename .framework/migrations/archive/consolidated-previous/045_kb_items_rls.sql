-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/045_kb_items_rls.sql:kb_items_rls:file" type="file" identity="kb_items_rls" parent="~/.framework/migrations/archive/consolidated-previous/045_kb_items_rls.sql"]

DROP POLICY IF EXISTS items_access ON public.items;

CREATE POLICY items_access ON public.items FOR ALL
  USING (
    account_id IN (SELECT public.get_accessible_accounts(public.current_actor_id()))
    OR (design_schema->>'scope' = 'platform' AND public.current_actor_id() IS NOT NULL)
    OR public.current_actor_id() IS NULL
  );

CREATE INDEX IF NOT EXISTS items_status_idx ON public.items (status);
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/045_kb_items_rls.sql:kb_items_rls:file"]
