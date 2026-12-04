#!/usr/bin/env tsx
/**
 * Restamp design_schema on existing ao_* runtime records (items/threads/messages)
 * from the current public.types rows. Record-level design_schema is snapshotted
 * at creation; new fields added to seed/types.json aren't writable until the
 * stamped schema is refreshed.
 * Run after sync-ao-types.ts.
 */
import { createClient } from '@supabase/supabase-js'
import { readFileSync, existsSync } from 'fs'
import { join, resolve } from 'path'

function loadEnv() {
  const envPath = join(process.cwd(), '.env')
  if (!existsSync(envPath)) return
  for (const line of readFileSync(envPath, 'utf8').split('\n')) {
    const t = line.trim()
    if (!t || t.startsWith('#')) continue
    const i = t.indexOf('=')
    if (i === -1) continue
    const k = t.slice(0, i).trim()
    const v = t.slice(i + 1).trim()
    if (k && !(k in process.env)) process.env[k] = v
  }
}
loadEnv()

const db = createClient(process.env.SUPABASE_URL!, process.env.SUPABASE_SERVICE_ROLE_KEY!, {
  auth: { persistSession: false },
})

const KIND_TO_TABLE: Record<string, string> = {
  item: 'items',
  thread: 'threads',
  message: 'messages',
  link: 'links',
  attachment: 'attachments',
  watcher: 'watchers',
}

async function main() {
  const { data: types, error } = await db
    .from('types')
    .select('id, kind, slug, design_schema')
    .like('slug', 'ao_%')
  if (error) throw error

  for (const t of types || []) {
    const table = KIND_TO_TABLE[t.kind]
    if (!table) { console.log(`${t.slug}: skipped (kind ${t.kind})`); continue }
    const { data: updated, error: upErr } = await db
      .from(table)
      .update({ design_schema: t.design_schema })
      .eq('type_id', t.id)
      .select('id')
    console.log(`${t.slug} (${table}): ${upErr ? 'ERR ' + upErr.message : `restamped ${updated?.length ?? 0} records`}`)
  }
}
main().catch((e) => { console.error(e); process.exit(1) })
