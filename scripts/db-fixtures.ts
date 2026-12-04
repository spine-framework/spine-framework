// Stage 2.0 — database fixture harness (monorepo-only; not shipped).
//
// Boots a local Supabase stack in Docker (.fixtures/ scratch workdir, ports
// 5542x/5543x so it cannot collide with a developer's own `supabase start`),
// builds three fixture databases, and asserts the migration/seed/tool-compat
// invariants Stage 2 retirement depends on:
//
//   F1  fresh install      — HEAD migrations + seeds on an empty database
//   F2  upgrade            — released 0.5.5 / AO 0.2.10 tree (commit d02d4a0)
//                            migrated + seeded, then HEAD pending migrations
//                            + re-seed applied on top
//   F2b upgrade            — same, from 0.5.3 / AO 0.2.8 (commit 577fbd5)
//
// Every result is recorded as evidence: "fixture" — a fixture database proves
// fixture behavior only; it is not observed evidence about any deployed
// project. Report: .fixtures/report.json.
//
// Usage:  npx tsx scripts/db-fixtures.ts [--only F1|F2|F2b] [--keep-stack]
//         npm run db:fixtures

import { execFileSync, execSync } from 'node:child_process'
import { existsSync, mkdirSync, readdirSync, readFileSync, rmSync, writeFileSync, cpSync } from 'node:fs'
import { join, resolve } from 'node:path'
import pg from 'pg'
import { collectMigrations, runMigrations, splitSqlStatements } from '../.framework/cli/commands/migrate.ts'
import { seedApp } from '../.framework/cli/commands/install-app.ts'
import { runPreflight } from '../.framework/cli/lib/migrate-preflight.ts'

const ROOT = resolve(import.meta.dirname, '..')
const FIXTURES = join(ROOT, '.fixtures')
const REPORT_PATH = join(FIXTURES, 'report.json')

// Live applications under active development. cortex/portal/workbench were
// sunset in 0019 — see custom/migrations/071_sunset_apps_soft_off.sql.
const FIVE_APPS = ['answer-once', 'demo'] as const

interface FixtureDef {
  name: string
  /** Commit whose tree is the upgrade baseline; null = fresh install. */
  baselineCommit: string | null
  baselineLabel: string
  /** 'git' = source tree at a commit; 'pkg' = the actual published npm tarballs. */
  baselineSource?: 'git' | 'pkg'
  /** For pkg baselines: framework and AO package versions. */
  pkgs?: { framework: string; answerOnce: string }
  /** Documented defects the baseline is EXPECTED to reproduce — records pass
   *  when the failure appears, fail when it doesn't. */
  expectedDefect?: string
  /** Model a partial/failed historical install: apply recorded customer
   *  workarounds so the baseline seed gets partway before failing. */
  dirtySeed?: string
  /** After the (dirty) baseline, overlay the HEAD AO tarball and re-run the
   *  *baseline* framework's seedApp — the customer recovery path for 0.2.11. */
  upgradePkg?: boolean
  /** With upgradePkg: also overlay the HEAD framework tarball's .framework/
   *  first and apply its migrations, then seed the upgraded AO with the
   *  *upgraded* framework's seedApp — the supported version-upgrade path. */
  upgradeFramework?: boolean
  /** Seed-first ordering check: apply framework migrations, seed the app's
   *  types only (creating global kind,slug rows), THEN apply custom
   *  migrations. Reproduces the ordering that broke 065 — guards must skip
   *  rows the seed already created. */
  seedFirst?: boolean
}

