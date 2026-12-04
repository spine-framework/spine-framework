
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/010_dogfood_apps.sql:module_header:module_header" type="module_header" identity="module_header" parent="none"]
-- CIL[DOC-MACRO purpose="File header marker for the dogfood apps migration"]
-- CIL[DOC-RESPONSIBILITY responsibility="Marks the start of the migration file; contains no executable code"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[\"custom/apps/cortex/pages/operations/OperationsDashboard.tsx\",\"custom/apps/portal/pages/ContentPage.tsx\",\".framework/functions/_shared/principal.ts\",\".framework/migrations/025_retype_threads_messages.sql\",\".framework/src/pages/admin/TypeDetailPage.tsx\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="none" errors="none" side_effects="none"]
-- CIL[DOC-MICRO logic_summary="Empty module header chunk; provides a boundary marker for the migration file" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-AUDIENCE audience="installer"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: custom/apps/cortex/pages/operations/OperationsDashboard.tsx, custom/apps/portal/pages/ContentPage.tsx, .framework/functions/_shared/principal.ts, .framework/migrations/025_retype_threads_messages.sql, .framework/src/pages/admin/TypeDetailPage.tsx, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]


-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/010_dogfood_apps.sql:module_header:module_header"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/010_dogfood_apps.sql:dogfood_app_records:insert" type="insert" identity="dogfood_app_records" parent="none"]
-- CIL[DOC-MACRO purpose="Seed CRM, Customer Portal and Marketplace app records"]
-- CIL[DOC-RESPONSIBILITY responsibility="Insert three dogfood app rows into public.apps"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[\"custom/apps/portal/pages/ContentPage.tsx\",\"custom/apps/cortex/pages/operations/OperationsDashboard.tsx\",\"custom/apps/cortex/functions/custom_cil-embeddings.ts\",\".framework/src/pages/admin/TypeDetailPage.tsx\",\".framework/src/pages/admin/RolesPage.tsx\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="three app rows in public.apps" errors="none" side_effects="inserts into public.apps"]
-- CIL[DOC-MICRO logic_summary="Multi-row INSERT creates crm, customer-portal and marketplace apps with custom/generic renderers and route prefixes" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: custom/apps/portal/pages/ContentPage.tsx, custom/apps/cortex/pages/operations/OperationsDashboard.tsx, custom/apps/cortex/functions/custom_cil-embeddings.ts, .framework/src/pages/admin/TypeDetailPage.tsx, .framework/src/pages/admin/RolesPage.tsx, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
INSERT INTO public.apps (id, slug, name, description, version, is_system, is_active, app_type, source, renderer, route_prefix, min_role, owner_account_id)
VALUES
  (
    gen_random_uuid(),
    'crm',
    'Spine CRM',
    'Internal CRM for sales, marketing, and customer success',
    '1.0.0',
    false,
    true,
    'custom',
    'custom',
    'custom',
    '/crm',
    'member',
    (SELECT id FROM public.accounts WHERE slug = 'spine-system')
  ),
  (
    gen_random_uuid(),
    'customer-portal',
    'Customer Portal',
    'Customer-facing portal: AI support, community, knowledge base, and learning',
    '1.0.0',
    false,
    true,
    'custom',
    'custom',
    'generic',
    '/portal',
    'member',
    (SELECT id FROM public.accounts WHERE slug = 'spine-system')
  ),
  (
    gen_random_uuid(),
    'marketplace',
    'Spine Marketplace',
    'Public feed of Spine apps — official and community-submitted',
    '1.0.0',
    false,
    true,
    'custom',
    'custom',
    'generic',
    '/marketplace',
    'member',
    (SELECT id FROM public.accounts WHERE slug = 'spine-system')
  );


-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/010_dogfood_apps.sql:dogfood_app_records:insert"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/010_dogfood_apps.sql:crm_item_types:insert" type="insert" identity="crm_item_types" parent="none"]
-- CIL[DOC-MACRO purpose="Seed CRM item types for deal, site visit, marketing touch and CSM health"]
-- CIL[DOC-RESPONSIBILITY responsibility="Insert CRM item type definitions with design schemas"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[\"custom/apps/portal/pages/ContentPage.tsx\",\".framework/src/pages/admin/TypeDetailPage.tsx\",\"custom/apps/cortex/pages/operations/OperationsDashboard.tsx\",\".framework/functions/_shared/principal.ts\",\".framework/functions/_shared/schema-utils.ts\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="four type rows in public.types" errors="none" side_effects="inserts into public.types"]
-- CIL[DOC-MICRO logic_summary="Multi-row INSERT defines deal, site_visit, marketing_touch and csm_health with fields, options and tenant ownership" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: custom/apps/portal/pages/ContentPage.tsx, .framework/src/pages/admin/TypeDetailPage.tsx, custom/apps/cortex/pages/operations/OperationsDashboard.tsx, .framework/functions/_shared/principal.ts, .framework/functions/_shared/schema-utils.ts, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
INSERT INTO public.types (id, app_id, kind, slug, name, description, icon, color, design_schema, validation_schema, ownership, is_active)
VALUES
  (
    gen_random_uuid(),
    (SELECT id FROM public.apps WHERE slug = 'crm'),
    'item',
    'deal',
    'Deal',
    'Sales opportunity with stage, value, and close date',
    'briefcase',
    '#3B82F6',
    '{
      "fields": {
        "stage": {"type": "select", "label": "Stage", "required": true, "options": ["prospecting","qualification","proposal","negotiation","closed_won","closed_lost"]},
        "value": {"type": "number", "label": "Deal Value (USD)", "required": false},
        "close_date": {"type": "date", "label": "Expected Close Date", "required": false},
        "owner_person_id": {"type": "string", "label": "Deal Owner", "required": false},
        "account_id": {"type": "string", "label": "Company", "required": false},
        "probability": {"type": "number", "label": "Probability %", "required": false},
        "source": {"type": "select", "label": "Lead Source", "required": false, "options": ["inbound","outbound","referral","event","paid","organic"]}
      }
    }'::jsonb,
    '{}'::jsonb,
    'tenant',
    true
  ),
  (
    gen_random_uuid(),
    (SELECT id FROM public.apps WHERE slug = 'crm'),
    'item',
    'site_visit',
    'Site Visit',
    'Website visit tracking event',
    'eye',
    '#8B5CF6',
    '{
      "fields": {
        "url": {"type": "string", "label": "Page URL", "required": true},
        "duration_seconds": {"type": "number", "label": "Duration (seconds)", "required": false},
        "source": {"type": "string", "label": "Traffic Source", "required": false},
        "utm_campaign": {"type": "string", "label": "UTM Campaign", "required": false},
        "utm_medium": {"type": "string", "label": "UTM Medium", "required": false},
        "utm_source": {"type": "string", "label": "UTM Source", "required": false},
        "referrer": {"type": "string", "label": "Referrer URL", "required": false}
      }
    }'::jsonb,
    '{}'::jsonb,
    'tenant',
    true
  ),
  (
    gen_random_uuid(),
    (SELECT id FROM public.apps WHERE slug = 'crm'),
    'item',
    'marketing_touch',
    'Marketing Touch',
    'Marketing touchpoint: channel, campaign, content, conversion',
    'megaphone',
    '#F59E0B',
    '{
      "fields": {
        "channel": {"type": "select", "label": "Channel", "required": true, "options": ["email","social","paid_search","organic_search","direct","event","referral"]},
        "campaign": {"type": "string", "label": "Campaign Name", "required": false},
        "content": {"type": "string", "label": "Content/Asset", "required": false},
        "converted": {"type": "boolean", "label": "Converted", "required": false},
        "deal_id": {"type": "string", "label": "Related Deal", "required": false}
      }
    }'::jsonb,
    '{}'::jsonb,
    'tenant',
    true
  ),
  (
    gen_random_uuid(),
    (SELECT id FROM public.apps WHERE slug = 'crm'),
    'item',
    'csm_health',
    'CSM Health Record',
    'Customer success health check: temperature, churn risk, adoption, NPS',
    'heart-pulse',
    '#10B981',
    '{
      "fields": {
        "temperature": {"type": "select", "label": "Health Temperature", "required": true, "options": ["green","yellow","red"]},
        "churn_risk_score": {"type": "number", "label": "Churn Risk Score (0-100)", "required": false},
        "adoption_score": {"type": "number", "label": "Adoption Score (0-100)", "required": false},
        "nps_score": {"type": "number", "label": "NPS Score (-100 to 100)", "required": false},
        "account_id": {"type": "string", "label": "Customer Account", "required": true},
        "notes": {"type": "text", "label": "CSM Notes", "required": false}
      }
    }'::jsonb,
    '{}'::jsonb,
    'tenant',
    true
  );


-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/010_dogfood_apps.sql:crm_item_types:insert"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/010_dogfood_apps.sql:customer_portal_item_types:insert" type="insert" identity="customer_portal_item_types" parent="none"]
-- CIL[DOC-MACRO purpose="Seed Customer Portal item types for support, community, KB, courses and integrity"]
-- CIL[DOC-RESPONSIBILITY responsibility="Insert Customer Portal item type definitions with design schemas"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[\"custom/apps/portal/pages/ContentPage.tsx\",\".framework/src/pages/admin/TypeDetailPage.tsx\",\"custom/apps/cortex/pages/operations/OperationsDashboard.tsx\",\".framework/functions/_shared/principal.ts\",\".framework/functions/_shared/schema-utils.ts\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="five type rows in public.types" errors="none" side_effects="inserts into public.types"]
-- CIL[DOC-MICRO logic_summary="Multi-row INSERT defines support_ticket, community_post, kb_article, course_lesson and integrity_report types" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: custom/apps/portal/pages/ContentPage.tsx, .framework/src/pages/admin/TypeDetailPage.tsx, custom/apps/cortex/pages/operations/OperationsDashboard.tsx, .framework/functions/_shared/principal.ts, .framework/functions/_shared/schema-utils.ts, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
INSERT INTO public.types (id, app_id, kind, slug, name, description, icon, color, design_schema, validation_schema, ownership, is_active)
VALUES
  (
    gen_random_uuid(),
    (SELECT id FROM public.apps WHERE slug = 'customer-portal'),
    'item',
    'support_ticket',
    'Support Ticket',
    'Customer support request with AI-first escalation chain',
    'ticket',
    '#EF4444',
    '{
      "fields": {
        "status": {"type": "select", "label": "Status", "required": true, "options": ["open","ai_responding","community_escalated","human_assigned","resolved","closed"]},
        "priority": {"type": "select", "label": "Priority", "required": true, "options": ["low","medium","high","urgent"]},
        "tier": {"type": "select", "label": "Support Tier", "required": false, "options": ["core","custom","enterprise"]},
        "assigned_agent_id": {"type": "string", "label": "Assigned Agent", "required": false},
        "integrity_status": {"type": "select", "label": "Integrity Status", "required": false, "options": ["clean","modified","unknown"]}
      }
    }'::jsonb,
    '{}'::jsonb,
    'tenant',
    true
  ),
  (
    gen_random_uuid(),
    (SELECT id FROM public.apps WHERE slug = 'customer-portal'),
    'item',
    'community_post',
    'Community Post',
    'Community discussion post with voting and accepted answers',
    'message-circle',
    '#6366F1',
    '{
      "fields": {
        "category": {"type": "select", "label": "Category", "required": true, "options": ["general","help","showcase","announcement","feedback"]},
        "votes": {"type": "number", "label": "Vote Count", "required": false},
        "accepted_answer_id": {"type": "string", "label": "Accepted Answer", "required": false},
        "is_answered": {"type": "boolean", "label": "Answered", "required": false}
      }
    }'::jsonb,
    '{}'::jsonb,
    'tenant',
    true
  ),
  (
    gen_random_uuid(),
    (SELECT id FROM public.apps WHERE slug = 'customer-portal'),
    'item',
    'kb_article',
    'Knowledge Base Article',
    'Help documentation and knowledge base article',
    'book-open',
    '#0EA5E9',
    '{
      "fields": {
        "slug": {"type": "string", "label": "URL Slug", "required": true},
        "tags": {"type": "array", "label": "Tags", "required": false},
        "helpful_count": {"type": "number", "label": "Helpful Count", "required": false},
        "not_helpful_count": {"type": "number", "label": "Not Helpful Count", "required": false},
        "content_markdown": {"type": "text", "label": "Article Content (Markdown)", "required": false}
      }
    }'::jsonb,
    '{}'::jsonb,
    'tenant',
    true
  ),
  (
    gen_random_uuid(),
    (SELECT id FROM public.apps WHERE slug = 'customer-portal'),
    'item',
    'course_lesson',
    'Course Lesson',
    'Learning content unit — part of a course sequence',
    'graduation-cap',
    '#F97316',
    '{
      "fields": {
        "course_slug": {"type": "string", "label": "Course", "required": true},
        "sequence": {"type": "number", "label": "Lesson Order", "required": true},
        "content_type": {"type": "select", "label": "Content Type", "required": true, "options": ["video","text","quiz","exercise"]},
        "duration_minutes": {"type": "number", "label": "Duration (minutes)", "required": false},
        "content_url": {"type": "string", "label": "Content URL / Attachment ID", "required": false}
      }
    }'::jsonb,
    '{}'::jsonb,
    'tenant',
    true
  ),
  (
    gen_random_uuid(),
    (SELECT id FROM public.apps WHERE slug = 'customer-portal'),
    'item',
    'integrity_report',
    'Integrity Report',
    'Spine core integrity check result from a customer deploy',
    'shield-check',
    '#84CC16',
    '{
      "fields": {
        "core_hash": {"type": "string", "label": "Core Hash (SHA-256)", "required": true},
        "manifest_hash": {"type": "string", "label": "Manifest Hash", "required": true},
        "status": {"type": "select", "label": "Status", "required": true, "options": ["clean","modified","unknown"]},
        "deploy_id": {"type": "string", "label": "Deploy ID", "required": false},
        "deploy_url": {"type": "string", "label": "Deploy URL", "required": false},
        "modified_files": {"type": "array", "label": "Modified Files", "required": false}
      }
    }'::jsonb,
    '{}'::jsonb,
    'tenant',
    true
  );


