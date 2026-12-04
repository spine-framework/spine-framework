#!/usr/bin/env tsx
/**
 * docs-retention-check.mts — D6 regression check.
 *
 * Asserts every 5-whys chain in the baseline corpus
 * (docs/audit/baseline/5whys-<version>.json) still exists. Each chain entry:
 *
 *   file         original location
 *   text         the chain body, captured at the baseline commit
 *   moved_to?    recorded destination(s) after a P3 migration — searched
 *                instead of `file`
 *   edited_text? recorded post-migration text — checked instead of `text`
 *                when the chain was deliberately edited during the move
 *
 * A chain that is neither at `file` nor at a recorded `moved_to` fails.
 * The corpus itself is the record of moves/edits — silent loss is what fails.
 *
 * Usage: npx tsx scripts/docs-retention-check.mts [--corpus <path>] [--quiet]
 */
import * as fs from 'node:fs'
import * as path from 'node:path'
import { fileURLToPath } from 'node:url'

const SCRIPT_DIR = path.dirname(fileURLToPath(import.meta.url))
const ROOT = path.resolve(SCRIPT_DIR, '..')
const corpusIdx = process.argv.indexOf('--corpus')
const QUIET = process.argv.includes('--quiet')

const corpusPath =
  corpusIdx !== -1
    ? path.resolve(process.argv[corpusIdx + 1])
    : fs
        .readdirSync(path.join(ROOT, 'docs/audit/baseline'))
        .filter((f) => /^5whys-.*\.json$/.test(f))
        .sort()
        .map((f) => path.join(ROOT, 'docs/audit/baseline', f))
        .pop()!

interface Chain {
  file: string
  kind: string
  heading: string
  text: string
  moved_to?: string | string[]
  edited_text?: string
}

const corpus = JSON.parse(fs.readFileSync(corpusPath, 'utf8'))
const chains: Chain[] = corpus.chains ?? []

const fileCache = new Map<string, string>()
const read = (rel: string): string | null => {
  if (!fileCache.has(rel)) {
    const abs = path.join(ROOT, rel)
    fileCache.set(rel, fs.existsSync(abs) ? fs.readFileSync(abs, 'utf8') : '')
  }
  return fileCache.get(rel) || null
}

const missing: { file: string; heading: string }[] = []
let present = 0

for (const c of chains) {
  const want = c.edited_text ?? c.text
  const destinations = c.moved_to ? [c.moved_to].flat() : [c.file]
  if (destinations.some((d) => read(d)?.includes(want))) {
    present++
    if (!QUIET) console.log(`PASS  ${destinations.join(', ')}  ${c.heading}`)
  } else {
    missing.push({ file: c.file, heading: c.heading })
    console.log(`FAIL  ${c.file}  ${c.heading} — chain not found at ${destinations.join(' or ')}`)
  }
}

console.log(`\n${present}/${chains.length} chains present — ${missing.length} missing`)
process.exit(missing.length ? 1 : 0)
