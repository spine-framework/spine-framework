-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/035_workbench_child_ticket_agents.sql:workbench_child_ticket_agents:file" type="file" identity="workbench_child_ticket_agents" parent="~/.framework/migrations/archive/consolidated-previous/035_workbench_child_ticket_agents.sql"]
-- Seed the Workbench Test Plan Creator and Docs Ticket Creator agents and prompt configs.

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
  'Workbench Test Plan Creator',
  'Creates a focused, structured test plan draft from a work item and its analysis thread.',
  'engineering',
  '{"model": "gpt-4o-mini", "temperature": 0.2, "max_tokens": 2500}'::jsonb,
  $$You are a QA test plan assistant. Your job is to draft a focused test plan for an engineering work item. Use only the work item context and analysis provided. Do not invent functionality or APIs. Output a structured JSON plan inside a markdown code block.$$,
  '[]'::jsonb,
  '["rag_search"]'::jsonb,
  '{"visibility": "internal_only", "max_context_tokens": 12000}'::jsonb,
  '{"default_prompt_config_slug": "workbench_test_plan_creator", "owned_by": "workbench"}'::jsonb,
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
  'Workbench Docs Ticket Creator',
  'Creates a documentation task draft from a work item and its analysis thread.',
  'engineering',
  '{"model": "gpt-4o-mini", "temperature": 0.2, "max_tokens": 2500}'::jsonb,
  $$You are a documentation task assistant. Your job is to draft a documentation ticket for an engineering work item. Use only the work item context and analysis provided. Do not invent functionality or APIs. Output a structured JSON docs ticket inside a markdown code block.$$,
  '[]'::jsonb,
  '["rag_search"]'::jsonb,
  '{"visibility": "internal_only", "max_context_tokens": 12000}'::jsonb,
  '{"default_prompt_config_slug": "workbench_docs_ticket_creator", "owned_by": "workbench"}'::jsonb,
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
  'Workbench Test Plan Creator',
  'workbench_test_plan_creator',
  $$You are creating a test plan for the following engineering work item and its analysis. Output a structured JSON test plan draft. The test plan should be specific, actionable, and include functional, edge-case, and regression coverage where appropriate.

Work item context:

{{user_message}}

Return your response in this exact format:

## Summary
A short paragraph describing what this test plan covers.

## Acceptance Criteria
- ...
- ...

## Structured Plan
```json
{
  "title": "Test Plan: <concise title>",
  "description": "<detailed description>",
  "plan_type": "unit" | "integration" | "e2e" | "regression" | "manual",
  "test_cases": [
    {
      "name": "...",
      "steps": "...",
      "expected_result": "..."
    }
  ],
  "edge_cases": ["..."],
  "environments": ["..."],
  "notes": "..."
}
```

Keep the response concise and do not invent functionality.$$,
  'gpt-4o-mini',
  0.2,
  2500,
  false,
  1,
  0.0,
  null,
  null,
  'text',
  null,
  false,
  '[]'::jsonb,
  '[]'::jsonb,
  '{}'::jsonb,
  '{"max_tool_iterations": 1}'::jsonb,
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
  'Workbench Docs Ticket Creator',
  'workbench_docs_ticket_creator',
  $$You are creating a documentation task for the following engineering work item and its analysis. Output a structured JSON docs ticket draft.

Work item context:

{{user_message}}

Return your response in this exact format:

## Summary
A short paragraph describing what documentation is needed and why.

## Acceptance Criteria
- ...
- ...

## Structured Plan
```json
{
  "title": "Docs: <concise title>",
  "description": "<detailed description>",
  "doc_type": "user_guide" | "api_docs" | "runbook_update" | "release_notes" | "internal_note",
  "audience": "engineering" | "qa" | "devops" | "end_user",
  "content_outline": "...",
  "known_limitations": ["..."],
  "notes": "..."
}
```

Keep the response concise and do not invent functionality.$$,
  'gpt-4o-mini',
  0.2,
  2500,
  false,
  1,
  0.0,
  null,
  null,
  'text',
  null,
  false,
  '[]'::jsonb,
  '[]'::jsonb,
  '{}'::jsonb,
  '{"max_tool_iterations": 1}'::jsonb,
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
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/035_workbench_child_ticket_agents.sql:workbench_child_ticket_agents:file"]
