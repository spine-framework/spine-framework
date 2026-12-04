---
title: Status Select Example
description: "Task-like design_schema with status and priority selects, list filters, summary stat cards, and a multi-section detail view."
example_type: design-schema
status: stable
layer: guide
audience: [developer]
tags: [design-schema, types, crud, examples]
related_primitives: [types]
related_functions: []
related_guides: [create-a-type]
describes:
  commit: b8f5a8c
  version: "0.6.1"
  note: "pre-book documentation tree archived at 0.6.1; canonical content now lives in .framework/src/instructions/ (book) — see docs/audit/coverage-matrix-0.6.1.md"

---

# Status Select Example

This schema models a task with a status workflow, priority, due date, and a rich-text description. The list view exposes filters and summary stat cards.

## JSON

```json
{
  "scope": "account",
  "fields": {
    "title": {
      "data_type": "text",
      "label": "Title",
      "required": true,
      "system": true,
      "validation": { "minLength": 1, "maxLength": 255 },
      "permissions": {
        "system_admin": ["read", "write"],
        "admin": ["read", "write"],
        "member": ["read", "write"]
      }
    },
    "status": {
      "data_type": "select",
      "label": "Status",
      "required": true,
      "options": [
        { "value": "todo", "label": "To Do" },
        { "value": "in_progress", "label": "In Progress" },
        { "value": "done", "label": "Done" }
      ]
    },
    "priority": {
      "data_type": "select",
      "label": "Priority",
      "required": true,
      "options": ["low", "medium", "high"]
    },
    "due_date": {
      "data_type": "date",
      "label": "Due Date",
      "required": false
    },
    "description": {
      "data_type": "rich_text",
      "label": "Description",
      "required": false
    }
  },
  "views": {
    "default_list": {
      "type": "list",
      "display": "table",
      "label": "Tasks",
      "fields": {
        "title": { "sortable": true, "searchable": true, "display_type": "text" },
        "status": { "sortable": true, "display_type": "badge" },
        "priority": { "sortable": true, "display_type": "badge" },
        "due_date": { "sortable": true, "display_type": "timestamp" },
        "created_at": { "sortable": true, "display_type": "timestamp" }
      },
      "default_sort": { "field": "due_date", "direction": "asc" },
      "filters": ["status", "priority", "due_date"],
      "stats": [
        { "title": "Total", "type": "count", "icon": "ClipboardIcon", "color": "blue" },
        { "title": "Open", "type": "filter_count", "icon": "ClockIcon", "color": "yellow", "filter": { "status": "todo" } },
        { "title": "Done", "type": "filter_count", "icon": "CheckCircleIcon", "color": "green", "filter": { "status": "done" } }
      ]
    },
    "default_detail": {
      "type": "detail",
      "label": "Task",
      "sections": [
        {
          "title": "Core Info",
          "fields": {
            "title": { "display_type": "input" },
            "status": { "display_type": "select" },
            "priority": { "display_type": "select" },
            "due_date": { "display_type": "date_picker" }
          }
        },
        {
          "title": "Description",
          "fields": {
            "description": { "display_type": "rich_text" }
          }
        }
      ]
    }
  },
  "record_permissions": {
    "system_admin": ["create", "read", "update", "delete"],
    "admin": ["create", "read", "update"],
    "member": ["create", "read", "update"]
  },
  "functionality": null
}
```

## What this demonstrates

- `select` fields with both string and object option styles.
- `display_type: "badge"` for quick visual status in list views.
- `filters` and `stats` in a list view to give users summary cards and filter controls.
- A multi-section detail view that separates form fields from long-form content.
