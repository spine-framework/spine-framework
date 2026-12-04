/**
 * Clean-room install check (Stage 1.6).
 *
 * Packs the local spine-framework + answer-once tarballs, scaffolds a fresh
 * project in an isolated directory via `spine-framework init`, installs the
 * app with `install-app --no-seed`, then asserts the shipped artifacts:
 * framework AGENTS block (incl. Decision records section), spine-* skills
 * (incl. spine-decision-capture), .framework/decisions/, and
 * custom/apps/answer-once/decisions/. Finally it edits an app-owned file and
 * verifies `update-app` aborts against the verified lockfile baseline.
 *
 * Read-only against the network beyond npm pack/install; no DB access.
 *
 * Usage: npx tsx scripts/cleanroom-check.ts [--dir /tmp/cleanroom] [--keep]
 *        [--skip-install]   (reuse an existing scaffold at --dir/proj)
 */
import { execSync, spawnSync } from 'node:child_process'
import {
  existsSync, mkdirSync, readdirSync, readFileSync, rmSync,
  appendFileSync, writeFileSync,
} from 'node:fs'
import { join, resolve, basename } from 'node:path'

const PROJECT_ROOT = resolve(new URL('..', import.meta.url).pathname)
const args = process.argv.slice(2)
const opt = (name: string, dflt: string) => {
  const i = args.indexOf(`--${name}`)
  return i >= 0 ? args[i + 1] : dflt
}
const flag = (name: string) => args.includes(`--${name}`)

const WORK = resolve(opt('dir', '/tmp/cleanroom'))
const PROJ = join(WORK, 'proj')
const PKGS = join(WORK, 'pkgs')
const KEEP = flag('keep')
const SKIP_INSTALL = flag('skip-install')

interface Check { name: string; ok: boolean; detail: string }
const checks: Check[] = []
const check = (name: string, ok: boolean, detail = '') =>
  checks.push({ name, ok, detail }) && console.log(`  ${ok ? '✓' : '✗'} ${name}${detail ? ` — ${detail}` : ''}`)

const run = (cmd: string, cwd: string, quiet = false): string =>
  execSync(cmd, { cwd, encoding: 'utf8', stdio: quiet ? 'pipe' : 'inherit', shell: '/bin/bash' }) ?? ''

const spawn = (cmd: string, cwd: string) =>
  spawnSync(cmd, { cwd, encoding: 'utf8', shell: '/bin/bash', timeout: 300_000 })

const globMd = (dir: string) =>
  existsSync(dir) ? readdirSync(dir).filter(f => f.endsWith('.md')) : []

function pack(dir: string): string {
  const out = run(`npm pack --pack-destination "${PKGS}"`, dir, true)
  const name = out.trim().split('\n').pop()!.trim()
  return join(PKGS, name)
}

let failed = false
const finish = () => {
  const bad = checks.filter(c => !c.ok)
  console.log(`\n${bad.length === 0 ? '✅' : '❌'} cleanroom-check: ${checks.length - bad.length}/${checks.length} passed`)
  for (const c of bad) console.log(`   FAIL ${c.name} — ${c.detail}`)
  console.log(`   workspace: ${WORK}${KEEP ? ' (kept)' : ''}`)
  process.exit(bad.length === 0 ? 0 : 1)
}

try {
  // ── 1. Pack framework + app tarballs ────────────────────────────────
  mkdirSync(PKGS, { recursive: true })
  if (existsSync(PROJ) && !SKIP_INSTALL) rmSync(PROJ, { recursive: true, force: true })

  console.log('\n1. Packing tarballs')
  const fwTgz = pack(PROJECT_ROOT)
  const aoTgz = pack(join(PROJECT_ROOT, 'custom/apps/answer-once'))
  console.log(`  framework: ${basename(fwTgz)}`)
  console.log(`  answer-once: ${basename(aoTgz)}`)

  if (!SKIP_INSTALL) {
    // ── 2. Scaffold a fresh project ───────────────────────────────────
    console.log('\n2. Scaffolding clean project')
    mkdirSync(PROJ, { recursive: true })
    run('npm init -y >/dev/null 2>&1', PROJ, true)
    run(`npm install "${fwTgz}" --save --no-audit --no-fund`, PROJ)
    run('npx spine-framework init .', PROJ)
    // init pins spine-framework@<ver>; re-point it at the local tarball so
    // the project under test is the artifact we just packed.
    const pkgPath = join(PROJ, 'package.json')
    const pkg = JSON.parse(readFileSync(pkgPath, 'utf8'))
    pkg.dependencies['spine-framework'] = `file:${fwTgz}`
    writeFileSync(pkgPath, JSON.stringify(pkg, null, 2) + '\n')
    run('npm install --no-audit --no-fund', PROJ)

    // ── 3. Install the app (files only — no DB in the clean room) ─────
    console.log('\n3. install-app --no-seed')
    run(`npx spine-framework install-app "${aoTgz}" --no-seed`, PROJ)
  }

  // ── 4. Artifact assertions ──────────────────────────────────────────
  console.log('\n4. Assertions')

  const agents = existsSync(join(PROJ, 'AGENTS.md')) ? readFileSync(join(PROJ, 'AGENTS.md'), 'utf8') : ''
  check('AGENTS.md framework block', agents.includes('spine-framework:begin'), 'missing spine-framework:begin marker')
  check('AGENTS.md Decision records section', /## Decision records/.test(agents), 'missing "## Decision records"')

  const skillsDir = join(PROJ, '.devin/skills')
  const skills = existsSync(skillsDir) ? readdirSync(skillsDir).filter(d => d.startsWith('spine-')) : []
  check('spine-* skills installed', skills.length >= 14, `found ${skills.length}`)
  check('spine-decision-capture skill', skills.includes('spine-decision-capture'), 'not in .devin/skills')

  const fwDecisions = globMd(join(PROJ, '.framework/decisions'))
  check('.framework/decisions populated', fwDecisions.length >= 8, `found ${fwDecisions.length}`)

  const aoDecisions = globMd(join(PROJ, 'custom/apps/answer-once/decisions'))
  check('answer-once decisions populated', aoDecisions.length >= 1, `found ${aoDecisions.length}`)

  check('answer-once app files', existsSync(join(PROJ, 'custom/apps/answer-once/manifest.json')), 'manifest.json missing')

  // ── 5. update-app guard: local edit must abort ──────────────────────
  console.log('\n5. update-app guard (local edit → abort)')
  const victim = join(PROJ, 'custom/apps/answer-once/index.tsx')
  if (!existsSync(victim)) {
    check('guard: editable file present', false, 'custom/apps/answer-once/index.tsx missing')
  } else {
    appendFileSync(victim, '\n// cleanroom local edit\n')
    const res = spawn(`npx spine-framework update-app "${aoTgz}"`, PROJ)
    const out = `${res.stdout ?? ''}${res.stderr ?? ''}`
    check('guard: update-app aborted', res.status !== 0, `exit ${res.status}`)
    const named = /index\.tsx/.test(out) || /baseline/i.test(out) || /modified/i.test(out)
    check('guard: abort names baseline or modified file', named, out.trim().split('\n').slice(-4).join(' | ').slice(0, 400))
  }

  if (!KEEP) console.log(`\n(cleanroom kept at ${WORK} — pass --dir to relocate)`)
} catch (err: any) {
  console.error(`\n❌ cleanroom-check crashed: ${err.message}`)
  process.exit(2)
}
finish()