const FIXTURE_DEFS: FixtureDef[] = [
  { name: 'F1',  baselineCommit: null,       baselineLabel: 'fresh' },
  { name: 'F2',  baselineCommit: 'd02d4a0',  baselineLabel: 'spine 0.5.5 / answer-once 0.2.10 (source)' },
  { name: 'F2b', baselineCommit: '577fbd5',  baselineLabel: 'spine 0.5.3 / answer-once 0.2.8 (source)' },
  // Published-artifact fixtures — the tarballs a customer actually installs.
  // 0.2.10 and 0.2.8 ship the manifest-version drift, so their seed is
  // *expected* to fail; the defect is recorded, not hidden.
  { name: 'F2-pkg',  baselineCommit: null, baselineSource: 'pkg', pkgs: { framework: '0.5.5', answerOnce: '0.2.10' }, expectedDefect: 'manifest/package version mismatch + decisions/ allowlist', baselineLabel: 'published spine 0.5.5 + AO 0.2.10 tarballs' },
  { name: 'F2b-pkg', baselineCommit: null, baselineSource: 'pkg', pkgs: { framework: '0.5.3', answerOnce: '0.2.8' }, expectedDefect: 'manifest/package version mismatch + emails/ allowlist', baselineLabel: 'published spine 0.5.3 + AO 0.2.8 tarballs' },
  // Candidate: HEAD's AO packed on the fly and installed onto the published
  // framework 0.5.5 — what a 0.5.5 customer would hit installing the next AO.
  { name: 'P-cand', baselineCommit: null, baselineSource: 'pkg', pkgs: { framework: '0.5.5', answerOnce: 'HEAD' }, expectedDefect: 'decisions/ rejected by <=0.5.x validator — below 0.3.0 peer floor', baselineLabel: 'published spine 0.5.5 + HEAD AO tarball (below 0.3.0 peer floor)' },
  // Peer-range floor tests — AO 0.3.0 declares spine-framework >=0.6.0 <0.7.0;
  // every published 0.5.x framework rejects the tarball's decisions/ dir.
  { name: 'P-cand-0.4.4', baselineCommit: null, baselineSource: 'pkg', pkgs: { framework: '0.4.4', answerOnce: 'HEAD' }, expectedDefect: 'agent/+installer/ rejected by 0.4.x validator — below peer floor', baselineLabel: 'published spine 0.4.4 + HEAD AO tarball (peer floor — documented unsupported)' },
  { name: 'P-cand-0.5.0', baselineCommit: null, baselineSource: 'pkg', pkgs: { framework: '0.5.0', answerOnce: 'HEAD' }, expectedDefect: 'decisions/ rejected by <=0.5.x validator — below 0.3.0 peer floor', baselineLabel: 'published spine 0.5.0 + HEAD AO tarball (below 0.3.0 peer floor)' },
  { name: 'P-cand-0.5.1', baselineCommit: null, baselineSource: 'pkg', pkgs: { framework: '0.5.1', answerOnce: 'HEAD' }, expectedDefect: 'decisions/ rejected by <=0.5.x validator — below 0.3.0 peer floor', baselineLabel: 'published spine 0.5.1 + HEAD AO tarball (below 0.3.0 peer floor)' },
  { name: 'P-cand-0.5.2', baselineCommit: null, baselineSource: 'pkg', pkgs: { framework: '0.5.2', answerOnce: 'HEAD' }, expectedDefect: 'decisions/ rejected by <=0.5.x validator — below 0.3.0 peer floor', baselineLabel: 'published spine 0.5.2 + HEAD AO tarball (below 0.3.0 peer floor)' },
  { name: 'P-cand-0.5.3', baselineCommit: null, baselineSource: 'pkg', pkgs: { framework: '0.5.3', answerOnce: 'HEAD' }, expectedDefect: 'decisions/ rejected by <=0.5.x validator — below 0.3.0 peer floor', baselineLabel: 'published spine 0.5.3 + HEAD AO tarball (below 0.3.0 peer floor)' },
  { name: 'P-cand-0.5.4', baselineCommit: null, baselineSource: 'pkg', pkgs: { framework: '0.5.4', answerOnce: 'HEAD' }, expectedDefect: 'decisions/ rejected by <=0.5.x validator — below 0.3.0 peer floor', baselineLabel: 'published spine 0.5.4 + HEAD AO tarball (below 0.3.0 peer floor)' },
  // Release candidates — the actual tarballs this release publishes.
  { name: 'RC-fresh', baselineCommit: null, baselineSource: 'pkg', pkgs: { framework: 'HEAD', answerOnce: 'HEAD' }, baselineLabel: 'HEAD tarballs — fresh install (spine 0.6.0 + AO 0.3.0 candidates)' },
  { name: 'RC-upgrade', baselineCommit: null, baselineSource: 'pkg', pkgs: { framework: '0.5.5', answerOnce: '0.2.11' }, upgradePkg: true, upgradeFramework: true, baselineLabel: 'published spine 0.5.5 + AO 0.2.11 → HEAD tarballs (0.6.0 + 0.3.0 upgrade)' },
  // Partial-install recovery: a customer who hand-fixed 0.2.10's manifest and
  // removed decisions/ got past validation but aborted mid-seed (missing
  // 064-070 → make_scenario). Recovery now means upgrading to the 0.6.0 +
  // AO 0.3.0 line — AO 0.3.0's peer floor is 0.6.0, so the framework must
  // move first. Must recover the dirty state without duplicate records or
  // destructive resets.
  { name: 'P-recover', baselineCommit: null, baselineSource: 'pkg', pkgs: { framework: '0.5.5', answerOnce: '0.2.10' }, dirtySeed: 'partial seed abort (missing migrations 064-070)', upgradePkg: true, upgradeFramework: true, baselineLabel: 'published spine 0.5.5 + partially-installed AO 0.2.10 → 0.6.0 + 0.3.0 recovery' },
  // The definitive post-publish check: install the *registry* artifact.
  { name: 'P-reg', baselineCommit: null, baselineSource: 'pkg', pkgs: { framework: '0.5.5', answerOnce: '0.2.11' }, baselineLabel: 'published spine 0.5.5 + registry AO 0.2.11 (post-publish)' },
  // Seed-first ordering (the 065 lesson): types exist as global rows before
  // the app's custom migrations run — INSERT..WHERE NOT EXISTS guards must
  // mirror the real (kind,slug) unique constraint or they collide fatally.
  { name: 'F1-seedfirst', baselineCommit: null, seedFirst: true, baselineLabel: 'fresh + seed-first ordering (065 regression)' },
]

const CONFIG_TOML = `project_id = "spine-fixtures"

[api]
enabled = true
port = 55421
schemas = ["public", "storage", "graphql_public"]
extra_search_path = ["public", "extensions"]
max_rows = 1000

[db]
port = 55432
shadow_port = 55420
major_version = 15

[studio]
enabled = false

[inbucket]
enabled = false

[storage]
enabled = true

[edge_runtime]
enabled = false

[realtime]
enabled = false

[analytics]
enabled = false
`

