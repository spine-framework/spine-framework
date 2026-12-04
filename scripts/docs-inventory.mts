#!/usr/bin/env tsx
/**
 * docs-inventory.mts — Phase 0 one-off survey for the docs/skills realignment
 * (docs/plans/docs-skills-realignment.md).
 *
 * Produces two artifacts:
 *   1. docs/audit/inventory-<version>.md — every tracked/untracked .md in the
 *      repo with path, class (per the plan §4.1 allowlist), line count,
 *      last-commit date, frontmatter presence, CIL/retired-tool hits, and
 *      inbound-link referrers.
 *   2. docs/audit/baseline/5whys-<version>.json — the verbatim 5-whys corpus:
 *      every `## Problem it solves` section, every docs/articles/ lede +
 *      `## The five whys` chain, and docs/agents/epistemic-layering.md.
 *      Ground truth for D6 / docs:retention-check.
 *
 * Usage: npx tsx scripts/docs-inventory.mts [version]   (default: package.json version)
 */
import * as fs from 'node:fs'
import * as path from 'node:path'
import { execSync } from 'node:child_process'
import { fileURLToPath } from 'node:url'

const ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..')
const VERSION =
  process.argv[2] ??
  JSON.parse(fs.readFileSync(path.join(ROOT, 'package.json'), 'utf8')).version
const HEAD = execSync('git rev-parse HEAD', { cwd: ROOT }).toString().trim()
const TODAY = new Date().toISOString().slice(0, 10)

/* ------------------------------- files ------------------------------- */

function gitFiles(args: string): string[] {
  return execSync(`git ls-files ${args}`, { cwd: ROOT })
    .toString()
    .split('\n')
    .filter(Boolean)
}
const mdFiles = [...gitFiles("'*.md'"), ...gitFiles("--others --exclude-standard '*.md'")].sort()

/* ------------------------- last-commit dates ------------------------- */
// One `git log` pass, newest-first: first time a path appears is its last commit.
const lastCommit = new Map<string, string>()
{
  const log = execSync("git log --pretty=format:'@%cs' --name-only -- '*.md'", { cwd: ROOT }).toString()
  let date = ''
  for (const line of log.split('\n')) {
    if (line.startsWith('@')) date = line.slice(1)
    else if (line.trim() && !lastCommit.has(line.trim())) lastCommit.set(line.trim(), date)
  }
}

/* --------------------------- classification --------------------------- */

