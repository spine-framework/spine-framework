-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/048_kb_prompt_integration.sql:kb_prompt_integration:file" type="file" identity="kb_prompt_integration" parent="~/.framework/migrations/archive/consolidated-previous/048_kb_prompt_integration.sql"]

-- Scope the Workbench Research Agent to the new core KB types and CIL chunks.

UPDATE public.prompt_configs
SET metadata = jsonb_set(
  metadata,
  '{retrieval_policy,item_types}',
  '["kb-spine-internal", "kb-spine-public", "kb-account", "cil_chunk"]'::jsonb,
  true
)
WHERE slug = 'workbench_research';
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/048_kb_prompt_integration.sql:kb_prompt_integration:file"]