// ---------------------------------------------------------------------------
// results

interface CheckResult { check: string; status: 'pass' | 'fail' | 'skip'; evidence: 'fixture'; detail?: string }
const results: Record<string, CheckResult[]> = {}
let currentFixture = ''

function record(check: string, ok: boolean | 'skip', detail?: string) {
  const status = ok === 'skip' ? 'skip' : ok ? 'pass' : 'fail'
  results[currentFixture].push({ check, status, evidence: 'fixture', detail })
  const mark = status === 'pass' ? '  ✓' : status === 'fail' ? '  ✗' : '  -'
  console.log(`${mark} ${check}${detail ? ` — ${detail}` : ''}`)
}

// ---------------------------------------------------------------------------
// shell helpers

function sh(cmd: string, opts: { quiet?: boolean; cwd?: string } = {}): string {
  try {
    return execSync(cmd, { cwd: opts.cwd ?? ROOT, encoding: 'utf8', stdio: opts.quiet ? 'pipe' : ['pipe', 'pipe', 'inherit'] }).trim()
  } catch (err: any) {
    throw new Error(`command failed: ${cmd}\n${err.stdout ?? ''}${err.stderr ?? ''}${err.message}`)
  }
}

// ---------------------------------------------------------------------------
// supabase stack

interface StackEnv { apiUrl: string; serviceKey: string; dbUrl: string }

function ensureConfig() {
  mkdirSync(join(FIXTURES, 'supabase'), { recursive: true })
  writeFileSync(join(FIXTURES, 'supabase', 'config.toml'), CONFIG_TOML)
}

function stackStart(): StackEnv {
  ensureConfig()
  console.log('Starting local supabase stack (.fixtures, ports 55421/55432)…')
  sh('supabase start --workdir .fixtures')
  const env = sh('supabase status --workdir .fixtures -o env', { quiet: true })
  const get = (key: string) => {
    const m = env.match(new RegExp(`^${key}="?([^"\\n]+)"?`, 'm'))
    if (!m) throw new Error(`supabase status did not report ${key}`)
    return m[1]
  }
  return { apiUrl: get('API_URL'), serviceKey: get('SERVICE_ROLE_KEY'), dbUrl: get('DB_URL') }
}

function stackStop() {
  try { sh('supabase stop --workdir .fixtures') } catch { /* already down */ }
}

function dbReset() {
  sh('supabase db reset --workdir .fixtures', { quiet: true })
}

/** Migrations land via direct pg; PostgREST caches its schema — force a reload
 *  before any REST (seed) traffic or new columns appear missing. */
async function reloadRestSchema(client: pg.Client) {
  await client.query(`NOTIFY pgrst, 'reload schema'`)
  await new Promise(r => setTimeout(r, 1500))
}

// ---------------------------------------------------------------------------
// migration machinery — baseline application mirrors runMigrations' semantics
// (per-file transaction, _spine_migrations tracking, rollback + stop on first
// failure) so HEAD's pending set is exactly what real `migrate` would see.

function collectSqlDir(dir: string): { name: string; path: string }[] {
  if (!existsSync(dir)) return []
  return readdirSync(dir)
    .filter(f => f.endsWith('.sql') && !f.startsWith('.'))
    .sort()
    .map(f => ({ name: f, path: join(dir, f) }))
}

async function applyFiles(client: pg.Client, files: { name: string; path: string }[]): Promise<{ applied: number; skipped: number; failed: number }> {
  let applied = 0, skipped = 0, failed = 0
  await client.query(`
    CREATE TABLE IF NOT EXISTS _spine_migrations (
      id SERIAL PRIMARY KEY,
      filename TEXT UNIQUE NOT NULL,
      applied_at TIMESTAMPTZ DEFAULT NOW()
    )
  `)
  const { rows } = await client.query('SELECT filename FROM _spine_migrations')
  const done = new Set(rows.map((r: { filename: string }) => r.filename))
  for (const { name, path } of files) {
    if (done.has(name)) { skipped++; continue }
    const statements = splitSqlStatements(readFileSync(path, 'utf8'))
    try {
      await client.query('BEGIN')
      for (const stmt of statements) await client.query(stmt)
      await client.query(`INSERT INTO _spine_migrations (filename) VALUES ($1) ON CONFLICT (filename) DO NOTHING`, [name])
      await client.query('COMMIT')
      applied++
    } catch (err: any) {
      await client.query('ROLLBACK').catch(() => {})
      console.log(`    ✗ ${name}: ${err.message}`)
      failed++
      break
    }
  }
  return { applied, skipped, failed }
}

// ---------------------------------------------------------------------------
// baseline tree extraction — git archive gives the exact released tree.

function exportBaseline(commit: string, dest: string) {
  rmSync(dest, { recursive: true, force: true })
  mkdirSync(dest, { recursive: true })
  const paths = ['.framework/migrations', '.framework/cli', '.framework/functions', 'custom/migrations', 'custom/apps', 'spine.config.json']
  const existing = paths.filter(p => {
    try { sh(`git cat-file -e ${commit}:${p}`, { quiet: true }); return true } catch { return false }
  })
  if (existing.length === 0) throw new Error(`no baseline paths found at ${commit}`)
  sh(`git archive ${commit} ${existing.join(' ')} | tar -x -C "${dest}"`, { quiet: true })
}

