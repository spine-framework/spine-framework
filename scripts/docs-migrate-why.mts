#!/usr/bin/env tsx
/**
 * docs-migrate-why.mts — Phase 3 one-off: migrate the 44 primitive 5-whys
 * chains from docs/spine-framework-documentation/ into the shipped book.
 *
 * For each corpus chain (docs/audit/baseline/5whys-*.json):
 *   - destination is MAP[basename] below (entity page or concept/reference)
 *   - inserts the section body verbatim MINUS the `## Problem it solves`
 *     heading and the repo-only article link, under `## Why it exists`
 *     (`### <primitive>` subsection when a page receives several chains)
 *   - entity pages: inserted before `## Fields and settings`; other pages:
 *     appended at the end
 *   - records `moved_to` + `edited_text` on the corpus entry so
 *     docs:retention-check verifies the migrated text
 *
 * Idempotent: skips chains whose corpus entry already has moved_to, and
 * skips inserting text already present at the destination.
 *
 * Usage: npx tsx scripts/docs-migrate-why.mts [--dry-run]
 */
import * as fs from 'node:fs'
import * as path from 'node:path'
import { fileURLToPath } from 'node:url'

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..')
const BOOK = '.framework/src/instructions'
const DRY = process.argv.includes('--dry-run')

/** primitive basename → book destination */
const MAP: Record<string, string> = {
  // config
  'actions': 'concepts/automation.md',
  'ai-agents': 'ai-agents.md',
  'api-keys': 'api-keys.md',
  'apps': 'apps.md',
  'embeddings': 'kb.md',
  'integrations': 'integrations.md',
  'link-types': 'runtime-collaboration.md',
  'pipelines': 'pipelines.md',
  'prompt-configs': 'prompts.md',
  'roles': 'roles.md',
  'schedules': 'timers.md',
  'system-settings': 'reference/database.md',
  'test-cases': 'testing.md',
  'timers': 'timers.md',
  'triggers': 'triggers.md',
  'types': 'types.md',
  'webhook-handlers': 'integrations.md',
  // internal
  '_spine-migrations': 'reference/database.md',
  'account-paths': 'concepts/scope-and-accounts.md',
  // runtime
  'accounts': 'accounts.md',
  'alerts': 'alerts.md',
  'api-key-usage-logs': 'api-keys.md',
  'attachments': 'runtime-collaboration.md',
  'document-leases': 'concepts/concurrency-and-idempotency.md',
  'episode-leases': 'concepts/concurrency-and-idempotency.md',
  'invites': 'invites.md',
  'item-progress': 'concepts/runtime-records.md',
  'items': 'concepts/runtime-records.md',
  'links': 'runtime-collaboration.md',
  'logs': 'logs.md',
  'messages': 'runtime-collaboration.md',
  'notifications': 'notifications.md',
  'observability': 'observability.md',
  'people': 'people.md',
  'pipeline-executions': 'pipeline-executions.md',
  'rate-limits': 'security.md',
  'schedule-executions': 'timers.md',
  'security-blocklist': 'security.md',
  'test-results': 'testing.md',
  'test-runs': 'testing.md',
  'threads': 'runtime-collaboration.md',
  'trigger-executions': 'pipeline-executions.md',
  'watchers': 'runtime-collaboration.md',
  'webhook-deliveries': 'deliveries.md',
}

const corpusPath = fs
  .readdirSync(path.join(ROOT, 'docs/audit/baseline'))
  .filter((f) => /^5whys-.*\.json$/.test(f))
  .sort()
  .map((f) => path.join(ROOT, 'docs/audit/baseline', f))
  .pop()!
const corpus = JSON.parse(fs.readFileSync(corpusPath, 'utf8'))

// group chains by destination
const byDest = new Map<string, { name: string; text: string; chain: any }[]>()
const skipped: string[] = []
for (const chain of corpus.chains) {
  if (chain.kind !== 'problem-it-solves') continue
  const name = path.basename(chain.file, '.md')
  const dest = MAP[name]
  if (!dest) { skipped.push(chain.file); continue }
  if (chain.moved_to) continue // already migrated
  // body = section text minus heading line and the repo-only article link;
  // links that cannot resolve inside the shipped book are demoted to text
  const destDir = path.posix.dirname(`${BOOK}/${MAP[path.basename(chain.file, '.md')]}`)
  const body = chain.text
    .replace(/^## Problem it solves\s*\n+/, '')
    .replace(/\n*See the long-form article:.*$/s, '')
    .replace(/\[([^\]]*)\]\(([^)\s]+)\)/g, (m, label, target) => {
      const t = String(target).split('#')[0]
      const rel = path.posix.normalize(path.posix.join(destDir, t))
      const rooted = path.posix.normalize(t)
      return fs.existsSync(path.join(ROOT, rel)) || fs.existsSync(path.join(ROOT, rooted)) ? m : label
    })
    .trim()
  ;(byDest.get(dest) ?? byDest.set(dest, []).get(dest)!).push({ name, text: body, chain })
}

if (skipped.length) console.log('UNMAPPED:', skipped.join(', '))

const editedDests = new Set<string>()
for (const [dest, items] of byDest) {
  const abs = path.join(ROOT, BOOK, dest)
  let src = fs.existsSync(abs) ? fs.readFileSync(abs, 'utf8') : null
  if (src === null) { console.log(`MISSING DEST ${dest} — skipping ${items.length} chain(s)`); continue }

  const blocks = items
    .filter((i) => !src!.includes(i.text))
    .map((i) => (items.length > 1 ? `### ${i.name}\n\n${i.text}` : i.text))
  if (!blocks.length) { items.forEach((i) => { i.chain.moved_to = `${BOOK}/${dest}`; i.chain.edited_text = i.text }); continue }

  const section = `## Why it exists\n\n${blocks.join('\n\n')}\n`
  if (src.includes('## Why it exists')) {
    // append inside existing section: insert before next `## ` or EOF
    src = src.replace(/(## Why it exists\n[\s\S]*?)(\n## |\s*$)/, (_m, s, tail) => `${s.trimEnd()}\n\n${blocks.join('\n\n')}\n${tail || ''}`)
  } else if (src.includes('\n## Fields and settings')) {
    src = src.replace('\n## Fields and settings', `\n${section}\n## Fields and settings`)
  } else {
    src = `${src.trimEnd()}\n\n${section}`
  }
  items.forEach((i) => { i.chain.moved_to = `${BOOK}/${dest}`; i.chain.edited_text = i.text })
  if (!DRY) fs.writeFileSync(abs, src)
  editedDests.add(dest)
  console.log(`${DRY ? 'dry ' : ''}${dest}  +${items.map((i) => i.name).join(', ')}`)
}

if (!DRY) fs.writeFileSync(corpusPath, JSON.stringify(corpus, null, 2) + '\n')
console.log(`\n${[...byDest.values()].flat().length} chains → ${editedDests.size} destinations${DRY ? ' (dry run)' : ''}`)
