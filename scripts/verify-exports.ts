#!/usr/bin/env tsx
// verify-exports — monorepo-only consequence check (evidence: source).
//
// For every custom/apps/<slug> with a standalone.config.json:
//   1. export the standalone tree to a temp dir (scripts/export-standalone.ts)
//   2. symlink the monorepo node_modules into the export
//   3. run the export's own scripts/assemble-functions.sh
//   4. esbuild --bundle every .assembled/netlify/functions/*.ts entry point
//   5. fail with a list of app → function → unresolved import
//
// Catches the failure mode where a shipped export references modules that are
// not part of its function set (e.g. a _shared import map entry) — the repo
// build stays green while the customer's Netlify deploy fails.

import { execFileSync } from 'node:child_process'
import fs from 'node:fs'
import os from 'node:os'
import path from 'node:path'
import { fileURLToPath, pathToFileURL } from 'node:url'
import * as esbuild from 'esbuild'
import { netlifyBundlerConfig } from '../.framework/cli/lib/netlify-bundler.ts'

const REPO_ROOT = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '..')
const TSX = path.join(REPO_ROOT, 'node_modules', '.bin', 'tsx')

interface AppFailure {
  app: string
  step: 'export' | 'assemble' | 'bundle'
  problems: Map<string, string[]> // function basename → error texts
}

function fail(msg: string): never {
  console.error(`❌ verify:exports: ${msg}`)
  process.exit(1)
}

async function main(): Promise<void> {
  const appsDir = path.join(REPO_ROOT, 'custom', 'apps')
  const apps = fs.readdirSync(appsDir, { withFileTypes: true })
    .filter(d => d.isDirectory() && fs.existsSync(path.join(appsDir, d.name, 'standalone.config.json')))
    .map(d => d.name)
    .sort()

  if (apps.length === 0) {
    console.log('verify:exports — no standalone apps found (custom/apps/*/standalone.config.json)')
    return
  }

  if (!fs.existsSync(TSX)) fail(`tsx not found at ${TSX} — run 'npm install' first`)

  console.log(`\nverify:exports — ${apps.length} standalone app(s): ${apps.join(', ')}\n`)

  const failures: AppFailure[] = []
  const tmpRoot = fs.mkdtempSync(path.join(os.tmpdir(), 'spine-verify-exports-'))

  try {
    for (const app of apps) {
      const outDir = path.join(tmpRoot, app)

      // 1. Export the standalone tree.
      try {
        execFileSync(TSX, [
          path.join(REPO_ROOT, 'scripts', 'export-standalone.ts'),
          '--app', app, '--output', outDir,
        ], { cwd: REPO_ROOT, stdio: ['ignore', 'inherit', 'pipe'] })
      } catch (err: any) {
        failures.push({
          app, step: 'export',
          problems: new Map([['(export)', [String(err.stderr ?? err.message)].slice(0, 2000)]]),
        })
        continue
      }

      // 2. Give the export resolvable node_modules without copying them.
      fs.symlinkSync(path.join(REPO_ROOT, 'node_modules'), path.join(outDir, 'node_modules'), 'junction')

      // 3. Assemble functions using the exported script — the same one the
      //    customer runs, so we test what ships.
      try {
        execFileSync('bash', [path.join(outDir, 'scripts', 'assemble-functions.sh')], {
          cwd: outDir, stdio: ['ignore', 'inherit', 'pipe'],
        })
      } catch (err: any) {
        failures.push({
          app, step: 'assemble',
          problems: new Map([['(assemble)', [String(err.stderr ?? err.message)].slice(0, 2000)]]),
        })
        continue
      }

      // 4. Bundle every function entry point like Netlify does — bundler and
      // externals come from the export's own generated netlify.toml, so the
      // simulation tracks the deployed config instead of a hardcoded copy.
      const { bundler, externals } = netlifyBundlerConfig(
        fs.readFileSync(path.join(outDir, 'netlify.toml'), 'utf8'))
      if (bundler && bundler !== 'esbuild') {
        console.warn(`  ⚠ ${app}: netlify.toml sets node_bundler="${bundler}" — esbuild simulation may not represent the deploy bundler`)
      }
      const fnDir = path.join(outDir, '.assembled', 'netlify', 'functions')
      const entries = fs.readdirSync(fnDir)
        .filter(f => f.endsWith('.ts'))
        .map(f => path.join(fnDir, f))
        .sort()

      try {
        await esbuild.build({
          entryPoints: entries,
          bundle: true,
          platform: 'node',
          format: 'cjs',
          external: externals,
          write: false,
          outdir: path.join(tmpRoot, 'out', app),
          logLevel: 'silent',
        })
        console.log(`  ✓ ${app}: exported, assembled, ${entries.length} function(s) bundled clean`)
      } catch (err: any) {
        const problems = new Map<string, string[]>()
        for (const e of err.errors ?? []) {
          const file = e.location?.file ? path.basename(e.location.file) : '(build)'
          const list = problems.get(file) ?? []
          list.push(e.text)
          problems.set(file, list)
        }
        if (problems.size === 0) problems.set('(build)', [String(err.message ?? err)])
        failures.push({ app, step: 'bundle', problems })
        console.log(`  ✗ ${app}: ${[...problems.values()].flat().length} bundling error(s)`)
      }
    }
  } finally {
    fs.rmSync(tmpRoot, { recursive: true, force: true })
  }

  if (failures.length > 0) {
    console.error('\n❌ verify:exports FAILED\n')
    for (const f of failures) {
      for (const [fn, texts] of f.problems) {
        console.error(`  ${f.app} → ${fn}`)
        for (const t of texts) console.error(`    ${t}`)
      }
      console.error('')
    }
    process.exit(1)
  }

  console.log('\n✅ verify:exports passed\n')
}

if (process.argv[1] && import.meta.url === pathToFileURL(path.resolve(process.argv[1])).href) {
  main().catch(err => { console.error(err); process.exit(1) })
}
