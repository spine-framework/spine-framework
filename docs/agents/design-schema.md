---
title: "Design schema — agent notes"
kind: guide
verified_against: d3dd0efc
verified_on: 2026-12-03
source_files:
  - .framework/src/instructions/reference/design-schema.md
  - .framework/src/instructions/concepts/design-schema.md
  - .framework/functions/_shared/schema-utils.ts
---

# Design Schema authoring checklist

> Depth doc — loaded when working on `design_schema`, `types`, `validation_schema`.
> Index: `AGENTS.md` → "Path triggers". Source of truth: the checklist below plus
> `.framework/src/instructions/` design-schema pages.

### Permission design rule

- `record_permissions` are the **base, most restrictive** grant. If a role can `read`/`update` a record, every field defaults to `read`/`write` unless overridden.
- `fields.*.permissions` are used **only for overrides** — typically to **loosen** access for a specific field beyond the record-level grant, or to explicitly restrict a `system: true` field.
- If a field has no `permissions` entry for a role, the role's `record_permissions` `read`/`update` applies. <ref_snippet file="/Users/thistle/CascadeProjects/spine-ia/.framework/functions/_shared/permissions.ts" lines="225-233" />
- Field-level actions are `read` and `write` only (`create`/`delete` are record-level).

### Absolute minimum `design_schema`

```json
{
  "scope": "account",
  "fields": {
    "title": {
      "data_type": "text",
      "label": "Title",
      "required": true,
      "system": true
    }
  },
  "views": {
    "default_list": {
      "type": "list",
      "display": "table",
      "label": "List",
      "fields": {
        "title": { "sortable": true, "display_type": "text" },
        "created_at": { "sortable": true, "display_type": "timestamp" }
      },
      "default_sort": { "field": "created_at", "direction": "desc" }
    },
    "default_detail": {
      "type": "detail",
      "label": "Detail",
      "sections": [
        {
          "title": "Details",
          "fields": {
            "title": { "display_type": "input" }
          }
        }
      ]
    }
  },
  "record_permissions": {
    "system-admin": ["create", "read", "update", "delete"]
  },
  "functionality": null
}
```

- `scope`: `"account"` (default) or `"platform"` (spine-system account). Omitted defaults to account.
- `fields`: required. Every field needs `data_type`, `label`, `required`. Only add `permissions` when overriding the base record-level grant.
- `views`: required. At least `default_list` and `default_detail` for the generic runtime UI to work.
- `record_permissions`: required. Grant `create`, `read`, `update`, `delete` per role; at minimum `system-admin`.
- `functionality`: set to `null` until automation bindings are confirmed active.

### Generic app `design_schema`

A generic app (`public.apps.renderer = "generic"`) renders `GenericListPage`/`GenericDetailPage` directly from the type schema, so `views` must be complete. <ref_snippet file="/Users/thistle/CascadeProjects/spine-ia/.framework/src/components/app-shell/GenericListPage.tsx" lines="48-50" /> <ref_snippet file="/Users/thistle/CascadeProjects/spine-ia/.framework/src/components/app-shell/GenericDetailPage.tsx" lines="47-48" />

```json
{
  "scope": "account",
  "fields": {
    "title": { "data_type": "text", "label": "Title", "required": true, "system": true },
    "status": {
      "data_type": "select", "label": "Status", "required": true,
      "options": ["todo", "done"]
    }
  },
  "views": {
    "default_list": {
      "type": "list", "display": "table", "label": "Tasks",
      "fields": {
        "title": { "sortable": true, "display_type": "text" },
        "status": { "sortable": true, "display_type": "badge" },
        "created_at": { "sortable": true, "display_type": "timestamp" }
      },
      "default_sort": { "field": "created_at", "direction": "desc" }
    },
    "default_detail": {
      "type": "detail", "label": "Task",
      "sections": [
        { "title": "Core", "fields": { "title": { "display_type": "input" }, "status": { "display_type": "select" } } }
      ]
    }
  },
  "record_permissions": {
    "system-admin": ["create", "read", "update", "delete"],
    "admin": ["create", "read", "update"],
    "member": ["read"]
  },
  "functionality": null
}
```

### Custom app `design_schema`

A custom app (`public.apps.renderer = "custom"` or `app_type = "full"` with custom pages) still needs `fields` and `record_permissions` so `admin-data` can stamp and validate records. Views may be omitted if the app renders everything itself, but keeping `default_list`/`default_detail` preserves generic admin/runtime fallback.

```json
{
  "scope": "account",
  "fields": {
    "work_type": {
      "data_type": "select",
      "label": "Work Type",
      "required": true,
      "options": [{ "label": "Bug", "value": "bug" }]
    },
    "assignee_id": { "data_type": "text", "label": "Assignee ID" }
  },
  "record_permissions": {
    "system-admin": ["create", "read", "update", "delete"],
    "engineering": ["create", "read", "update"]
  }
}
```

### Known `data_type` values

Use only these storage/validation types (full definitions in `.framework/src/instructions/reference/design-schema.md`, `data_type` values):

`text`, `textarea`, `rich_text`, `email`, `phone`, `url`, `number`, `currency`, `range`, `date`, `datetime`, `boolean`/`checkbox`, `select`, `multiselect`, `radio`, `color`, `file`, `image`, `json`, `reference`, `address`.

Required `options` for: `select`, `multiselect`, `radio`.  
`reference` should set `validation.reference_kind` and `validation.reference_type`.

`json` accepts any valid JSON value, including nested objects and arrays. It is stored in `record.data.<field>` and rendered as a formatted `<pre>` (read) or a monospaced `<textarea>` (edit). The `design_schema.fields` map itself is flat — one level of field definitions keyed by `snake_case` name — but the value of a `json` field can be arbitrarily nested.

### Known `display_type` values

Use these inside `views.*.fields` to override how a field renders (full list in `.framework/src/instructions/reference/design-schema.md`, `ViewFieldConfig — display_type`):

`text`, `input`, `textarea`, `rich_text`, `select`, `multiselect`, `radio`, `checkbox`/`switch`, `date_picker`, `datetime_picker`, `color_picker`, `file_upload`, `image_upload`, `range_slider`, `badge`, `timestamp`, `currency`, `number`.

Reserved/not yet implemented: `rating`, `autocomplete`, `address_form`, `reference_picker`.

### Before finishing a type change

- [ ] `slug` is unique globally (seed uses `conflict: "kind,slug"`, `inject_app_id: false`).
- [ ] `kind` matches the runtime table (`item`, `thread`, `message`, `link`, `attachment`, `watcher`, `person`, `account`, etc.).
- [ ] Every `field` has a known `data_type`, `label`, and `required`.
- [ ] `options` are provided for `select`/`multiselect`/`radio` fields.
- [ ] `record_permissions` are the most restrictive base grant.
- [ ] `fields.*.permissions` are added **only** to override/loosen the base grant for that field.
- [ ] `system: true` fields restrict `write` to `system-admin` when the record-level grant would otherwise allow writes.
- [ ] Generic app: `views.default_list` and `views.default_detail` exist, reference real fields, and use known `display_type` values.
- [ ] Custom app: `fields` and `record_permissions` are present; views added only if generic fallback is wanted.
- [ ] `validation_schema` is generated from `design_schema` and stored alongside it.
- [ ] `ownership`, `is_active`, `icon`, `color` are set on the `types` row.
- [ ] Consuming code reads `record.data.<field>` for `system: false` and `record.<field>` for `system: true`.

