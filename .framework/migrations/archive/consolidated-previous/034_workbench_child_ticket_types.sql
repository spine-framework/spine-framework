-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/034_workbench_child_ticket_types.sql:workbench_child_ticket_types:file" type="file" identity="workbench_child_ticket_types" parent="~/.framework/migrations/archive/consolidated-previous/034_workbench_child_ticket_types.sql"]
-- Add the workbench_docs_ticket type and ensure the link types used for child tickets exist.

INSERT INTO public.types (
  id, app_id, kind, slug, name, description, icon, color, design_schema, validation_schema, ownership, is_active
)
VALUES (
  gen_random_uuid(),
  (SELECT id FROM public.apps WHERE slug = 'workbench'),
  'item',
  'workbench_docs_ticket',
  'Workbench Docs Ticket',
  'Documentation task spawned from an engineering work item to track user-facing or internal docs work',
  'file-text',
  '#F59E0B',
  '{"scope":"account","fields":{"doc_type":{"label":"Doc Type","data_type":"select","options":[{"label":"User Guide","value":"user_guide"},{"label":"API Docs","value":"api_docs"},{"label":"Runbook Update","value":"runbook_update"},{"label":"Release Notes","value":"release_notes"},{"label":"Internal Note","value":"internal_note"}]},"work_item_id":{"label":"Work Item ID","data_type":"text"},"status":{"label":"Status","data_type":"select","options":[{"label":"Draft","value":"draft"},{"label":"In Review","value":"in_review"},{"label":"Published","value":"published"},{"label":"Archived","value":"archived"}]},"audience":{"label":"Audience","data_type":"select","options":[{"label":"Engineering","value":"engineering"},{"label":"QA","value":"qa"},{"label":"DevOps","value":"devops"},{"label":"End User","value":"end_user"}]},"content_outline":{"label":"Content Outline","data_type":"textarea"}},"record_permissions":{"system_admin":["create","read","update","delete"],"engineering_admin":["create","read","update","delete"],"engineering":["create","read","update"],"devops":["read","update"],"incident_commander":["read"]}}'::jsonb,
  '{}'::jsonb,
  'system',
  true
)
ON CONFLICT (slug) DO UPDATE SET
  app_id = EXCLUDED.app_id,
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  icon = EXCLUDED.icon,
  color = EXCLUDED.color,
  design_schema = EXCLUDED.design_schema,
  validation_schema = EXCLUDED.validation_schema,
  ownership = EXCLUDED.ownership,
  is_active = EXCLUDED.is_active,
  updated_at = now();

INSERT INTO public.link_types (
  app_id, slug, name, description, is_active
)
SELECT
  id,
  'workbench_verified_by',
  'Verified By',
  'Work item is verified by a test plan or test run',
  true
FROM public.apps
WHERE slug = 'workbench'
ON CONFLICT (app_id, slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  is_active = EXCLUDED.is_active,
  updated_at = now();

INSERT INTO public.link_types (
  app_id, slug, name, description, is_active
)
SELECT
  id,
  'workbench_documented_by',
  'Documented By',
  'Record documented by a runbook, KB, postmortem, or docs ticket',
  true
FROM public.apps
WHERE slug = 'workbench'
ON CONFLICT (app_id, slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  is_active = EXCLUDED.is_active,
  updated_at = now();
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/034_workbench_child_ticket_types.sql:workbench_child_ticket_types:file"]
