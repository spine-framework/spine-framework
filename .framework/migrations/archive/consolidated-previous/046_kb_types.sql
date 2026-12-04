-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/046_kb_types.sql:kb_types:file" type="file" identity="kb_types" parent="~/.framework/migrations/archive/consolidated-previous/046_kb_types.sql"]

INSERT INTO public.types (app_id, kind, slug, name, description, icon, color, design_schema, validation_schema, ownership, is_active)
VALUES (
  NULL,
  'item',
  'kb-spine-admin',
  'Spine KB Admin',
  'Spine knowledge base articles for system administrators only',
  'shield',
  '#EF4444',
  $DS$
  {
    "scope": "platform",
    "fields": {
      "title": { "data_type": "text", "label": "Title", "required": true, "system": true },
      "description": { "data_type": "textarea", "label": "Description", "required": false, "system": true },
      "status": { "data_type": "select", "label": "Status", "required": true, "system": true, "options": ["draft", "published", "archived"] },
      "content": { "data_type": "textarea", "label": "Content", "required": true },

      "tags": { "data_type": "multiselect", "label": "Tags", "required": false, "options": ["support", "how-to", "faq", "tutorial"] },
      "category": { "data_type": "multiselect", "label": "Category", "required": false, "options": ["how-to", "runbook", "policy", "faq", "tutorial"] },
      "product": { "data_type": "multiselect", "label": "Product", "required": false, "options": ["spine-framework", "cortex", "workbench", "portal"] },
      "version": { "data_type": "text", "label": "Version", "required": false },

      "last_reviewed_at": { "data_type": "datetime", "label": "Last Reviewed", "required": false },
      "reviewer_id": { "data_type": "text", "label": "Reviewer ID", "required": false },
      "is_ai_generated": { "data_type": "boolean", "label": "AI Generated", "required": false },

      "customer_segment": { "data_type": "multiselect", "label": "Customer Segment", "required": false, "options": ["enterprise", "startup", "all"] },
      "feature_flag": { "data_type": "text", "label": "Feature Flag", "required": false },

      "work_ticket_id": { "data_type": "text", "label": "Work Ticket ID", "required": false },
      "source_file": { "data_type": "text", "label": "Source File Path", "required": false },
      "source_function": { "data_type": "text", "label": "Source Function", "required": false }
    },
    "views": {
      "default_list": {
        "type": "list",
        "display": "table",
        "label": "Admin Articles",
        "fields": {
          "title": { "sortable": true, "display_type": "text" },
          "status": { "sortable": true, "display_type": "badge" },
          "product": { "sortable": true, "display_type": "text" },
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
              "content": { "display_type": "textarea" }
            }
          },
          {
            "title": "Categorization",
            "fields": {
              "tags": { "display_type": "multiselect" },
              "category": { "display_type": "multiselect" },
              "product": { "display_type": "multiselect" },
              "version": { "display_type": "text" }
            }
          },
          {
            "title": "Review",
            "fields": {
              "last_reviewed_at": { "display_type": "timestamp" },
              "reviewer_id": { "display_type": "text" },
              "is_ai_generated": { "display_type": "checkbox" }
            }
          },
          {
            "title": "Targeting",
            "fields": {
              "customer_segment": { "display_type": "multiselect" },
              "feature_flag": { "display_type": "text" }
            }
          },
          {
            "title": "Context",
            "fields": {
              "work_ticket_id": { "display_type": "text" },
              "source_file": { "display_type": "text" },
              "source_function": { "display_type": "text" }
            }
          }
        ]
      }
    },
    "record_permissions": {
      "system_admin": ["create", "read", "update", "delete"]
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
  $DS$::jsonb,
  '{}'::jsonb,
  'system',
  true
)
ON CONFLICT (slug) DO UPDATE
SET name = EXCLUDED.name,
    description = EXCLUDED.description,
    icon = EXCLUDED.icon,
    color = EXCLUDED.color,
    design_schema = EXCLUDED.design_schema,
    validation_schema = EXCLUDED.validation_schema,
    ownership = EXCLUDED.ownership,
    is_active = EXCLUDED.is_active;