// ---------------------------------------------------------------------------
// env switching — migrate validates SUPABASE_URL as hosted-format but connects
// via SUPABASE_DB_URL when present; seedApp needs the real REST URL.

function envForMigrate(dbUrl: string) {
  process.env.SUPABASE_URL = 'https://fixture.supabase.co'
  process.env.SUPABASE_DB_URL = dbUrl
}
function envForSeed(apiUrl: string, serviceKey: string) {
  process.env.SUPABASE_URL = apiUrl
  process.env.SUPABASE_SERVICE_ROLE_KEY = serviceKey
}

// ---------------------------------------------------------------------------
// assertions

async function assertSeedCoverage(client: pg.Client, appsDir: string, tag: string) {
  for (const slug of FIVE_APPS) {
    const appDir = join(appsDir, slug)
    if (!existsSync(appDir)) { record(`seeds present: ${slug}`, 'skip', `${tag}: no app dir`); continue }
    const seedDir = join(appDir, 'seed')
    if (!existsSync(seedDir)) continue
    const manifest = JSON.parse(readFileSync(join(appDir, 'manifest.json'), 'utf8'))
    const declared: { file: string; table: string; conflict: string }[] = Array.isArray(manifest.seed) ? manifest.seed : [
      { file: 'seed/roles.json', table: 'roles', conflict: 'slug' },
      { file: 'seed/types.json', table: 'types', conflict: 'kind,slug' },
      { file: 'seed/link-types.json', table: 'link_types', conflict: 'app_id,slug' },
    ]
    for (const entry of declared) {
      const file = join(appDir, entry.file)
      if (!existsSync(file)) continue
      const records = JSON.parse(readFileSync(file, 'utf8'))
      if (!Array.isArray(records) || records.length === 0) continue
      const col = entry.conflict.split(',').pop()!.trim()
      const values = records.map(r => r[col]).filter(v => typeof v === 'string')
      if (values.length === 0) continue
      const distinct = [...new Set(values)]
      const { rows } = await client.query(
        `SELECT count(DISTINCT ${col})::int AS n FROM public.${entry.table} WHERE ${col} = ANY($1)`, [distinct]
      )
      record(`${tag} seed coverage: ${slug}/${entry.table}`, rows[0].n === distinct.length, `${rows[0].n}/${distinct.length} ${col}s`)
    }
  }
}

async function assert079(client: pg.Client, pendingNames: string[]) {
  const { rows: migRows } = await client.query(`SELECT 1 FROM _spine_migrations WHERE filename LIKE '079%'`)
  const applied079 = pendingNames.some(n => n.startsWith('079')) || migRows.length > 0
  if (!applied079) {
    record('migration 079 expectations', 'skip', '079 not in applied set — CIL retirement migration not written yet')
    return
  }
  const q = async (sql: string, params?: any[]) => (await client.query(sql, params)).rows
  const count = async (sql: string, params?: any[]) => (await client.query(sql, params)).rows[0]?.n ?? 0

  record('079: cil_* types inactive',
    (await count(`SELECT count(*)::int n FROM public.types WHERE slug LIKE 'cil\\_%' AND is_active`)) === 0)
  record('079: cil_* link types inactive',
    (await count(`SELECT count(*)::int n FROM public.link_types WHERE slug LIKE 'cil\\_%' AND is_active`)) === 0)
  // fetch_document is a TS-side agent tool (agent-runner), not a DB function —
  // the DB-side contract is the rename inside available_tools: the legacy slug
  // is gone, the new one is present wherever the old one was.
  record('079: cil_fetch_document renamed in available_tools',
    (await count(`SELECT count(*)::int n FROM public.prompt_configs pc
      WHERE EXISTS (SELECT 1 FROM jsonb_array_elements_text(pc.available_tools) t
                    WHERE t.value = 'cil_fetch_document')`)) === 0)
  record('079: no available_tools references any cil_* slug',
    (await count(`SELECT count(*)::int n FROM public.prompt_configs pc
      WHERE EXISTS (SELECT 1 FROM jsonb_array_elements_text(pc.available_tools) t
                    WHERE t.value LIKE 'cil\\_%')`)) === 0)
  record('079: directive types remain active',
    (await count(`SELECT count(*)::int n FROM public.types WHERE slug LIKE '%directive%' AND is_active`)) > 0)
  record('079: deny_cil config gone',
    (await count(`SELECT count(*)::int n FROM public.prompt_configs
      WHERE metadata->'retrieval_policy' ? 'deny_cil'`)) === 0)
  record('079: thread cil_config gone',
    (await count(`SELECT count(*)::int n FROM public.threads WHERE data ? 'cil_config'`)) === 0)
}

// ---------------------------------------------------------------------------
// published-package baseline — npm tarballs, not source. The framework
// tarball supplies .framework/{migrations,cli,functions}; the AO tarball
// supplies the app package (seed/, manifest.json, installer/migrations).
// The seed runs through the framework tarball's own seedApp — the actual
// published install path a customer executes.

