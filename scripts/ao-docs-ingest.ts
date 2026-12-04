import fs from 'fs/promises'
import path from 'path'
import { createHash } from 'crypto'
import { fileURLToPath } from 'node:url'
import { create as adminCreate, update as adminUpdate } from '../.framework/functions/admin-data.ts'
import { kbIngest } from '../.framework/functions/_shared/kb.ts'
import { adminDb } from '../.framework/functions/_shared/db.ts'

/**
 * ao-docs-ingest.ts — ingest shipped docs into the AO public support KB.
 * Plan: docs/plans/support-kb-docs-ingest.md
 *
 * Doc set = docs-manifest.json filtered to:
 *   .framework/src/instructions/**   minus internal/
 *   .framework/templates/agent/**
 *   custom/apps/answer-once/**
 * (demo app + all non-shipped docs are absent from the manifest by design.)
 *
 * --dry-run (Phase 0): resolve the doc set, apply the sanitization denylist
 * fail-closed, print per-doc verdicts + counts. No writes, no creds needed.
 *
 * Ingest (Phase 1): upsert ao_kb_article by data.source_file on spine-system,
 * then minimal doc-publish: create/update the ao_kb_shared platform artifact
 * (ticket-free provenance — the journey publishArticle hard-requires a source
 * ticket, and its one-shot flavor guard forbids republish anyway) and embed it
 * via kbIngest.
 * Env: SUPABASE_URL / SUPABASE_SERVICE_ROLE_KEY / OPENAI_API_KEY.
 * Flags: --limit N (first N docs), --prune (deactivate items whose
 *        source_file left the doc set), --dry-run.
 */

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..')
const MANIFEST_PATH = path.join(ROOT, 'docs-manifest.json')
const ACCOUNT_SLUG = 'spine-system'
const ARTICLE_SLUG = 'ao_kb_article'
const SHARED_SLUG = 'ao_kb_shared'
const PRODUCT = 'spine-framework'

const INCLUDE_PREFIXES = [
  '.framework/src/instructions/',
  '.framework/templates/agent/',
  'custom/apps/answer-once/',
]