function classify(rel: string): string {
  if (rel.startsWith('.fixtures/')) return 'fixture'
  if (rel.startsWith('node_modules/')) return 'vendored'
  if (rel.startsWith('.framework/src/instructions/')) return 'living:shipped-book'
  if (rel.startsWith('.framework/templates/agent/')) return 'living:shipped-template'
  if (/^\.framework\/decisions\//.test(rel) || /^custom\/decisions\//.test(rel)) return 'living:decision'
  if (/^custom\/apps\/[^/]+\/decisions\//.test(rel)) return 'living:decision'
  if (/^custom\/apps\/[^/]+\/(src\/instructions|agent)\//.test(rel)) return 'living:app-shipped'
  if (rel.startsWith('custom/.devin/')) return 'living:app-installed' // install-app copies here; derived
  if (rel === 'AGENTS.md' || rel === '.devin/instructions.md' || rel.startsWith('.devin/')) return 'living:repo'
  if (rel.startsWith('docs/agents/')) return 'living:repo'
  if (rel.startsWith('docs/articles/')) return 'living:narrative'
  if (rel.startsWith('docs/audit/')) return 'living:tooling'
  if (/^custom\/apps\/[^/]+\/docs\//.test(rel)) return 'living:app-shipped'
  if (rel.endsWith('/LICENSE.md') || rel === 'LICENSE.md') return 'legal'
  if (rel.endsWith('/README.md') || rel === 'README.md') return 'living:readme'
  if (rel.startsWith('docs/archive/')) return 'point-in-time:archive'
  if (rel.startsWith('docs/plans/')) return 'point-in-time:plan'
  return 'unknown'
}

/* ----------------------------- scanning ------------------------------ */

const CIL_PATTERNS = [/\bcil_\w+/g, /npm run mcp/g, /cil-legacy/g]
const FM_PRESENT = /^---\r?\n[\s\S]*?\r?\n---/

interface Row {
  rel: string
  cls: string
  lines: number
  last: string
  fm: string // 'yes' | 'no'
  fmKeys: string
  cil: string[]
  inbound: string[]
  body: string
}

const rows: Row[] = mdFiles.map((rel) => {
  const abs = path.join(ROOT, rel)
  const body = fs.existsSync(abs) ? fs.readFileSync(abs, 'utf8') : ''
  const fmBlock = body.match(FM_PRESENT)
  const fmKeys = fmBlock
    ? [...fmBlock[0].matchAll(/^([a-zA-Z_][\w-]*):/gm)].map((m) => m[1]).join(',')
    : ''
  const cil: string[] = []
  for (const p of CIL_PATTERNS)
    for (const m of body.matchAll(p)) if (!cil.includes(m[0])) cil.push(m[0])
  return {
    rel,
    cls: classify(rel),
    lines: body === '' ? 0 : body.split('\n').length,
    last: lastCommit.get(rel) ?? 'untracked',
    fm: fmBlock ? 'yes' : 'no',
    fmKeys,
    cil,
    inbound: [],
    body,
  }
})

// Inbound links: markdown link targets and backticked repo-relative paths.
const byRel = new Map(rows.map((r) => [r.rel, r]))
for (const r of rows) {
  const dir = path.dirname(r.rel)
  const targets = new Set<string>()
  for (const m of r.body.matchAll(/\[[^\]]*\]\(([^)\s]+)\)/g)) {
    const t = m[1].split('#')[0]
    if (!t || /^(https?:|mailto:|#)/.test(t)) continue
    const resolved = path.normalize(path.join(dir, t)).split(path.sep).join('/')
    if (byRel.has(resolved)) targets.add(resolved)
  }
  for (const m of r.body.matchAll(/`((?:docs|\.framework|\.devin|custom|scripts|AGENTS|README|PLAN|STRUCTURE|security-audit)[^`\s]*\.md)`/g)) {
    const t = m[1].replace(/[.,;:)]+$/, '')
    if (byRel.has(t)) targets.add(t)
  }
  for (const t of targets) byRel.get(t)!.inbound.push(r.rel)
}

/* ------------------------------ corpus -------------------------------- */

interface Chain {
  file: string
  kind: string
  heading: string
  text: string
  confirmed: string | null
}
const chains: Chain[] = []
const confirmedOf = (text: string): string | null => {
  const m = text.match(/\(confirmed[:\s]+([^)]+)\)/i) ?? text.match(/\(confirmed\s+([^)]+)\)/i)
  return m ? m[1].trim() : null
}
const section = (body: string, headingRe: RegExp): string | null => {
  const start = body.search(headingRe)
  if (start === -1) return null
  const rest = body.slice(start)
  const next = rest.slice(1).search(/^## /m)
  return next === -1 ? rest.trimEnd() : rest.slice(0, next + 1).trimEnd()
}

for (const r of rows) {
  const sec = section(r.body, /^## Problem it solves\s*$/m)
  if (sec && r.rel !== 'docs/plans/docs-skills-realignment.md') {
    chains.push({ file: r.rel, kind: 'problem-it-solves', heading: '## Problem it solves', text: sec, confirmed: confirmedOf(r.body) })
  }
  if (r.rel.startsWith('docs/articles/') && r.rel !== 'docs/articles/README.md') {
    const titleEnd = r.body.search(/^## /m)
    const lede = titleEnd === -1 ? r.body : r.body.slice(0, titleEnd)
    const fmStrip = lede.replace(FM_PRESENT, '').trim()
    const why = section(r.body, /^## The five whys\s*$/m)
    chains.push({
      file: r.rel,
      kind: 'article',
      heading: 'lede + ## The five whys',
      text: why ? `${fmStrip}\n\n${why}` : fmStrip,
      confirmed: confirmedOf(r.body),
    })
  }
  if (r.rel === 'docs/agents/epistemic-layering.md') {
    chains.push({ file: r.rel, kind: 'agent-doc', heading: '(whole file)', text: r.body.trim(), confirmed: confirmedOf(r.body) })
  }
}

const baselineDir = path.join(ROOT, 'docs/audit/baseline')
fs.mkdirSync(baselineDir, { recursive: true })
const corpusPath = path.join(baselineDir, `5whys-${VERSION}.json`)
fs.writeFileSync(
  corpusPath,
  JSON.stringify({ version: VERSION, commit: HEAD, generated: TODAY, chains }, null, 2) + '\n'
)

/* ------------------------------ report -------------------------------- */

const count = (pred: (r: Row) => boolean) => rows.filter(pred).length
const byClass = new Map<string, number>()
for (const r of rows) byClass.set(r.cls, (byClass.get(r.cls) ?? 0) + 1)

let out = `---
title: "Docs inventory — ${VERSION} baseline"
kind: report
class: point-in-time
describes: { npm_version: "${VERSION}", commit: "${HEAD}" }
generated: "${TODAY}"
generated_by: "npx tsx scripts/docs-inventory.mts ${VERSION}"
---

# Docs inventory — ${VERSION} baseline

Phase 0 artifact of \`docs/plans/docs-skills-realignment.md\`. Every \`.md\`
tracked by git (plus untracked non-ignored \`.md\`), classified per the plan's
§4.1 allowlist. Point-in-time: do not update in place; regenerate instead.

## Summary

- **${rows.length}** markdown files total
- **${count((r) => r.cls.startsWith('living'))}** living — **${count((r) => r.cls.startsWith('point-in-time'))}** point-in-time — **${count((r) => r.cls === 'unknown')}** unknown — **${count((r) => r.cls === 'fixture')}** fixture
- **${count((r) => r.fm === 'yes')}** with frontmatter
- **${count((r) => r.cil.length > 0)}** with CIL/retired-tool references
- 5-whys corpus: **${chains.length}** entries → \`baseline/5whys-${VERSION}.json\`

| Class | Files |
|---|---|
${[...byClass.entries()].sort().map(([c, n]) => `| ${c} | ${n} |`).join('\n')}

## Files

| File | Class | Lines | Last commit | FM | CIL hits | Linked from |
|---|---|---|---|---|---|---|
${rows
  .map((r) => {
    const inb = r.inbound.length
    const inbTxt = inb === 0 ? '—' : inb <= 4 ? r.inbound.map((x) => `\`${x}\``).join(', ') : `${inb} files`
    return `| \`${r.rel}\` | ${r.cls} | ${r.lines} | ${r.last} | ${r.fm}${r.fmKeys ? ` (${r.fmKeys})` : ''} | ${r.cil.join(', ') || '—'} | ${inbTxt} |`
  })
  .join('\n')}
`

const invPath = path.join(ROOT, 'docs/audit', `inventory-${VERSION}.md`)
fs.writeFileSync(invPath, out)
console.log(`wrote ${path.relative(ROOT, invPath)} (${rows.length} files)`)
console.log(`wrote ${path.relative(ROOT, corpusPath)} (${chains.length} chains)`)
