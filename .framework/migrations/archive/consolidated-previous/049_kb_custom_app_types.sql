-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/049_kb_custom_app_types.sql:kb_custom_app_types:file" type="file" identity="kb_custom_app_types" parent="~/.framework/migrations/archive/consolidated-previous/049_kb_custom_app_types.sql"]

-- Per-app KB type templates (internal + public). Seeded with scope=platform
-- so records live in the spine-system account and are permissioned by role.

WITH base_design AS (
  SELECT $DS$
  {
    "scope": "platform",
    "fields": {
      "title": { "data_type": "text", "label": "Title", "required": true, "system": true },
      "description": { "data_type": "textarea", "label": "Description", "required": false, "system": true },
      "status": { "data_type": "select", "label": "Status", "required": true, "system": true, "options": ["draft", "published", "archived"] },
      "content": { "data_type": "textarea", "label": "Content", "required": true },
      "tags": { "data_type": "multiselect", "label": "Tags", "required": false, "options": ["support", "how-to", "faq", "tutorial"] }
    },
    "views": {
      "default_list": {
        "type": "list",
        "display": "table",
        "label": "Articles",
        "fields": {
          "title": { "sortable": true, "display_type": "text" },
          "status": { "sortable": true, "display_type": "badge" },
          "created_at": { "sortable": true, "display_type": "timestamp" }
        },
        "default_sort": { "field": "created_at", "direction": "desc" }
      },
      "default_detail": {
        "type": "detail",
        "label": "Article",
        "sections": [
          {
            "title": "Core",
            "fields": {
              "title": { "display_type": "input" },
              "status": { "display_type": "select" },
              "description": { "display_type": "textarea" },
              "content": { "display_type": "textarea" },
              "tags": { "display_type": "multiselect" }
            }
          }
        ]
      }
    },
    "functionality": {
      "kb": {
        "vector_fields": ["title", "description", "content", "tags"],
        "chunk_field": "content",
        "chunk_size": 800,
        "chunk_overlap": 100
      }
    }
  }
  $DS$::jsonb AS design_schema
)

INSERT INTO public.types (app_id, kind, slug, name, description, icon, color, design_schema, validation_schema, ownership, is_active)
SELECT
  a.id,
  'item',
  'kb-cortex-internal',
  'Cortex KB Internal',
  'Cortex knowledge base for spine employees',
  'lock',
  '#F59E0B',
  b.design_schema || '{"record_permissions": {"system_admin": ["create","read","update","delete"], "spine-employee": ["create","read","update"]}}'::jsonb,
  '{}'::jsonb,
  'tenant',
  true
FROM public.apps a, base_design b
WHERE a.slug = 'cortex'
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  icon = EXCLUDED.icon,
  color = EXCLUDED.color,
  design_schema = EXCLUDED.design_schema,
  validation_schema = EXCLUDED.validation_schema,
  ownership = EXCLUDED.ownership,
  is_active = EXCLUDED.is_active;

INSERT INTO public.types (app_id, kind, slug, name, description, icon, color, design_schema, validation_schema, ownership, is_active)
SELECT
  a.id,
  'item',
  'kb-cortex-public',
  'Cortex KB Public',
  'Cortex knowledge base for customers and employees',
  'book-open',
  '#10B981',
  b.design_schema || '{"record_permissions": {"system_admin": ["create","read","update","delete"], "spine-employee": ["create","read","update"], "customer": ["read"]}}'::jsonb,
  '{}'::jsonb,
  'tenant',
  true
FROM public.apps a, base_design b
WHERE a.slug = 'cortex'
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  icon = EXCLUDED.icon,
  color = EXCLUDED.color,
  design_schema = EXCLUDED.design_schema,
  validation_schema = EXCLUDED.validation_schema,
  ownership = EXCLUDED.ownership,
  is_active = EXCLUDED.is_active;

INSERT INTO public.types (app_id, kind, slug, name, description, icon, color, design_schema, validation_schema, ownership, is_active)
SELECT
  a.id,
  'item',
  'kb-portal-internal',
  'Portal KB Internal',
  'Portal knowledge base for spine employees',
  'lock',
  '#F59E0B',
  b.design_schema || '{"record_permissions": {"system_admin": ["create","read","update","delete"], "spine-employee": ["create","read","update"]}}'::jsonb,
  '{}'::jsonb,
  'tenant',
  true
FROM public.apps a, base_design b
WHERE a.slug = 'portal'
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  icon = EXCLUDED.icon,
  color = EXCLUDED.color,
  design_schema = EXCLUDED.design_schema,
  validation_schema = EXCLUDED.validation_schema,
  ownership = EXCLUDED.ownership,
  is_active = EXCLUDED.is_active;

INSERT INTO public.types (app_id, kind, slug, name, description, icon, color, design_schema, validation_schema, ownership, is_active)
SELECT
  a.id,
  'item',
  'kb-portal-public',
  'Portal KB Public',
  'Portal knowledge base for customers and employees',
  'book-open',
  '#10B981',
  b.design_schema || '{"record_permissions": {"system_admin": ["create","read","update","delete"], "spine-employee": ["create","read","update"], "customer": ["read"]}}'::jsonb,
  '{}'::jsonb,
  'tenant',
  true
FROM public.apps a, base_design b
WHERE a.slug = 'portal'
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  icon = EXCLUDED.icon,
  color = EXCLUDED.color,
  design_schema = EXCLUDED.design_schema,
  validation_schema = EXCLUDED.validation_schema,
  ownership = EXCLUDED.ownership,
  is_active = EXCLUDED.is_active;

INSERT INTO public.types (app_id, kind, slug, name, description, icon, color, design_schema, validation_schema, ownership, is_active)
SELECT
  a.id,
  'item',
  'kb-workbench-internal',
  'Workbench KB Internal',
  'Workbench knowledge base for spine employees',
  'lock',
  '#F59E0B',
  b.design_schema || '{"record_permissions": {"system_admin": ["create","read","update","delete"], "spine-employee": ["create","read","update"]}}'::jsonb,
  '{}'::jsonb,
  'tenant',
  true
FROM public.apps a, base_design b
WHERE a.slug = 'workbench'
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  icon = EXCLUDED.icon,
  color = EXCLUDED.color,
  design_schema = EXCLUDED.design_schema,
  validation_schema = EXCLUDED.validation_schema,
  ownership = EXCLUDED.ownership,
  is_active = EXCLUDED.is_active;

INSERT INTO public.types (app_id, kind, slug, name, description, icon, color, design_schema, validation_schema, ownership, is_active)
SELECT
  a.id,
  'item',
  'kb-workbench-public',
  'Workbench KB Public',
  'Workbench knowledge base for customers and employees',
  'book-open',
  '#10B981',
  b.design_schema || '{"record_permissions": {"system_admin": ["create","read","update","delete"], "spine-employee": ["create","read","update"], "customer": ["read"]}}'::jsonb,
  '{}'::jsonb,
  'tenant',
  true
FROM public.apps a, base_design b
WHERE a.slug = 'workbench'
ON CONFLICT (slug) DO UPDATE SET
  name = EXCLUDED.name,
  description = EXCLUDED.description,
  icon = EXCLUDED.icon,
  color = EXCLUDED.color,
  design_schema = EXCLUDED.design_schema,
  validation_schema = EXCLUDED.validation_schema,
  ownership = EXCLUDED.ownership,
  is_active = EXCLUDED.is_active;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/049_kb_custom_app_types.sql:kb_custom_app_types:file"]