// Fail-closed sanitization denylist (plan §3). A match excludes the doc from
// the ingest set and records it for human review — never auto-redacts.
// Identifier patterns catch internal names/paths/refs; value patterns catch
// actual credential material (env-var NAMES are legitimate public docs).
const DENYLIST: Array<{ pattern: RegExp; why: string }> = [
  { pattern: /spine-ia/i, why: 'private monorepo name' },
  { pattern: /CascadeProjects/i, why: 'local workspace path' },
  { pattern: /\/Users\//i, why: 'local filesystem path' },
  { pattern: /art-mojo-admin/i, why: 'legacy private org name' },
  { pattern: /jyanuujwuuxhklpusssy/i, why: 'dev project ref' },
  { pattern: /mgkurpvwupxvwkujqjqc/i, why: 'demo project ref' },
  { pattern: /sb_secret_[A-Za-z0-9_]+/, why: 'supabase secret key value' },
  { pattern: /sbp_[a-f0-9]{20,}/i, why: 'supabase access token value' },
  { pattern: /eyJhbGciOi[A-Za-z0-9_-]{20,}/, why: 'JWT credential value' },
  { pattern: /postgres(ql)?:\/\/[^:]+:(?!postgres@|<pw>)[^@\s]+@/, why: 'db credential in URL' },
  { pattern: /sk-[A-Za-z0-9_-]{20,}/, why: 'openai-style key value' },
]

const TAG_FROM_PATH: Array<{ match: RegExp; tag: string }> = [
  { match: /\/guide\//, tag: 'tutorial' },
  { match: /\/qa\//, tag: 'faq' },
  { match: /\/tasks\//, tag: 'how-to' },
  { match: /\/operations\//, tag: 'how-to' },
  { match: /\/reference\//, tag: 'how-to' },
  { match: /\/skills\//, tag: 'how-to' },
  { match: /troubleshoot|debug/i, tag: 'troubleshooting' },
]

interface DocEntry {
  path: string
  title: string
  description: string
  tags: string[]
  body: string
  contentHash: string
  denied: string[]
}

function parseFrontmatter(raw: string): { fm: Record<string, string>; body: string } {
  const m = raw.match(/^---\n([\s\S]*?)\n---\n([\s\S]*)$/)
  if (!m) return { fm: {}, body: raw }
  const fm: Record<string, string> = {}
  for (const line of m[1].split('\n').filter(l => !/^\s/.test(l))) {
    const idx = line.indexOf(':')
    if (idx === -1) continue
    fm[line.slice(0, idx).trim()] = line.slice(idx + 1).trim().replace(/^["']|["']$/g, '')
  }
  return { fm, body: m[2] }
}

function tagsFor(p: string): string[] {
  const tags = new Set(['docs'])
  for (const { match, tag } of TAG_FROM_PATH) if (match.test(p)) tags.add(tag)
  if (![...tags].some(t => t !== 'docs')) tags.add('how-to')
  return [...tags]
}

async function resolveDocSet(): Promise<DocEntry[]> {
  const manifest = JSON.parse(await fs.readFile(MANIFEST_PATH, 'utf8'))
  const entries: DocEntry[] = []
  for (const f of manifest.files as Array<{ path: string }>) {
    const rel = f.path
    if (!INCLUDE_PREFIXES.some(p => rel.startsWith(p))) continue
    if (rel.includes('/internal/')) continue
    if (!rel.endsWith('.md')) continue

    const raw = await fs.readFile(path.join(ROOT, rel), 'utf8')
    const { fm, body } = parseFrontmatter(raw)
    const denied = DENYLIST.filter(d => d.pattern.test(raw)).map(d => d.why)
    entries.push({
      path: rel,
      title: fm.title || path.basename(rel, '.md'),
      description: fm.description || '',
      tags: tagsFor(rel),
      body,
      contentHash: createHash('sha256').update(body).digest('hex').slice(0, 16),
      denied: [...new Set(denied)],
    })
  }
  return entries
}

async function dryRun() {
  const entries = await resolveDocSet()
  const clean = entries.filter(e => e.denied.length === 0)
  const flagged = entries.filter(e => e.denied.length > 0)

  console.log(`doc set: ${entries.length} resolved — ${clean.length} clean, ${flagged.length} flagged\n`)
  for (const e of flagged) console.log(`  FLAG  ${e.path}  — ${e.denied.join(', ')}`)
  if (flagged.length) console.log('')
  const byTag = new Map<string, number>()
  for (const e of clean) for (const t of e.tags) byTag.set(t, (byTag.get(t) ?? 0) + 1)
  console.log('tag distribution:', Object.fromEntries([...byTag].sort()))
}

/* ------------------------------- ingest ------------------------------- */

async function typeId(slug: string): Promise<string> {
  const { data, error } = await adminDb.from('types').select('id').eq('kind', 'item').eq('slug', slug).single()
  if (error || !data) throw new Error(`Type not found: ${slug} — ${error?.message}`)
  return data.id
}

async function buildCtx(accountId: string) {
  const { data: person } = await adminDb.from('people').select('id').eq('account_id', accountId).limit(1).maybeSingle()
  return {
    requestId: `ao-docs-ingest-${Date.now()}`,
    accountId,
    appId: null,
    principal: { id: person?.id ?? accountId, type: 'machine' as const, roles: [{ slug: 'system_admin', is_system: true }] },
    db: adminDb,
    query: {},
    requestPath: '/admin-data',
  } as any
}

async function findBySource(type: string, sourceFile: string) {
  const { data } = await adminDb
    .from('items')
    .select('id, data, status')
    .eq('type_id', type)
    .eq('data->>source_file', sourceFile)
    .eq('is_active', true)
    .maybeSingle()
  return data
}

async function ingest(limit: number | null, prune: boolean) {
  const { data: account, error: acctErr } = await adminDb.from('accounts').select('id').eq('slug', ACCOUNT_SLUG).single()
  if (acctErr || !account) throw new Error(`Account not found: ${ACCOUNT_SLUG}`)
  const ctx = await buildCtx(account.id)
  const articleTypeId = await typeId(ARTICLE_SLUG)
  const sharedTypeId = await typeId(SHARED_SLUG)
  const manifest = JSON.parse(await fs.readFile(MANIFEST_PATH, 'utf8'))

  let docs = (await resolveDocSet()).filter(e => e.denied.length === 0)
  if (limit) docs = docs.slice(0, limit)

  const stats = { created: 0, updated: 0, skipped: 0, failed: 0, pruned: 0, errors: [] as string[] }

  for (const doc of docs) {
    try {
      const existing = await findBySource(articleTypeId, doc.path)
      if (existing?.data?.content_hash === doc.contentHash) {
        stats.skipped++
        continue
      }

      // 1. Source article — upsert on spine-system.
      const articleData = {
        content: doc.body,
        description: doc.description,
        tags: doc.tags,
        product: PRODUCT,
        source_file: doc.path,
        source_commit: manifest.commit,
        content_hash: doc.contentHash,
        learning_scope: 'shared',
        is_ai_generated: false,
      }
      let articleId: string
      if (existing) {
        const rec = await adminUpdate(
          { ...ctx, query: { entity: 'items', id: existing.id, method: 'PATCH' } },
          { id: existing.id, data: articleData },
        )
        articleId = rec.id
        stats.updated++
      } else {
        const rec = await adminCreate(ctx, {
          entity: 'items',
          type_slug: ARTICLE_SLUG,
          title: doc.title,
          status: 'published',
          data: articleData,
        })
        articleId = rec.id
        stats.created++
      }

      // 2. Shared platform artifact — create or update in place (stable id).
      const { data: artifact } = await adminDb
        .from('items')
        .select('id')
        .eq('type_id', sharedTypeId)
        .eq('data->>source_article_id', articleId)
        .eq('is_active', true)
        .maybeSingle()

      const artifactData = {
        content: doc.body,
        description: doc.description,
        tags: doc.tags,
        product: PRODUCT,
        source_article_id: articleId,
        source_file: doc.path,
        source_commit: manifest.commit,
        is_ai_generated: false,
      }
      let artifactId: string
      if (artifact) {
        const rec = await adminUpdate(
          { ...ctx, query: { entity: 'items', id: artifact.id, method: 'PATCH' } },
          { id: artifact.id, data: artifactData },
        )
        artifactId = rec.id
      } else {
        // scope=platform — admin-data auto-homes into spine-system.
        const rec = await adminCreate(ctx, {
          entity: 'items',
          type_slug: SHARED_SLUG,
          title: doc.title,
          status: 'published',
          data: artifactData,
        })
        artifactId = rec.id
        // Point the source at its artifact (same shape the journey stamps).
        await adminUpdate(
          { ...ctx, query: { entity: 'items', id: articleId, method: 'PATCH' } },
          { id: articleId, data: { ...articleData, shared_article_id: artifactId } },
        )
      }

      // 3. Embed the artifact (lease/revoke handled inside kbIngest).
      await kbIngest(ctx, { id: artifactId })
      console.log(`[${existing ? 'updated' : 'created'}] ${doc.path} → article ${articleId} / shared ${artifactId}`)
    } catch (err: any) {
      stats.failed++
      const msg = `${doc.path}: ${err?.message || err}`
      stats.errors.push(msg)
      console.error(`[failed] ${msg}`)
    }
  }

  if (prune) {
    const keep = new Set(docs.map(d => d.path))
    const { data: existing } = await adminDb
      .from('items')
      .select('id, data')
      .eq('type_id', articleTypeId)
      .eq('data->>product', PRODUCT)
      .eq('is_active', true)
      .not('data->>source_file', 'is', null)
    for (const row of existing ?? []) {
      const sf = row.data?.source_file
      if (!sf || keep.has(sf)) continue
      await adminDb.from('items').update({ is_active: false }).eq('id', row.id)
      if (row.data?.shared_article_id) {
        await adminDb.from('items').update({ is_active: false }).eq('id', row.data.shared_article_id)
      }
      stats.pruned++
      console.log(`[pruned] ${sf}`)
    }
  }

  console.log(JSON.stringify({ stats }, null, 2))
}

const args = process.argv.slice(2)
const limitArg = args.find(a => a.startsWith('--limit='))
if (args.includes('--dry-run')) {
  await dryRun()
} else {
  await ingest(limitArg ? parseInt(limitArg.split('=')[1], 10) : null, args.includes('--prune'))
}