function exportPkgBaseline(def: FixtureDef, dest: string) {
  rmSync(dest, { recursive: true, force: true })
  mkdirSync(dest, { recursive: true })
  const { framework, answerOnce } = def.pkgs!
  const dl = join(dest, '_tgz')
  mkdirSync(dl)
  // 'HEAD' packs the repo working tree — release-candidate coverage runs the
  // same code path against the tarball that will be published.
  const fwTgz = framework === 'HEAD'
    ? sh(`npm pack --pack-destination "${dl}"`, { quiet: true, cwd: ROOT }).split('\n').pop()!.trim()
    : sh(`npm pack spine-framework@${framework} --pack-destination "${dl}"`, { quiet: true }).split('\n').pop()!.trim()
  const aoTgz = answerOnce === 'HEAD'
    ? sh(`npm pack --pack-destination "${dl}"`, { quiet: true, cwd: join(ROOT, 'custom/apps/answer-once') }).split('\n').pop()!.trim()
    : sh(`npm pack @spine-framework/answer-once@${answerOnce} --pack-destination "${dl}"`, { quiet: true }).split('\n').pop()!.trim()
  sh(`tar xzf "${join(dl, fwTgz)}" -C "${dest}" && mv "${dest}/package/.framework" "${dest}/.framework"`, { quiet: true })
  const aoDir = join(dest, 'custom/apps/answer-once')
  mkdirSync(aoDir, { recursive: true })
  mkdirSync(join(dest, '_ao'))
  sh(`tar xzf "${join(dl, aoTgz)}" -C "${dest}/_ao" --strip-components=1`, { quiet: true })
  // AO ships its migrations under installer/migrations — install-app copies
  // them into the project's custom/migrations at install time.
  mkdirSync(join(dest, 'custom/migrations'), { recursive: true })
  const aoMigs = join(dest, '_ao/installer/migrations')
  if (existsSync(aoMigs)) for (const f of readdirSync(aoMigs).filter(f => f.endsWith('.sql'))) cpSync(join(aoMigs, f), join(dest, 'custom/migrations', f))
  sh(`mv "${dest}/_ao"/* "${aoDir}/"`, { quiet: true })
}

// ---------------------------------------------------------------------------
// fixture run