-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/010_dogfood_apps.sql:customer_portal_item_types:insert"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/010_dogfood_apps.sql:marketplace_item_types:insert" type="insert" identity="marketplace_item_types" parent="none"]
-- CIL[DOC-MACRO purpose="Seed Marketplace app listing type"]
-- CIL[DOC-RESPONSIBILITY responsibility="Insert the marketplace_app item type definition"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[\".framework/src/pages/admin/TypeDetailPage.tsx\",\"custom/apps/cortex/pages/operations/OperationsDashboard.tsx\",\".framework/migrations/025_retype_threads_messages.sql\",\"custom/apps/portal/pages/ContentPage.tsx\",\"custom/apps/cortex/functions/custom_cil-embeddings.ts\",\"\\\"]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="type row in public.types" errors="none" side_effects="inserts into public.types"]
-- CIL[DOC-MICRO logic_summary="Single-row INSERT defines marketplace_app with listing status, category, package, git url and rating fields" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: .framework/src/pages/admin/TypeDetailPage.tsx, custom/apps/cortex/pages/operations/OperationsDashboard.tsx, .framework/migrations/025_retype_threads_messages.sql, custom/apps/portal/pages/ContentPage.tsx, custom/apps/cortex/functions/custom_cil-embeddings.ts, \."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
INSERT INTO public.types (id, app_id, kind, slug, name, description, icon, color, design_schema, validation_schema, ownership, is_active)
VALUES
  (
    gen_random_uuid(),
    (SELECT id FROM public.apps WHERE slug = 'marketplace'),
    'item',
    'marketplace_app',
    'Marketplace App',
    'Spine app listing in the marketplace',
    'package',
    '#8B5CF6',
    '{
      "fields": {
        "status": {"type": "select", "label": "Listing Status", "required": true, "options": ["draft","submitted","approved","rejected","archived"]},
        "category": {"type": "select", "label": "Category", "required": true, "options": ["crm","support","productivity","analytics","integration","ai","devtools","other"]},
        "npm_package": {"type": "string", "label": "npm Package Name", "required": false},
        "git_url": {"type": "string", "label": "Git Repository URL", "required": false},
        "spine_version_min": {"type": "string", "label": "Minimum Spine Version", "required": false},
        "screenshots": {"type": "array", "label": "Screenshot URLs", "required": false},
        "install_count": {"type": "number", "label": "Install Count", "required": false},
        "rating": {"type": "number", "label": "Average Rating (1-5)", "required": false},
        "install_instructions": {"type": "object", "label": "Install Instructions (JSON)", "required": false}
      }
    }'::jsonb,
    '{}'::jsonb,
    'tenant',
    true
  );


-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/010_dogfood_apps.sql:marketplace_item_types:insert"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/010_dogfood_apps.sql:customer_portal_nav_items:update" type="update" identity="customer_portal_nav_items" parent="none"]
-- CIL[DOC-MACRO purpose="Set Customer Portal navigation items"]
-- CIL[DOC-RESPONSIBILITY responsibility="Update nav_items JSON for the customer-portal app"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="updated app row" errors="none" side_effects="updates public.apps nav_items"]
-- CIL[DOC-MICRO logic_summary="UPDATE sets nav_items for customer-portal to include tickets, community, KB, courses and integrity entries" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
UPDATE public.apps SET nav_items = '[
  {"id": "tickets", "label": "Support", "icon": "ticket", "path": "tickets", "type_slug": "support_ticket", "view": "default_list"},
  {"id": "community", "label": "Community", "icon": "message-circle", "path": "community", "type_slug": "community_post", "view": "default_list"},
  {"id": "knowledge-base", "label": "Knowledge Base", "icon": "book-open", "path": "kb", "type_slug": "kb_article", "view": "default_list"},
  {"id": "courses", "label": "Courses", "icon": "graduation-cap", "path": "courses", "type_slug": "course_lesson", "view": "default_list"},
  {"id": "integrity", "label": "Integrity Reports", "icon": "shield-check", "path": "integrity", "type_slug": "integrity_report", "view": "default_list"}
]'::jsonb
WHERE slug = 'customer-portal';


-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/010_dogfood_apps.sql:customer_portal_nav_items:update"]
-- CIL[BEGIN stable_id="~/.framework/migrations/archive/consolidated-previous/010_dogfood_apps.sql:marketplace_nav_items:update" type="update" identity="marketplace_nav_items" parent="none"]
-- CIL[DOC-MACRO purpose="Set Marketplace navigation items"]
-- CIL[DOC-RESPONSIBILITY responsibility="Update nav_items JSON for the marketplace app"]
-- CIL[DOC-CONTEXT module="migrations" layer="database" related_files="[]"]
-- CIL[DOC-CONTRACT inputs="none" outputs="updated app row" errors="none" side_effects="updates public.apps nav_items"]
-- CIL[DOC-MICRO logic_summary="UPDATE sets nav_items for marketplace to include browse and my-apps entries" notable_decisions="[]"]
-- CIL[DOC-CONFIDENCE pass="second" score="0.97" flags="none"]
-- CIL[DOC-STABILITY stability="stable"]
-- CIL[DOC-VECTOR type="context" content="Layer: database. Direct callers: 0. Direct calls: 0. Related files: none."]
-- CIL[DOC-VECTOR type="blast_radius" content="Direct callers: 0. Total affected: 0."]
-- CIL[DOC-VECTOR type="configuration" content="No configuration dependencies."]
-- CIL[DOC-VECTOR type="constraint" content="No test paths identified."]
-- CIL[DOC-VECTOR type="implementation_pattern" content="" status="pending_human_input"]
-- CIL[DOC-VECTOR type="user_journey" content="" status="pending_human_input"]
UPDATE public.apps SET nav_items = '[
  {"id": "browse", "label": "Browse Apps", "icon": "package", "path": "browse", "type_slug": "marketplace_app", "view": "default_list"},
  {"id": "my-apps", "label": "My Submissions", "icon": "user", "path": "my-apps", "type_slug": "marketplace_app", "view": "default_list"}
]'::jsonb
WHERE slug = 'marketplace';
-- CIL[END stable_id="~/.framework/migrations/archive/consolidated-previous/010_dogfood_apps.sql:marketplace_nav_items:update"]