INSERT INTO public.types (app_id, kind, slug, name, description, icon, color, design_schema, validation_schema, ownership, is_active)
VALUES (
  NULL,
  'item',
  'kb-spine-internal',
  'Spine KB Internal',
  'Spine knowledge base articles for spine employees',
  'lock',
  '#F59E0B',
  $DS$
  {
    "scope": "platform",
    "fields": {
      "title": { "data_type": "text", "label": "Title", "required": true, "system": true },
      "description": { "data_type": "textarea", "label": "Description", "required": false, "system": true },
      "status": { "data_type": "select", "label": "Status", "required": true, "system": true, "options": ["draft", "published", "archived"] },
      "content": { "data_type": "textarea", "label": "Content", "required": true },

      "tags": { "data_type": "multiselect", "label": "Tags", "required": false, "options": ["support", "how-to", "faq", "tutorial"] },
      "category": { "data_type": "multiselect", "label": "Category", "required": false, "options": ["how-to", "runbook", "policy", "faq", "tutorial"] },
      "product": { "data_type": "multiselect", "label": "Product", "required": false, "options": ["spine-framework", "cortex", "workbench", "portal"] },
      "version": { "data_type": "text", "label": "Version", "required": false },

      "last_reviewed_at": { "data_type": "datetime", "label": "Last Reviewed", "required": false },
      "reviewer_id": { "data_type": "text", "label": "Reviewer ID", "required": false },
      "is_ai_generated": { "data_type": "boolean", "label": "AI Generated", "required": false },

      "customer_segment": { "data_type": "multiselect", "label": "Customer Segment", "required": false, "options": ["enterprise", "startup", "all"] },
      "feature_flag": { "data_type": "text", "label": "Feature Flag", "required": false },

      "work_ticket_id": { "data_type": "text", "label": "Work Ticket ID", "required": false },
      "source_file": { "data_type": "text", "label": "Source File Path", "required": false },
      "source_function": { "data_type": "text", "label": "Source Function", "required": false }
    },
    "views": {
      "default_list": {
        "type": "list",
        "display": "table",
        "label": "Internal Articles",
        "fields": {
          "title": { "sortable": true, "display_type": "text" },
          "status": { "sortable": true, "display_type": "badge" },
          "product": { "sortable": true, "display_type": "text" },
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
              "content": { "display_type": "textarea" }
            }
          },
          {
            "title": "Categorization",
            "fields": {
              "tags": { "display_type": "multiselect" },
              "category": { "display_type": "multiselect" },
              "product": { "display_type": "multiselect" },
              "version": { "display_type": "text" }
            }
          },
          {
            "title": "Review",
            "fields": {
              "last_reviewed_at": { "display_type": "timestamp" },
              "reviewer_id": { "display_type": "text" },
              "is_ai_generated": { "display_type": "checkbox" }
            }
          },
          {
            "title": "Targeting",
            "fields": {
              "customer_segment": { "display_type": "multiselect" },
              "feature_flag": { "display_type": "text" }
            }
          },
          {
            "title": "Context",
            "fields": {
              "work_ticket_id": { "display_type": "text" },
              "source_file": { "display_type": "text" },
              "source_function": { "display_type": "text" }
            }
          }
        ]
      }
    },
    "record_permissions": {
      "system_admin": ["create", "read", "update", "delete"],
      "support": ["create", "read", "update"],
      "engineering_admin": ["create", "read", "update"],
      "engineering": ["create", "read", "update"],
      "devops": ["create", "read", "update"],
      "incident_commander": ["create", "read", "update"]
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
  $DS$::jsonb,
  '{}'::jsonb,
  'system',
  true
)
ON CONFLICT (slug) DO UPDATE
SET name = EXCLUDED.name,
    description = EXCLUDED.description,
    icon = EXCLUDED.icon,
    color = EXCLUDED.color,
    design_schema = EXCLUDED.design_schema,
    validation_schema = EXCLUDED.validation_schema,
    ownership = EXCLUDED.ownership,
    is_active = EXCLUDED.is_active;

