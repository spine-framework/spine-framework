#!/usr/bin/env tsx
/**
 * docs-release-check.mts — release-time docs/skills gate (D3/D4).
 *
 * Modes:
 *   (default)            D3 anchor check: every living doc's `verified_against`
 *                        resolves and is an ancestor of HEAD.
 *   --affected B..H      Map files changed in base..head through each living
 *                        doc's `source_files` and each skill's
 *                        `depends_on.files`. A doc is stale when a cited source
 *                        changed and `verified_against` does not descend from
 *                        the commit that changed it (i.e. not re-verified).
 *                        A skill is stale when a cited file changed but the
 *                        skill itself was not touched in the range.
 *   --manifest VERSION   D4: write docs-manifest.json — every shipped doc and
 *                        skill stamped with the release version and commit.
 *
 * --fail makes stale --affected results exit 1 (report mode is the default,
 * matching the first-rc ratchet in plan §5.3).
 *
 * Usage:
 *   npx tsx scripts/docs-release-check.mts [--affected A..B] [--manifest V] [--fail]
 */
import * as fs from 'node:fs'
import * as path from 'node:path'
import { execSync } from 'node:child_process'
import { fileURLToPath } from 'node:url'
import { mdFiles, classify, parseFm, fmList, fmStr } from './lib/docs-common.mts'

const SCRIPT_DIR = path.dirname(fileURLToPath(import.meta.url))
const ROOT = path.resolve(SCRIPT_DIR, '..')
const FAIL = process.argv.includes('--fail')
const SHIPPED = (c: string) =>
  c.startsWith('living:shipped') || c === 'living:app-shipped'

const git = (args: string) => execSync(`git ${args}`, { cwd: ROOT }).toString().trim()

interface Doc {
  file: string
  cls: string
  isSkill: boolean
  verifiedAgainst: string
  cited: string[] // source_files ∪ depends_on.files
}
const docs: Doc[] = []
for (const rel of mdFiles(ROOT)) {
  const cls = classify(rel)
  if (!cls.startsWith('living')) continue
  const { fm } = parseFm(fs.readFileSync(path.join(ROOT, rel), 'utf8'))
  if (!fm) continue
  const dep = (fm.depends_on ?? {}) as Record<string, string[]>
  docs.push({
    file: rel,
    cls,
    isSkill: rel.endsWith('SKILL.md'),
    verifiedAgainst: fmStr(fm, 'verified_against'),
    cited: [...fmList(fm, 'source_files'), ...(dep.files ?? [])],
  })
}

const isAncestor = (a: string, b: string) => {
  try { execSync(`git merge-base --is-ancestor ${a} ${b}`, { cwd: ROOT }); return true } catch { return false }
}

let failures = 0

/* ---- default mode: D3 ancestor check ---- */
if (!process.argv.includes('--affected') && !process.argv.includes('--manifest')) {
  let ok = 0
  const bad: string[] = []
  for (const d of docs) {
    if (d.isSkill || !d.verifiedAgainst) continue // lint owns missing fm
    if (isAncestor(d.verifiedAgainst, 'HEAD')) ok++
    else bad.push(`${d.file} — verified_against ${d.verifiedAgainst} is not an ancestor of HEAD`)
  }
  for (const b of bad) console.log(`STALE ${b}`)
  console.log(`\nD3: ${ok} living docs anchored to ancestors of HEAD, ${bad.length} stale`)
  failures = bad.length
}

/* ---- --affected B..H ---- */
const affIdx = process.argv.indexOf('--affected')
if (affIdx !== -1) {
  const range = process.argv[affIdx + 1]
  const [base, head] = range.includes('..') ? range.split('..') : [range, 'HEAD']
  const changed = git(`diff --name-only ${base}..${head}`).split('\n').filter(Boolean)
  const changedSet = new Set(changed)
  const hitBy = (cited: string, self: string) => {
    const c = cited.replace(/\/+$/, '')
    if (changedSet.has(c)) return true
    // a cited directory covers every changed file beneath it — except the
    // doc itself: a doc's own edit cannot make it stale.
    return fs.existsSync(path.join(ROOT, c)) && fs.statSync(path.join(ROOT, c)).isDirectory()
      ? changed.some((f) => f !== self && f.startsWith(c + '/'))
      : false
  }

  const stale: string[] = []
  const affected: string[] = []
  for (const d of docs) {
    const hit = d.cited.filter((c) => hitBy(c, d.file))
    if (!hit.length) continue
    affected.push(`${d.file}  (cites: ${hit.join(', ')})`)
    if (d.isSkill) {
      if (!changedSet.has(d.file)) stale.push(`${d.file} — cited files changed; skill not touched in range`)
      continue
    }
    if (!d.verifiedAgainst) { stale.push(`${d.file} — no verified_against`); continue }
    for (const c of hit) {
      // exclude the doc itself: its own edit must not count as a source change
      const lastCommit = git(`log -1 --format=%H ${base}..${head} -- "${c}" ":(exclude)${d.file}"`)
      if (lastCommit && !isAncestor(lastCommit, d.verifiedAgainst)) {
        stale.push(`${d.file} — ${c} changed at ${lastCommit.slice(0, 7)} after verified_against ${d.verifiedAgainst.slice(0, 7)}`)
        break
      }
    }
  }
  console.log(`--affected ${range}: ${changed.length} files changed, ${affected.length} docs/skills cite them`)
  for (const a of affected) console.log(`  affected  ${a}`)
  for (const s of stale) console.log(`  STALE     ${s}`)
  if (stale.length) failures = stale.length
}

/* ---- --manifest VERSION ---- */
const manIdx = process.argv.indexOf('--manifest')
if (manIdx !== -1) {
  const version = process.argv[manIdx + 1]
  const files = docs
    .filter((d) => SHIPPED(d.cls))
    .map((d) => ({ path: d.file, class: d.cls, ...(d.verifiedAgainst ? { verified_against: d.verifiedAgainst } : {}) }))
    .sort((a, b) => a.path.localeCompare(b.path))
  const out = { version, commit: git('rev-parse HEAD'), generated: new Date().toISOString().slice(0, 10), files }
  fs.writeFileSync(path.join(ROOT, 'docs-manifest.json'), JSON.stringify(out, null, 2) + '\n')
  console.log(`docs-manifest.json: ${files.length} shipped docs/skills stamped ${version}`)
}

process.exit(FAIL && failures ? 1 : 0)
