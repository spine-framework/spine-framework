import fs from 'fs/promises'
import path from 'path'
import yaml from 'js-yaml'
import { create as adminCreate, update as adminUpdate } from '../.framework/functions/admin-data.ts'
import { kbIngest } from '../.framework/functions/_shared/kb.ts'
import { adminDb } from '../.framework/functions/_shared/db.ts'

const DOCS_ROOT = 'docs/spine-framework-documentation'
const MANIFEST_PATH = path.join(DOCS_ROOT, 'manifest.json')
const TARGET_TYPE_SLUG = 'kb-spine-internal'
const ACCOUNT_SLUG = 'spine-system'
const CREATED_BY_PERSON_ID = '69fbb941-344a-446b-85ad-50a73cab9051'

const VALID_TAGS = new Set(['support', 'how-to', 'faq', 'tutorial'])
const VALID_CATEGORIES = new Set(['how-to', 'runbook', 'policy', 'faq', 'tutorial'])

const LAYER_TO_CATEGORY: Record<string, string> = {
  overview: 'how-to',
  concept: 'how-to',
  reference: 'runbook',
  guide: 'tutorial',
  quickstart: 'tutorial',
  'task-guide': 'tutorial',
  operations: 'runbook',
}

function normaliseTags(input: string[]): string[] {
  return input
    .map(t => {
      const lower = String(t).toLowerCase()
      if (lower.includes('faq')) return 'faq'
      if (lower.includes('how-to') || lower.includes('howto') || lower.includes('guide')) return 'how-to'
      if (lower.includes('tutorial')) return 'tutorial'
      if (lower.includes('support')) return 'support'
      return lower
    })
    .filter(t => VALID_TAGS.has(t))
}

function parseArrayValue(value: string): string[] {
  const inside = value.replace(/^\[/, '').replace(/\]$/, '').trim()
  if (!inside) return []
  return inside
    .split(/,\s*/)
    .map(s => s.trim().replace(/^["']|["']$/g, ''))
    .filter(Boolean)
}

function parseFrontmatter(raw: string): any {
  const frontmatter: any = {}
  const lines = raw.split('\n')
  for (const line of lines) {
    const idx = line.indexOf(':')
    if (idx === -1) continue
    const key = line.slice(0, idx).trim()
    const value = line.slice(idx + 1).trim()
    if (value.startsWith('[') && value.endsWith(']')) {
      frontmatter[key] = parseArrayValue(value)
    } else if (value === 'true' || value === 'false') {
      frontmatter[key] = value === 'true'
    } else {
      frontmatter[key] = value.replace(/^["']|["']$/g, '')
    }
  }
  return frontmatter
}

function parseMarkdown(filePath: string, content: string): { frontmatter: any; body: string } {
  const match = content.match(/^---\n([\s\S]*?)\n---\n([\s\S]*)$/)
  if (!match) {
    return { frontmatter: {}, body: content.trim() }
  }
  const frontmatter = parseFrontmatter(match[1])
  const body = match[2].trim()
  return { frontmatter, body }
}

async function buildCtx(accountId: string) {
  return {
    requestId: `kb-ingest-${Date.now()}`,
    accountId,
    appId: null,
    principal: {
      id: CREATED_BY_PERSON_ID,
      type: 'machine' as const,
      roles: [{ slug: 'system_admin', is_system: true }],
    },
    db: adminDb,
    query: {},
    requestPath: '/admin-data',
  } as any
}

async function main() {
  const { data: account } = await adminDb
    .from('accounts')
    .select('id')
    .eq('slug', ACCOUNT_SLUG)
    .single()

  if (!account) throw new Error(`Account not found: ${ACCOUNT_SLUG}`)
  const accountId = account.id

  const { data: typeRecord } = await adminDb
    .from('types')
    .select('id')
    .eq('slug', TARGET_TYPE_SLUG)
    .eq('kind', 'item')
    .single()

  if (!typeRecord) throw new Error(`Type not found: ${TARGET_TYPE_SLUG}`)
  const typeId = typeRecord.id

  const manifest = JSON.parse(await fs.readFile(MANIFEST_PATH, 'utf8'))
  const pages: Array<{ path: string }> = []

  function collectPages(obj: any) {
    if (Array.isArray(obj)) {
      for (const item of obj) collectPages(item)
    } else if (typeof obj === 'object' && obj) {
      if (obj.path) pages.push({ path: obj.path })
      for (const key of Object.keys(obj)) collectPages(obj[key])
    }
  }
  collectPages(manifest)

  const stats = { created: 0, updated: 0, failed: 0, skipped: 0, errors: [] as string[] }

  for (const page of pages) {
    if (!page.path.endsWith('.md')) continue
    const filePath = path.join(DOCS_ROOT, page.path)
    const sourceFile = filePath.replace(/^docs\//, '')

    try {
      const raw = await fs.readFile(filePath, 'utf8')
      const { frontmatter, body } = parseMarkdown(filePath, raw)

      const title = frontmatter.title || path.basename(page.path, '.md')
      const description = frontmatter.description || ''
      const tags = normaliseTags(frontmatter.tags || [])
      const layer = frontmatter.layer || 'overview'
      const category = [LAYER_TO_CATEGORY[layer] || 'how-to'].filter(c => VALID_CATEGORIES.has(c))
      const product = 'spine-framework'

      const existing = await adminDb
        .from('items')
        .select('id')
        .eq('type_id', typeId)
        .eq('data->>source_file', sourceFile)
        .eq('is_active', true)
        .maybeSingle()

      const ctx = await buildCtx(accountId)
      const recordData: any = {
        entity: 'items',
        title,
        description,
        status: 'published',
        data: {
          content: body,
          tags,
          category,
          product,
          source_file: sourceFile,
          version: frontmatter.version || '',
          is_ai_generated: false,
        },
      }

      let record: any
      if (existing?.data?.id) {
        recordData.id = existing.data.id
        record = await adminUpdate(
          { ...ctx, query: { entity: 'items', id: existing.data.id, method: 'PATCH' } },
          recordData
        )
        stats.updated++
      } else {
        recordData.type_slug = TARGET_TYPE_SLUG
        record = await adminCreate(
          { ...ctx, query: { entity: 'items', method: 'POST' } },
          recordData
        )
        stats.created++
      }

      await kbIngest(ctx, { id: record.id })
      console.log(`[${existing?.data?.id ? 'updated' : 'created'}] ${sourceFile} -> ${record.id}`)
    } catch (err: any) {
      stats.failed++
      const msg = `${sourceFile}: ${err?.message || err}`
      stats.errors.push(msg)
      console.error(`[failed] ${msg}`)
    }
  }

  console.log(JSON.stringify({ stats }, null, 2))
}

main().catch(e => {
  console.error(e)
  process.exit(1)
})