INSERT INTO public.types (app_id, kind, slug, name, description, icon, color, design_schema, validation_schema, ownership, is_active)
VALUES (
  NULL,
  'item',
  'kb-spine-public',
  'Spine KB Public',
  'Spine knowledge base articles for customers and employees',
  'book-open',
  '#10B981',
  $DS$
  {
    "scope": "platform",
    "fields": {
      "title": { "data_type": "text", "label": "Title", "required": true, "system": true },
      "description": { "data_type": "textarea", "label": "Description", "required": false, "system": true },
      "status": { "data_type": "select", "label": "Status", "required": true, "system": true, "options": ["draft", "published", "archived"] },
      "content": { "data_type": "textarea", "label": "Content", "required": true },

      "tags": { "data_type": "multiselect", "label": "Tags", "required": false, "options": ["support", "how-to", "faq", "tutorial"] },
      "category": { "data_type": "multiselect", "label": "Category", "required": false, "options": ["how-to", "runbook", "policy", "faq", "tutorial"] },
      "product": { "data_type": "multiselect", "label": "Product", "required": false, "options": ["spine-framework", "cortex", "workbench", "portal"] },
      "version": { "data_type": "text", "label": "Version", "required": false },

      "last_reviewed_at": { "data_type": "datetime", "label": "Last Reviewed", "required": false },
      "reviewer_id": { "data_type": "text", "label": "Reviewer ID", "required": false },
      "is_ai_generated": { "data_type": "boolean", "label": "AI Generated", "required": false },

      "customer_segment": { "data_type": "multiselect", "label": "Customer Segment", "required": false, "options": ["enterprise", "startup", "all"] },
      "feature_flag": { "data_type": "text", "label": "Feature Flag", "required": false },

      "work_ticket_id": { "data_type": "text", "label": "Work Ticket ID", "required": false },
      "source_file": { "data_type": "text", "label": "Source File Path", "required": false },
      "source_function": { "data_type": "text", "label": "Source Function", "required": false }
    },
    "views": {
      "default_list": {
        "type": "list",
        "display": "table",
        "label": "Public Articles",
        "fields": {
          "title": { "sortable": true, "display_type": "text" },
          "status": { "sortable": true, "display_type": "badge" },
          "product": { "sortable": true, "display_type": "text" },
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
              "content": { "display_type": "textarea" }
            }
          },
          {
            "title": "Categorization",
            "fields": {
              "tags": { "display_type": "multiselect" },
              "category": { "display_type": "multiselect" },
              "product": { "display_type": "multiselect" },
              "version": { "display_type": "text" }
            }
          },
          {
            "title": "Review",
            "fields": {
              "last_reviewed_at": { "display_type": "timestamp" },
              "reviewer_id": { "display_type": "text" },
              "is_ai_generated": { "display_type": "checkbox" }
            }
          },
          {
            "title": "Targeting",
            "fields": {
              "customer_segment": { "display_type": "multiselect" },
              "feature_flag": { "display_type": "text" }
            }
          },
          {
            "title": "Context",
            "fields": {
              "work_ticket_id": { "display_type": "text" },
              "source_file": { "display_type": "text" },
              "source_function": { "display_type": "text" }
            }
          }
        ]
      }
    },
    "record_permissions": {
      "system_admin": ["create", "read", "update", "delete"],
      "support": ["create", "read", "update"],
      "engineering_admin": ["create", "read", "update"],
      "engineering": ["create", "read", "update"],
      "devops": ["create", "read", "update"],
      "incident_commander": ["create", "read", "update"],
      "member": ["read"]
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
  $DS$::jsonb,
  '{}'::jsonb,
  'system',
  true
)
ON CONFLICT (slug) DO UPDATE
SET name = EXCLUDED.name,
    description = EXCLUDED.description,
    icon = EXCLUDED.icon,
    color = EXCLUDED.color,
    design_schema = EXCLUDED.design_schema,
    validation_schema = EXCLUDED.validation_schema,
    ownership = EXCLUDED.ownership,
    is_active = EXCLUDED.is_active;

