#!/usr/bin/env node
// Apply ONE migration file to a target Supabase Postgres and record it in
// _spine_migrations — for surgical hotfixes when `migrate` would apply many
// pending files. Usage:
//   SUPABASE_DB_URL=postgresql://postgres:<pw>@db.<ref>.supabase.co:5432/postgres \
//     node scripts/apply-single-migration.mjs <migration-file>
import { readFileSync } from 'node:fs'
import pg from 'pg'

const file = process.argv[2]
const url = process.env.SUPABASE_DB_URL
if (!file || !url) {
  console.error('usage: SUPABASE_DB_URL=... node scripts/apply-single-migration.mjs <migration-file>')
  process.exit(2)
}
const filename = file.split('/').pop()
const sql = readFileSync(file, 'utf8')
const client = new pg.Client({ connectionString: url, ssl: { rejectUnauthorized: false } })

await client.connect()
try {
  await client.query('BEGIN')
  await client.query(`CREATE TABLE IF NOT EXISTS _spine_migrations (
    filename TEXT UNIQUE NOT NULL,
    applied_at TIMESTAMPTZ DEFAULT NOW()
  )`)
  const { rows } = await client.query('SELECT filename FROM _spine_migrations WHERE filename = $1', [filename])
  if (rows.length > 0) {
    console.log(`• ${filename} already applied — skipping`)
    await client.query('ROLLBACK')
    process.exit(0)
  }
  await client.query(sql)
  await client.query('INSERT INTO _spine_migrations (filename) VALUES ($1) ON CONFLICT (filename) DO NOTHING', [filename])
  await client.query('COMMIT')
  console.log(`✓ applied ${filename}`)
} catch (err) {
  await client.query('ROLLBACK').catch(() => {})
  console.error(`❌ ${filename} failed: ${err.message}`)
  process.exit(1)
} finally {
  await client.end()
}
