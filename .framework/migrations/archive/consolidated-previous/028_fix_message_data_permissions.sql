
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/028_fix_message_data_permissions.sql:module_header:module_header" type="module_header" identity="module_header" parent="none"]
-- CIL[DOC-MACRO purpose="Migration header for adding AI metadata fields to support_reply/community_reply design_schema"]
-- CIL[DOC-RESPONSIBILITY responsibility="Declares the migration scope; contains no executable logic"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[\".framework/migrations/015_simplify_apps_table.sql\",\"custom/apps/cortex/pages/operations/OperationsDashboard.tsx\",\".framework/src/components/ui/table-primitives.tsx\",\".framework/src/pages/admin/TypeDetailPage.tsx\",\"custom/apps/cortex/functions/custom_cil-embeddings.ts\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="none" side_effects="none"]
-- CIL[DOC-MICRO logic_summary="Empty module header chunk; declares the migration scope for adding AI metadata fields to support_reply and community_reply design_schema" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-AUDIENCE audience="installer"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: .framework/migrations/015_simplify_apps_table.sql, custom/apps/cortex/pages/operations/OperationsDashboard.tsx, .framework/src/components/ui/table-primitives.tsx, .framework/src/pages/admin/TypeDetailPage.tsx, custom/apps/cortex/functions/custom_cil-embeddings.ts, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/028_fix_message_data_permissions.sql:module_header:module_header"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/028_fix_message_data_permissions.sql:apply_ai_metadata_fields:do" type="do" identity="apply_ai_metadata_fields" parent="none"]
-- CIL[DOC-MACRO purpose="Apply AI metadata fields to support_reply and community_reply design schemas"]
-- CIL[DOC-RESPONSIBILITY responsibility="Update type definitions and stamped design_schema on existing messages for support_reply and community_reply with AI metadata fields and permissions"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[\"custom/apps/portal/pages/ContentPage.tsx\",\"custom/apps/cortex/pages/operations/OperationsDashboard.tsx\",\"custom/apps/cortex/functions/custom_cil-embeddings.ts\",\".framework/src/pages/admin/TypeDetailPage.tsx\",\".framework/functions/_shared/schema-utils.ts\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="types and messages rows with updated design_schema" errors="none_explicit" side_effects="schema_data_update"]
-- CIL[DOC-MICRO logic_summary="Declares a jsonb variable ai_fields and uses jsonb_set to merge AI metadata field definitions into design_schema fields for matching support_reply/community_reply types and messages" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: custom/apps/portal/pages/ContentPage.tsx, custom/apps/cortex/pages/operations/OperationsDashboard.tsx, custom/apps/cortex/functions/custom_cil-embeddings.ts, .framework/src/pages/admin/TypeDetailPage.tsx, .framework/functions/_shared/schema-utils.ts, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]

DO $$
DECLARE
  ai_fields jsonb := '{
    "message_type": { "data_type": "text", "label": "Message Type", "system": true, "permissions": { "system_admin": ["read"], "support_admin": ["read"], "support": ["read"], "member_admin": ["read"], "member": ["read"] } },
    "confidence": { "data_type": "number", "label": "AI Confidence", "system": true, "permissions": { "system_admin": ["read"], "support_admin": ["read"], "support": ["read"], "member_admin": ["read"], "member": ["read"] } },
    "retrieval_confidence": { "data_type": "number", "label": "Retrieval Confidence", "system": true, "permissions": { "system_admin": ["read"], "support_admin": ["read"], "support": ["read"], "member_admin": ["read"], "member": ["read"] } },
    "retrieved_sources": { "data_type": "json", "label": "Retrieved Sources", "system": true, "permissions": { "system_admin": ["read"], "support_admin": ["read"], "support": ["read"], "member_admin": ["read"], "member": ["read"] } },
    "agent_id": { "data_type": "text", "label": "Agent ID", "system": true, "permissions": { "system_admin": ["read"], "support_admin": ["read"], "support": ["read"], "member_admin": ["read"], "member": ["read"] } },
    "prompt_config_id": { "data_type": "text", "label": "Prompt Config ID", "system": true, "permissions": { "system_admin": ["read"], "support_admin": ["read"], "support": ["read"], "member_admin": ["read"], "member": ["read"] } },
    "sender_type": { "data_type": "text", "label": "Sender Type", "system": true, "permissions": { "system_admin": ["read"], "support_admin": ["read"], "support": ["read"], "member_admin": ["read"], "member": ["read"] } },
    "feedback": { "data_type": "text", "label": "Feedback", "system": true, "permissions": { "system_admin": ["read", "write"], "support_admin": ["read"], "support": ["read"], "member_admin": ["read", "write"], "member": ["read", "write"] } },
    "feedback_at": { "data_type": "datetime", "label": "Feedback At", "system": true, "permissions": { "system_admin": ["read", "write"], "support_admin": ["read"], "support": ["read"], "member_admin": ["read", "write"], "member": ["read", "write"] } },
    "escalated": { "data_type": "boolean", "label": "Escalated", "system": true, "permissions": { "system_admin": ["read"], "support_admin": ["read"], "support": ["read"], "member_admin": ["read"], "member": ["read"] } },
    "suggested_title": { "data_type": "text", "label": "Suggested Title", "system": true, "permissions": { "system_admin": ["read"], "support_admin": ["read"], "support": ["read"], "member_admin": ["read"], "member": ["read"] } },
    "tool_calls": { "data_type": "json", "label": "Tool Calls", "system": true, "permissions": { "system_admin": ["read"], "support_admin": ["read"], "support": ["read"], "member_admin": ["read"], "member": ["read"] } }
  }'::jsonb;
BEGIN
  UPDATE types
  SET design_schema = jsonb_set(
    design_schema,
    '{fields}',
    COALESCE(design_schema->'fields', '{}'::jsonb) || ai_fields
  )
  WHERE slug IN ('support_reply', 'community_reply')
    AND kind = 'message';

  UPDATE messages
  SET design_schema = jsonb_set(
    design_schema,
    '{fields}',
    COALESCE(design_schema->'fields', '{}'::jsonb) || ai_fields
  )
  WHERE type_id IN (
    SELECT id FROM types WHERE slug IN ('support_reply', 'community_reply') AND kind = 'message'
  );
END $$;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/028_fix_message_data_permissions.sql:apply_ai_metadata_fields:do"]