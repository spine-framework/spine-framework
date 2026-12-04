---
describes:
  commit: e271544
  version: "0.6.1"
  note: "point-in-time plan archived at 0.6.1; superseded by shipped work or the app sunset (0019)"
---

# DB Security Risk Audit

**Date:** 2026-07-31
**Scope:** `.framework/functions` and `custom/apps` TypeScript source
**Method:** Static analysis of all `adminDb` / `ctx.db` query chains. Each interaction was rated green/yellow/red based on whether it scopes to the current account or uses Supabase RLS.

## Rating key

- **Green** — query uses `ctx.db` (RLS), or uses `adminDb` with an explicit `account_id` / `ctx.accountId` filter, or operates on a global table with a known slug/id.
- **Yellow** — query lacks an obvious account filter but uses other filters or a derived id from a prior scoped query; needs manual review.
- **Red** — runtime-table `select` / `update` / `delete` by a user-supplied id, or an `insert` missing `account_id`; likely cross-tenant exposure.

## Totals

- Green: 331
- Yellow: 163
- Red: 125

## Highest-risk files and patterns

The red findings are concentrated in:

1. `.framework/functions/_shared/agent-runner.ts` — ~25 red hits. Thread/message/prompt/watcher lookups and inserts use `adminDb` without account filters; `threadId`, `promptConfigId`, `pipelineId` flow from user input.
2. `.framework/functions/_shared/kb.ts` — `kbIngest`, `kbRevoke`, `kbSearch` read/insert/delete `items` and `embeddings` without account filter; `embeddings` inserts missing `account_id`.
3. `.framework/functions/_shared/cil.ts` — CIL file/project item updates (`fileItem.id`, `projItem.id`, `projectId`) lack `account_id` filters.
4. `custom/apps/cortex/functions/custom_case_analysis.ts` — reads `threads` / `messages` by `ticketId` from body with no account filter.
5. `custom/apps/cortex/functions/custom_support-solution.ts` and `custom_support-redaction.ts` — read internal support threads by user-supplied `ticket_id`.
6. `custom/apps/portal/functions/custom_support-triage.ts` — reads `prompt_configs` by resolved id with no account filter.
7. `.framework/functions/_shared/permissions.ts` — `getPersonRoles` reads `people` by `personId` with no account filter.
8. `.framework/functions/admin-funnel.ts` — reads funnel `items` without account filter.

## Known false positives / context

- `accounts` lookups by `slug = 'spine-system'` are platform-global lookups and are typically safe, but flagged because they do not use an `account_id` filter.
- `prompt_configs` / `types` lookups by resolved slug are usually global resources; the scanner flags them for manual confirmation.
- `.framework/functions/_shared/principal.ts` auth lookups (`people` by `email` / `auth_uid`) use `adminDb` by design during authentication; these should be reviewed but are not user-app data leaks.

## Recommended next steps

1. **Short-term:** Add `.eq('account_id', ctx.accountId)` (or equivalent) to the red runtime-table queries. Start with `_shared/agent-runner.ts` and `_shared/kb.ts` because they are shared modules called by many functions.
2. **Long-term:** Move runtime-record CRUD through the `/api/admin-data` chokepoint so permission/sanitization/audit logic is centralized.
3. **Verify:** After fixes, re-run this scanner and confirm red count drops to the expected false-positive set.

---

*Full per-interaction list follows.*

### Red (high risk)
- **custom/apps/cortex/functions/custom_case_analysis.ts:4** | `select threads` | runtime table threads select with no account filter
  `adminDb .from('threads') .select('id, visibility, data') .eq('target_type', 'items') .eq('target_id', ticketId) const result = { externalMessages: [], internalMessages: [], solutio`
- **custom/apps/cortex/functions/custom_kb-embeddings.ts:4** | `select accounts` | runtime table accounts select with no account filter
  `adminDb.from('accounts').select('id').eq('slug', 'spine-system').maybeSingle() _platformAccountId = data?.id ?? null return _platformAccountId } async function handleGenerateEmbedd`
- **custom/apps/cortex/functions/custom_kb-embeddings.ts:54** | `delete embeddings` | runtime table embeddings delete with no account filter
  `adminDb .from('embeddings') .delete() .eq('document_id', itemId) .eq('metadata->>item_type', 'kb_article') if (error) throw error return { deleted: data?.length || 0 } } export con`
- **custom/apps/cortex/functions/custom_support-redaction.ts:4** | `select threads` | runtime table threads select with no account filter
  `adminDb .from('threads') .select('id') .eq('target_type', 'items') .eq('target_id', ticket_id) .eq('visibility', 'internal') .eq('data->>thread_purpose', 'redaction_analysis') .may`
- **custom/apps/cortex/functions/custom_support-solution.ts:44** | `select threads` | runtime table threads select with no account filter
  `adminDb .from('threads') .select('id') .eq('target_type', 'items') .eq('target_id', ticket_id) .eq('visibility', 'internal') .eq('data->>thread_purpose', 'solution_ai') .maybeSingl`
- **custom/apps/portal/functions/custom_funnel-signal.ts:360** | `select items` | runtime table items select with no account filter
  `adminDb .from('items') .select('id, data') .eq('type_id', TYPE_IDS.anonymous_session) .eq('data->identity->>anonymous_id', payload.anonymous_id!) .eq('is_active', true) .order('cre`
- **custom/apps/portal/functions/custom_support-triage.ts:24** | `select prompt_configs` | runtime table prompt_configs by id (promptConfigId) with no account filter
  `adminDb.from('prompt_configs').select('confidence_threshold').eq('id', promptConfigId).single() const threshold = pcRow?.confidence_threshold ?? 0.75 const escalated = agentMsg?.da`
- **.framework/functions/_shared/agent-runner.ts:110** | `select messages` | runtime table messages select with no account filter
  `adminDb .from('messages') .select('*') .eq('thread_id', threadId) .order('created_at', { ascending: false }) .limit(limit) if (error) { console.error('Failed to load history:', err`
- **.framework/functions/_shared/agent-runner.ts:232** | `insert watchers` | Insert into watchers without account_id
  `adminDb.from('watchers').insert(notifications) if (error) throw new Error(`Notification failed: ${error.message}`) } return { notified_count: notifications.length } } async functio`
- **.framework/functions/_shared/agent-runner.ts:265** | `select pipelines` | runtime table pipelines select with no account filter
  `adminDb .from('pipelines') .select('id') .or(`slug.eq.${pipelineId},name.eq.${pipelineId}`) .eq('is_active', true) .maybeSingle() if (pipelineLookupError) { console.warn(`Escalatio`
- **.framework/functions/_shared/agent-runner.ts:288** | `select messages` | runtime table messages select with no account filter
  `adminDb .from('messages') .select('id', { count: 'exact', head: true }) .eq('thread_id', threadId) const sequence = (count ?? 0) + 1 const direction = messageType === 'human' ? 'in`
- **.framework/functions/_shared/agent-runner.ts:382** | `select threads` | runtime table threads by id (threadId) with no account filter
  `adminDb .from('threads') .select('*, type:types(*)') .eq('id', threadId) .single() if (threadError || !thread) { console.error(`Thread not found: ${threadId}`, threadError) return `
