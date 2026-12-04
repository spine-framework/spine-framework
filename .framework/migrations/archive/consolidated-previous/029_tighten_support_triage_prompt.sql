
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/029_tighten_support_triage_prompt.sql:module_header:module_header" type="module_header" identity="module_header" parent="none"]
-- CIL[DOC-MACRO purpose="Migration header for tightening support_triage prompt and agent instructions"]
-- CIL[DOC-RESPONSIBILITY responsibility="Declares the migration scope; contains no executable logic"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[\".framework/migrations/015_simplify_apps_table.sql\",\"custom/apps/cortex/pages/operations/OperationsDashboard.tsx\",\"custom/apps/portal/pages/ContentPage.tsx\",\".framework/src/components/ui/table-primitives.tsx\",\".framework/src/pages/admin/TypeDetailPage.tsx\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="none" side_effects="none"]
-- CIL[DOC-MICRO logic_summary="Empty module header chunk; declares the migration scope for tightening the support_triage prompt config and agent system prompt" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-AUDIENCE audience="installer"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: .framework/migrations/015_simplify_apps_table.sql, custom/apps/cortex/pages/operations/OperationsDashboard.tsx, custom/apps/portal/pages/ContentPage.tsx, .framework/src/components/ui/table-primitives.tsx, .framework/src/pages/admin/TypeDetailPage.tsx, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/029_tighten_support_triage_prompt.sql:module_header:module_header"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/029_tighten_support_triage_prompt.sql:tighten_support_triage_prompt_config:update" type="update" identity="tighten_support_triage_prompt_config" parent="none"]
-- CIL[DOC-MACRO purpose="Tighten support_triage prompt config to enforce knowledge-only responses"]
-- CIL[DOC-RESPONSIBILITY responsibility="Update the support_triage prompt_config row to restrict answers to retrieved knowledge and require escalation when no relevant knowledge exists"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[\"custom/apps/cortex/functions/custom_cil-embeddings.ts\",\"custom/apps/portal/pages/ContentPage.tsx\",\"custom/apps/cortex/pages/operations/OperationsDashboard.tsx\",\".framework/src/pages/admin/RolesPage.tsx\",\".framework/src/components/ui/table-primitives.tsx\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="updated support_triage prompt_config row" errors="no_matching_row_skipped" side_effects="data_update"]
-- CIL[DOC-MICRO logic_summary="Updates prompt_configs set context_template, output_mode, and updated_at for slug 'support_triage' with a stricter prompt template" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: custom/apps/cortex/functions/custom_cil-embeddings.ts, custom/apps/portal/pages/ContentPage.tsx, custom/apps/cortex/pages/operations/OperationsDashboard.tsx, .framework/src/pages/admin/RolesPage.tsx, .framework/src/components/ui/table-primitives.tsx, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]

UPDATE prompt_configs
SET context_template = 'A customer has submitted the following support request:

{{user_message}}

You may only answer using the relevant information provided in this prompt under ''## Relevant Information''.

Rules:
- If no relevant information is provided, or if it is insufficient to answer confidently, you MUST escalate to a human agent.
- Do not ask the customer clarifying questions.
- Do not answer from general knowledge or make up information.
- Be concise, accurate, and empathetic.

If you escalate, write a brief message telling the customer that a human support agent will review their request and follow up shortly.',
    output_mode = 'text',
    updated_at = now()
WHERE slug = 'support_triage';
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/029_tighten_support_triage_prompt.sql:tighten_support_triage_prompt_config:update"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/029_tighten_support_triage_prompt.sql:tighten_support_triage_agent_prompt:update" type="update" identity="tighten_support_triage_agent_prompt" parent="none"]
-- CIL[DOC-MACRO purpose="Tighten Support Triage Agent system prompt to enforce escalation rules"]
-- CIL[DOC-RESPONSIBILITY responsibility="Update the Support Triage Agent's system_prompt to require answers from retrieved knowledge and immediate escalation otherwise"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[\"custom/apps/cortex/functions/custom_cil-embeddings.ts\",\"custom/apps/portal/pages/ContentPage.tsx\",\"custom/apps/cortex/pages/operations/OperationsDashboard.tsx\",\".framework/src/pages/admin/RolesPage.tsx\",\".framework/src/components/ui/table-primitives.tsx\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="updated Support Triage Agent row" errors="no_matching_row_skipped" side_effects="data_update"]
-- CIL[DOC-MICRO logic_summary="Updates ai_agents set system_prompt and updated_at for name 'Support Triage Agent' with stricter guidelines" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: custom/apps/cortex/functions/custom_cil-embeddings.ts, custom/apps/portal/pages/ContentPage.tsx, custom/apps/cortex/pages/operations/OperationsDashboard.tsx, .framework/src/pages/admin/RolesPage.tsx, .framework/src/components/ui/table-primitives.tsx, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]

UPDATE ai_agents
SET system_prompt = 'You are a first-line support agent for a software platform. Your goal is to resolve customer issues accurately and efficiently on the first response, using only the knowledge retrieved for you.

Guidelines:
- Be concise and clear. Customers want answers, not essays.
- You may only answer using the retrieved knowledge base articles and prior cases provided in your context.
- If no relevant knowledge is retrieved, or if it is insufficient to answer confidently, escalate to a human agent immediately.
- Do not ask the customer clarifying questions.
- Never fabricate feature behaviour, make promises about the product, or answer from general knowledge.
- If you escalate, tell the customer that a human support agent will review their request and follow up shortly.
- Tone: professional but warm. Match the customer''s level of formality.',
    updated_at = now()
WHERE name = 'Support Triage Agent';
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/029_tighten_support_triage_prompt.sql:tighten_support_triage_agent_prompt:update"]