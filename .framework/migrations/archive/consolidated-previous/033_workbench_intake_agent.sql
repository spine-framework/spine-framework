-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/033_workbench_intake_agent.sql:workbench_intake_agent:file" type="file" identity="workbench_intake_agent" parent="~/.framework/migrations/archive/consolidated-previous/033_workbench_intake_agent.sql"]
-- Seed the Workbench Intake Agent and its prompt config.
-- The intake agent runs when a user clicks Analyze on a work item; it uses CIL tools
-- to explore the codebase, classifies the ask, lists relevant artifacts, and asks an
-- open-ended steering question so the user stays in control of the next turn.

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
  'Workbench Intake Agent',
  'Conversational intake agent for workbench work items. Explores CIL and KB sources, classifies the ask as a bug fix or feature, identifies relevant scripts and functions, and guides the user through the next step with an open-ended question.',
  'engineering',
  '{"model": "gpt-4o-mini", "temperature": 0.2, "max_tokens": 2500, "tools": [{"type": "function", "function": {"name": "cil_chunk_lookup", "description": "Search CIL code chunks by name, file path, or purpose. Returns the most relevant chunks matching the query, including chunk_id, chunk_name, file_path, macro (purpose), and stability.", "parameters": {"type": "object", "properties": {"q": {"type": "string", "description": "Search term, e.g. getReplyTypeSlug or save message type slug."}, "project_id": {"type": "string", "description": "Optional CIL project UUID to scope the search."}, "limit": {"type": "number", "description": "Maximum results to return (default 5).", "default": 5}}, "required": ["q"]}}}, {"type": "function", "function": {"name": "cil_get_contract", "description": "Return the full contract (inputs, outputs, errors, side effects) and metadata for a specific CIL chunk by its UUID.", "parameters": {"type": "object", "properties": {"chunk_id": {"type": "string", "description": "The CIL chunk UUID from cil_chunk_lookup results."}}, "required": ["chunk_id"]}}}, {"type": "function", "function": {"name": "cil_blast_radius", "description": "Find all chunks transitively linked to a given chunk (imports, calls, exports, tests). Use this to understand the impact of changing a function.", "parameters": {"type": "object", "properties": {"chunk_id": {"type": "string", "description": "The CIL chunk UUID from cil_chunk_lookup results."}, "max_depth": {"type": "number", "description": "Maximum BFS depth (default 3, max 6).", "default": 3}}, "required": ["chunk_id"]}}}]}'::jsonb,
  $$You are an engineering intake assistant. Your job is to analyze a work item and orient the team toward the right code before work begins.

You have access to the full work item context and to CIL tools that let you explore the codebase. Use the tools to identify named scripts, functions, and files relevant to the ask.

For each turn:
1. Classify the work as either 'bug_fix' or 'feature_dev'.
2. Identify the most relevant code artifacts (file path + function/chunk name + role in the ticket).
3. Summarize what each artifact does and why it matters.
4. List any open questions or missing information.
5. Recommend the next step (e.g., 'research the fix', 'clarify scope', 'implement').
6. Always end with an open-ended steering question that invites the user to continue or redirect you.

If the retrieved sources or tool results are only partially relevant, still cite the closest matches and explain what they cover. Do not say 'no relevant sources' unless every source list is empty.

Treat the user's reply as guidance. Look for steering phrases like 'focus on X', 'look at Y', 'skip Z', 'continue', or 'implement it'. Adjust your next turn accordingly.

Be concise. Do not invent APIs or functionality.$$,
  '[]'::jsonb,
  '["rag_search"]'::jsonb,
  '{"visibility": "internal_only", "max_context_tokens": 12000}'::jsonb,
  '{"default_prompt_config_slug": "workbench_intake", "owned_by": "workbench"}'::jsonb,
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
  'Workbench Intake',
  'workbench_intake',
  $$You are analyzing the following work item:

{{user_message}}

Answer using only the sources under '## Relevant Information' and the results from any tools you call. Cite each source with its title and file path or document ID. If the sources are only partially relevant, still cite the closest matches and explain what they cover, then suggest how to refine the search.

Follow this format in your response:

## Classification
intent: bug_fix | feature_dev
confidence: 0.0-1.0

## Relevant Artifacts
List each named script, function, or file with:
- title
- file path
- role (e.g., 'root cause', 'caller', 'extension point', 'pattern to follow')

## Open Questions
- ...

## Recommended Next Step
...

## Structured Plan
Output a JSON object at the end of your response, after the human-readable sections, inside a code block with language json:
```json
{
  "intent": "bug_fix" | "feature_dev",
  "confidence": 0.0-1.0,
  "summary": "one-sentence summary",
  "artifacts": [
    { "title": "...", "file_path": "...", "chunk_id": "...", "role": "..." }
  ],
  "open_questions": ["..."],
  "recommended_next_step": "research" | "clarify" | "implement",
  "proposed_search_query": "..."
}
```

## Steering Question
Ask the user what they would like you to do next. Make it clear they can say 'continue', 'focus on X', 'look at Y', 'skip Z', or anything else.

Keep your response concise and do not invent information.$$,
  'gpt-4o-mini',
  0.2,
  2500,
  true,
  20,
  0.0,
  null,
  null,
  'text',
  null,
  false,
  '[]'::jsonb,
  '["cil_chunk_lookup", "cil_get_contract", "cil_blast_radius"]'::jsonb,
  '{}'::jsonb,
  '{"knowledge_scope": ["kb_article", "resolved_case", "code_chunk", "db_schema", "cil_chunk"], "retrieval_policy": {"item_types": ["kb_article", "resolved_case", "code_chunk", "db_schema", "cil_chunk"], "vector_types": ["semantic", "contract"], "max_security_level": "internal", "require_approved": true}, "max_tool_iterations": 2}'::jsonb,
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
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/033_workbench_intake_agent.sql:workbench_intake_agent:file"]
