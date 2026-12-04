// release-provenance — write a committed release record tying a published
// artifact back to its source commit, integrity manifest, and observed
// registry/deploy evidence. Answers "what was delivered and what verified
// it" — distinct from "the checks exist" or "the checks passed locally".
//
// Run AFTER npm publish + deploys, then commit releases/:
//   npx tsx scripts/release-provenance.ts --pkg-dir .
//   npx tsx scripts/release-provenance.ts --pkg-dir custom/apps/answer-once
//
// Evidence labels follow the plan convention: observed = read from the
// registry/tree now; source = derived from the repo; asserted = supplied by
// the caller (the release process).

import { execFileSync } from 'node:child_process'
import fs from 'node:fs'
import path from 'node:path'
import { fileURLToPath, pathToFileURL } from 'node:url'

const REPO_ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..')

interface Provenance {
  format_version: 1
  package: string
  version: string
  source_commit: string
  tree_digest: string | null
  recorded_at: string
  checks: Record<string, { result: string; evidence: 'observed' | 'source' | 'asserted' }>
  artifacts: Array<{ channel: string; name: string; version: string; integrity?: string; shasum?: string; evidence: string }>
  deploys: Array<{ site: string; deploy_id: string; commit_ref: string | null; state: string; evidence: string }>
  notes: string[]
}

function arg(args: string[], name: string): string | undefined {
  const i = args.indexOf(name)
  return i >= 0 ? args[i + 1] : undefined
}

function git(args: string[], cwd: string): string {
  return execFileSync('git', args, { cwd, encoding: 'utf8' }).trim()
}

export function main(argv: string[]): number {
  const pkgDir = arg(argv, '--pkg-dir') ?? '.'
  const pkg = JSON.parse(fs.readFileSync(path.join(REPO_ROOT, pkgDir, 'package.json'), 'utf8'))
  const name = arg(argv, '--package') ?? pkg.name
  const version = arg(argv, '--version') ?? pkg.version
  const commit = arg(argv, '--commit') ?? git(['rev-parse', 'HEAD'], REPO_ROOT)

  const checks: Provenance['checks'] = {}
  // Observed: the frozen manifest actually verifies against this tree, now.
  try {
    execFileSync('npm', ['run', 'verify', '--silent'], { cwd: REPO_ROOT, stdio: ['ignore', 'pipe', 'pipe'] })
    checks['integrity_verify'] = { result: 'pass', evidence: 'observed' }
  } catch {
    checks['integrity_verify'] = { result: 'fail', evidence: 'observed' }
  }
  // Asserted: the full gate ran earlier in the release flow.
  checks['release_gate'] = { result: arg(argv, '--gate') ?? 'asserted-passed', evidence: 'asserted' }

  let treeDigest: string | null = null
  try {
    treeDigest = JSON.parse(fs.readFileSync(path.join(REPO_ROOT, '.spine-manifest.json'), 'utf8')).tree_digest ?? null
  } catch {}

  // Observed: what the registry actually holds for this version.
  const artifacts: Provenance['artifacts'] = []
  try {
    const view = JSON.parse(execFileSync('npm', ['view', `${name}@${version}`, 'dist', '--json'],
      { encoding: 'utf8' }))
    artifacts.push({ channel: 'npm', name, version, integrity: view.integrity, shasum: view.shasum, evidence: 'observed' })
  } catch (e: any) {
    artifacts.push({ channel: 'npm', name, version, evidence: `observed-failed: ${e.message?.slice(0, 200)}` })
  }

  const deploys: Provenance['deploys'] = []
  // --deploy <site_id>[:<site_name>] may repeat; each polls the latest deploy.
  const deployArgs = argv.flatMap((a, i) => (a === '--deploy' ? [argv[i + 1]] : []))
  for (const d of deployArgs) {
    const [siteId, siteName] = d.split(':')
    try {
      const out = execFileSync('netlify', ['api', 'listSiteDeploys', '--data',
        JSON.stringify({ site_id: siteId, per_page: '1' })], { encoding: 'utf8', timeout: 120000 })
      const latest = JSON.parse(out)[0]
      deploys.push({
        site: siteName ?? siteId,
        deploy_id: latest.id,
        commit_ref: latest.commit_ref ?? null,
        state: latest.state,
        evidence: 'observed',
      })
    } catch (e: any) {
      deploys.push({ site: siteName ?? siteId, deploy_id: '', commit_ref: null, state: `observed-failed: ${e.message?.slice(0, 120)}`, evidence: 'observed' })
    }
  }

  const provenance: Provenance = {
    format_version: 1,
    package: name,
    version,
    source_commit: commit,
    tree_digest: treeDigest,
    recorded_at: new Date().toISOString(),
    checks,
    artifacts,
    deploys,
    notes: (argv.flatMap((a, i) => (a === '--note' ? [argv[i + 1]] : []))),
  }

  const outDir = path.join(REPO_ROOT, 'releases')
  fs.mkdirSync(outDir, { recursive: true })
  const base = name.replace(/^@[^/]+\//, '').replace(/[^a-z0-9-]/g, '-')
  const outFile = path.join(outDir, `${base}-${version}.json`)
  fs.writeFileSync(outFile, JSON.stringify(provenance, null, 2) + '\n')
  console.log(`✅ wrote ${path.relative(REPO_ROOT, outFile)}`)
  return checks['integrity_verify'].result === 'pass' ? 0 : 1
}

if (process.argv[1] && import.meta.url === pathToFileURL(path.resolve(process.argv[1])).href) {
  process.exit(main(process.argv.slice(2)))
}
