-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/044_update_workbench_types.sql:update_workbench_types:file" type="file" identity="update_workbench_types" parent="~/.framework/migrations/archive/consolidated-previous/044_update_workbench_types.sql"]
-- Update workbench_work_item to match the seed schema and deactivate deprecated types

UPDATE public.types
SET design_schema = $DESIGN$
{
  "scope": "account",
  "fields": {
    "title": {
      "label": "Title",
      "data_type": "text",
      "required": true,
      "system": true
    },
    "description": {
      "label": "Description",
      "data_type": "textarea",
      "required": false,
      "system": true
    },
    "status": {
      "label": "Status",
      "data_type": "select",
      "required": true,
      "system": true,
      "options": [
        { "label": "Triage", "value": "triage" },
        { "label": "Backlog", "value": "backlog" },
        { "label": "Assigned", "value": "assigned" },
        { "label": "In Progress", "value": "in_progress" },
        { "label": "In Review", "value": "in_review" },
        { "label": "Resolved", "value": "resolved" },
        { "label": "Closed", "value": "closed" },
        { "label": "Parking", "value": "parking" }
      ]
    },
    "work_type": {
      "label": "Work Type",
      "data_type": "select",
      "required": true,
      "options": [
        { "label": "Bug", "value": "bug" },
        { "label": "Task", "value": "task" },
        { "label": "Feature", "value": "feature" },
        { "label": "Technical Debt", "value": "technical_debt" },
        { "label": "Incident Followup", "value": "incident_followup" },
        { "label": "Doc", "value": "doc" },
        { "label": "Test Plan", "value": "test_plan" }
      ]
    },
    "priority": {
      "label": "Priority",
      "data_type": "select",
      "options": [
        { "label": "P0", "value": "p0" },
        { "label": "P1", "value": "p1" },
        { "label": "P2", "value": "p2" },
        { "label": "P3", "value": "p3" }
      ]
    },
    "severity": {
      "label": "Severity",
      "data_type": "select",
      "options": [
        { "label": "SEV1", "value": "sev1" },
        { "label": "SEV2", "value": "sev2" },
        { "label": "SEV3", "value": "sev3" },
        { "label": "SEV4", "value": "sev4" }
      ]
    },
    "team": {
      "label": "Team",
      "data_type": "select",
      "options": [
        { "label": "Unassigned", "value": "unassigned" },
        { "label": "Product", "value": "product" },
        { "label": "Engineering", "value": "engineering" },
        { "label": "Implementation", "value": "implementation" },
        { "label": "DevOps", "value": "devops" },
        { "label": "QA", "value": "qa" },
        { "label": "Delivery", "value": "delivery" },
        { "label": "Docs", "value": "docs" },
        { "label": "Support", "value": "support" },
        { "label": "Sales", "value": "sales" },
        { "label": "Management", "value": "management" },
        { "label": "Proserve", "value": "proserve" },
        { "label": "All", "value": "*" }
      ]
    },
    "assignee_id": { "label": "Assignee ID", "data_type": "text" },
    "agent_id": { "label": "Assigned Agent ID", "data_type": "text" },
    "epic_id": { "label": "Epic ID", "data_type": "text" },
    "sprint_id": { "label": "Sprint ID", "data_type": "text" },
    "order": { "label": "Order", "data_type": "number" },
    "story_points": { "label": "Story Points", "data_type": "number" },
    "is_blocked": { "label": "Blocked", "data_type": "boolean" },
    "blocked_reason": { "label": "Blocked Reason", "data_type": "textarea" },
    "cortex_ticket_id": { "label": "Cortex Ticket ID", "data_type": "text" },
    "cased_analysis_id": { "label": "Case Analysis ID", "data_type": "text" },
    "kb_article_id": { "label": "KB Article ID", "data_type": "text" },
    "cil_project_id": { "label": "CIL Project ID", "data_type": "text" },
    "cil_snapshot": { "label": "CIL Snapshot", "data_type": "json" },
    "support_summary": { "label": "Support Summary", "data_type": "textarea" },
    "ai_confidence": { "label": "AI Confidence", "data_type": "number" },
    "started_at": { "label": "Started At", "data_type": "text" },
    "resolved_at": { "label": "Resolved At", "data_type": "text" },
    "closed_at": { "label": "Closed At", "data_type": "text" },
    "incident_status": {
      "label": "Incident Status",
      "data_type": "select",
      "options": [
        { "label": "Declared", "value": "declared" },
        { "label": "Investigating", "value": "investigating" },
        { "label": "Mitigating", "value": "mitigating" },
        { "label": "Monitoring", "value": "monitoring" },
        { "label": "Resolved", "value": "resolved" },
        { "label": "Postmortem Pending", "value": "postmortem_pending" },
        { "label": "Postmortem Complete", "value": "postmortem_complete" }
      ]
    },
    "commander_id": { "label": "Incident Commander ID", "data_type": "text" },
    "responders": { "label": "Responders", "data_type": "json" },
    "affected_services": { "label": "Affected Services", "data_type": "json" },
    "affected_accounts": { "label": "Affected Accounts", "data_type": "json" },
    "mitigated_at": { "label": "Mitigated At", "data_type": "text" },
    "recovered_at": { "label": "Recovered At", "data_type": "text" },
    "postmortem_id": { "label": "Postmortem ID", "data_type": "text" },
    "doc_type": { "label": "Doc Type", "data_type": "select", "options": [{"label":"User Guide","value":"user_guide"},{"label":"API Docs","value":"api_docs"},{"label":"Runbook Update","value":"runbook_update"},{"label":"Release Notes","value":"release_notes"},{"label":"Internal Note","value":"internal_note"}] },
    "audience": { "label": "Audience", "data_type": "select", "options": [{"label":"Engineering","value":"engineering"},{"label":"QA","value":"qa"},{"label":"DevOps","value":"devops"},{"label":"End User","value":"end_user"},{"label":"Product","value":"product"},{"label":"Delivery","value":"delivery"},{"label":"Docs","value":"docs"}] },
    "content_outline": { "label": "Content Outline", "data_type": "textarea" },
    "plan_type": { "label": "Plan Type", "data_type": "select", "options": [{"label":"Unit","value":"unit"},{"label":"Integration","value":"integration"},{"label":"E2E","value":"e2e"},{"label":"Regression","value":"regression"},{"label":"Manual","value":"manual"}] },
    "test_case_ids": { "label": "Test Case IDs", "data_type": "json" },
    "release_id": { "label": "Release ID", "data_type": "text" },
    "incident_id": { "label": "Incident ID", "data_type": "text" }
  },
  "views": {
    "default_list": {
      "type": "list",
      "label": "Work Items",
      "display": "table",
      "fields": {
        "title": { "sortable": true, "display_type": "text" },
        "status": { "sortable": true, "display_type": "badge" },
        "work_type": { "sortable": true, "display_type": "badge" },
        "priority": { "sortable": true, "display_type": "badge" },
        "severity": { "sortable": true, "display_type": "badge" },
        "team": { "sortable": true, "display_type": "badge" },
        "assignee_id": { "sortable": false, "display_type": "text" },
        "is_blocked": { "sortable": false, "display_type": "badge" },
        "created_at": { "sortable": true, "display_type": "timestamp" }
      },
      "default_sort": { "field": "created_at", "direction": "desc" }
    },
    "default_detail": {
      "type": "detail",
      "label": "Work Item",
      "sections": [
        {
          "title": "Core",
          "fields": {
            "title": { "display_type": "input" },
            "description": { "display_type": "textarea" },
            "status": { "display_type": "select" },
            "work_type": { "display_type": "select" },
            "priority": { "display_type": "select" },
            "severity": { "display_type": "select" },
            "team": { "display_type": "select" },
            "assignee_id": { "display_type": "input" }
          }
        },
        {
          "title": "Planning",
          "fields": {
            "epic_id": { "display_type": "input" },
            "sprint_id": { "display_type": "input" },
            "order": { "display_type": "input" },
            "story_points": { "display_type": "input" }
          }
        },
        {
          "title": "Incident",
          "fields": {
            "incident_status": { "display_type": "select" },
            "commander_id": { "display_type": "input" },
            "responders": { "display_type": "textarea" },
            "affected_services": { "display_type": "textarea" },
            "affected_accounts": { "display_type": "textarea" },
            "mitigated_at": { "display_type": "input" },
            "recovered_at": { "display_type": "input" },
            "postmortem_id": { "display_type": "input" }
          }
        },
        {
          "title": "Evidence",
          "fields": {
            "cortex_ticket_id": { "display_type": "input" },
            "cased_analysis_id": { "display_type": "input" },
            "kb_article_id": { "display_type": "input" },
            "cil_project_id": { "display_type": "input" },
            "cil_snapshot": { "display_type": "textarea" },
            "support_summary": { "display_type": "textarea" },
            "ai_confidence": { "display_type": "input" }
          }
        },
        {
          "title": "Blocked",
          "fields": {
            "is_blocked": { "display_type": "input" },
            "blocked_reason": { "display_type": "textarea" }
          }
        },
        {
          "title": "Timeline",
          "fields": {
            "started_at": { "display_type": "input" },
            "resolved_at": { "display_type": "input" },
            "closed_at": { "display_type": "input" }
          }
        }
      ]
    }
  },
  "record_permissions": {
    "system_admin": ["create", "read", "update", "delete"],
    "support": ["create", "read", "update"],
    "support_admin": ["create", "read", "update"],
    "engineering": ["create", "read", "update"],
    "engineering_admin": ["create", "read", "update"],
    "devops": ["create", "read", "update"],
    "qa": ["create", "read", "update"],
    "product": ["create", "read", "update"],
    "delivery": ["create", "read", "update"],
    "docs": ["create", "read", "update"],
    "sales": ["create", "read", "update"],
    "management": ["create", "read", "update"],
    "proserve": ["create", "read", "update"]
  }
}
$DESIGN$::jsonb,
    validation_schema = $VALIDATION$
{
  "fields": {
    "title": { "data_type": "text", "required": true },
    "description": { "data_type": "textarea", "required": false },
    "status": { "data_type": "select", "required": true, "options": [{"label":"Triage","value":"triage"},{"label":"Backlog","value":"backlog"},{"label":"Assigned","value":"assigned"},{"label":"In Progress","value":"in_progress"},{"label":"In Review","value":"in_review"},{"label":"Resolved","value":"resolved"},{"label":"Closed","value":"closed"},{"label":"Parking","value":"parking"}] },
    "work_type": { "data_type": "select", "required": true, "options": [{"label":"Bug","value":"bug"},{"label":"Task","value":"task"},{"label":"Feature","value":"feature"},{"label":"Technical Debt","value":"technical_debt"},{"label":"Incident Followup","value":"incident_followup"},{"label":"Doc","value":"doc"},{"label":"Test Plan","value":"test_plan"}] },
    "priority": { "data_type": "select", "required": false, "options": [{"label":"P0","value":"p0"},{"label":"P1","value":"p1"},{"label":"P2","value":"p2"},{"label":"P3","value":"p3"}] },
    "severity": { "data_type": "select", "required": false, "options": [{"label":"SEV1","value":"sev1"},{"label":"SEV2","value":"sev2"},{"label":"SEV3","value":"sev3"},{"label":"SEV4","value":"sev4"}] },
    "team": { "data_type": "select", "required": false, "options": [{"label":"Unassigned","value":"unassigned"},{"label":"Product","value":"product"},{"label":"Engineering","value":"engineering"},{"label":"Implementation","value":"implementation"},{"label":"DevOps","value":"devops"},{"label":"QA","value":"qa"},{"label":"Delivery","value":"delivery"},{"label":"Docs","value":"docs"},{"label":"Support","value":"support"},{"label":"Sales","value":"sales"},{"label":"Management","value":"management"},{"label":"Proserve","value":"proserve"},{"label":"All","value":"*"}] },
    "assignee_id": { "data_type": "text", "required": false },
    "agent_id": { "data_type": "text", "required": false },
    "epic_id": { "data_type": "text", "required": false },
    "sprint_id": { "data_type": "text", "required": false },
    "order": { "data_type": "number", "required": false },
    "story_points": { "data_type": "number", "required": false },
    "is_blocked": { "data_type": "boolean", "required": false },
    "blocked_reason": { "data_type": "textarea", "required": false },
    "cortex_ticket_id": { "data_type": "text", "required": false },
    "cased_analysis_id": { "data_type": "text", "required": false },
    "kb_article_id": { "data_type": "text", "required": false },
    "cil_project_id": { "data_type": "text", "required": false },
    "cil_snapshot": { "data_type": "json", "required": false },
    "support_summary": { "data_type": "textarea", "required": false },
    "ai_confidence": { "data_type": "number", "required": false },
    "started_at": { "data_type": "text", "required": false },
    "resolved_at": { "data_type": "text", "required": false },
    "closed_at": { "data_type": "text", "required": false },
    "incident_status": { "data_type": "select", "required": false, "options": [{"label":"Declared","value":"declared"},{"label":"Investigating","value":"investigating"},{"label":"Mitigating","value":"mitigating"},{"label":"Monitoring","value":"monitoring"},{"label":"Resolved","value":"resolved"},{"label":"Postmortem Pending","value":"postmortem_pending"},{"label":"Postmortem Complete","value":"postmortem_complete"}] },
    "commander_id": { "data_type": "text", "required": false },
    "responders": { "data_type": "json", "required": false },
    "affected_services": { "data_type": "json", "required": false },
    "affected_accounts": { "data_type": "json", "required": false },
    "mitigated_at": { "data_type": "text", "required": false },
    "recovered_at": { "data_type": "text", "required": false },
    "postmortem_id": { "data_type": "text", "required": false },
    "doc_type": { "data_type": "select", "required": false, "options": [{"label":"User Guide","value":"user_guide"},{"label":"API Docs","value":"api_docs"},{"label":"Runbook Update","value":"runbook_update"},{"label":"Release Notes","value":"release_notes"},{"label":"Internal Note","value":"internal_note"}] },
    "audience": { "data_type": "select", "required": false, "options": [{"label":"Engineering","value":"engineering"},{"label":"QA","value":"qa"},{"label":"DevOps","value":"devops"},{"label":"End User","value":"end_user"},{"label":"Product","value":"product"},{"label":"Delivery","value":"delivery"},{"label":"Docs","value":"docs"}] },
    "content_outline": { "data_type": "textarea", "required": false },
    "plan_type": { "data_type": "select", "required": false, "options": [{"label":"Unit","value":"unit"},{"label":"Integration","value":"integration"},{"label":"E2E","value":"e2e"},{"label":"Regression","value":"regression"},{"label":"Manual","value":"manual"}] },
    "test_case_ids": { "data_type": "json", "required": false },
    "release_id": { "data_type": "text", "required": false },
    "incident_id": { "data_type": "text", "required": false }
  }
}
$VALIDATION$::jsonb,
    updated_at = now()
WHERE kind = 'item' AND slug = 'workbench_work_item';

UPDATE public.types
SET is_active = false,
    updated_at = now()
WHERE kind = 'item' AND slug = 'workbench_test_plan';

UPDATE public.types
SET is_active = false,
    updated_at = now()
WHERE kind = 'item' AND slug = 'workbench_docs_ticket';
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/044_update_workbench_types.sql:update_workbench_types:file"]
