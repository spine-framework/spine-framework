#!/usr/bin/env tsx
/**
 * docs-lint.mts — repo-wide docs + skills lint (docs/skills realignment P2).
 *
 * Every tracked .md is classified per the plan §4.1 allowlist and checked by
 * rules scoped to its class:
 *
 *   location    .md outside allowlisted locations
 *   frontmatter living: title, kind, verified_against, verified_on
 *               (+audience for the shipped book); SKILL.md: name, description,
 *               depends_on; point-in-time: describes (or archive banner)
 *   kind        taxonomy
 *   provenance  living non-skill: source_files or asserted_by non-empty
 *   sources     cited source_files / depends_on.files exist in the tree
 *   commands    depends_on.commands resolve (npm script / spine-framework cmd)
 *   denylist    cil_*, `npm run mcp`, cil-legacy (living classes only)
 *   links       markdown links resolve (book: must stay inside instructions/)
 *   paths       backticked repo paths exist (living classes only)
 *   headings    book entity/ui 7-section template
 *   entity-why  kind: entity requires `## Why it exists` (lands in P3)
 *
 * docs-debt.json grandfathers current violations: a violation NOT in debt
 * fails; a debt entry that no longer matches warns (shrink-only baseline).
 *
 * Usage:
 *   npx tsx scripts/docs-lint.mts [--root <dir>] [--write-debt] [--quiet]
 */
import * as fs from 'node:fs'
import * as path from 'node:path'
import { fileURLToPath } from 'node:url'
import { mdFiles, classify, parseFm, fmList, fmStr, citedPaths, isPlaceholder } from './lib/docs-common.mts'

const SCRIPT_DIR = path.dirname(fileURLToPath(import.meta.url))
const rootIdx = process.argv.indexOf('--root')
const ROOT = rootIdx !== -1 ? path.resolve(process.argv[rootIdx + 1]) : path.resolve(SCRIPT_DIR, '..')
const WRITE_DEBT = process.argv.includes('--write-debt')
const QUIET = process.argv.includes('--quiet')
const DEBT_PATH = path.join(ROOT, 'docs-debt.json')
const INSTRUCTIONS = path.join(ROOT, '.framework/src/instructions')

const KINDS = new Set(['guide', 'concept', 'task', 'reference', 'entity', 'ui', 'index', 'narrative', 'plan', 'report', 'qa'])
const REQUIRED_FM = ['title', 'kind', 'verified_against', 'verified_on']
const ENTITY_HEADINGS = [
  '## What this is for', '## Fields and settings', '## Minimal configuration',
  '## Full configuration', '## Example', '## Core files', '## Agent notes',
]
const DENYLIST = [/\bcil_\w+/g, /npm run mcp/g, /cil-legacy/g]
const LIVE = (c: string) => c.startsWith('living')

interface V { file: string; rule: string; detail: string }