- **.framework/functions/_shared/agent-runner.ts:400** | `select prompt_configs` | runtime table prompt_configs by id (promptConfigId) with no account filter
  `adminDb .from('prompt_configs') .select('*') .eq('id', promptConfigId) .eq('is_active', true) .single() if (configError || !promptConfig) { console.error(`Prompt config not found: `
- **.framework/functions/_shared/cil.ts:97** | `update items` | runtime table items by id (fileItem.id) with no account filter
  `adminDb .from('items') .update({ data: { ...fileItem.data, ...extraData, status, last_status_at: new Date().toISOString(), }, }) .eq('id', fileItem.id) } export function buildFileT`
- **.framework/functions/_shared/cil.ts:235** | `select items` | runtime table items select by user-supplied id (projectId) with no account filter
  `adminDb.from('items').select('id, data').eq('id', projectId).maybeSingle() projItem = data } if (!projItem) return await adminDb .from('items') .update({ data: { ...projItem.data, `
- **.framework/functions/_shared/cil.ts:239** | `update items` | runtime table items by id (projItem.id) with no account filter
  `adminDb .from('items') .update({ data: { ...projItem.data, file_tree: tree, ...extraData, last_tree_update: new Date().toISOString(), }, }) .eq('id', projItem.id) }`
- **.framework/functions/_shared/kb.ts:78** | `select accounts` | runtime table accounts select with no account filter
  `adminDb .from('accounts') .select('id') .eq('slug', 'spine-system') .maybeSingle() return data?.id ?? null } export async function kbIngest(ctx: CoreContext, body: { id: string }):`
- **.framework/functions/_shared/kb.ts:90** | `select items` | runtime table items select by user-supplied id (id) with no account filter
  `adminDb .from('items') .select('*') .eq('id', id) .maybeSingle() if (error) throw error if (!record) throw new Error('record not found') if (record.status !== 'published') { await `
- **.framework/functions/_shared/kb.ts:164** | `insert embeddings` | Insert into embeddings without account_id
  `adminDb.from('embeddings').insert(embeddingsToInsert) if (insertError) throw insertError return { ok: true, message: 'embeddings generated', count: embeddingsToInsert.length } } ex`
- **.framework/functions/_shared/kb.ts:177** | `delete embeddings` | runtime table embeddings delete with no account filter
  `adminDb .from('embeddings') .delete() .eq('document_id', id) if (deleteError) throw deleteError return { ok: true, message: 'embeddings revoked', count: data || 0 } } export async `
- **.framework/functions/_shared/kb.ts:199** | `select items` | runtime table items select with no account filter
  `adminDb.from('items').select('id').eq('type_id', typeRecord.id).eq('status', 'published') if (body.app_id) query = query.eq('app_id', body.app_id) const { data: records, error } = `
- **.framework/functions/_shared/permissions.ts:21** | `select people` | runtime table people select by user-supplied id (personId) with no account filter
  `adminDb .from('people') .select('role:role_id(slug)') .eq('id', personId) .eq('is_active', true) .single() const roleSlug = (person?.role as any)?.slug || Array.isArray(person?.rol`
- **.framework/functions/_shared/principal.ts:132** | `select people` | runtime table people by id (byEmail.id) with no account filter
  `adminDb .from('people') .select('id, auth_uid') .eq('email', email) .maybeSingle() if (byEmail) { if (!byEmail.auth_uid) { await adminDb .from('people') .update({ auth_uid: authUse`
- **.framework/functions/_shared/principal.ts:132** | `update people` | runtime table people by id (byEmail.id) with no account filter
  `adminDb .from('people') .update({ auth_uid: authUserId }) .eq('id', byEmail.id) } return byEmail.id } } const { data: byAuthId } = await adminDb .from('people') .select('id') .eq('`
- **.framework/functions/_shared/principal.ts:134** | `select people` | runtime table people select with no account filter
  `adminDb .from('people') .select('id') .eq('auth_uid', authUserId) .maybeSingle() if (byAuthId) return byAuthId.id return authUserId } function getClientIp(event: any): string | und`
- **.framework/functions/_shared/resolve-ids.ts:32** | `select accounts` | runtime table accounts select with no account filter
  `adminDb .from('accounts') .select('id') .eq('slug', slug) .single() if (error || !data) throw new Error(`Account not found: ${slug}`) return data.id } export async function resolve`
- **.framework/functions/_shared/resolve-ids.ts:37** | `select prompt_configs` | runtime table prompt_configs select with no account filter
  `adminDb .from('prompt_configs') .select('id') .eq('slug', slug) .eq('is_active', true) .single() if (error || !data) throw new Error(`Prompt config not found: ${slug}`) return data`
- **.framework/functions/_shared/webhook-registration.ts:25** | `select webhook_handlers` | runtime table webhook_handlers select with no account filter
  `db .from('webhook_handlers') .select('name') .eq('name', name) .eq('is_active', true) .eq('is_deleted', false) .maybeSingle() if (error) { console.error(`[webhook-registration] Err`
- **.framework/functions/_shared/webhook-registry.ts:38** | `select webhook_handlers` | runtime table webhook_handlers select with no account filter
  `adminDb .from('webhook_handlers') .select('name') .eq('is_active', true) if (error) { console.error('[webhook-registry] Failed to list handlers:', error) return [] } return data?.m`
- **.framework/functions/admin-funnel.ts:20** | `select items` | runtime table items select with no account filter
  `adminDb .from('items') .select('*', { count: 'exact', head: true }) .eq('type_id', instanceType.id) .not('data->>claimed_by_person_id', 'is', null) const stageDistribution = Object`
- **.framework/functions/admin-install-funnel.ts:29** | `select items` | runtime table items select with no account filter
  `adminDb .from('items') .select('data->>version') .eq('type_id', instanceType.id) const versionCounts = versionData?.reduce((acc, item) => { const version = item.data?.version || 'u`
- **.framework/functions/ai-interactions.ts:10** | `select messages` | runtime table messages by id (message_id) with no account filter
  `adminDb .from('messages').select('data').eq('id', message_id).single() if (msg) { await adminDb .from('messages') .update({ data: { ...(msg.data || {}), feedback } }) .eq('id', mes`
- **.framework/functions/ai-interactions.ts:11** | `update messages` | runtime table messages by id (message_id) with no account filter
  `adminDb .from('messages') .update({ data: { ...(msg.data || {}), feedback } }) .eq('id', message_id) } if (feedback === 'not_helpful' && ticket_id) { const { data: ticket } = await`
- **.framework/functions/ai-interactions.ts:13** | `select items` | runtime table items select by user-supplied id (ticket_id) with no account filter
  `adminDb .from('items').select('status, data').eq('id', ticket_id).single() if (ticket && ticket.status !== 'human_assigned' && ticket.status !== 'resolved') { await adminDb .from('`
- **.framework/functions/ai-interactions.ts:15** | `update items` | runtime table items update by user-supplied id (ticket_id) with no account filter
  `adminDb .from('items') .update({ status: 'human_assigned', data: { ...(ticket.data || {}), aim_escalation_reason: 'thumbs_down' }, updated_at: new Date().toISOString(), }) .eq('id'`
- **.framework/functions/ai-interactions.ts:16** | `select items` | runtime table items by id (interaction.id) with no account filter
  `adminDb .from('items') .select('id, data') .contains('data', { ai_message_id: message_id }) .limit(1) if (interactionRows?.length) { const interaction = interactionRows[0] await ad`
- **.framework/functions/ai-interactions.ts:19** | `update items` | runtime table items by id (interaction.id) with no account filter
  `adminDb .from('items') .update({ data: { ...(interaction.data || {}), customer_feedback: feedback } }) .eq('id', interaction.id) } await emitLog(ctx, 'ai_interaction.feedback_submi`
- **.framework/functions/ai-interactions.ts:65** | `select items` | runtime table items select by user-supplied id (id) with no account filter
  `adminDb .from('items').select('data').eq('id', id).single() if (!existing) throw new Error('Interaction record not found') return update( { ...ctx, query: { ...(ctx.query || {}), e`
- **.framework/functions/api-keys.ts:34** | `select api_keys` | runtime table api_keys select by user-supplied id (id) with no account filter
  `db .from('api_keys') .select('*') .order('created_at', { ascending: false }) if (integration_id) { query = query.eq('integration_id', integration_id) } if (key_type) { query = quer`
- **.framework/functions/cil-agent-ingest.ts:78** | `select items` | runtime table items select by user-supplied id (req.project_id) with no account filter
  `adminDb .from('items') .select('id, title, data') .eq('id', req.project_id) .maybeSingle() if (projectError || !projectItem) throw new Error(`Project not found: ${req.project_id}`)`
- **.framework/functions/cil-agent-ingest.ts:160** | `select items` | runtime table items select by user-supplied id (fileId) with no account filter
  `adminDb.from('items').select('id, data').eq('id', fileId).maybeSingle() if (fileItem) { const newFileData = { ...fileItem.data, stored_hash: computedHash, line_count: lines.length,`
- **.framework/functions/cil-agent-ingest.ts:180** | `select items` | runtime table items by id (c.chunk_id) with no account filter
  `adminDb.from('items').select('id, data').eq('id', c.chunk_id).maybeSingle() if (!chunk) { results.push({ chunk_id: c.chunk_id, ok: false, error: 'Chunk not found' }) continue } con`
- **.framework/functions/cil-agent-ingest.ts:220** | `select items` | runtime table items select by user-supplied id (fileId) with no account filter
  `adminDb.from('items').select('id, title, data').eq('id', fileId).maybeSingle() if (!fileItem) throw new Error(`File not found: ${fileId}`) const updateCtx = { ...ctx, query: { ...c`
- **.framework/functions/cil-agent-ingest.ts:231** | `select items` | runtime table items select by user-supplied id (fileId) with no account filter
  `adminDb.from('items').select('id') .filter('data->>kb_type', 'eq', 'cil_chunk') .filter('data->>file_id', 'eq', fileId) for (const c of chunks || []) { const chunkUpdateCtx = { ...`
- **.framework/functions/cil-agent-ingest.ts:237** | `select items` | runtime table items select by user-supplied id (fileId) with no account filter
  `adminDb.from('items').select('id, title, data').eq('id', fileId).maybeSingle() if (!fileItem) throw new Error(`File not found: ${fileId}`) const oldPath = fileItem.data?.file_path `
- **.framework/functions/cil-agent.ts:45** | `select items` | runtime table items select by user-supplied id (args.chunk_id) with no account filter
  `adminDb .from('items').select('id, data').eq('id', args.chunk_id).maybeSingle() if (!chunk) return { status: 'not_found', chunk_id: args.chunk_id } const codeContent = chunk.data?.`
- **.framework/functions/cil-callmap.ts:182** | `select items` | runtime table items select by user-supplied id (projectId) with no account filter
  `adminDb.from('items').select('id, data').eq('id', projectId).maybeSingle() projItem = data } if (!projItem) return const currentPipelineStatus = projItem.data?.file_statuses?.[file`
- **.framework/functions/cil-callmap.ts:187** | `update items` | runtime table items update by user-supplied id (projectId) with no account filter
  `adminDb.from('items') .update({ data: { ...projItem.data, file_statuses: fileStatuses } }) .eq('id', projectId) .select('id') if (updateErr) { console.error(`pipeline status advanc`
- **.framework/functions/cil-callmap.ts:333** | `delete links` | runtime table links delete by user-supplied id (projectId) with no account filter
  `adminDb.from('links') .delete().eq('link_type_id', ltId!).in('source_id', ids.slice(i, i + UUID_IN_LIMIT)).select('id') deleted += (deletedRows || []).length } } const { data: proj`
- **.framework/functions/cil-callmap.ts:338** | `select items` | runtime table items select by user-supplied id (projectId) with no account filter
  `adminDb.from('items').select('id, data').eq('id', projectId).maybeSingle() const fileTree = (projectItem?.data?.file_tree as FileTreeNode) || null const { data: fileItems } = await`
- **.framework/functions/cil-callmap.ts:366** | `select items` | runtime table items select by user-supplied id (fileId) with no account filter
  `adminDb .from('items').select('id, title, data').eq('id', fileId).maybeSingle() if (!fileItem) throw new Error(`File not found: ${fileId}`) const projectId = fileItem.data?.project`
- **.framework/functions/cil-callmap.ts:378** | `select items` | runtime table items select by user-supplied id (projectId) with no account filter
  `adminDb .from('items').select('id, title, data') .filter('data->>project_id', 'eq', projectId) .filter('data->>kb_type', 'eq', 'cil_chunk').eq('is_active', true) const fileItemsByP`
- **.framework/functions/cil-callmap.ts:401** | `select items` | runtime table items select by user-supplied id (projectId) with no account filter
  `adminDb .from('items').select('data').eq('id', projectId).maybeSingle() const repoPath: string = projectItem?.data?.repo_path || body?.repo_path || '' if (!repoPath) throw new Erro`
- **.framework/functions/cil-callmap.ts:457** | `select items` | runtime table items select by user-supplied id (projectId) with no account filter
  `adminDb.from('items').select('id, data').eq('id', projectId).maybeSingle() const selectedExtensions = body?.selected_extensions || (projectItem?.data?.selected_extensions as string`
- **.framework/functions/cil-config.ts:74** | `select items` | runtime table items select by user-supplied id (projectId) with no account filter
  `adminDb.from('items').select('id', { count: 'exact' }) .filter('data->>project_id', 'eq', projectId) .filter('data->>kb_type', 'eq', 'cil_config') .eq('is_active', true), resolveLi`
- **.framework/functions/cil-config.ts:78** | `select items` | runtime table items select by user-supplied id (projectId) with no account filter
  `adminDb.from('items').select('id') .filter('data->>project_id', 'eq', projectId) .filter('data->>kb_type', 'eq', 'cil_config').eq('is_active', true) const ids = (configIds || []).m`
- **.framework/functions/cil-config.ts:79** | `select links` | runtime table links select by user-supplied id (projectId) with no account filter
  `adminDb.from('links').select('id', { count: 'exact' }) .eq('link_type_id', configuresTypeId!).in('source_id', ids) linkCount = count || 0 } } return { project_id: projectId, config`
- **.framework/functions/cil-config.ts:84** | `select items` | runtime table items select by user-supplied id (projectId) with no account filter
  `adminDb.from('items').select('id, data').eq('id', projectId).maybeSingle() if (!repoPath) repoPath = projectItem?.data?.repo_path || '' if (!repoPath) throw new Error('repo_path no`
- **.framework/functions/cil-context.ts:3** | `select items` | runtime table items select by user-supplied id (id) with no account filter
  `adminDb.from('items').select('id, title, data') .eq('id', id).maybeSingle() return data } async function findChunkByName(name: string, projectId?: string): Promise<any | null> { le`
- **.framework/functions/cil-context.ts:10** | `select links` | runtime table links select with no account filter
  `adminDb.from('links').select('source_id') .eq('link_type_id', callsLinkTypeId) .eq('target_id', id) for (const link of callerLinks || []) { const callerId = link.source_id if (visi`
- **.framework/functions/cil-context.ts:31** | `select links` | runtime table links select with no account filter
  `adminDb.from('links').select('source_id, metadata') .eq('link_type_id', configuresLinkTypeId) .eq('target_id', chunkId) if (!configLinks?.length) return [] const results: { field_n`
- **.framework/functions/cil-context.ts:60** | `select links` | runtime table links select with no account filter
  `adminDb.from('links').select('target_id') .eq('link_type_id', callsLinkTypeId).eq('source_id', chunk.id) for (const l of calleeLinks || []) { const callee = await getChunkById(l.ta`
- **.framework/functions/cil-context.ts:64** | `select links` | runtime table links select with no account filter
  `adminDb.from('links').select('target_id, metadata') .eq('link_type_id', testedByLinkTypeId).eq('source_id', chunk.id) for (const l of testLinks || []) { testPaths.push({ path: l.me`
- **.framework/functions/cil-doc.ts:41** | `select items` | runtime table items select by user-supplied id (fileId) with no account filter
  `adminDb .from('items') .select('id, title, data') .filter('data->>kb_type', 'eq', 'cil_chunk') .filter('data->>project_id', 'eq', projectId) .eq('is_active', true) return (allChunk`
- **.framework/functions/cil-doc.ts:43** | `select items` | runtime table items select by user-supplied id (fileId) with no account filter
  `adminDb .from('items') .select('id, title, data') .filter('data->>kb_type', 'eq', 'cil_chunk') .filter('data->>file_id', 'eq', fileId) .eq('is_active', true) const allDocumented = `
- **.framework/functions/cil-doc.ts:46** | `select items` | runtime table items select by user-supplied id (fileId) with no account filter
  `adminDb .from('items') .select('id, data') .eq('id', fileId) .maybeSingle() if (!fileItem) return const updateCtx = { ...ctx, query: { ...(ctx.query || {}), entity: 'items', id: fi`
- **.framework/functions/cil-doc.ts:125** | `select items` | runtime table items select by user-supplied id (projectId) with no account filter
  `adminDb.from('items').select('id, data').eq('id', projectId).maybeSingle() const repoPath = projectItem?.data?.repo_path || '' if (repoPath) { const byFile = new Map<string, any[]>`
- **.framework/functions/cil-doc.ts:170** | `select items` | runtime table items select by user-supplied id (projectId) with no account filter
  `adminDb.from('items').select('id, data').eq('id', projectId).maybeSingle() if (projectItem) { const prices = MODEL_PRICES[model] || MODEL_PRICES[DEFAULT_MODEL] const approxCost = (`
- **.framework/functions/cil-embeddings.ts:141** | `select items` | runtime table items select by user-supplied id (fileId) with no account filter
  `adminDb .from('items') .select('id, title, data') .filter('data->>kb_type', 'eq', 'cil_chunk') .filter('data->>file_id', 'eq', fileId) .eq('is_active', true) if (!fileChunks || fil`
- **.framework/functions/cil-embeddings.ts:143** | `select embeddings` | runtime table embeddings select by user-supplied id (fileId) with no account filter
  `adminDb .from('embeddings') .select('document_id') .in('document_id', chunkIds) .is('revoked_at', null) const embeddedChunkIds = new Set((embeddedDocs || []).map((e: any) => e.docu`
- **.framework/functions/cil-embeddings.ts:145** | `select items` | runtime table items select by user-supplied id (fileId) with no account filter
  `adminDb .from('items') .select('id, data') .eq('id', fileId) .maybeSingle() if (!fileItem) return const cil_file_status = secondPass ? 'pass7_complete' : 'pass4_complete' const pip`
- **.framework/functions/cil-embeddings.ts:164** | `select items` | runtime table items select by user-supplied id (projectId) with no account filter
  `adminDb.from('items').select('id, data').eq('id', projectId).maybeSingle() projItem = data } if (!projItem) return const currentPipelineStatus = projItem.data?.file_statuses?.[file`
- **.framework/functions/cil-embeddings.ts:168** | `update items` | runtime table items update by user-supplied id (projectId) with no account filter
  `adminDb.from('items') .update({ data: { ...projItem.data, file_statuses: fileStatuses } }) .eq('id', projectId) .select('id') if (fsErr) { console.error(`pipeline status advance to`
- **.framework/functions/cil-embeddings.ts:315** | `select items` | runtime table items select by user-supplied id (projectId) with no account filter
  `adminDb.from('items').select('id, data').eq('id', projectId).maybeSingle() const selectedPaths: string[] = projectItem?.data?.selected_paths || [] const fileTree = (projectItem?.da`
- **.framework/functions/cil-embeddings.ts:436** | `insert embeddings` | Insert into embeddings without account_id
  `adminDb.from('embeddings').insert(rowsToInsert.slice(i, i + INSERT_BATCH)) if (e) errors.push(`embedding insert batch failed: ${e.message}`) } const PARALLEL_UPDATE = 5 const updat`
- **.framework/functions/cil-embeddings.ts:440** | `update embeddings` | runtime table embeddings update by user-supplied id (id) with no account filter
  `adminDb.from('embeddings').update(row).eq('id', id) .then(({ error: e }) => { if (e) errors.push(`embedding update ${id}: ${e.message}`) }) ) } } await Promise.all(updatePromises) `
- **.framework/functions/cil-embeddings.ts:497** | `delete embeddings` | runtime table embeddings delete with no account filter
  `adminDb .from('embeddings') .delete() .eq('document_id', chunkId) if (error) throw new Error(`Failed to delete embeddings: ${error.message}`) return { chunk_id: chunkId, deleted: t`
- **.framework/functions/cil-graph.ts:6** | `select items` | runtime table items by id (chunkId) with no account filter
  `adminDb .from('items') .select('id, title, data') .eq('id', chunkId) .maybeSingle() if (byId) return byId const { data: byTitle } = await adminDb .from('items') .select('id, title,`
- **.framework/functions/cil-graph.ts:92** | `select items` | runtime table items select by user-supplied id (fileId) with no account filter
  `adminDb .from('items') .select('id, title, data') .eq('id', fileId) .maybeSingle() if (!file) throw new Error(`File not found: ${fileId}`) const { data: chunks } = await adminDb .f`
- **.framework/functions/cil-graph.ts:111** | `select links` | runtime table links select with no account filter
  `adminDb .from('links') .select('target_id, metadata') .eq('source_id', fileId) .eq('link_type_id', importLinkTypeId) imports = importLinks || [] } catch { } return { file: { id: fi`
- **.framework/functions/cil-graph.ts:179** | `select items` | runtime table items select by user-supplied id (fileId) with no account filter
  `adminDb .from('items') .select('id, title, data') .filter('data->>kb_type', 'eq', 'cil_chunk') .eq('is_active', true) .limit(limit - results.length) if (projectId) dbQuery = dbQuer`
- **.framework/functions/cil-graph.ts:186** | `select items` | runtime table items select by user-supplied id (fileId) with no account filter
  `adminDb.from('items').select('id, title, data') .eq('id', fileId).maybeSingle() if (!fileItem) throw new Error(`File not found: ${fileId}`) const { data: chunks } = await adminDb.f`
- **.framework/functions/cil-ingest.ts:144** | `select items` | runtime table items select by user-supplied id (projectId) with no account filter
  `adminDb.from('items').select('id, data').eq('id', projectId).maybeSingle() const fileTree = (projItem?.data?.file_tree as FileTreeNode) || null let targetFiles: string[] = [] if (f`
- **.framework/functions/cil-ingest.ts:248** | `select items` | runtime table items select by user-supplied id (req.project_id) with no account filter
  `adminDb .from('items') .select('id, title, data') .eq('id', req.project_id) .maybeSingle() if (projectError || !projectItem) throw new Error(`Project not found: ${req.project_id}`)`
- **.framework/functions/cil-ingest.ts:286** | `select items` | runtime table items by id (proposalId) with no account filter
  `adminDb .from('items') .select('id, data') .eq('id', proposalId) .maybeSingle() if (!proposal) throw new Error(`Proposal not found: ${proposalId}`) const pd = proposal.data || {} c`
- **.framework/functions/cil-ingest.ts:291** | `select items` | runtime table items select by user-supplied id (fileId) with no account filter
  `adminDb .from('items').select('id, data').eq('id', fileId).maybeSingle() if (!fileItem) throw new Error(`File not found: ${fileId}`) const relPath: string = fileItem.data?.file_pat`
- **.framework/functions/cil-ingest.ts:343** | `select items` | runtime table items by id (proposalId) with no account filter
  `adminDb .from('items') .select('id, data') .eq('id', proposalId) .maybeSingle() if (!proposal) throw new Error(`Proposal not found: ${proposalId}`) const pd = proposal.data || {} c`
- **.framework/functions/cil-ingest.ts:355** | `select items` | runtime table items select by user-supplied id (fileId) with no account filter
  `adminDb .from('items').select('id, data').eq('id', fileId).maybeSingle() if (!fileItem) throw new Error(`File not found: ${fileId}`) const relPath: string = fileItem.data?.file_pat`
- **.framework/functions/cil-ingest.ts:381** | `select items` | runtime table items by id (chunkId) with no account filter
  `adminDb .from('items').select('id', { count: 'exact' }) .filter('data->>project_id', 'eq', req.project_id) .filter('data->>kb_type', 'eq', 'cil_chunk').eq('is_active', true) const `
- **.framework/functions/cil-ingest.ts:383** | `select items` | runtime table items by id (chunkId) with no account filter
  `adminDb .from('items').select('id', { count: 'exact' }) .filter('data->>project_id', 'eq', req.project_id) .filter('data->>kb_type', 'eq', 'cil_chunk_proposal') .filter('data->>rev`
- **.framework/functions/cil-ingest.ts:392** | `select items` | runtime table items by id (chunkId) with no account filter
  `adminDb .from('items').select('id, data').eq('id', chunkId).maybeSingle() if (!chunk) throw new Error(`Chunk not found: ${chunkId}`) const cd = chunk.data || {} const fileId = cd.f`
- **.framework/functions/cil-pipeline.ts:17** | `select items` | runtime table items select by user-supplied id (project_id) with no account filter
  `adminDb.from('items').select('data') .eq('id', project_id).maybeSingle() if (!project) throw new Error(`Project not found: ${project_id}`) return project } function getCompletedSte`
- **.framework/functions/cil-pipeline.ts:208** | `update items` | runtime table items update by user-supplied id (project_id) with no account filter
  `adminDb.from('items') .update({ data: { ...project.data, file_statuses: fileStatuses, last_ingested_at: new Date().toISOString() } }) .eq('id', project_id) if (error) throw new Err`
- **.framework/functions/cil-project.ts:42** | `select items` | runtime table items select by user-supplied id (id) with no account filter
  `adminDb .from('items') .select('id, title, description, status, data, created_at, updated_at') .eq('type_id', typeId) .eq('is_active', true) .order('created_at', { ascending: false`
- **.framework/functions/cil-project.ts:51** | `select items` | runtime table items select by user-supplied id (id) with no account filter
  `adminDb .from('items') .select('id, title, description, status, data, created_at, updated_at') .eq('id', id) .single() if (error || !data) throw new Error(`Project not found: ${id}`
- **.framework/functions/cil-project.ts:61** | `select items` | runtime table items select by user-supplied id (id) with no account filter
  `adminDb .from('items').select('data').eq('id', id).maybeSingle() if (fetchErr || !current) throw new Error(`Project not found: ${id}`) const mergedData = { ...(current.data || {}),`
- **.framework/functions/cil-project.ts:73** | `select items` | runtime table items select by user-supplied id (id) with no account filter
  `adminDb .from('items') .select('id, title, data') .eq('id', id) .maybeSingle() if (!projectItem) throw new Error(`Project not found: ${id}`) const deletedCounts: Record<string, num`
- **.framework/functions/cil-project.ts:98** | `delete embeddings` | runtime table embeddings delete by user-supplied id (id) with no account filter
  `adminDb .from('embeddings') .delete({ count: 'exact' }) .in('document_id', batch) embeddingsDeleted += count || 0 } deletedCounts.embeddings = embeddingsDeleted } for (const kbType`
- **.framework/functions/cil-project.ts:101** | `select items` | runtime table items select by user-supplied id (id) with no account filter
  `adminDb .from('items') .select('id') .filter('data->>project_id', 'eq', id) .filter('data->>kb_type', 'eq', kbType) deletedCounts[kbType] = await bulkAdminRemove(ctx, 'items', (ite`
- **.framework/functions/cil-project.ts:104** | `select items` | runtime table items select by user-supplied id (id) with no account filter
  `adminDb .from('items') .select('data') .eq('id', id) .maybeSingle() if (error || !data) throw new Error(`Project not found: ${id}`) const fileStatuses: Record<string, string> = dat`
- **.framework/functions/cil-validate.ts:18** | `select items` | runtime table items by id (chunk.chunk_id) with no account filter
  `adminDb .from('items') .select('id, data') .eq('id', chunk.chunk_id) .maybeSingle() if (error || !item) { results.push({ chunk_id: chunk.chunk_id, chunk_name: chunk.chunk_name, sta`
- **.framework/functions/cil-validate.ts:47** | `select items` | runtime table items select by user-supplied id (req.chunk_id) with no account filter
  `adminDb .from('items') .select('id, data') .eq('id', req.chunk_id) .maybeSingle() if (!item) throw new Error(`Chunk not found: ${req.chunk_id}`) const { error } = await adminDb .fr`
- **.framework/functions/cil-validate.ts:56** | `update items` | runtime table items update by user-supplied id (req.chunk_id) with no account filter
  `adminDb .from('items') .update({ data: { ...item.data, stored_hash: newHash, hash_updated_at: new Date().toISOString() }, updated_at: new Date().toISOString(), }) .eq('id', req.chu`
- **.framework/functions/cil-validate.ts:61** | `select items` | runtime table items select by user-supplied id (fileId) with no account filter
  `adminDb .from('items') .select('id, title, data') .eq('id', fileId) .maybeSingle() if (!fileItem) throw new Error(`File not found: ${fileId}`) const filePath: string = fileItem.dat`
- **.framework/functions/cil-validate.ts:64** | `select items` | runtime table items select by user-supplied id (projectId) with no account filter
  `adminDb .from('items') .select('data') .eq('id', projectId) .maybeSingle() repoPath = project?.data?.repo_path || null } if (!repoPath) throw new Error('Could not determine repo_pa`
- **.framework/functions/embeddings.ts:70** | `select items` | runtime table items select by user-supplied id (item_id) with no account filter
  `adminDb .from('items') .select('*, type:types(design_schema)') .eq('id', item_id) .single() if (itemErr || !item) throw new Error(`Item ${item_id} not found`) const typeDesign = it`
- **.framework/functions/embeddings.ts:201** | `update embeddings` | runtime table embeddings by id (existingRow.id) with no account filter
  `adminDb.from('embeddings').update(row).eq('id', existingRow.id) } else { await adminDb.from('embeddings').insert(row) } created.push(key) } await emitLog(ctx, 'embeddings.generated`
- **.framework/functions/embeddings.ts:202** | `insert embeddings` | Insert into embeddings without account_id
  `adminDb.from('embeddings').insert(row) } created.push(key) } await emitLog(ctx, 'embeddings.generated', { type: 'item', id: item_id }, { after: { vectors_created: created.length, v`
- **.framework/functions/embeddings.ts:319** | `select accounts` | runtime table accounts select with no account filter
  `adminDb.from('accounts').select('id').eq('slug', 'spine-system').maybeSingle() _platformAccountId = data?.id ?? null return _platformAccountId } type ContentBuilder = (item: any, m`
- **.framework/functions/embeddings.ts:329** | `select embeddings` | runtime table embeddings select by user-supplied id (id) with no account filter
  `db .from('embeddings') .select('*') .order('created_at', { ascending: false }) if (model_id) { query = query.eq('model_id', model_id) } if (document_id) { query = query.eq('documen`
- **.framework/functions/embeddings.ts:485** | `update embeddings` | runtime table embeddings update with no account filter
  `adminDb .from('embeddings') .update({ approved_at: now, revoked_at: null }) .eq('document_id', document_id) .select('id') if (error) throw error await emitLog(ctx, 'embeddings.appr`
- **.framework/functions/eval-harness.ts:48** | `select items` | runtime table items select with no account filter
  `adminDb.from('items').select('*').eq('status', 'active').limit(500) if (typeRow?.id) q = q.eq('type_id', typeRow.id) if (test_type) q = q.eq('data->>test_type', test_type) const { `
- **.framework/functions/eval-harness.ts:50** | `select accounts` | runtime table accounts select with no account filter
  `adminDb .from('accounts').select('id').eq('slug', 'spine-system').maybeSingle() const accountIds = [ctx.accountId] if (platformAccount?.id && platformAccount.id !== ctx.accountId) `
- **.framework/functions/invites.ts:315** | `update people` | runtime table people update by user-supplied id (person_id) with no account filter
  `adminDb .from('people') .update({ status: 'inactive', is_active: false, updated_at: new Date().toISOString(), }) .eq('id', person_id) if (error) throw error await emitLog(ctx, 'inv`
- **.framework/functions/pipeline-executions.ts:18** | `select pipeline_executions` | runtime table pipeline_executions select by user-supplied id (id) with no account filter
  `db .from('pipeline_executions') .select('*') .order('created_at', { ascending: false }) if (pipeline_id) query = query.eq('pipeline_id', pipeline_id) if (status) query = query.eq('`
- **.framework/functions/pipelines.ts:19** | `select pipelines` | runtime table pipelines select with no account filter
  `db .from('pipelines') .select('*') .eq('trigger_type', trigger_type) if (app_id) { query = query.eq('app_id', app_id) } if (include_inactive !== 'true') { query = query.eq('is_acti`
- **.framework/functions/pipelines.ts:25** | `select pipelines` | runtime table pipelines select by user-supplied id (id) with no account filter
  `db .from('pipelines') .select('*') if (app_id) { query = query.eq('app_id', app_id) } const { data, error: err } = await query.order('name') if (err) throw err const sanitized = []`
- **.framework/functions/prompt-configs.ts:15** | `select prompt_configs` | runtime table prompt_configs select by user-supplied id (id) with no account filter
  `db .from('prompt_configs') .select('*') .order('name') if (model) { query = query.eq('model', model) } if (is_active !== undefined) { query = query.eq('is_active', is_active === 't`
- **.framework/functions/system.ts:79** | `select test_runs` | runtime table test_runs select with no account filter
  `adminDb .from('test_runs') .select('suite, status, started_at') .order('started_at', { ascending: false }) .limit(1) .single() if (data) { checks.test_runs = { last_suite: data.sui`
- **.framework/functions/tests.ts:6** | `select test_runs` | runtime table test_runs by id (runId) with no account filter
  `adminDb .from('test_runs') .select('*') .eq('id', runId) .single() if (runErr || !run) { return { error: `Test run not found: ${runId}`, status: 404 } } const { data: results, erro`
- **.framework/functions/tests.ts:24** | `select test_runs` | runtime table test_runs select with no account filter
  `adminDb .from('test_runs') .select('id, suite, status, started_at, finished_at, duration_ms, total, passed, failed, skipped, triggered_by') .order('started_at', { ascending: false `
- **.framework/functions/timers.ts:10** | `select timers` | runtime table timers select by user-supplied id (id) with no account filter
  `db .from('timers') .select('*') .order('name') if (app_id) { query = query.eq('app_id', app_id) } if (timer_type) { query = query.eq('timer_type', timer_type) } if (is_active !== u`
- **.framework/functions/triggers.ts:21** | `select triggers` | runtime table triggers select with no account filter
  `db .from('triggers') .select('*') .eq('event_type', event_type) .order('name') if (app_id) { query = query.eq('app_id', app_id) } if (include_inactive !== 'true') { query = query.e`
- **.framework/functions/triggers.ts:34** | `select triggers` | runtime table triggers select by user-supplied id (id) with no account filter
  `db .from('triggers') .select('*') .order('name') if (app_id) { query = query.eq('app_id', app_id) } if (event_type) { query = query.eq('event_type', event_type) } if (include_inact`
- **.framework/functions/triggers.ts:39** | `select triggers` | runtime table triggers select by user-supplied id (id) with no account filter
  `db .from('triggers') .select('*') .eq('id', id) .single() if (err) throw err return await sanitizeRecordData(ctx, data, 'trigger') }) export const getExecutions = createHandler(asy`

### Yellow (review)
- **custom/apps/cortex/functions/custom_code-ingestion.ts:12** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('id, data') .eq('type_id', typeId) .filter('data->>kb_type', 'eq', 'code_chunk') .filter('data->code_metadata->>chunk_id', 'eq', chunkId) .maybeSingl`
- **custom/apps/cortex/functions/custom_code-ingestion.ts:113** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('id, data') .eq('type_id', typeId) .filter('data->>kb_type', 'eq', 'code_chunk') .filter('data->code_metadata->>chunk_id', 'eq', syntheticChunkId) .m`
- **custom/apps/cortex/functions/custom_kb-embeddings.ts:50** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('id, title, description, status, data') .in('id', docIds) const itemMap = new Map((items || []).map((i: any) => [i.id, i])) return deduped.map((r: an`
- **custom/apps/cortex/functions/custom_kb-ingestion.ts:150** | `select embeddings` | runtime table embeddings by id (existing.id) — id came from a prior scoped query but not re-verified with account filter
  `adminDb .from('embeddings') .select('metadata->>vector_type') .eq('document_id', existing.id) return { found: true, item: existing, embeddings: embeddings?.length || 0, vector_type`
- **custom/apps/cortex/functions/custom_kb-ingestion.ts:174** | `delete embeddings` | runtime table embeddings by id (existing.id) — id came from a prior scoped query but not re-verified with account filter
  `adminDb .from('embeddings') .delete() .eq('document_id', existing.id) await adminDb .from('items') .delete() .eq('id', existing.id) return { deleted: true } } break default: if (me`
- **custom/apps/cortex/functions/custom_kb-ingestion.ts:175** | `delete items` | runtime table items by id (existing.id) — id came from a prior scoped query but not re-verified with account filter
  `adminDb .from('items') .delete() .eq('id', existing.id) return { deleted: true } } break default: if (method === 'POST') { return await handleIngestChunks(ctx, body.chunks, body.fo`
- **custom/apps/cortex/functions/custom_schema-ingestion.ts:6** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('id, data') .eq('type_id', typeId) .filter('data->>kb_type', 'eq', 'db_schema') .filter('data->>table_name', 'eq', tableName) .maybeSingle() return d`
- **custom/apps/portal/functions/custom_portal-community-escalation.ts:175** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('id') .eq('type_id', communityPostTypeId) .eq('data->>post_id', post.id) .gt('created_at', post.created_at) .limit(1) if (!replies || replies.length `
- **custom/apps/portal/functions/custom_portal-status.ts:23** | `rpc null` | Could not determine table
  `adminDb.rpc('get_trace_stats', { ...params, p_limit: 5, p_offset: 0, p_sort: 'started' }), adminDb.rpc('get_business_outcomes', { ...params, p_limit: 10, p_offset: 0 }), adminDb.rp`
- **custom/apps/portal/functions/custom_portal-status.ts:24** | `rpc null` | Could not determine table
  `adminDb.rpc('get_business_outcomes', { ...params, p_limit: 10, p_offset: 0 }), adminDb.rpc('get_metric_series', { p_account_id: ctx.accountId, p_metric_name: 'request_count', p_gra`
- **custom/apps/portal/functions/custom_portal-status.ts:25** | `rpc null` | Could not determine table
  `adminDb.rpc('get_metric_series', { p_account_id: ctx.accountId, p_metric_name: 'request_count', p_granularity: '1 hour', p_date_from: dateFrom, p_date_to: dateTo, }), ]) if (traces`
- **custom/apps/portal/functions/custom_stitch-identity.ts:62** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('id, data, created_at') .eq('type_id', funnel_signal_type_id) .eq('data->identity->>anonymous_id', anonymous_id) .is('account_id', null) .order('crea`
- **.framework/functions/_shared/agent-runner.ts:31** | `select accounts` | runtime table accounts filtered by non-account field with no account_id scope
  `adminDb .from('accounts').select('id').eq('slug', 'spine-system').maybeSingle() const accountIds: string[] = [accountId] if (platformAccount?.id && platformAccount.id !== accountId`
- **.framework/functions/_shared/agent-runner.ts:35** | `rpc null` | Could not determine table
  `adminDb.rpc('match_embeddings', { query_embedding: `[${queryEmbedding.join(',')}]`, match_count: MATCH_COUNT * (hasProjectFilter ? 5 : 3), filter_account_ids: accountIds, filter_ve`
- **.framework/functions/_shared/agent-runner.ts:46** | `rpc items` | RPC match_embeddings — verify account filtering
  `adminDb.rpc('match_embeddings', { query_embedding: `[${queryEmbedding.join(',')}]`, match_count: MATCH_COUNT * (hasProjectFilter ? 5 : 1), filter_account_ids: accountIds, filter_ve`
- **.framework/functions/_shared/agent-runner.ts:121** | `select actions` | Unknown table actions
  `adminDb .from('actions') .select('*') .eq('slug', call.tool) .eq('is_active', true) .single() if (error || !action) { return { tool: call.tool, id: call.id, result: null, error: `T`
- **.framework/functions/_shared/agent-runner.ts:192** | `select null` | Could not determine table
  `adminDb .from(entity) .select('*') .eq('account_id', ctx.accountId) .limit(limit) Object.entries(filters).forEach(([key, value]) => { query = query.eq(key, value) }) const { data, `
- **.framework/functions/_shared/agent-runner.ts:200** | `insert null` | Could not determine table
  `adminDb .from(entity) .insert({ ...data, account_id: ctx.accountId, created_by: ctx.principal?.id, created_at: new Date().toISOString(), updated_at: new Date().toISOString() }) .se`
- **.framework/functions/_shared/agent-runner.ts:396** | `select ai_agents` | Unknown table ai_agents
  `adminDb .from('ai_agents') .select('*') .eq('id', agentId) .eq('is_active', true) .single() if (agentError || !agent) { console.error(`Agent not found: ${agentId}`, agentError) ret`
- **.framework/functions/_shared/agent-runner.ts:555** | `select logs` | Unknown table logs
  `adminDb .from('logs') .select('id, app_id, type_id, level, message, context, metadata, created_at') .eq('account_id', ctx.accountId) .order('created_at', { ascending: false }) .lim`
- **.framework/functions/_shared/kb.ts:174** | `rpc embeddings` | RPC revoke_embeddings_for_item — verify account filtering
  `adminDb.rpc('revoke_embeddings_for_item', { p_item_id: id }) if (error) throw error const { error: deleteError } = await adminDb .from('embeddings') .delete() .eq('document_id', id`
- **.framework/functions/_shared/kb.ts:251** | `rpc null` | Could not determine table
  `adminDb.rpc('match_embeddings', { query_embedding: `[${queryEmbedding.join(',')}]`, match_count: limit * 3, filter_account_ids: accountIds, filter_vector_type: vt, similarity_thres`
- **.framework/functions/_shared/logging.ts:73** | `select system_settings` | Unknown table system_settings
  `adminDb .from('system_settings') .select('scope, scope_id, value') .eq('key', 'logging') if (error || !rows || rows.length === 0) { cache.set(cacheKey, defaultLevels) return defaul`
- **.framework/functions/_shared/pipeline-runner.ts:35** | `select actions` | Unknown table actions
  `adminDb .from('actions') .select('*') .eq('slug', stage.stage_type) .eq('is_active', true) .single() if (actionError || !action) { throw new Error(`Action not found for stage type:`
- **.framework/functions/_shared/pipeline-runner.ts:85** | `update null` | Could not determine table
  `adminDb .from(entity) .update({ ...data, updated_at: new Date().toISOString(), updated_by: ctx.principal?.id }) .eq('id', record_id) .select() .single() if (error) throw new Error(`
- **.framework/functions/_shared/pipeline-runner.ts:89** | `insert null` | Could not determine table
  `adminDb .from(entity) .insert({ ...data, account_id: ctx.accountId, created_by: isUuid(ctx.principal?.id) ? ctx.principal?.id : null, created_at: new Date().toISOString(), updated_`
- **.framework/functions/_shared/pipeline-runner.ts:168** | `select null` | Could not determine table
  `adminDb .from(entity) .select('*') .eq('account_id', ctx.accountId) .limit(parseInt(limit.toString())) Object.entries(filters).forEach(([key, value]) => { dbQuery = dbQuery.eq(key,`
- **.framework/functions/_shared/principal.ts:68** | `select schedules` | Unknown table schedules
  `adminDb .from('schedules') .select(` *, machine:machine_principal_id (*) `) .eq('id', scheduleId) .single() if (scheduleError || !schedule) { throw new Error('Invalid or inactive s`
- **.framework/functions/_shared/principal.ts:69** | `rpc triggers` | RPC validate_schedule_creator — verify account filtering
  `adminDb.rpc('validate_schedule_creator', { p_schedule_id: scheduleId }) if (validationError || !validation.is_valid) { throw new Error(validation.error_message || 'Schedule validat`
- **.framework/functions/_shared/resolve-ids.ts:35** | `select ai_agents` | Unknown table ai_agents
  `adminDb .from('ai_agents') .select('id') .eq('name', name) .eq('is_active', true) .single() if (error || !data) throw new Error(`AI agent not found: ${name}`) return data.id } expo`
- **.framework/functions/_shared/trigger-engine.ts:19** | `select triggers` | runtime table triggers by id (trigger.id) — id came from a prior scoped query but not re-verified with account filter
  `adminDb .from('triggers') .select('*') .eq('event_type', eventType) .eq('is_active', true) .order('created_at') if (error) { console.error(`[${ctx.requestId}] Trigger query error:``
- **.framework/functions/_shared/trigger-engine.ts:30** | `rpc null` | Could not determine table
  `adminDb.rpc('increment_trigger_count', { p_trigger_id: trigger.id }) }) .eq('id', trigger.id) await emitAudit(ctx, 'trigger.fired', { type: 'trigger', id: trigger.id, account_id: c`
- **.framework/functions/admin-data.ts:25** | `select null` | Could not determine table
  `db.from(entity).select('*') const targetSlugs: string[] = [] if (type_slug) targetSlugs.push(type_slug) if (type_slugs) { const raw = Array.isArray(type_slugs) ? type_slugs : (type`
- **.framework/functions/admin-data.ts:173** | `select types` | Global table types read by user-supplied id
  `adminDb.from('types').select('id, slug').in('id', Array.from(typeIds)) const slugById = new Map((typeRows || []).map((t: any) => [t.id, t.slug] as [string, string])) record.type_sl`
- **.framework/functions/admin-funnel.ts:4** | `select item_type_registry` | Unknown table item_type_registry
  `adminDb .from('item_type_registry') .select('id') .eq('slug', 'funnel_signal') .single() const { data: sessionType } = await adminDb .from('item_type_registry') .select('id') .eq('`
- **.framework/functions/admin-funnel.ts:5** | `select item_type_registry` | Unknown table item_type_registry
  `adminDb .from('item_type_registry') .select('id') .eq('slug', 'anonymous_session') .single() const { data: instanceType } = await adminDb .from('item_type_registry') .select('id') `
- **.framework/functions/admin-funnel.ts:5** | `select item_type_registry` | Unknown table item_type_registry
  `adminDb .from('item_type_registry') .select('id') .eq('slug', 'spine_instance') .single() if (!signalType || !sessionType || !instanceType) { throw new Error('Required types not fo`
- **.framework/functions/admin-funnel.ts:7** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('data->>stage, account_id') .eq('type_id', signalType.id) .gte('created_at', new Date(Date.now() - 30 * 24 * 60 * 60 * 1000).toISOString()) const sta`
- **.framework/functions/admin-funnel.ts:12** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('*', { count: 'exact', head: true }) .eq('type_id', sessionType.id) .is('data->lifecycle->>stitched_to_account_id', null) .gte('created_at', new Date`
- **.framework/functions/admin-funnel.ts:15** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('account_id') .eq('type_id', signalType.id) .gte('created_at', new Date(Date.now() - 30 * 24 * 60 * 60 * 1000).toISOString()) .not('account_id', 'is'`
- **.framework/functions/admin-install-funnel.ts:5** | `select item_type_registry` | Unknown table item_type_registry
  `adminDb .from('item_type_registry') .select('id') .eq('slug', 'funnel_signal') .single() if (!signalType) { throw new Error('funnel_signal type not found') } const { count: totalDo`
- **.framework/functions/admin-install-funnel.ts:6** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('*', { count: 'exact', head: true }) .eq('type_id', signalType.id) .eq('data->>source', 'inst') .eq('data->>action_type', 'download') const { data: i`
- **.framework/functions/admin-install-funnel.ts:7** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('data->>serial') .eq('type_id', signalType.id) .eq('data->>source', 'inst') .not('data->>serial', 'is', null) const uniqueInstallers = new Set(instal`
- **.framework/functions/admin-install-funnel.ts:50** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('*', { count: 'exact', head: true }) .eq('type_id', signalType.id) .eq('data->>source', 'inst') .eq('data->>action_type', 'download') .gte('created_a`
- **.framework/functions/admin-install-funnel.ts:60** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('*', { count: 'exact', head: true }) .eq('type_id', signalType.id) .eq('data->>source', 'inst') .eq('data->>action_type', 'install') .gte('created_at`
- **.framework/functions/admin-install-funnel.ts:88** | `select item_type_registry` | Unknown table item_type_registry
  `adminDb .from('item_type_registry') .select('id') .eq('slug', 'funnel_signal') .single() if (!signalType) { throw new Error('funnel_signal type not found') } const { data: instance`
- **.framework/functions/admin-signals.ts:6** | `select item_type_registry` | Unknown table item_type_registry
  `adminDb .from('item_type_registry') .select('id') .eq('slug', 'funnel_signal') .single() if (!signalType) { throw new Error('funnel_signal type not found') } const { count: totalSi`
- **.framework/functions/admin-signals.ts:6** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('*', { count: 'exact', head: true }) .eq('type_id', signalType.id) const { count: signalsToday } = await adminDb .from('items') .select('*', { count:`
- **.framework/functions/admin-signals.ts:29** | `select item_type_registry` | Unknown table item_type_registry
  `adminDb .from('item_type_registry') .select('id') .eq('slug', 'funnel_signal') .single() if (!signalType) { throw new Error('funnel_signal type not found') } let query = adminDb .f`
- **.framework/functions/ai-agents.ts:10** | `select ai_agents` | Unknown table ai_agents
  `db .from('ai_agents') .select('*') .order('name') if (agent_type) { query = query.eq('agent_type', agent_type) } if (is_active !== undefined) { query = query.eq('is_active', is_act`
- **.framework/functions/ai-agents.ts:18** | `select ai_agents` | Unknown table ai_agents
  `db .from('ai_agents') .select('*') .eq('id', id) .single() if (err) throw err return await sanitizeRecordData(ctx, data, 'ai_agent') }) export const create = createHandler(async (c`
- **.framework/functions/apps.ts:48** | `select apps` | Global table apps read by user-supplied id
  `db .from('apps') .select('*') .eq('is_active', true) if (id) { query = query.eq('id', id) } else { query = query.eq('slug', slug) } const { data, error: err } = await query.single(`
- **.framework/functions/cil-agent-ingest.ts:95** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb.from('items').select('id, title, data') .filter('data->>kb_type', 'eq', 'cil_file') .filter('data->>project_id', 'eq', req.project_id) .eq('is_active', true) const result =`
- **.framework/functions/cil-agent-ingest.ts:131** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb.from('items').select('id, data') .filter('data->>kb_type', 'eq', 'cil_chunk') .filter('data->>file_id', 'eq', fileId) .eq('is_active', true) const existingByChunkId = new M`
- **.framework/functions/cil-agent-ingest.ts:197** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb.from('items').select('id, title, data') .filter('data->>kb_type', 'eq', 'cil_file') .filter('data->>project_id', 'eq', req.project_id) .eq('is_active', true) if (req.file_i`
- **.framework/functions/cil-agent-ingest.ts:243** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb.from('items').select('id, data') .filter('data->>kb_type', 'eq', 'cil_chunk') .filter('data->>file_id', 'eq', fileId) for (const c of chunks || []) { const cd = c.data || {`
- **.framework/functions/cil-agent.ts:131** | `rpc items` | RPC match_embeddings — verify account filtering
  `adminDb.rpc('match_embeddings', { query_embedding: `[${vec.join(',')}]`, match_count: 8, filter_vector_type: 'semantic', similarity_threshold: 0.2, filter_item_types: ['cil_chunk']`
- **.framework/functions/cil-agent.ts:134** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('id, data') .in('id', chunkIds) if (projectId) { chunkQuery = chunkQuery.filter('data->>project_id', 'eq', projectId) } const { data: chunks } = awai`
- **.framework/functions/cil-callmap.ts:99** | `select links` | runtime table links filtered by non-account field with no account_id scope
  `adminDb .from('links') .select('id') .eq('source_id', sourceItem.id) .eq('target_id', targetItem.id) .eq('link_type_id', linkTypeId) .maybeSingle() if (existing) return false const`
- **.framework/functions/cil-callmap.ts:107** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('id') .filter('data->>project_id', 'eq', projectId) .filter('data->>kb_type', 'eq', 'cil_file') .eq('is_active', true), adminDb .from('items') .selec`
- **.framework/functions/cil-callmap.ts:109** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('id') .filter('data->>project_id', 'eq', projectId) .filter('data->>kb_type', 'eq', 'cil_chunk') .eq('is_active', true), ]) const ids = [ ...(fileIte`
- **.framework/functions/cil-callmap.ts:124** | `delete links` | runtime table links filtered by non-account field with no account_id scope
  `adminDb .from('links') .delete() .eq('link_type_id', ltId) .in('source_id', ids.slice(i, i + UUID_IN_LIMIT)) .select('id') deleted += (deletedRows || []).length } } return deleted `
- **.framework/functions/cil-callmap.ts:211** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items').select('id, title, data') .filter('data->>project_id', 'eq', projectId) .filter('data->>kb_type', 'eq', 'cil_file') .eq('is_active', true) const testFiles = `
- **.framework/functions/cil-callmap.ts:251** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('id, title, data') .in('id', matchedIds.slice(i, i + UUID_IN_LIMIT)) for (const c of data || []) { const name = c.data?.chunk_name if (name) fullChun`
- **.framework/functions/cil-callmap.ts:298** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('id') .filter('data->>project_id', 'eq', projectId) .filter('data->>kb_type', 'eq', 'cil_file') const { data: chunkItems } = await adminDb .from('ite`
- **.framework/functions/cil-callmap.ts:299** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('id') .filter('data->>project_id', 'eq', projectId) .filter('data->>kb_type', 'eq', 'cil_chunk') const fileIds = (fileItems || []).map((f: any) => f.`
- **.framework/functions/cil-callmap.ts:306** | `select links` | runtime table links filtered by non-account field with no account_id scope
  `adminDb.from('links').select('id', { count: 'exact' }) .eq('link_type_id', typeId).in('source_id', ids.slice(i, i + UUID_IN_LIMIT)) total += count || 0 } return total } const impor`
- **.framework/functions/cil-callmap.ts:327** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items').select('id') .filter('data->>project_id', 'eq', projectId) .filter('data->>kb_type', 'in', '(cil_chunk,cil_file)') const ids = (chunkItems || []).map((c: any`
- **.framework/functions/cil-callmap.ts:343** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('id, data') .filter('data->>project_id', 'eq', projectId) .filter('data->>kb_type', 'eq', 'cil_file') .eq('is_active', true) let resetCount = 0 for (`
- **.framework/functions/cil-callmap.ts:372** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items').select('id, title, data') .filter('data->>project_id', 'eq', projectId) .filter('data->>kb_type', 'eq', 'cil_file').eq('is_active', true) const { data: allCh`
- **.framework/functions/cil-callmap.ts:405** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('id, data->>chunk_name, data->>kb_type') .filter('data->>project_id', 'eq', projectId) .filter('data->>kb_type', 'eq', 'cil_chunk') .eq('is_active', `
- **.framework/functions/cil-callmap.ts:478** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb.from('items').select('id, title, data') .filter('data->>project_id', 'eq', projectId) .filter('data->>kb_type', 'eq', 'cil_file').eq('is_active', true) .order('id') if (fil`
- **.framework/functions/cil-callmap.ts:489** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb.from('items').select('id, data->>chunk_name, data->>kb_type') .filter('data->>project_id', 'eq', projectId) .filter('data->>kb_type', 'eq', 'cil_chunk') .eq('is_active', tr`
- **.framework/functions/cil-callmap.ts:525** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb.from('items').select('id, title, data') .filter('data->>project_id', 'eq', projectId) .filter('data->>kb_type', 'eq', 'cil_chunk') .eq('is_active', true) .in('data->>file_p`
- **.framework/functions/cil-config.ts:107** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb.from('items').select('id, data') .filter('data->>project_id', 'eq', projectId) .filter('data->>kb_type', 'eq', 'cil_config').eq('is_active', true) const existingBySlug = ne`
- **.framework/functions/cil-config.ts:181** | `select links` | runtime table links filtered by non-account field with no account_id scope
  `adminDb.from('links').select('source_id, target_id') .in('source_id', configIds.slice(i, i + SUPABASE_IN_LIMIT)) .eq('link_type_id', configuresTypeId) for (const l of existingLinks`
- **.framework/functions/cil-context.ts:4** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb.from('items').select('id, title, data') .filter('data->>kb_type', 'eq', 'cil_chunk') .filter('data->>chunk_name', 'eq', name) .eq('is_active', true) if (projectId) q = q.fi`
- **.framework/functions/cil-doc.ts:12** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('id, title, data') .filter('data->>kb_type', 'eq', 'cil_chunk') .filter('data->>project_id', 'eq', projectId) .eq('is_active', true) .order('id') .ra`
- **.framework/functions/cil-doc.ts:37** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('id, data') .filter('data->>kb_type', 'eq', 'cil_file') .filter('data->>project_id', 'eq', projectId) .eq('is_active', true) const selectedFileIds = `
- **.framework/functions/cil-embeddings.ts:29** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('*', { count: 'exact', head: true }) .filter('data->>kb_type', 'eq', 'cil_chunk') .filter('data->>project_id', 'eq', projectId) .eq('is_active', true`
- **.framework/functions/cil-embeddings.ts:35** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('id, data->>file_path') .filter('data->>kb_type', 'eq', 'cil_chunk') .filter('data->>project_id', 'eq', projectId) .eq('is_active', true) .in('data->`
- **.framework/functions/cil-embeddings.ts:55** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('id, title, data') .in('id', pageIds) if (error) throw new Error(`Failed to load source chunks: ${error.message}`) const chunkMap = new Map((chunks |`
- **.framework/functions/cil-embeddings.ts:112** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('id, data') .filter('data->>kb_type', 'eq', 'cil_file') .filter('data->>project_id', 'eq', projectId) .eq('is_active', true) const selectedFileIds = `
- **.framework/functions/cil-embeddings.ts:124** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('id, title, data') .filter('data->>kb_type', 'eq', 'cil_chunk') .filter('data->>project_id', 'eq', projectId) .eq('is_active', true) return (allChunk`
- **.framework/functions/cil-embeddings.ts:184** | `select embeddings` | runtime table embeddings filtered by non-account field with no account_id scope
  `adminDb .from('embeddings') .select('id, content_hash, metadata') .eq('document_id', chunkId) const existingMap = new Map<string, any>() for (const row of existing || []) { existin`
- **.framework/functions/cil-embeddings.ts:186** | `delete embeddings` | runtime table embeddings filtered by non-account field with no account_id scope
  `adminDb.from('embeddings').delete().eq('document_id', chunkId) existingMap.clear() } const toEmbed = vectors.filter(v => { const hash = contentHash(v.text) const row = existingMap.`
- **.framework/functions/cil-embeddings.ts:215** | `rpc items` | RPC ? — verify account filtering
  `adminDb.rpc('match_embeddings', rpcParams) if (error) throw new Error(`match_embeddings RPC error: ${error.message}`) const chunkIds = [...new Set((matches || []).map((m: any) => m`
- **.framework/functions/cil-embeddings.ts:218** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('id, title, data') .in('id', chunkIds) const chunkMap = new Map((chunks || []).map((c: any) => [c.id, c])) return (matches || []) .filter((m: any) =>`
- **.framework/functions/cil-embeddings.ts:249** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('id, data') .filter('data->>kb_type', 'eq', 'cil_chunk') .filter('data->>project_id', 'eq', projectId) .filter('data->>review_status', 'eq', 'approve`
- **.framework/functions/cil-embeddings.ts:270** | `select embeddings` | runtime table embeddings filtered by non-account field with no account_id scope
  `adminDb .from('embeddings') .select('document_id') .in('document_id', chunkIds.slice(i, i + SUPABASE_IN_LIMIT)) for (const row of emb || []) existingDocIds.add(row.document_id) } c`
- **.framework/functions/cil-embeddings.ts:335** | `select embeddings` | runtime table embeddings filtered by non-account field with no account_id scope
  `adminDb .from('embeddings') .select('id, document_id, content_hash, metadata') .in('document_id', pageChunkIds.slice(i, i + SUPABASE_IN_LIMIT)) existingRows.push(...(data || [])) }`
- **.framework/functions/cil-embeddings.ts:393** | `delete embeddings` | runtime table embeddings filtered by non-account field with no account_id scope
  `adminDb.from('embeddings').delete().in('document_id', pageChunkIds.slice(i, i + SUPABASE_IN_LIMIT)) } for (const item of toEmbed) { item.existingRowId = undefined } } const OPENAI_`
- **.framework/functions/cil-embeddings.ts:448** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('id', { count: 'exact' }) .filter('data->>kb_type', 'eq', 'cil_chunk') .filter('data->>project_id', 'eq', projectId) .eq('is_active', true) const { d`
- **.framework/functions/cil-embeddings.ts:454** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('id') .filter('data->>kb_type', 'eq', 'cil_chunk') .filter('data->>project_id', 'eq', projectId) .eq('is_active', true) const chunkIds = (chunkItems `
- **.framework/functions/cil-embeddings.ts:465** | `select embeddings` | runtime table embeddings filtered by non-account field with no account_id scope
  `adminDb .from('embeddings') .select('document_id') .in('document_id', chunkIds) .is('revoked_at', null) embeddedCount = new Set((embeddedDocs || []).map((e: any) => e.document_id))`
- **.framework/functions/cil-graph.ts:9** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('id, title, data') .eq('title', chunkId) .eq('is_active', true) .filter('data->>kb_type', 'eq', 'cil_chunk') .maybeSingle() if (byTitle) return byTit`
- **.framework/functions/cil-graph.ts:10** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('id, title, data') .filter('data->>chunk_name', 'eq', chunkId) .eq('is_active', true) .filter('data->>kb_type', 'eq', 'cil_chunk') .maybeSingle() ret`
- **.framework/functions/cil-graph.ts:18** | `select links` | runtime table links filtered by non-account field with no account_id scope
  `adminDb.from('links').select('target_id').eq('source_id', chunkId).eq('link_type_id', linkTypeId) : adminDb.from('links').select('source_id').eq('target_id', chunkId).eq('link_type`
- **.framework/functions/cil-graph.ts:20** | `select links` | runtime table links filtered by non-account field with no account_id scope
  `adminDb.from('links').select('source_id').eq('target_id', chunkId).eq('link_type_id', linkTypeId) const { data: links } = await query if (!links || links.length === 0) return [] co`
- **.framework/functions/cil-graph.ts:31** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('id, data') .in('id', ids) return (chunks || []).map((c: any) => ({ chunk_id: c.id, chunk_name: c.data?.chunk_name || c.data?.title || 'Unknown', fil`
- **.framework/functions/cil-graph.ts:101** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('id, title, data') .filter('data->>kb_type', 'eq', 'cil_chunk') .filter('data->>file_id', 'eq', fileId) .eq('is_active', true) let imports: any[] = [`
- **.framework/functions/cil-graph.ts:132** | `rpc items` | RPC match_embeddings — verify account filtering
  `adminDb.rpc('match_embeddings', { query_embedding: vectorLiteral, match_count: limit, filter_vector_type: 'semantic', similarity_threshold: 0.2, filter_item_types: ['cil_chunk'], }`
- **.framework/functions/cil-graph.ts:141** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('id, title, data') .in('id', matchIds) .eq('is_active', true) if (projectId) { chunkQuery = chunkQuery.filter('data->>project_id', 'eq', projectId) }`
- **.framework/functions/cil-graph.ts:189** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb.from('items').select('id, title, data') .filter('data->>kb_type', 'eq', 'cil_chunk') .filter('data->>file_id', 'eq', fileId) .eq('is_active', true) const sorted = (chunks |`
- **.framework/functions/cil-graph.ts:225** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb.from('items').select('id, title, data') .filter('data->>kb_type', 'eq', 'cil_file') .filter('data->>project_id', 'eq', projectId) .eq('is_active', true), adminDb.from('item`
- **.framework/functions/cil-graph.ts:235** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb.from('items').select('id, title, data') .filter('data->>kb_type', 'eq', 'cil_chunk') .filter('data->>project_id', 'eq', projectId) .eq('is_active', true) .limit(500), ]) le`
- **.framework/functions/cil-graph.ts:248** | `select links` | runtime table links filtered by non-account field with no account_id scope
  `adminDb .from('links') .select('source_id, target_id, metadata') .eq('link_type_id', importLinkTypeId) .in('source_id', fileIds) importEdges = edges || [] } } catch { } let callEdg`
- **.framework/functions/cil-graph.ts:259** | `select links` | runtime table links filtered by non-account field with no account_id scope
  `adminDb .from('links') .select('source_id, target_id, metadata') .eq('link_type_id', callLinkTypeId) .in('source_id', chunkIds) callEdges = edges || [] } } catch { } return { proje`
- **.framework/functions/cil-ingest.ts:156** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('id, title, data') .filter('data->>project_id', 'eq', projectId) .filter('data->>kb_type', 'eq', 'cil_file') .eq('is_active', true) const existingByP`
- **.framework/functions/cil-ingest.ts:205** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('data->file_id, data->chunk_name') .filter('data->>project_id', 'eq', projectId) .filter('data->>kb_type', 'eq', 'cil_chunk') .eq('is_active', true) `
- **.framework/functions/cil-ingest.ts:379** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items').select('id', { count: 'exact' }) .filter('data->>project_id', 'eq', req.project_id) .filter('data->>kb_type', 'eq', 'cil_file').eq('is_active', true) const {`
- **.framework/functions/cil-pipeline.ts:161** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb.from('items').select('data') .filter('data->>kb_type', 'eq', 'cil_chunk') .filter('data->>project_id', 'eq', project_id) .eq('is_active', true) .in('data->>file_path' as an`
- **.framework/functions/cil-project.ts:9** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb.from('items').select('id, data', { count: 'exact' }) .filter('data->>kb_type', 'eq', 'cil_file') .filter('data->>project_id', 'eq', projectId) .eq('is_active', true), admin`
- **.framework/functions/cil-project.ts:10** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb.from('items').select('id, data', { count: 'exact' }) .filter('data->>kb_type', 'eq', 'cil_chunk') .filter('data->>project_id', 'eq', projectId) .eq('is_active', true), admi`
- **.framework/functions/cil-project.ts:10** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb.from('items').select('id, data', { count: 'exact' }) .filter('data->>kb_type', 'eq', 'cil_chunk_proposal') .filter('data->>project_id', 'eq', projectId) .eq('is_active', tr`
- **.framework/functions/cil-project.ts:37** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('id, title, data, created_at') .eq('type_id', proposalTypeId) .eq('is_active', true) .filter('data->>project_id', 'eq', id) .filter('data->>review_st`
- **.framework/functions/cil-project.ts:74** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('id') .filter('data->>project_id', 'eq', id) .filter('data->>kb_type', 'eq', 'cil_file') const fileIds = (fileItems || []).map((f: any) => f.id) cons`
- **.framework/functions/cil-project.ts:75** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('id') .filter('data->>project_id', 'eq', id) .filter('data->>kb_type', 'eq', 'cil_chunk') const chunkIds = (chunkItems || []).map((c: any) => c.id) i`
- **.framework/functions/cil-project.ts:79** | `select links` | runtime table links filtered by non-account field with no account_id scope
  `adminDb.from('links').select('id').in('source_id', batch), adminDb.from('links').select('id').in('target_id', batch), ]) for (const l of sourceLinks || []) linkIdsToDelete.push(l.i`
- **.framework/functions/cil-project.ts:80** | `select links` | runtime table links filtered by non-account field with no account_id scope
  `adminDb.from('links').select('id').in('target_id', batch), ]) for (const l of sourceLinks || []) linkIdsToDelete.push(l.id) for (const l of targetLinks || []) linkIdsToDelete.push(`
- **.framework/functions/cil-project.ts:109** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb.from('items') .select('*', { count: 'exact', head: true }) .filter('data->>kb_type', 'eq', 'cil_chunk') .filter('data->>project_id', 'eq', id) .eq('is_active', true) return`
- **.framework/functions/cil-validate.ts:73** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('id, data') .filter('data->>file_id', 'eq', fileId) .filter('data->>kb_type', 'eq', 'cil_chunk') .eq('is_active', true) if (!chunks?.length) { return`
- **.framework/functions/embeddings.ts:128** | `select embeddings` | runtime table embeddings filtered by non-account field with no account_id scope
  `adminDb .from('embeddings') .select('id, content_hash, chunk_index, metadata') .eq('document_id', item_id) const existingMap = new Map<string, any>() for (const row of existing || `
- **.framework/functions/embeddings.ts:132** | `delete embeddings` | runtime table embeddings filtered by non-account field with no account_id scope
  `adminDb.from('embeddings').delete().eq('document_id', item_id) existingMap.clear() } const created: string[] = [] const skipped: string[] = [] const errors: string[] = [] const syn`
- **.framework/functions/embeddings.ts:478** | `update embeddings` | runtime table embeddings filtered by non-account field with no account_id scope
  `adminDb .from('embeddings') .update({ revoked_at: new Date().toISOString() }) .eq('document_id', document_id) .is('revoked_at', null) .select('id') if (error) throw error await emi`
- **.framework/functions/eval-harness.ts:58** | `rpc null` | Could not determine table
  `adminDb.rpc('match_embeddings', { query_embedding: `[${queryEmbedding.join(',')}]`, match_count: match_count * 2, filter_account_ids: accountIds, filter_vector_type: 'semantic', si`
- **.framework/functions/eval-harness.ts:123** | `select items` | runtime table items filtered by non-account field with no account_id scope
  `adminDb .from('items') .select('data') .eq('status', 'active') .eq('type_id', typeRow?.id || '00000000-0000-0000-0000-000000000000') .limit(1000) const countByType: Record<string, `
- **.framework/functions/integration-outbound.ts:11** | `select integrations` | Unknown table integrations
  `adminDb .from('integrations') .select('*') .eq('slug', integration_slug) .eq('account_id', ctx.accountId) .eq('is_active', true) .maybeSingle() if (tenant) integration = tenant } i`
- **.framework/functions/integration-outbound.ts:14** | `select integrations` | Unknown table integrations
  `adminDb .from('integrations') .select('*') .eq('slug', integration_slug) .is('account_id', null) .eq('is_active', true) .maybeSingle() if (system) integration = system } if (!integ`
- **.framework/functions/integration-routes.ts:15** | `select integrations` | Unknown table integrations
  `adminDb .from('integrations') .select('*') .eq('slug', slug) .eq('account_id', apiKey.account_id) .eq('is_active', true) .single() if (integrationError || !integration) { const e: `
- **.framework/functions/invites.ts:44** | `update people` | runtime table people by id (person.id) — id came from a prior scoped query but not re-verified with account filter
  `adminDb .from('people') .update({ data: { ...meta, invite_attempts: attempts, invite_blocked_at: blocked ? new Date().toISOString() : null, }, updated_at: new Date().toISOString(),`
- **.framework/functions/logs.ts:19** | `select logs` | Unknown table logs
  `db .from('logs') .select('id, span_name, metadata, created_at', { count: 'exact' }) .eq('span_name', 'threshold.breached') .order('created_at', { ascending: false }) if (!isSystemA`
- **.framework/functions/logs.ts:31** | `select logs` | Unknown table logs
  `db .from('logs') .select('*', { count: 'exact' }) .order('created_at', { ascending: false }) if (!isSystemAdmin(ctx.principal) && ctx.accountId) { query = query.eq('account_id', ct`
- **.framework/functions/observability.ts:15** | `select logs` | Unknown table logs
  `db .from('logs') .select('created_at') .gte('created_at', from) .lte('created_at', to) if (!isSystemAdmin(ctx.principal) && ctx.accountId) { query = query.eq('account_id', ctx.acco`
- **.framework/functions/observability.ts:28** | `select logs` | Unknown table logs
  `db .from('logs') .select('outcome, level') .gte('created_at', from) .lte('created_at', to) if (!isSystemAdmin(ctx.principal) && ctx.accountId) { query = query.eq('account_id', ctx.`
- **.framework/functions/observability.ts:37** | `select logs` | Unknown table logs
  `db .from('logs') .select('duration_ms') .not('duration_ms', 'is', null) .gte('created_at', from) .lte('created_at', to) if (source) query = query.eq('span_name', source) if (!isSys`
- **.framework/functions/observability.ts:94** | `select logs` | Unknown table logs
  `db .from('logs') .select('created_by') .gte('created_at', from) .lte('created_at', to) if (!isSystemAdmin(ctx.principal) && ctx.accountId) { query = query.eq('account_id', ctx.acco`
- **.framework/functions/pipeline-executions.ts:76** | `select pipeline_executions` | runtime table pipeline_executions filtered by non-account field with no account_id scope
  `db .from('pipeline_executions') .select('*') .eq('status', 'running') .order('started_at', { ascending: false }) if (pipeline_id) query = query.eq('pipeline_id', pipeline_id) const`
- **.framework/functions/pipeline-executions.ts:93** | `select pipeline_executions` | runtime table pipeline_executions filtered by non-account field with no account_id scope
  `db .from('pipeline_executions') .select('id, status') if (pipeline_id) query = query.eq('pipeline_id', pipeline_id) if (date_from) query = query.gte('created_at', date_from) if (da`
- **.framework/functions/roles.ts:55** | `select roles` | Global table roles read by user-supplied id
  `adminDb .from('roles') .select('id') .eq('slug', slug) if (app_id) { query = query.eq('app_id', app_id) } else { query = query.is('app_id', null) } const { data: existing } = await`
- **.framework/functions/system-cron.ts:20** | `rpc actions` | RPC get_due_schedules — verify account filtering
  `adminDb.rpc('get_due_schedules', { p_now: new Date().toISOString() }) if (schedulesError) { throw new Error(`Failed to fetch due schedules: ${schedulesError.message}`) } if (!dueSc`
- **.framework/functions/system-cron.ts:25** | `rpc actions` | RPC validate_schedule_creator — verify account filtering
  `adminDb.rpc('validate_schedule_creator', { p_schedule_id: schedule.schedule_id }) if (validationError || !validation?.is_valid) { results.push({ scheduleId: schedule.schedule_id, a`
- **.framework/functions/system-cron.ts:33** | `select actions` | Unknown table actions
  `adminDb .from('actions') .select('*') .eq('id', schedule.action_id) .single() if (actionError || !action) { throw new Error(`Action not found: ${schedule.action_id}`) } const { dat`
- **.framework/functions/system-cron.ts:107** | `rpc schedule_executions` | RPC update_schedule_after_run — verify account filtering
  `adminDb.rpc('update_schedule_after_run', { p_schedule_id: schedule.schedule_id, p_success: true, p_error_message: null }) await emitAudit(executionCtx, 'schedule.execute', { type: `
- **.framework/functions/system-cron.ts:138** | `rpc null` | Could not determine table
  `adminDb.rpc('update_schedule_after_run', { p_schedule_id: schedule.schedule_id, p_success: false, p_error_message: errorMessage }) results.push({ scheduleId: schedule.schedule_id, `
- **.framework/functions/system-cron.ts:151** | `rpc null` | Could not determine table
  `adminDb.rpc('get_due_timers', { p_now: new Date().toISOString() }) if (!timersError && dueTimers && dueTimers.length > 0) { for (const timer of dueTimers) { const timerStartTime = `
- **.framework/functions/system-cron.ts:198** | `rpc null` | Could not determine table
  `adminDb.rpc('update_timer_after_run', { p_timer_id: timer.timer_id, p_success: result.status === 'completed', p_error_message: result.error || null }) results.push({ scheduleId: ti`
- **.framework/functions/system-cron.ts:218** | `rpc null` | Could not determine table
  `adminDb.rpc('update_timer_after_run', { p_timer_id: timer.timer_id, p_success: false, p_error_message: timerError.message }) results.push({ scheduleId: timer.timer_id, actionId: ti`
- **.framework/functions/system-cron.ts:360** | `select threshold_alerts` | Unknown table threshold_alerts
  `adminDb .from('threshold_alerts') .select('*') .eq('is_active', true) if (error) { console.error('Failed to fetch thresholds:', error) return results } if (!thresholds || threshold`
- **.framework/functions/system-cron.ts:365** | `rpc null` | Could not determine table
  `adminDb.rpc('get_error_rate', { p_window_minutes: window_minutes }) if (errorRateData && errorRateData.length > 0) { actualValue = errorRateData[0].error_rate || 0 breached = opera`
- **.framework/functions/system-cron.ts:375** | `rpc null` | Could not determine table
  `adminDb.rpc('get_latency_percentiles', { p_window_minutes: window_minutes }) if (latencyData && latencyData.length > 0) { actualValue = latencyData[0].p95 || 0 breached = operator `
- **.framework/functions/system-cron.ts:393** | `rpc null` | Could not determine table
  `adminDb.rpc('get_pipeline_stats', { p_window_minutes: window_minutes }) if (pipelineStats && pipelineStats.length > 0) { const totalSuccess = pipelineStats[0].total_success || 0 co`
- **.framework/functions/system-cron.ts:423** | `rpc null` | Could not determine table
  `adminDb.rpc('cleanup_old_logs', { p_retention_days: 90 }) if (error) { console.error('Log cleanup failed:', error) return 0 } const deletedCount = data?.[0]?.deleted_count || 0 if `
- **.framework/functions/system.ts:35** | `select accounts` | runtime table accounts filtered by non-account field with no account_id scope
  `adminDb .schema('public' as any) .from('schema_migrations' as any) .select('version') .order('version', { ascending: true }) appliedMigrations = (data || []).map((r: any) => r.vers`
- **.framework/functions/system.ts:58** | `select accounts` | runtime table accounts filtered by non-account field with no account_id scope
  `adminDb.from('accounts').select('id').limit(1) checks.database.connected = !error checks.database.latency_ms = Date.now() - dbStart } catch { checks.database.connected = false } co`
- **.framework/functions/system.ts:74** | `select test_runs` | runtime table test_runs filtered by non-account field with no account_id scope
  `adminDb .schema('public' as any) .from('schema_migrations' as any) .select('version') const applied = (data || []).map((r: any) => r.version) checks.migrations.applied = applied.le`
- **.framework/functions/tests.ts:9** | `select test_results` | runtime table test_results filtered by non-account field with no account_id scope
  `adminDb .from('test_results') .select('*') .eq('run_id', runId) .order('status', { ascending: true }) .order('file', { ascending: true }) .order('name', { ascending: true }) if (re`
- **.framework/functions/tests.ts:13** | `select test_runs` | runtime table test_runs filtered by non-account field with no account_id scope
  `adminDb .from('test_runs') .select('suite, status, started_at, passed, failed, total, duration_ms') .gte('started_at', since) .order('started_at', { ascending: false }) .limit(200)`
- **.framework/functions/types.ts:31** | `select types` | Global table types read by user-supplied id
  `db .from('types') .select('*') .eq('id', id) .eq('is_active', true) .single() if (err) throw err return await sanitizeRecordData(ctx, data, 'type') }) export const getBySlug = crea`
- **.framework/functions/types.ts:85** | `select types` | Global table types read by user-supplied id
  `adminDb .from('types') .select('*') .eq('id', id) .eq('is_active', true) .single() if (!existing) { throw new Error('Type not found') } if (existing.ownership === 'system' && body.`
- **.framework/functions/types.ts:111** | `update types` | Global table types read by user-supplied id
  `adminDb .from('types') .update(updates) .eq('id', id) .select() .single() if (error) throw error await emitLog(ctx, 'type.updated', { type_id: data.id, type_slug: data.slug, type_k`
- **.framework/functions/types.ts:116** | `select types` | Global table types read by user-supplied id
  `adminDb .from('types') .select('*') .eq('id', id) .eq('is_active', true) .single() if (!existing) { throw new Error('Type not found') } if (existing.ownership === 'system') { throw`
- **.framework/functions/types.ts:119** | `update types` | Global table types read by user-supplied id
  `adminDb .from('types') .update({ is_active: false }) .eq('id', id) if (error) throw error await emitLog(ctx, 'type.deleted', { type_id: existing.id, type_slug: existing.slug, type_`

### Green (looks OK)
- **custom/apps/cortex/functions/custom_case_analysis.ts:6** | `select messages` | runtime table messages with account_id filter
- **custom/apps/cortex/functions/custom_case_analysis.ts:20** | `select items` | runtime table items with account_id filter
- **custom/apps/cortex/functions/custom_case_analysis.ts:38** | `select items` | runtime table items with account_id filter
- **custom/apps/cortex/functions/custom_case_analysis.ts:70** | `insert items` | Insert into items sets account_id
- **custom/apps/cortex/functions/custom_case_analysis.ts:91** | `upsert links` | runtime table links with account_id filter
- **custom/apps/cortex/functions/custom_case_analysis.ts:111** | `select items` | runtime table items with account_id filter
- **custom/apps/cortex/functions/custom_case_analysis.ts:122** | `select messages` | runtime table messages with account_id filter
- **custom/apps/cortex/functions/custom_case_analysis.ts:124** | `insert messages` | Insert into messages sets account_id
- **custom/apps/cortex/functions/custom_kb-embeddings.ts:10** | `select items` | runtime table items with account_id filter
- **custom/apps/cortex/functions/custom_kb-embeddings.ts:12** | `select items` | runtime table items with account_id filter
- **custom/apps/cortex/functions/custom_kb-embeddings.ts:36** | `rpc items` | RPC match_embeddings includes account param
- **custom/apps/cortex/functions/custom_kb-ingestion.ts:73** | `select items` | Uses ctx.db (RLS-scoped)
- **custom/apps/cortex/functions/custom_kb-ingestion.ts:115** | `insert embeddings` | Uses ctx.db (RLS-scoped)
- **custom/apps/cortex/functions/custom_support-solution.ts:22** | `select apps` | Global table apps by known slug/id
- **custom/apps/cortex/functions/custom_tag_management.ts:5** | `select types` | Global table types with account filter
- **custom/apps/cortex/functions/custom_tag_management.ts:7** | `select items` | runtime table items with account_id filter
- **custom/apps/cortex/functions/custom_tag_management.ts:14** | `insert items` | Insert into items sets account_id
- **custom/apps/cortex/functions/custom_tag_management.ts:33** | `update items` | runtime table items with account_id filter
- **custom/apps/cortex/functions/custom_tag_management.ts:53** | `select items` | runtime table items with account_id filter
- **custom/apps/cortex/functions/custom_tag_management.ts:79** | `select items` | runtime table items with account_id filter
- **custom/apps/cortex/functions/custom_tag_management.ts:81** | `select items` | runtime table items with account_id filter
- **custom/apps/cortex/functions/custom_tag_management.ts:83** | `update items` | runtime table items with account_id filter
- **custom/apps/cortex/functions/custom_tag_management.ts:88** | `update items` | runtime table items with account_id filter
- **custom/apps/portal/functions/custom_anonymous-sessions.ts:24** | `select items` | Uses ctx.db (RLS-scoped)
- **custom/apps/portal/functions/custom_anonymous-sessions.ts:42** | `select accounts` | Uses ctx.db (RLS-scoped)
- **custom/apps/portal/functions/custom_anonymous-sessions.ts:52** | `update items` | Uses ctx.db (RLS-scoped)
- **custom/apps/portal/functions/custom_anonymous-sessions.ts:71** | `select items` | Uses ctx.db (RLS-scoped)
- **custom/apps/portal/functions/custom_anonymous-sessions.ts:131** | `update accounts` | Uses ctx.db (RLS-scoped)
- **custom/apps/portal/functions/custom_anonymous-sessions.ts:144** | `update items` | Uses ctx.db (RLS-scoped)
- **custom/apps/portal/functions/custom_anonymous-sessions.ts:192** | `insert items` | Uses ctx.db (RLS-scoped)
- **custom/apps/portal/functions/custom_anonymous-sessions.ts:200** | `insert links` | Uses ctx.db (RLS-scoped)
- **custom/apps/portal/functions/custom_anonymous-sessions.ts:210** | `update accounts` | Uses ctx.db (RLS-scoped)
- **custom/apps/portal/functions/custom_anonymous-sessions.ts:222** | `select items` | Uses ctx.db (RLS-scoped)
- **custom/apps/portal/functions/custom_anonymous-sessions.ts:233** | `insert links` | Uses ctx.db (RLS-scoped)
- **custom/apps/portal/functions/custom_anonymous-sessions.ts:268** | `select items` | Uses ctx.db (RLS-scoped)
- **custom/apps/portal/functions/custom_anonymous-sessions.ts:284** | `select items` | Uses ctx.db (RLS-scoped)
- **custom/apps/portal/functions/custom_claim-instance.ts:68** | `select items` | runtime table items with account_id filter
- **custom/apps/portal/functions/custom_claim-instance.ts:94** | `upsert links` | runtime table links with account_id filter
- **custom/apps/portal/functions/custom_claim-instance.ts:110** | `select items` | runtime table items with account_id filter
- **custom/apps/portal/functions/custom_claim-instance.ts:123** | `select accounts` | runtime table accounts with account_id filter
- **custom/apps/portal/functions/custom_funnel-signal.ts:155** | `select items` | runtime table items with account_id filter
- **custom/apps/portal/functions/custom_funnel-signal.ts:166** | `select items` | runtime table items with account_id filter
- **custom/apps/portal/functions/custom_funnel-signal.ts:325** | `select accounts` | runtime table accounts with account_id filter
- **custom/apps/portal/functions/custom_funnel-signal.ts:480** | `insert links` | Insert into links sets account_id
- **custom/apps/portal/functions/custom_funnel-signal.ts:546** | `select accounts` | runtime table accounts with account_id filter
- **custom/apps/portal/functions/custom_funnel-signal.ts:558** | `insert links` | Insert into links sets account_id
- **custom/apps/portal/functions/custom_funnel-timers.ts:17** | `select accounts` | Uses ctx.db (RLS-scoped)
- **custom/apps/portal/functions/custom_funnel-timers.ts:46** | `select items` | Uses ctx.db (RLS-scoped)
- **custom/apps/portal/functions/custom_funnel-timers.ts:115** | `update accounts` | Uses ctx.db (RLS-scoped)
- **custom/apps/portal/functions/custom_funnel-timers.ts:152** | `select items` | Uses ctx.db (RLS-scoped)
- **custom/apps/portal/functions/custom_funnel-timers.ts:168** | `update items` | Uses ctx.db (RLS-scoped)
- **custom/apps/portal/functions/custom_funnel-timers.ts:202** | `select accounts` | Uses ctx.db (RLS-scoped)
- **custom/apps/portal/functions/custom_funnel-timers.ts:225** | `select items` | Uses ctx.db (RLS-scoped)
- **custom/apps/portal/functions/custom_funnel-timers.ts:240** | `select items` | Uses ctx.db (RLS-scoped)
- **custom/apps/portal/functions/custom_funnel-timers.ts:244** | `select items` | Uses ctx.db (RLS-scoped)
- **custom/apps/portal/functions/custom_funnel-timers.ts:268** | `update items` | Uses ctx.db (RLS-scoped)
- **custom/apps/portal/functions/custom_funnel-timers.ts:272** | `insert items` | Uses ctx.db (RLS-scoped)
- **custom/apps/portal/functions/custom_funnel-timers.ts:281** | `select accounts` | Uses ctx.db (RLS-scoped)
- **custom/apps/portal/functions/custom_funnel-timers.ts:297** | `select items` | Uses ctx.db (RLS-scoped)
- **custom/apps/portal/functions/custom_funnel-timers.ts:320** | `select items` | Uses ctx.db (RLS-scoped)
- **custom/apps/portal/functions/custom_funnel-timers.ts:352** | `update items` | Uses ctx.db (RLS-scoped)
- **custom/apps/portal/functions/custom_funnel-timers.ts:358** | `insert items` | Uses ctx.db (RLS-scoped)
- **custom/apps/portal/functions/custom_portal-community-escalation.ts:21** | `select items` | runtime table items with account_id filter
- **custom/apps/portal/functions/custom_portal-community-escalation.ts:73** | `update items` | runtime table items with account_id filter
- **custom/apps/portal/functions/custom_portal-community-escalation.ts:105** | `select pipelines` | runtime table pipelines with account_id filter
- **custom/apps/portal/functions/custom_portal-community-escalation.ts:115** | `insert pipeline_executions` | Insert into pipeline_executions sets account_id
- **custom/apps/portal/functions/custom_portal-community-escalation.ts:150** | `select items` | runtime table items with account_id filter
- **custom/apps/portal/functions/custom_portal-signals.ts:11** | `select types` | Global table types with account filter
- **custom/apps/portal/functions/custom_portal-signals.ts:16** | `insert items` | Insert into items sets account_id
- **custom/apps/portal/functions/custom_stitch-identity.ts:31** | `select items` | runtime table items with account_id filter
- **custom/apps/portal/functions/custom_stitch-identity.ts:106** | `insert links` | Insert into links sets account_id
- **custom/apps/portal/functions/custom_stitch-identity.ts:131** | `select accounts` | runtime table accounts with account_id filter
- **custom/apps/portal/functions/custom_support-triage.ts:4** | `select apps` | Global table apps by known slug/id
- **custom/apps/portal/functions/custom_support-triage.ts:61** | `select prompt_configs` | runtime table prompt_configs with account_id filter
- **custom/apps/portal/functions/custom_support-triage.ts:64** | `select items` | runtime table items with account_id filter
- **custom/apps/workbench/functions/custom_workbench-observability.ts:5** | `rpc null` | Uses ctx.db (RLS-scoped)
- **custom/apps/workbench/functions/custom_workbench-observability.ts:16** | `rpc null` | Uses ctx.db (RLS-scoped)
- **custom/apps/workbench/functions/custom_workbench-observability.ts:23** | `rpc null` | Uses ctx.db (RLS-scoped)
- **custom/apps/workbench/functions/custom_workbench-observability.ts:28** | `rpc null` | Uses ctx.db (RLS-scoped)
- **custom/apps/workbench/functions/custom_workbench-observability.ts:36** | `rpc null` | Uses ctx.db (RLS-scoped)
- **.framework/functions/_shared/agent-runner.ts:64** | `select items` | runtime table items with account_id filter
- **.framework/functions/_shared/agent-runner.ts:87** | `select embeddings` | runtime table embeddings with account_id filter
- **.framework/functions/_shared/agent-runner.ts:173** | `rpc embeddings` | RPC search_similar_embeddings includes account param
- **.framework/functions/_shared/agent-runner.ts:179** | `select embeddings` | runtime table embeddings with account_id filter
- **.framework/functions/_shared/agent-runner.ts:214** | `update watchers` | runtime table watchers with account_id filter
- **.framework/functions/_shared/agent-runner.ts:243** | `select threads` | runtime table threads with account_id filter
- **.framework/functions/_shared/agent-runner.ts:246** | `update threads` | runtime table threads with account_id filter
- **.framework/functions/_shared/agent-runner.ts:249** | `select threads` | runtime table threads with account_id filter
- **.framework/functions/_shared/agent-runner.ts:251** | `select items` | runtime table items with account_id filter
- **.framework/functions/_shared/agent-runner.ts:257** | `update items` | runtime table items with account_id filter
- **.framework/functions/_shared/agent-runner.ts:467** | `select items` | runtime table items with account_id filter
- **.framework/functions/_shared/agent-runner.ts:470** | `select items` | runtime table items with account_id filter
- **.framework/functions/_shared/agent-runner.ts:489** | `select link_types` | Global table link_types with account filter
- **.framework/functions/_shared/agent-runner.ts:504** | `select links` | runtime table links with account_id filter
- **.framework/functions/_shared/agent-runner.ts:509** | `select links` | runtime table links with account_id filter
- **.framework/functions/_shared/agent-runner.ts:518** | `select items` | runtime table items with account_id filter
- **.framework/functions/_shared/agent-runner.ts:522** | `select items` | runtime table items with account_id filter
- **.framework/functions/_shared/agent-runner.ts:525** | `select items` | runtime table items with account_id filter
- **.framework/functions/_shared/agent-runner.ts:542** | `select items` | runtime table items with account_id filter
- **.framework/functions/_shared/agent-runner.ts:548** | `select items` | runtime table items with account_id filter
- **.framework/functions/_shared/agent-runner.ts:560** | `select observability` | runtime table observability with account_id filter
- **.framework/functions/_shared/kb.ts:111** | `select types` | Global table types with account filter
- **.framework/functions/_shared/kb.ts:191** | `select types` | Global table types by known slug/id
- **.framework/functions/_shared/pipeline-runner.ts:19** | `select pipelines` | runtime table pipelines with account_id filter
- **.framework/functions/_shared/pipeline-runner.ts:22** | `insert pipeline_executions` | Insert into pipeline_executions sets account_id
- **.framework/functions/_shared/pipeline-runner.ts:46** | `update pipeline_executions` | runtime table pipeline_executions with account_id filter
- **.framework/functions/_shared/pipeline-runner.ts:61** | `update pipeline_executions` | runtime table pipeline_executions with account_id filter
- **.framework/functions/_shared/pipeline-runner.ts:106** | `insert watchers` | Insert into watchers sets account_id
- **.framework/functions/_shared/pipeline-runner.ts:123** | `select embeddings` | runtime table embeddings with account_id filter
- **.framework/functions/_shared/principal.ts:42** | `select api_keys` | runtime table api_keys with account_id filter
- **.framework/functions/_shared/principal.ts:49** | `select api_key_usage_logs` | runtime table api_key_usage_logs with account_id filter
- **.framework/functions/_shared/principal.ts:56** | `insert api_key_usage_logs` | Insert into api_key_usage_logs sets account_id
- **.framework/functions/_shared/principal.ts:87** | `select triggers` | runtime table triggers with account_id filter
- **.framework/functions/_shared/principal.ts:103** | `select api_keys` | runtime table api_keys with account_id filter
- **.framework/functions/_shared/resolve-ids.ts:12** | `select types` | Global table types by known slug/id
- **.framework/functions/_shared/resolve-ids.ts:19** | `select types` | Global table types by known slug/id
- **.framework/functions/_shared/resolve-ids.ts:28** | `select link_types` | Global table link_types by known slug/id
- **.framework/functions/_shared/retry-deliveries.ts:6** | `select webhook_deliveries` | runtime table webhook_deliveries with account_id filter
- **.framework/functions/_shared/trigger-engine.ts:29** | `update triggers` | runtime table triggers with account_id filter
- **.framework/functions/_shared/webhook-registration.ts:8** | `upsert webhook_handlers` | runtime table webhook_handlers with account_id filter
- **.framework/functions/_shared/webhook-registration.ts:18** | `update webhook_handlers` | runtime table webhook_handlers with account_id filter
- **.framework/functions/_shared/webhook-registry.ts:9** | `select webhook_handlers` | runtime table webhook_handlers with account_id filter
- **.framework/functions/_shared/webhook-registry.ts:15** | `select webhook_handlers` | runtime table webhook_handlers with account_id filter
- **.framework/functions/account-nodes.ts:5** | `select accounts` | Uses ctx.db (RLS-scoped)
- **.framework/functions/account-nodes.ts:5** | `rpc accounts` | Uses ctx.db (RLS-scoped)
- **.framework/functions/account-nodes.ts:7** | `select accounts` | Uses ctx.db (RLS-scoped)
- **.framework/functions/account-nodes.ts:11** | `rpc null` | Uses ctx.db (RLS-scoped)
- **.framework/functions/admin-data.ts:55** | `select types` | Global table types by known slug/id
- **.framework/functions/admin-data.ts:60** | `select types` | Global table types by known slug/id
- **.framework/functions/admin-data.ts:88** | `select links` | Uses ctx.db (RLS-scoped)
- **.framework/functions/admin-data.ts:107** | `select items` | Uses ctx.db (RLS-scoped)
- **.framework/functions/admin-data.ts:119** | `select links` | Uses ctx.db (RLS-scoped)
- **.framework/functions/admin-data.ts:130** | `select types` | Global table types by known slug/id
- **.framework/functions/admin-data.ts:142** | `select items` | Uses ctx.db (RLS-scoped)
- **.framework/functions/admin-data.ts:153** | `select items` | Uses ctx.db (RLS-scoped)
- **.framework/functions/admin-data.ts:180** | `select null` | Uses ctx.db (RLS-scoped)
- **.framework/functions/admin-data.ts:236** | `insert null` | Uses ctx.db (RLS-scoped)
- **.framework/functions/admin-data.ts:252** | `select types` | Global table types by known slug/id
- **.framework/functions/admin-data.ts:282** | `select null` | Uses ctx.db (RLS-scoped)
- **.framework/functions/admin-data.ts:310** | `select accounts` | runtime table accounts with account_id filter
- **.framework/functions/admin-data.ts:325** | `insert null` | Uses ctx.db (RLS-scoped)
- **.framework/functions/admin-data.ts:329** | `update null` | Uses ctx.db (RLS-scoped)
- **.framework/functions/admin-data.ts:337** | `update null` | Uses ctx.db (RLS-scoped)
- **.framework/functions/admin-data.ts:345** | `delete null` | Uses ctx.db (RLS-scoped)
- **.framework/functions/admin-data.ts:371** | `select null` | Uses ctx.db (RLS-scoped)
- **.framework/functions/admin-install-funnel.ts:12** | `select items` | runtime table items with account_id filter
- **.framework/functions/admin-install-funnel.ts:12** | `select items` | runtime table items with account_id filter
- **.framework/functions/admin-install-funnel.ts:15** | `select items` | runtime table items with account_id filter
- **.framework/functions/admin-install-funnel.ts:17** | `select items` | runtime table items with account_id filter
- **.framework/functions/admin-install-funnel.ts:21** | `select items` | runtime table items with account_id filter
- **.framework/functions/admin-install-funnel.ts:96** | `select items` | runtime table items with account_id filter
- **.framework/functions/admin-signals.ts:8** | `select items` | runtime table items with account_id filter
- **.framework/functions/admin-signals.ts:11** | `select items` | runtime table items with account_id filter
- **.framework/functions/admin-signals.ts:12** | `select items` | runtime table items with account_id filter
- **.framework/functions/admin-signals.ts:16** | `select items` | runtime table items with account_id filter
- **.framework/functions/admin-signals.ts:24** | `select items` | runtime table items with account_id filter
- **.framework/functions/admin-signals.ts:30** | `select items` | runtime table items with account_id filter
- **.framework/functions/ai-agents.ts:29** | `insert ai_agents` | Uses ctx.db (RLS-scoped)
- **.framework/functions/ai-agents.ts:39** | `update ai_agents` | Uses ctx.db (RLS-scoped)
- **.framework/functions/ai-agents.ts:44** | `select ai_agents` | Uses ctx.db (RLS-scoped)
- **.framework/functions/ai-agents.ts:51** | `delete ai_agents` | Uses ctx.db (RLS-scoped)
- **.framework/functions/ai-interactions.ts:99** | `select items` | Uses ctx.db (RLS-scoped)
- **.framework/functions/ai-interactions.ts:102** | `select types` | Global table types by known slug/id
- **.framework/functions/api-keys.ts:44** | `select api_keys` | runtime table api_keys with account_id filter
- **.framework/functions/api-keys.ts:61** | `insert api_keys` | Uses ctx.db (RLS-scoped)
- **.framework/functions/api-keys.ts:67** | `select api_keys` | Uses ctx.db (RLS-scoped)
- **.framework/functions/api-keys.ts:113** | `update api_keys` | Uses ctx.db (RLS-scoped)
- **.framework/functions/api-keys.ts:117** | `select api_key_usage_logs` | Uses ctx.db (RLS-scoped)
- **.framework/functions/apps.ts:42** | `rpc apps` | RPC get_account_apps includes account param
- **.framework/functions/apps.ts:59** | `rpc apps` | Uses ctx.db (RLS-scoped)
- **.framework/functions/apps.ts:65** | `select apps` | Uses ctx.db (RLS-scoped)
- **.framework/functions/apps.ts:66** | `insert apps` | Uses ctx.db (RLS-scoped)
- **.framework/functions/apps.ts:81** | `select apps` | Uses ctx.db (RLS-scoped)
- **.framework/functions/apps.ts:93** | `update apps` | Uses ctx.db (RLS-scoped)
- **.framework/functions/apps.ts:112** | `select apps` | Uses ctx.db (RLS-scoped)
- **.framework/functions/apps.ts:112** | `update apps` | Uses ctx.db (RLS-scoped)
- **.framework/functions/apps.ts:117** | `rpc null` | Uses ctx.db (RLS-scoped)
- **.framework/functions/apps.ts:120** | `rpc null` | Uses ctx.db (RLS-scoped)
- **.framework/functions/auth.ts:17** | `select people` | Uses ctx.db (RLS-scoped)
- **.framework/functions/auth.ts:26** | `rpc null` | Uses ctx.db (RLS-scoped)
- **.framework/functions/cil-agent.ts:217** | `select accounts` | runtime table accounts with account_id filter
- **.framework/functions/cil-agent.ts:239** | `select messages` | runtime table messages with account_id filter
- **.framework/functions/cil-config.ts:166** | `select items` | runtime table items with account_id filter
- **.framework/functions/cil-config.ts:168** | `select items` | runtime table items with account_id filter
- **.framework/functions/cil-embeddings.ts:198** | `update embeddings` | runtime table embeddings with account_id filter
- **.framework/functions/cil-embeddings.ts:199** | `insert embeddings` | Insert into embeddings sets account_id
- **.framework/functions/cil-embeddings.ts:240** | `select accounts` | runtime table accounts with account_id filter
- **.framework/functions/cil-embeddings.ts:288** | `select items` | runtime table items with account_id filter
- **.framework/functions/deliveries.ts:4** | `select webhook_deliveries` | Uses ctx.db (RLS-scoped)
- **.framework/functions/deliveries.ts:10** | `select webhook_deliveries` | Uses ctx.db (RLS-scoped)
- **.framework/functions/deliveries.ts:11** | `select webhook_deliveries` | Uses ctx.db (RLS-scoped)
- **.framework/functions/embeddings.ts:27** | `insert embeddings` | Uses ctx.db (RLS-scoped)
- **.framework/functions/embeddings.ts:55** | `update embeddings` | Uses ctx.db (RLS-scoped)
- **.framework/functions/embeddings.ts:356** | `select embeddings` | runtime table embeddings with account_id filter
- **.framework/functions/embeddings.ts:369** | `select embeddings` | Uses ctx.db (RLS-scoped)
- **.framework/functions/embeddings.ts:390** | `insert embeddings` | Uses ctx.db (RLS-scoped)
- **.framework/functions/embeddings.ts:408** | `delete embeddings` | Uses ctx.db (RLS-scoped)
- **.framework/functions/embeddings.ts:426** | `delete embeddings` | Uses ctx.db (RLS-scoped)
- **.framework/functions/embeddings.ts:444** | `rpc embeddings` | Uses ctx.db (RLS-scoped)
- **.framework/functions/embeddings.ts:464** | `select embeddings` | Uses ctx.db (RLS-scoped)
- **.framework/functions/eval-harness.ts:34** | `select types` | Global table types by known slug/id
- **.framework/functions/eval-harness.ts:36** | `select items` | Uses ctx.db (RLS-scoped)
- **.framework/functions/eval-harness.ts:47** | `select types` | Global table types by known slug/id
- **.framework/functions/eval-harness.ts:95** | `insert pipeline_executions` | Insert into pipeline_executions sets account_id
- **.framework/functions/eval-harness.ts:116** | `select pipeline_executions` | runtime table pipeline_executions with account_id filter
- **.framework/functions/eval-harness.ts:121** | `select types` | Global table types by known slug/id
- **.framework/functions/integration-outbound.ts:6** | `select webhook_deliveries` | runtime table webhook_deliveries with account_id filter
- **.framework/functions/integration-outbound.ts:9** | `update webhook_deliveries` | runtime table webhook_deliveries with account_id filter
- **.framework/functions/integration-outbound.ts:43** | `insert webhook_deliveries` | Insert into webhook_deliveries sets account_id
- **.framework/functions/integration-outbound.ts:53** | `update webhook_deliveries` | runtime table webhook_deliveries with account_id filter
- **.framework/functions/integration-outbound.ts:124** | `select webhook_deliveries` | runtime table webhook_deliveries with account_id filter
- **.framework/functions/integration-outbound.ts:130** | `update webhook_deliveries` | runtime table webhook_deliveries with account_id filter
- **.framework/functions/integration-outbound.ts:182** | `select webhook_deliveries` | runtime table webhook_deliveries with account_id filter
- **.framework/functions/integration-outbound.ts:191** | `update webhook_deliveries` | runtime table webhook_deliveries with account_id filter
- **.framework/functions/integration-routes.ts:13** | `select api_keys` | runtime table api_keys with account_id filter
- **.framework/functions/integration-routes.ts:73** | `insert webhook_deliveries` | Insert into webhook_deliveries sets account_id
- **.framework/functions/integration-routes.ts:123** | `update webhook_deliveries` | runtime table webhook_deliveries with account_id filter
- **.framework/functions/integration-routes.ts:170** | `update webhook_deliveries` | runtime table webhook_deliveries with account_id filter
- **.framework/functions/integration-routes.ts:184** | `update webhook_deliveries` | runtime table webhook_deliveries with account_id filter
- **.framework/functions/integrations.ts:15** | `select integrations` | Uses ctx.db (RLS-scoped)
- **.framework/functions/integrations.ts:27** | `select integrations` | Uses ctx.db (RLS-scoped)
- **.framework/functions/integrations.ts:41** | `insert integrations` | Uses ctx.db (RLS-scoped)
- **.framework/functions/integrations.ts:51** | `update integrations` | Uses ctx.db (RLS-scoped)
- **.framework/functions/integrations.ts:62** | `select integrations` | Uses ctx.db (RLS-scoped)
- **.framework/functions/integrations.ts:69** | `update integrations` | Uses ctx.db (RLS-scoped)
- **.framework/functions/invites.ts:26** | `select people` | runtime table people with account_id filter
- **.framework/functions/invites.ts:35** | `select people` | runtime table people with account_id filter
- **.framework/functions/invites.ts:39** | `select people` | runtime table people with account_id filter
- **.framework/functions/invites.ts:61** | `select accounts` | runtime table accounts with account_id filter
- **.framework/functions/invites.ts:63** | `select types` | Global table types with account filter
- **.framework/functions/invites.ts:64** | `select roles` | Global table roles with account filter
- **.framework/functions/invites.ts:66** | `select roles` | Global table roles with account filter
- **.framework/functions/invites.ts:68** | `update people` | runtime table people with account_id filter
- **.framework/functions/invites.ts:75** | `select types` | Global table types by known slug/id
- **.framework/functions/invites.ts:79** | `select types` | Global table types by known slug/id
- **.framework/functions/invites.ts:81** | `select roles` | Global table roles by known slug/id
- **.framework/functions/invites.ts:83** | `select roles` | Global table roles with account filter
- **.framework/functions/invites.ts:84** | `insert roles` | Insert into roles sets account_id
- **.framework/functions/invites.ts:88** | `insert accounts` | Insert into accounts sets account_id
- **.framework/functions/invites.ts:91** | `update people` | runtime table people with account_id filter
- **.framework/functions/invites.ts:105** | `select roles` | Global table roles with account filter
- **.framework/functions/invites.ts:107** | `select roles` | Global table roles with account filter
- **.framework/functions/invites.ts:107** | `select types` | Global table types with account filter
- **.framework/functions/invites.ts:109** | `update people` | runtime table people with account_id filter
- **.framework/functions/invites.ts:121** | `select people` | runtime table people with account_id filter
- **.framework/functions/invites.ts:133** | `select roles` | Global table roles with account filter
- **.framework/functions/invites.ts:135** | `select people` | runtime table people with account_id filter
- **.framework/functions/invites.ts:139** | `select types` | Global table types with account filter
- **.framework/functions/invites.ts:149** | `insert people` | Insert into people sets account_id
- **.framework/functions/invites.ts:184** | `select roles` | Global table roles with account filter
- **.framework/functions/invites.ts:187** | `select people` | runtime table people with account_id filter
- **.framework/functions/invites.ts:206** | `select people` | runtime table people with account_id filter
- **.framework/functions/invites.ts:217** | `update people` | runtime table people with account_id filter
- **.framework/functions/invites.ts:240** | `select people` | runtime table people with account_id filter
- **.framework/functions/invites.ts:250** | `update people` | runtime table people with account_id filter
- **.framework/functions/invites.ts:259** | `select people` | runtime table people with account_id filter
- **.framework/functions/invites.ts:263** | `update people` | runtime table people with account_id filter
- **.framework/functions/invites.ts:272** | `select people` | runtime table people with account_id filter
- **.framework/functions/invites.ts:279** | `update people` | runtime table people with account_id filter
- **.framework/functions/invites.ts:306** | `select people` | runtime table people with account_id filter
- **.framework/functions/item-progress.ts:19** | `select item_progress` | Uses ctx.db (RLS-scoped)
- **.framework/functions/item-progress.ts:28** | `select item_progress` | Uses ctx.db (RLS-scoped)
- **.framework/functions/item-progress.ts:32** | `select types` | Global table types by known slug/id
- **.framework/functions/item-progress.ts:33** | `select item_progress` | Uses ctx.db (RLS-scoped)
- **.framework/functions/item-progress.ts:42** | `select items` | runtime table items with account_id filter
- **.framework/functions/item-progress.ts:43** | `select people` | runtime table people with account_id filter
- **.framework/functions/item-progress.ts:67** | `upsert item_progress` | Uses ctx.db (RLS-scoped)
- **.framework/functions/item-progress.ts:75** | `select item_progress` | Uses ctx.db (RLS-scoped)
- **.framework/functions/item-progress.ts:75** | `select types` | Global table types by known slug/id
- **.framework/functions/item-progress.ts:83** | `update item_progress` | Uses ctx.db (RLS-scoped)
- **.framework/functions/logs.ts:40** | `select logs` | Uses ctx.db (RLS-scoped)
- **.framework/functions/logs.ts:66** | `select logs` | Uses ctx.db (RLS-scoped)
- **.framework/functions/logs.ts:71** | `rpc logs` | Uses ctx.db (RLS-scoped)
- **.framework/functions/logs.ts:79** | `select logs` | Uses ctx.db (RLS-scoped)
- **.framework/functions/logs.ts:98** | `insert logs` | Uses ctx.db (RLS-scoped)
- **.framework/functions/logs.ts:122** | `delete logs` | Uses ctx.db (RLS-scoped)
- **.framework/functions/observability.ts:60** | `select pipeline_executions` | runtime table pipeline_executions with account_id filter
- **.framework/functions/observability.ts:102** | `rpc items` | Uses ctx.db (RLS-scoped)
- **.framework/functions/observability.ts:131** | `select items` | runtime table items with account_id filter
- **.framework/functions/observability.ts:138** | `select items` | runtime table items with account_id filter
- **.framework/functions/observability.ts:141** | `select items` | runtime table items with account_id filter
- **.framework/functions/pipeline-executions.ts:23** | `select pipeline_executions` | runtime table pipeline_executions with account_id filter
- **.framework/functions/pipeline-executions.ts:25** | `insert pipeline_executions` | Uses ctx.db (RLS-scoped)
- **.framework/functions/pipeline-executions.ts:38** | `update pipeline_executions` | Uses ctx.db (RLS-scoped)
- **.framework/functions/pipeline-executions.ts:58** | `select pipeline_executions` | Uses ctx.db (RLS-scoped)
- **.framework/functions/pipeline-executions.ts:59** | `update pipeline_executions` | Uses ctx.db (RLS-scoped)
- **.framework/functions/pipeline-executions.ts:64** | `update pipeline_executions` | Uses ctx.db (RLS-scoped)
- **.framework/functions/pipeline-executions.ts:98** | `delete pipeline_executions` | Uses ctx.db (RLS-scoped)
- **.framework/functions/pipelines.ts:30** | `select pipelines` | runtime table pipelines with account_id filter
- **.framework/functions/pipelines.ts:56** | `insert pipelines` | Uses ctx.db (RLS-scoped)
- **.framework/functions/pipelines.ts:72** | `select pipelines` | Uses ctx.db (RLS-scoped)
- **.framework/functions/pipelines.ts:78** | `update pipelines` | Uses ctx.db (RLS-scoped)
- **.framework/functions/pipelines.ts:99** | `select pipelines` | Uses ctx.db (RLS-scoped)
- **.framework/functions/pipelines.ts:108** | `update pipelines` | Uses ctx.db (RLS-scoped)
- **.framework/functions/pipelines.ts:114** | `select pipeline_executions` | Uses ctx.db (RLS-scoped)
- **.framework/functions/pipelines.ts:119** | `select pipelines` | Uses ctx.db (RLS-scoped)
- **.framework/functions/pipelines.ts:119** | `delete pipelines` | Uses ctx.db (RLS-scoped)
- **.framework/functions/prompt-configs.ts:21** | `select prompt_configs` | runtime table prompt_configs with account_id filter
- **.framework/functions/prompt-configs.ts:28** | `insert prompt_configs` | Uses ctx.db (RLS-scoped)
- **.framework/functions/prompt-configs.ts:71** | `update prompt_configs` | Uses ctx.db (RLS-scoped)
- **.framework/functions/prompt-configs.ts:76** | `select prompt_configs` | Uses ctx.db (RLS-scoped)
- **.framework/functions/prompt-configs.ts:84** | `delete prompt_configs` | Uses ctx.db (RLS-scoped)
- **.framework/functions/roles.ts:15** | `select roles` | Uses ctx.db (RLS-scoped)
- **.framework/functions/roles.ts:23** | `select roles` | Uses ctx.db (RLS-scoped)
- **.framework/functions/roles.ts:70** | `insert roles` | Uses ctx.db (RLS-scoped)
- **.framework/functions/roles.ts:76** | `select roles` | Uses ctx.db (RLS-scoped)
- **.framework/functions/roles.ts:80** | `update roles` | Uses ctx.db (RLS-scoped)
- **.framework/functions/roles.ts:95** | `select roles` | Uses ctx.db (RLS-scoped)
- **.framework/functions/roles.ts:105** | `update roles` | Uses ctx.db (RLS-scoped)
- **.framework/functions/system-cron.ts:41** | `select api_keys` | runtime table api_keys with account_id filter
- **.framework/functions/system-cron.ts:96** | `insert schedule_executions` | Insert into schedule_executions sets account_id
- **.framework/functions/system-cron.ts:130** | `insert schedule_executions` | Insert into schedule_executions sets account_id
- **.framework/functions/timers.ts:16** | `select timers` | runtime table timers with account_id filter
- **.framework/functions/timers.ts:25** | `insert timers` | Uses ctx.db (RLS-scoped)
- **.framework/functions/timers.ts:35** | `update timers` | Uses ctx.db (RLS-scoped)
- **.framework/functions/timers.ts:37** | `select timers` | Uses ctx.db (RLS-scoped)
- **.framework/functions/timers.ts:40** | `delete timers` | Uses ctx.db (RLS-scoped)
- **.framework/functions/timers.ts:54** | `select timers` | Uses ctx.db (RLS-scoped)
- **.framework/functions/timers.ts:66** | `update timers` | Uses ctx.db (RLS-scoped)
- **.framework/functions/triggers.ts:42** | `select trigger_executions` | Uses ctx.db (RLS-scoped)
- **.framework/functions/triggers.ts:59** | `insert triggers` | Uses ctx.db (RLS-scoped)
- **.framework/functions/triggers.ts:70** | `update triggers` | Uses ctx.db (RLS-scoped)
- **.framework/functions/triggers.ts:72** | `select triggers` | Uses ctx.db (RLS-scoped)
- **.framework/functions/triggers.ts:74** | `update triggers` | Uses ctx.db (RLS-scoped)
- **.framework/functions/triggers.ts:83** | `select triggers` | Uses ctx.db (RLS-scoped)
- **.framework/functions/triggers.ts:84** | `update triggers` | Uses ctx.db (RLS-scoped)
- **.framework/functions/types.ts:12** | `select types` | Global table types by known slug/id
- **.framework/functions/types.ts:35** | `select types` | Uses ctx.db (RLS-scoped)
- **.framework/functions/types.ts:37** | `rpc types` | Uses ctx.db (RLS-scoped)
- **.framework/functions/types.ts:44** | `select types` | Global table types by known slug/id
- **.framework/functions/types.ts:54** | `insert types` | Insert into global table types
