/**
 * docs-common.mts — shared helpers for the docs tooling
 * (docs-inventory, docs-lint, docs-release-check, docs-retention-check).
 */
import * as fs from 'node:fs'
import * as path from 'node:path'
import { execSync } from 'node:child_process'

/** All repo .md files: tracked plus untracked, non-ignored. */
export function mdFiles(root: string): string[] {
  const ls = (args: string) =>
    execSync(`git ls-files ${args}`, { cwd: root }).toString().split('\n').filter(Boolean)
  return [...ls("'*.md'"), ...ls("--others --exclude-standard '*.md'")].sort()
}

/** Map a repo-relative path to its allowlist class (plan §4.1). */
export function classify(rel: string): string {
  if (rel.startsWith('.fixtures/')) return 'fixture'
  if (rel.startsWith('node_modules/')) return 'vendored'
  if (rel.startsWith('.framework/src/instructions/')) return 'living:shipped-book'
  if (rel.startsWith('.framework/templates/agent/')) return 'living:shipped-template'
  if (/^\.framework\/decisions\//.test(rel) || /^custom\/decisions\//.test(rel)) return 'living:decision'
  if (/^custom\/apps\/[^/]+\/decisions\//.test(rel)) return 'living:decision'
  if (/^custom\/apps\/[^/]+\/(src\/instructions|agent)\//.test(rel)) return 'living:app-shipped'
  if (rel.startsWith('custom/.devin/')) return 'living:app-installed'
  if (/^custom\/apps\/[^/]+\/docs\//.test(rel)) return 'living:app-shipped'
  if (rel === 'AGENTS.md' || rel === '.devin/instructions.md' || rel.startsWith('.devin/')) return 'living:repo'
  if (rel.startsWith('docs/agents/')) return 'living:repo'
  if (rel.startsWith('docs/articles/')) return 'living:narrative'
  if (rel.startsWith('docs/audit/')) return 'living:tooling'
  if (rel.endsWith('/LICENSE.md') || rel === 'LICENSE.md') return 'legal'
  if (rel.startsWith('docs/archive/')) return 'point-in-time:archive'
  if (rel.startsWith('docs/plans/')) return 'point-in-time:plan'
  if (rel.endsWith('/README.md') || rel === 'README.md') return 'living:readme'
  return 'unknown'
}

export type Fm = Record<string, string | string[] | Record<string, string[]>>

/**
 * Minimal YAML-frontmatter parser. Handles `key: scalar`, `key:` + `- item`
 * lists, `key: [a, b]` inline lists, and one level of nesting for
 * `depends_on:`-style `key:` + subkey lists.
 */
export function parseFm(src: string): { fm: Fm | null; body: string } {
  if (!src.startsWith('---')) return { fm: null, body: src }
  const end = src.indexOf('\n---', 3)
  if (end === -1) return { fm: null, body: src }
  const fm: Fm = {}
  let key: string | null = null
  let subkey: string | null = null
  const push = (v: string) => {
    v = v.trim().replace(/^['"]|['"]$/g, '')
    if (!v) return
    if (key && subkey) ((fm[key] as Record<string, string[]>)[subkey] ??= []).push(v)
    else if (key) {
      if (!Array.isArray(fm[key])) fm[key] = []
      ;(fm[key] as string[]).push(v)
    }
  }
  for (const line of src.slice(3, end).split('\n')) {
    const sub = line.match(/^\s{2,}(\w[\w-]*):\s*(.*)$/)
    const item = line.match(/^\s+-\s+(.+)$/)
    const kv = line.match(/^(\w[\w-]*):\s*(.*)$/)
    if (item && (key || subkey)) { push(item[1]); continue }
    if (sub && key) {
      const v = sub[2].trim()
      if (v === '') {
        if (typeof fm[key] !== 'object' || Array.isArray(fm[key])) fm[key] = {}
        ;(fm[key] as Record<string, string[]>)[sub[1]] ??= []
        subkey = sub[1]
      } else {
        ;((fm[key] as Record<string, string[]>)[sub[1]] ??= []).push(v.replace(/^['"]|['"]$/g, ''))
        subkey = null
      }
      continue
    }
    if (kv) {
      const v = kv[2].trim()
      key = kv[1]; subkey = null
      if (v === '') { fm[key] = []; continue }
      fm[key] = v.startsWith('[')
        ? v.replace(/^\[|\]$/g, '').split(',').map((s) => s.trim().replace(/^['"]|['"]$/g, '')).filter(Boolean)
        : v.replace(/^['"]|['"]$/g, '')
      continue
    }
  }
  return { fm, body: src.slice(end + 4) }
}

export const fmList = (fm: Fm | null, k: string): string[] =>
  fm && Array.isArray(fm[k]) ? (fm[k] as string[]) : []

export const fmStr = (fm: Fm | null, k: string): string =>
  fm && typeof fm[k] === 'string' ? (fm[k] as string) : ''

const ROOTED_RE = /^(?:\.framework\/|\.devin\/|custom\/|docs\/|scripts\/|config\/|integrations\/|public\/|bin\/|netlify\.toml$|package\.json$|AGENTS\.md$|README\.md$|PLAN\.md$|STRUCTURE\.md$)/

/** True for repo-rooted paths (`.framework/x`, `custom/y`, `AGENTS.md`). */
export const isRooted = (p: string) => ROOTED_RE.test(p)

/** Repo paths referenced inside markdown, tagged by resolution rule. */
export function* citedPaths(src: string): Generator<{ target: string; rooted: boolean }> {
  for (const m of src.matchAll(/\[[^\]]*\]\(([^)\s]+)\)/g)) {
    const t = m[1].split('#')[0]
    // only check targets that look like paths (contain '/' or end .md) — bare tokens are anchors/words
    if (t && !/^(https?:|mailto:|#)/.test(t) && (t.includes('/') || t.endsWith('.md'))) {
      yield { target: t, rooted: isRooted(t) }
    }
  }
  for (const m of src.matchAll(/`((?:\.framework|\.devin|custom|docs|scripts|config|integrations|public|bin)\/[^`\s]+|(?:netlify\.toml|package\.json|AGENTS\.md|README\.md|PLAN\.md|STRUCTURE\.md))`/g)) {
    yield { target: m[1].replace(/:\d+(-\d+)?(,\d+(-\d+)?)*$/, '').replace(/[.,;:)]+$/, ''), rooted: true }
  }
}

export const isPlaceholder = (p: string) => /[*<{}]/.test(p) || p.endsWith('...')