const pkgScripts: Set<string> = (() => {
  try {
    return new Set(Object.keys(JSON.parse(fs.readFileSync(path.join(ROOT, 'package.json'), 'utf8')).scripts ?? {}))
  } catch { return new Set() }
})()
const cliCommands: Set<string> = (() => {
  const dir = path.join(ROOT, '.framework/cli')
  const out = new Set<string>()
  const scan = (d: string) => {
    for (const e of fs.readdirSync(d, { withFileTypes: true })) {
      const p = path.join(d, e.name)
      if (e.isDirectory()) scan(p)
      else if (e.name.endsWith('.ts')) {
        out.add(e.name.slice(0, -3)) // file stem = command name
        const src = fs.readFileSync(p, 'utf8')
        for (const m of src.matchAll(/\.command\(\s*['"`]([\w-]+)/g)) out.add(m[1])
      }
    }
  }
  try { scan(dir) } catch {}
  return out
})()

function checkCommand(cmd: string): string | null {
  const npm = cmd.match(/^npm run ([\w:.-]+)/)
  if (npm) return pkgScripts.has(npm[1]) ? null : `no npm script '${npm[1]}'`
  const cli = cmd.match(/^(?:npx\s+)?spine-framework\s+(\S+)/)
  if (cli) {
    if (cli[1].startsWith('-')) return null // Commander built-ins (--version, --help)
    return cliCommands.has(cli[1]) ? null : `no CLI command '${cli[1]}'`
  }
  return null // external tools (netlify, git, npx tsx, …) — presence is env-dependent
}

const violations: V[] = []
const reports: { file: string; status: string }[] = []

for (const rel of mdFiles(ROOT)) {
  const cls = classify(rel)
  const abs = path.join(ROOT, rel)
  const src = fs.existsSync(abs) ? fs.readFileSync(abs, 'utf8') : ''
  const { fm, body } = parseFm(src)
  const isSkill = rel.endsWith('SKILL.md')
  const v = (rule: string, detail: string) => violations.push({ file: rel, rule, detail })

  if (cls === 'fixture' || cls === 'vendored' || cls === 'legal' || cls === 'living:decision') {
    reports.push({ file: rel, status: 'SKIP' }); continue
  }
  if (cls === 'unknown') {
    v('location', 'file outside allowlisted locations (see plan §4.1)')
    reports.push({ file: rel, status: 'CHECKED' }); continue
  }

  /* ---- point-in-time ---- */
  if (cls.startsWith('point-in-time')) {
    if (!fm || !('describes' in fm)) v('frontmatter', `missing 'describes' (point-in-time must declare the commit/version it covers)`)
    reports.push({ file: rel, status: 'CHECKED' }); continue
  }

  /* ---- living ---- */
  // docs that govern the docs system itself legitimately name the denylist
  const inBookInternal =
    rel.startsWith('.framework/src/instructions/internal/') || cls === 'living:tooling'

  if (isSkill) {
    if (!fm) { v('frontmatter', 'missing YAML frontmatter') }
    else {
      for (const k of ['name', 'description']) if (!fmStr(fm, k)) v('frontmatter', `missing '${k}'`)
      const dep = fm.depends_on
      if (dep === undefined || dep === null || typeof dep !== 'object' || Array.isArray(dep)) {
        v('depends_on', `missing 'depends_on' block (files:/commands:)`)
      } else {
        const shippedCls = cls === 'living:shipped-book' || cls === 'living:shipped-template'
        for (const f of (dep.files ?? [])) {
          if (shippedCls && f.startsWith('custom/')) continue // consumer-tree ref
          if (!isPlaceholder(f) && !fs.existsSync(path.join(ROOT, f))) v('sources', `depends_on.files '${f}' not found`)
        }
        for (const c of (dep.commands ?? [])) {
          const err = checkCommand(String(c))
          if (err) v('commands', `depends_on '${c}': ${err}`)
        }
      }
    }
  } else {
    // docs frontmatter
    if (!fm) {
      v('frontmatter', 'missing YAML frontmatter block')
    } else {
      for (const k of REQUIRED_FM) if (!(k in fm)) v('frontmatter', `missing required key '${k}'`)
      if (cls === 'living:shipped-book' && !('audience' in fm)) v('frontmatter', `missing 'audience' (shipped book)`)
      if ('kind' in fm && !KINDS.has(String(fm.kind))) v('kind', `'${fm.kind}' not in {${[...KINDS].join(', ')}}`)
      if ('verified_on' in fm && !/^\d{4}-\d{2}-\d{2}$/.test(String(fm.verified_on))) v('frontmatter', `'verified_on' should be YYYY-MM-DD, got '${fm.verified_on}'`)
      if (fmList(fm, 'source_files').length === 0 && fmList(fm, 'asserted_by').length === 0) {
        v('provenance', `needs non-empty 'source_files' or 'asserted_by'`)
      }
      for (const f of fmList(fm, 'source_files')) {
        if (!isPlaceholder(f) && !fs.existsSync(path.join(ROOT, f))) v('sources', `source_files '${f}' not found`)
      }
      const kind = String(fm.kind ?? '')
      if (cls === 'living:shipped-book' && (kind === 'entity' || kind === 'ui')) {
        const heads = new Set([...body.matchAll(/^## .+$/gm)].map((m) => m[0].trim()))
        for (const h of ENTITY_HEADINGS) if (!heads.has(h)) v('headings', `missing '${h}'`)
      }
      if (kind === 'entity' && !/^## Why it exists\s*$/m.test(body)) {
        v('entity-why', `entity page missing '## Why it exists' (5-whys home; lands in P3)`)
      }
    }
  }

  // denylist — living classes only (point-in-time docs legitimately discuss CIL history).
  // A line containing `lint-allow` waives the rule for that line only — for
  // intentional retirement-era references (e.g. a legacy alias that still maps
  // in the runner), where the literal name is itself the fact being recorded.
  if (!inBookInternal) {
    const lines = src.split('\n')
    for (const p of DENYLIST)
      for (const m of src.matchAll(p)) {
        const line = lines[src.slice(0, m.index ?? 0).split('\n').length - 1]
        if (!line.includes('lint-allow')) v('denylist', `retired-tool reference '${m[0]}'`)
      }
  }

  // links + backticked paths — target must resolve file-relative OR repo-rooted
  const shipped = cls === 'living:shipped-book' || cls === 'living:shipped-template'
  for (const { target: t, rooted } of citedPaths(src)) {
    if (isPlaceholder(t)) continue
    // `custom/` paths inside shipped docs describe the consumer's scaffolded
    // project tree (e.g. `custom/functions/` exists after `init`), not this repo.
    if (shipped && t.startsWith('custom/')) continue
    const rel = path.resolve(path.dirname(abs), t)
    if (fs.existsSync(rel)) {
      if (cls === 'living:shipped-book' && path.relative(INSTRUCTIONS, rel).startsWith('..')) {
        v('links', `\`${t}\` resolves outside instructions/`)
      }
      continue
    }
    if (!rooted || !fs.existsSync(path.join(ROOT, t))) {
      v(rooted ? 'paths' : 'links', `\`${t}\` does not exist`)
    }
  }

  reports.push({ file: rel, status: 'CHECKED' })
}

/* --------------------------- debt baseline --------------------------- */

interface Debt { lint: { file: string; rule: string }[]; stale: string[] }
let debt: Debt = { lint: [], stale: [] }
try { debt = JSON.parse(fs.readFileSync(DEBT_PATH, 'utf8')) } catch {}

if (WRITE_DEBT) {
  const existing = JSON.stringify(debt) !== '{}' ? debt : { lint: [], stale: [] }
  const seen = new Set<string>()
  const entries = violations
    .map(({ file, rule }) => ({ file, rule }))
    .filter((d) => (seen.has(`${d.file}${d.rule}`) ? false : (seen.add(`${d.file}${d.rule}`), true)))
  const out: Debt = { lint: entries, stale: existing.stale ?? [] }
  fs.writeFileSync(DEBT_PATH, JSON.stringify(out, null, 2) + '\n')
  console.log(`docs-debt.json: wrote ${out.lint.length} lint entr${out.lint.length === 1 ? 'y' : 'ies'}`)
}

const debtSet = new Set(debt.lint.map((d) => `${d.file}${d.rule}`))
const uncovered = violations.filter((x) => !debtSet.has(`${x.file}${x.rule}`))
const matched = new Set(violations.filter((x) => debtSet.has(`${x.file}${x.rule}`)).map((x) => `${x.file}${x.rule}`))
const staleDebt = debt.lint.filter((d) => !matched.has(`${d.file}${d.rule}`))

if (!QUIET) {
  const byFile = new Map<string, V[]>()
  for (const x of uncovered) (byFile.get(x.file) ?? byFile.set(x.file, []).get(x.file)!).push(x)
  for (const r of reports) {
    const fileV = byFile.get(r.file) ?? []
    const icon = fileV.length ? 'FAIL' : r.status === 'SKIP' ? 'SKIP' : 'PASS'
    if (icon !== 'PASS' || !QUIET) console.log(`${icon}  ${r.file}`)
    for (const x of fileV) console.log(`      [${x.rule}] ${x.detail}`)
  }
}
for (const d of staleDebt) console.warn(`warn  stale debt entry — no current violation: ${d.file} [${d.rule}]`)
console.log(
  `\n${reports.length} files — ${uncovered.length} uncovered violation(s), ` +
  `${matched.size} covered by docs-debt.json, ${staleDebt.length} stale debt entr${staleDebt.length === 1 ? 'y' : 'ies'}`
)
process.exit(uncovered.length ? 1 : 0)