INSERT INTO public.types (app_id, kind, slug, name, description, icon, color, design_schema, validation_schema, ownership, is_active)
VALUES (
  NULL,
  'item',
  'kb-account',
  'KB Account',
  'Account-specific knowledge base articles',
  'briefcase',
  '#3B82F6',
  $DS$
  {
    "scope": "account",
    "fields": {
      "title": { "data_type": "text", "label": "Title", "required": true, "system": true },
      "description": { "data_type": "textarea", "label": "Description", "required": false, "system": true },
      "status": { "data_type": "select", "label": "Status", "required": true, "system": true, "options": ["draft", "published", "archived"] },
      "content": { "data_type": "textarea", "label": "Content", "required": true },

      "tags": { "data_type": "multiselect", "label": "Tags", "required": false, "options": ["support", "how-to", "faq", "tutorial"] },
      "category": { "data_type": "multiselect", "label": "Category", "required": false, "options": ["how-to", "runbook", "policy", "faq", "tutorial"] },
      "product": { "data_type": "multiselect", "label": "Product", "required": false, "options": ["spine-framework", "cortex", "workbench", "portal"] },
      "version": { "data_type": "text", "label": "Version", "required": false },

      "last_reviewed_at": { "data_type": "datetime", "label": "Last Reviewed", "required": false },
      "reviewer_id": { "data_type": "text", "label": "Reviewer ID", "required": false },
      "is_ai_generated": { "data_type": "boolean", "label": "AI Generated", "required": false },

      "customer_segment": { "data_type": "multiselect", "label": "Customer Segment", "required": false, "options": ["enterprise", "startup", "all"] },
      "feature_flag": { "data_type": "text", "label": "Feature Flag", "required": false },

      "work_ticket_id": { "data_type": "text", "label": "Work Ticket ID", "required": false },
      "source_file": { "data_type": "text", "label": "Source File Path", "required": false },
      "source_function": { "data_type": "text", "label": "Source Function", "required": false }
    },
    "views": {
      "default_list": {
        "type": "list",
        "display": "table",
        "label": "Account Articles",
        "fields": {
          "title": { "sortable": true, "display_type": "text" },
          "status": { "sortable": true, "display_type": "badge" },
          "product": { "sortable": true, "display_type": "text" },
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
              "content": { "display_type": "textarea" }
            }
          },
          {
            "title": "Categorization",
            "fields": {
              "tags": { "display_type": "multiselect" },
              "category": { "display_type": "multiselect" },
              "product": { "display_type": "multiselect" },
              "version": { "display_type": "text" }
            }
          },
          {
            "title": "Review",
            "fields": {
              "last_reviewed_at": { "display_type": "timestamp" },
              "reviewer_id": { "display_type": "text" },
              "is_ai_generated": { "display_type": "checkbox" }
            }
          },
          {
            "title": "Targeting",
            "fields": {
              "customer_segment": { "display_type": "multiselect" },
              "feature_flag": { "display_type": "text" }
            }
          },
          {
            "title": "Context",
            "fields": {
              "work_ticket_id": { "display_type": "text" },
              "source_file": { "display_type": "text" },
              "source_function": { "display_type": "text" }
            }
          }
        ]
      }
    },
    "record_permissions": {
      "system_admin": ["create", "read", "update", "delete"],
      "support": ["create", "read", "update"],
      "engineering_admin": ["create", "read", "update"],
      "engineering": ["create", "read", "update"],
      "devops": ["create", "read", "update"],
      "incident_commander": ["create", "read", "update"],
      "member": ["create", "read", "update"]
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
  $DS$::jsonb,
  '{}'::jsonb,
  'system',
  true
)
ON CONFLICT (slug) DO UPDATE
SET name = EXCLUDED.name,
    description = EXCLUDED.description,
    icon = EXCLUDED.icon,
    color = EXCLUDED.color,
    design_schema = EXCLUDED.design_schema,
    validation_schema = EXCLUDED.validation_schema,
    ownership = EXCLUDED.ownership,
    is_active = EXCLUDED.is_active;
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/046_kb_types.sql:kb_types:file"]
