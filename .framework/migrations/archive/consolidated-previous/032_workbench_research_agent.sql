-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/032_workbench_research_agent.sql:workbench_research_agent:file" type="file" identity="workbench_research_agent" parent="~/.framework/migrations/archive/consolidated-previous/032_workbench_research_agent.sql"]
-- Seed the Workbench Research Agent and its prompt config so the
-- custom_workbench-research Netlify function can resolve them at runtime.
-- This migration is idempotent: it upserts by (app_id, name) for agents
-- and (app_id, slug) for prompt configs, scoped to the workbench app.

INSERT INTO public.ai_agents (
  app_id,
  name,
  description,
  agent_type,
  model_config,
  system_prompt,
  tools,
  capabilities,
  constraints,
  metadata,
  ownership,
  is_system,
  is_active
)
SELECT
  id,
  'Workbench Research Agent',
  'Internal research agent for workbench work items. Searches CIL and knowledge base sources and returns a concise summary with citations.',
  'engineering',
  '{"model": "gpt-4o-mini", "temperature": 0.2, "max_tokens": 1500}'::jsonb,
  $$You are an engineering research assistant. Your job is to help a work item owner find relevant code and knowledge base sources.

You can only use the retrieved sources provided in your context. For each source you cite, include the title and, when available, the file path or document ID. If the sources are only partially relevant, still cite the closest matches and explain what they cover, then suggest how to refine the search. Only say "no relevant sources" if the retrieved list is completely empty.

Format your answer as concise prose followed by a short takeaway. Do not invent functionality, APIs, or KB articles that are not in the retrieved sources.

If the work item context is unclear, state what information is missing rather than guessing.$$,
  '[]'::jsonb,
  '["rag_search"]'::jsonb,
  '{"visibility": "internal_only", "max_context_tokens": 12000}'::jsonb,
  '{"default_prompt_config_slug": "workbench_research", "owned_by": "workbench"}'::jsonb,
  'platform',
  true,
  true
FROM public.apps
WHERE slug = 'workbench'
ON CONFLICT (app_id, name) DO UPDATE SET
  description = EXCLUDED.description,
  agent_type = EXCLUDED.agent_type,
  model_config = EXCLUDED.model_config,
  system_prompt = EXCLUDED.system_prompt,
  tools = EXCLUDED.tools,
  capabilities = EXCLUDED.capabilities,
  constraints = EXCLUDED.constraints,
  metadata = EXCLUDED.metadata,
  ownership = EXCLUDED.ownership,
  is_system = EXCLUDED.is_system,
  is_active = EXCLUDED.is_active,
  updated_at = now();

INSERT INTO public.prompt_configs (
  app_id,
  name,
  slug,
  context_template,
  model,
  temperature,
  max_tokens,
  is_multi_turn,
  max_history_messages,
  confidence_threshold,
  escalation_action,
  escalation_target,
  output_mode,
  output_field,
  requires_review,
  knowledge_sources,
  available_tools,
  tool_constraints,
  metadata,
  ownership,
  is_system,
  is_active
)
SELECT
  id,
  'Workbench Research',
  'workbench_research',
  $$You are an engineering research assistant helping with the following work item:

{{user_message}}

Answer using only the sources under '## Relevant Information'. Cite each source with its title and file path or document ID. If the sources are only partially relevant, still cite the closest matches and explain what they cover, then suggest how to refine the search. Do not say "no relevant sources" unless the retrieved list is completely empty.

Keep your response concise: list the most relevant code chunks and KB articles first, then a one-sentence takeaway. Do not invent information.$$,
  'gpt-4o-mini',
  0.2,
  1500,
  true,
  10,
  0.0,
  null,
  null,
  'text',
  null,
  false,
  '[]'::jsonb,
  '[]'::jsonb,
  '{}'::jsonb,
  '{"knowledge_scope": ["kb_article", "resolved_case", "code_chunk", "db_schema", "cil_chunk"], "retrieval_policy": {"item_types": ["kb_article", "resolved_case", "code_chunk", "db_schema", "cil_chunk"], "vector_types": ["semantic", "contract"], "max_security_level": "internal", "require_approved": true}}'::jsonb,
  'platform',
  true,
  true
FROM public.apps
WHERE slug = 'workbench'
ON CONFLICT (app_id, slug) DO UPDATE SET
  name = EXCLUDED.name,
  context_template = EXCLUDED.context_template,
  model = EXCLUDED.model,
  temperature = EXCLUDED.temperature,
  max_tokens = EXCLUDED.max_tokens,
  is_multi_turn = EXCLUDED.is_multi_turn,
  max_history_messages = EXCLUDED.max_history_messages,
  confidence_threshold = EXCLUDED.confidence_threshold,
  escalation_action = EXCLUDED.escalation_action,
  escalation_target = EXCLUDED.escalation_target,
  output_mode = EXCLUDED.output_mode,
  output_field = EXCLUDED.output_field,
  requires_review = EXCLUDED.requires_review,
  knowledge_sources = EXCLUDED.knowledge_sources,
  available_tools = EXCLUDED.available_tools,
  tool_constraints = EXCLUDED.tool_constraints,
  metadata = EXCLUDED.metadata,
  ownership = EXCLUDED.ownership,
  is_system = EXCLUDED.is_system,
  is_active = EXCLUDED.is_active,
  updated_at = now();
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/032_workbench_research_agent.sql:workbench_research_agent:file"]