async function runFixture(def: FixtureDef, env: StackEnv) {
  currentFixture = def.name
  results[def.name] = []
  console.log(`\n=== ${def.name}: ${def.baselineLabel} ===`)
  const client = new pg.Client({ connectionString: env.dbUrl })
  try {
    dbReset()
    await client.connect()

    if (def.baselineCommit || def.baselineSource === 'pkg') {
      const baselineDir = join(FIXTURES, `baseline-${def.name}`)
      if (def.baselineSource === 'pkg') exportPkgBaseline(def, baselineDir)
      else exportBaseline(def.baselineCommit!, baselineDir)
      const files = [
        ...collectSqlDir(join(baselineDir, '.framework/migrations')),
        ...collectSqlDir(join(baselineDir, 'custom/migrations')),
      ]
      const r = await applyFiles(client, files)
      record('baseline migrations apply cleanly', r.failed === 0 && r.applied > 0, `${r.applied} applied, ${r.skipped} skipped, ${r.failed} failed`)
      if (r.failed > 0) return
      await reloadRestSchema(client)

      // Published-tarball baselines get no accommodations — known defects must
      // reproduce exactly as a customer would hit them.
      if (def.baselineSource !== 'pkg') {

      // Baseline accommodations — reproduce the *as-deployed* state where the
      // published seed path is known-broken. Each is a recorded check, not a
      // silent patch:
      //  - AO: shipped manifest.json versions drifted from package.json since
      //    0.2.6, so the released seed-app path always threw; real deployments
      //    were seeded via scripts/seed-answer-once.ts. Patch manifest version
      //    to the package version to model the deployed state.
      //  - demo @0.5.3: emails/ predated the allowlist entry; the dir has no
      //    DB effect, so it is removed from the baseline tree.
      const aoDir = join(baselineDir, 'custom/apps/answer-once')
      const aoManifest = join(aoDir, 'manifest.json')
      if (existsSync(aoManifest)) {
        const m = JSON.parse(readFileSync(aoManifest, 'utf8'))
        const p = JSON.parse(readFileSync(join(aoDir, 'package.json'), 'utf8'))
        if (m.version !== p.version) {
          const old = m.version
          m.version = p.version; writeFileSync(aoManifest, JSON.stringify(m, null, 2) + '\n')
          record('baseline accommodation: AO manifest version patched', true, `manifest ${old} → package ${p.version} (shipped-drift defect)`)
        }
      }
      for (const slug of FIVE_APPS) {
        for (const dir of ['emails', 'decisions']) {
          const p = join(baselineDir, 'custom/apps', slug, dir)
          if (existsSync(p)) {
            rmSync(p, { recursive: true })
            record(`baseline accommodation: ${slug} ${dir}/ removed (era allowlist gap)`, true, 'directory has no DB effect')
          }
        }
      }
      }

      // dirtySeed: model the customer workaround path on a published artifact —
      // hand-fix the manifest drift and drop the dirs the old validator
      // rejects. The seed then proceeds until the missing-migration stage
      // aborts it mid-way, leaving a partially-seeded database.
      if (def.dirtySeed) {
        const aoDir = join(baselineDir, 'custom/apps/answer-once')
        const aoManifest = join(aoDir, 'manifest.json')
        if (existsSync(aoManifest)) {
          const m = JSON.parse(readFileSync(aoManifest, 'utf8'))
          const p = JSON.parse(readFileSync(join(aoDir, 'package.json'), 'utf8'))
          if (m.version !== p.version) {
            m.version = p.version; writeFileSync(aoManifest, JSON.stringify(m, null, 2) + '\n')
            record('dirty-state accommodation: AO manifest version patched (customer workaround)', true)
          }
        }
        for (const dir of ['decisions', 'emails']) {
          const p = join(aoDir, dir)
          if (existsSync(p)) {
            rmSync(p, { recursive: true })
            record(`dirty-state accommodation: AO ${dir}/ removed (customer workaround)`, true, 'directory has no DB effect')
          }
        }
      }

      // Baseline seeds run through the *baseline's* own seedApp — reproducing
      // the released install path era-accurately (schema and validator both).
      // For pkg baselines this is the framework tarball's seedApp — the actual
      // published install path.
      const baselineSeed = (await import(
        join(baselineDir, '.framework/cli/commands/install-app.ts')
      )).seedApp as typeof seedApp
      envForSeed(env.apiUrl, env.serviceKey)
      const baselineConfig = existsSync(join(baselineDir, 'spine.config.json'))
        ? join(baselineDir, 'spine.config.json') : join(ROOT, 'spine.config.json')
      const seedApps = def.baselineSource === 'pkg' ? (['answer-once'] as const) : FIVE_APPS
      const expectedFailure = def.expectedDefect ?? def.dirtySeed
      for (const slug of seedApps) {
        const appDir = join(baselineDir, 'custom/apps', slug)
        if (!existsSync(appDir)) { record(`baseline seed: ${slug}`, 'skip', 'not in baseline tree'); continue }
        try {
          await baselineSeed(appDir, slug, baselineConfig, { assumeYes: true })
          if (expectedFailure && slug === 'answer-once') {
            record(`baseline seed: ${slug}`, false, `EXPECTED failure "${expectedFailure}" did NOT reproduce — investigate`)
          } else {
            record(`baseline seed: ${slug}`, true)
          }
        } catch (err: any) {
          const msg = String(err?.message ?? err).split('\n')[0]
          record(`baseline seed: ${slug}`, !expectedFailure || slug !== 'answer-once' ? false : true,
            expectedFailure && slug === 'answer-once' ? `documented failure reproduced: ${msg}` : msg)
        }
      }
      if (def.baselineSource === 'pkg') {
        for (const slug of FIVE_APPS) if (slug !== 'answer-once') record(`baseline seed: ${slug}`, 'skip', 'not published on npm')
      }
      if (expectedFailure) {
        // Coverage of a seed that failed by documented defect is moot — the
        // absence IS the defect's blast radius, already recorded above.
        for (const slug of seedApps) record(`baseline seed coverage: ${slug}/*`, 'skip', 'moot — baseline seed failed on documented defect')
      } else {
        await assertSeedCoverage(client, join(baselineDir, 'custom/apps'), 'baseline')
      }

      // upgradePkg: overlay the HEAD AO tarball on the (possibly dirty)
      // baseline and re-run the *baseline framework's* seedApp — the published
      // recovery path for a customer upgrading AO without upgrading Spine.
      if (def.upgradePkg) {
        const dl = join(baselineDir, '_tgz')
        // upgradeFramework: the customer's `npm i spine-framework@next` step —
        // replace .framework/ with the HEAD tarball's copy, apply its pending
        // migrations, then seed the upgraded app with the upgraded CLI.
        let upgradeSeed = baselineSeed
        if (def.upgradeFramework) {
          const fwT = sh(`npm pack --pack-destination "${dl}"`, { quiet: true, cwd: ROOT }).split('\n').pop()!.trim()
          const fwu = join(baselineDir, '_fwu')
          rmSync(fwu, { recursive: true, force: true })
          mkdirSync(fwu, { recursive: true })
          sh(`tar xzf "${join(dl, fwT)}" -C "${fwu}"`, { quiet: true })
          rmSync(join(baselineDir, '.framework'), { recursive: true, force: true })
          cpSync(join(fwu, 'package/.framework'), join(baselineDir, '.framework'), { recursive: true })
          const fm = await applyFiles(client, collectSqlDir(join(baselineDir, '.framework/migrations')))
          record('upgrade: HEAD framework tarball migrations apply cleanly', fm.failed === 0, `${fm.applied} applied, ${fm.skipped} skipped, ${fm.failed} failed`)
          if (fm.failed > 0) return
          await reloadRestSchema(client)
          // The baseline's install-app module graph is already cached — a
          // distinct extraction path forces a fresh graph (incl. validate-app)
          // for the upgraded CLI. PROJECT_ROOT is process.cwd(), so module
          // location does not change seed behavior.
          upgradeSeed = (await import(
            join(fwu, 'package/.framework/cli/commands/install-app.ts')
          )).seedApp as typeof seedApp
        }
        const tgz = sh(`npm pack --pack-destination "${dl}"`, { quiet: true, cwd: join(ROOT, 'custom/apps/answer-once') }).split('\n').pop()!.trim()
        const appDir = join(baselineDir, 'custom/apps/answer-once')
        sh(`tar xzf "${join(dl, tgz)}" -C "${appDir}" --strip-components=1`, { quiet: true })
        const aoMigs = join(appDir, 'installer/migrations')
        if (existsSync(aoMigs)) for (const f of readdirSync(aoMigs).filter(f => f.endsWith('.sql'))) cpSync(join(aoMigs, f), join(baselineDir, 'custom/migrations', f))
        const rm = await applyFiles(client, collectSqlDir(join(baselineDir, 'custom/migrations')))
        record('recovery: upgraded package migrations apply cleanly', rm.failed === 0, `${rm.applied} applied, ${rm.skipped} skipped, ${rm.failed} failed`)
        await reloadRestSchema(client)
        for (const [label, attempt] of [['recovery seed: answer-once', 1], ['recovery seed is idempotent', 2]] as const) {
          try { await upgradeSeed(appDir, 'answer-once', baselineConfig, { assumeYes: true }); record(label, true) }
          catch (err: any) { record(label, false, `attempt ${attempt}: ${String(err?.message ?? err).split('\n')[0]}`) }
        }
        const { rows: dupRows } = await client.query(`SELECT count(*)::int n FROM (SELECT kind, slug FROM public.types GROUP BY kind, slug HAVING count(*) > 1) d`)
        record('recovery: no duplicate (kind,slug) types', dupRows[0].n === 0, `${dupRows[0].n} duplicates`)
        await assertSeedCoverage(client, join(baselineDir, 'custom/apps'), 'recovery')
      }
    }

    // seedFirst (065 regression): framework migrations → types-only app seed
    // (global kind,slug rows) → custom migrations. The normal flow then finds
    // nothing pending and re-seeds idempotently on top.
    if (def.seedFirst) {
      const fm = await applyFiles(client, collectSqlDir(join(ROOT, '.framework/migrations')))
      record('seed-first: framework migrations apply', fm.failed === 0, `${fm.applied} applied, ${fm.failed} failed`)
      const tmp = join(FIXTURES, `seedfirst-${def.name}`)
      rmSync(tmp, { recursive: true, force: true })
      cpSync(join(ROOT, 'custom/apps/answer-once'), tmp, { recursive: true })
      const mf = JSON.parse(readFileSync(join(tmp, 'manifest.json'), 'utf8'))
      mf.seed = [{ file: 'seed/types.json', table: 'types', conflict: 'kind,slug' }]
      writeFileSync(join(tmp, 'manifest.json'), JSON.stringify(mf, null, 2))
      envForSeed(env.apiUrl, env.serviceKey)
      const headConfig = existsSync(join(ROOT, 'spine.config.json'))
        ? JSON.parse(readFileSync(join(ROOT, 'spine.config.json'), 'utf8')) : null
      try {
        await seedApp(tmp, 'answer-once', headConfig, { assumeYes: true })
      } catch {
        // types-only manifests trip later seedApp phases — only the global
        // type rows matter for the ordering check
      }
      const { rows: seeded } = await client.query(`SELECT count(*)::int n FROM public.types WHERE slug LIKE 'ao_%'`)
      record('seed-first: global type rows exist before custom migrations', seeded[0].n >= 8, `${seeded[0].n} ao_* types`)
      await reloadRestSchema(client)
      const cm = await applyFiles(client, collectSqlDir(join(ROOT, 'custom/migrations')))
      record('seed-first: custom migrations apply over seeded types', cm.failed === 0,
        `${cm.applied} applied, ${cm.skipped} skipped, ${cm.failed} failed`)
    }

    // Pending = HEAD files not yet tracked — exactly what `migrate` will apply.
    const headFiles = collectMigrations(false)
    await client.query(`CREATE TABLE IF NOT EXISTS _spine_migrations (id SERIAL PRIMARY KEY, filename TEXT UNIQUE NOT NULL, applied_at TIMESTAMPTZ DEFAULT NOW())`)
    const { rows: appliedRows } = await client.query('SELECT filename FROM _spine_migrations')
    const appliedSet = new Set(appliedRows.map((r: { filename: string }) => r.filename))
    const pending = headFiles.filter(f => !appliedSet.has(f.name))

    const probe = {
      hasRow: async (table: string, column: string, value: string) => {
        const { rows } = await client.query(`SELECT 1 FROM public.${table} WHERE ${column} = $1 LIMIT 1`, [value])
        return rows.length > 0
      },
    }
    const pre = await runPreflight({
      migrations: pending.map(f => ({ name: f.name, sql: readFileSync(f.path, 'utf8') })),
      probe,
    })
    // On a fresh install (F1) pending migrations can reference types the apps
    // seed *after* migrate — the same order install-app uses. Those refs are
    // deferred and re-probed post-seed below. On upgrade fixtures the baseline
    // seeds ran first, so zero blocked is required at preflight time.
    // UPDATE-refs are exempt in both: an UPDATE on an absent row is a no-op —
    // migration 042 deliberately tolerates uninstalled apps' types that way.
    const isUpdateRef = (b: { file: string; line: number }) => {
      const file = pending.find(f => f.name === b.file)
      if (!file) return false
      const lines = readFileSync(file.path, 'utf8').split('\n')
      for (let i = b.line - 1; i >= 0; i--) {
        if (/^\s*(update|insert|delete|select)\b/i.test(lines[i])) return /^update/i.test(lines[i].trim())
      }
      return false
    }
    const hardBlocked = pre.blocked.filter(b => !isUpdateRef(b))
    if (def.baselineCommit) {
      record('preflight: zero missing mandatory references', hardBlocked.length === 0,
        hardBlocked.length ? hardBlocked.slice(0, 3).map(b => `${b.table}.${b.column}=${b.value}`).join(', ') : `${pre.checks.length} checks${pre.blocked.length ? ` (+${pre.blocked.length} UPDATE-only tolerated)` : ''}`)
    }

    envForMigrate(env.dbUrl)
    const r1 = await runMigrations()
    record(def.baselineCommit ? 'pending migrations apply cleanly' : 'all migrations apply cleanly',
      r1 !== null && r1.failed === 0, r1 ? `${r1.applied} applied, ${r1.skipped} skipped, ${r1.failed} failed` : 'no credentials')
    if (!r1 || r1.failed > 0) return

    // CREATE OR REPLACE does not validate plpgsql FOR-loop queries — a wrong
    // SRF alias applies "cleanly" and fails on first call (086 lesson, a
    // downstream build found every atomic call raising 42703). Invoke the
    // RPC for real: a random-uuid target exercises conditions/patch/delta
    // loops even though no row matches.
    {
      let atomicErr: string | null = null
      try {
        await client.query(
          `SELECT public.record_atomic_update('items', gen_random_uuid(),
             '[{"path":"data.n","op":"gte","value":0}]'::jsonb,
             '{"title":"probe"}'::jsonb, '{"probe_n":1}'::jsonb)`
        )
      } catch (e: any) { atomicErr = e.message }
      record('record_atomic_update executes (loops + SRF aliases valid)', atomicErr === null, atomicErr ?? 'no exception')
    }

    const r2 = await runMigrations()
    record('migrate re-run is a no-op', r2 !== null && r2.applied === 0 && r2.failed === 0 && r2.skipped === headFiles.length,
      r2 ? `${r2.skipped} skipped` : 'no credentials')
    await reloadRestSchema(client)

    // Upgrade path re-seeds apps from HEAD (install-app runs migrate + seed).
    envForSeed(env.apiUrl, env.serviceKey)
    for (const slug of FIVE_APPS) {
      const appDir = join(ROOT, 'custom/apps', slug)
      if (!existsSync(appDir)) continue
      // Post-upgrade/fresh seeds model `install-app --reconcile-owned-types`
      // with the admin confirming — manifest-owned type drift is sanctioned.
      const manifest = JSON.parse(readFileSync(join(appDir, 'manifest.json'), 'utf8'))
      const owned = Array.isArray(manifest.owned_types) && manifest.owned_types.length > 0
      try { await seedApp(appDir, slug, join(ROOT, 'spine.config.json'), { reconcileOwnedTypes: owned, assumeYes: true }); record(`${def.baselineCommit ? 'post-upgrade' : 'fresh'} seed: ${slug}`, true) }
      catch (err: any) { record(`${def.baselineCommit ? 'post-upgrade' : 'fresh'} seed: ${slug}`, false, String(err?.message ?? err).split('\n')[0]) }
    }
    await assertSeedCoverage(client, join(ROOT, 'custom/apps'), 'head')

    if (!def.baselineCommit && hardBlocked.length > 0) {
      const unresolved: string[] = []
      for (const b of hardBlocked) {
        if (!(await probe.hasRow(b.table, b.column, b.value))) unresolved.push(`${b.table}.${b.column}=${b.value}`)
      }
      record('preflight: seed-provided references resolve post-seed', unresolved.length === 0,
        unresolved.slice(0, 3).join(', ') || `${hardBlocked.length} deferred refs all present`)
    } else if (!def.baselineCommit) {
      record('preflight: zero missing mandatory references', true, `${pre.checks.length} checks${pre.blocked.length ? ` (+${pre.blocked.length} UPDATE-only tolerated)` : ''}`)
    }

    await assert079(client, pending.map(f => f.name))
  } finally {
    await client.end()
    currentFixture = ''
  }
}

// ---------------------------------------------------------------------------

async function main() {
  const args = process.argv.slice(2)
  const only = args.includes('--only') ? args[args.indexOf('--only') + 1].split(',') : null
  const keepStack = args.includes('--keep-stack')

  const env = stackStart()
  try {
    for (const def of FIXTURE_DEFS) {
      if (only && !only.includes(def.name)) continue
      await runFixture(def, env)
    }
  } finally {
    if (!keepStack) stackStop()
  }

  mkdirSync(FIXTURES, { recursive: true })
  writeFileSync(REPORT_PATH, JSON.stringify({ generated_at: new Date().toISOString(), evidence: 'fixture', fixtures: results }, null, 2))

  const fails = Object.values(results).flat().filter(r => r.status === 'fail')
  const skips = Object.values(results).flat().filter(r => r.status === 'skip')
  console.log(`\ndb:fixtures — ${Object.values(results).flat().length} checks, ${fails.length} failed, ${skips.length} skipped`)
  console.log(`report: ${REPORT_PATH}`)
  process.exit(fails.length > 0 ? 1 : 0)
}

main().catch(err => { console.error(err); process.exit(1) })
