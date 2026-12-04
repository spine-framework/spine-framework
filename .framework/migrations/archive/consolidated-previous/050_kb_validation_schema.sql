
-- Generate validation_schema for all kb-* types from their design_schema fields.

UPDATE public.types
SET validation_schema = $VS${
  "fields": {
    "title": { "data_type": "text", "required": true },
    "description": { "data_type": "textarea", "required": false },
    "status": { "data_type": "select", "required": true, "options": ["draft", "published", "archived"] },
    "content": { "data_type": "textarea", "required": true },

    "tags": { "data_type": "multiselect", "required": false, "options": ["support", "how-to", "faq", "tutorial"] },
    "category": { "data_type": "multiselect", "required": false, "options": ["how-to", "runbook", "policy", "faq", "tutorial"] },
    "product": { "data_type": "multiselect", "required": false, "options": ["spine-framework", "cortex", "workbench", "portal"] },
    "version": { "data_type": "text", "required": false },

    "last_reviewed_at": { "data_type": "datetime", "required": false },
    "reviewer_id": { "data_type": "text", "required": false },
    "is_ai_generated": { "data_type": "boolean", "required": false },

    "customer_segment": { "data_type": "multiselect", "required": false, "options": ["enterprise", "startup", "all"] },
    "feature_flag": { "data_type": "text", "required": false },

    "work_ticket_id": { "data_type": "text", "required": false },
    "source_file": { "data_type": "text", "required": false },
    "source_function": { "data_type": "text", "required": false }
  }
}$VS$::jsonb
WHERE slug LIKE 'kb-%' AND kind = 'item';
