#!/usr/bin/env tsx
/**
 * Sync answer-once type design_schemas from seed/types.json into public.types.
 * Unlike seed-answer-once.ts (which uses ignoreDuplicates), this UPDATES the
 * design_schema of existing ao_* types and inserts missing ones.
 * Run generate-validation-schemas.ts afterwards to rebuild validation_schema.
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

async function main() {
  const types = JSON.parse(
    readFileSync(join(resolve(process.cwd()), 'custom/apps/answer-once/seed/types.json'), 'utf8'),
  )
  for (const t of types) {
    const { data: existing } = await db
      .from('types').select('id').eq('kind', t.kind).eq('slug', t.slug).maybeSingle()
    if (existing?.id) {
      const { error } = await db.from('types')
        .update({
          name: t.name,
          description: t.description,
          icon: t.icon,
          color: t.color,
          ownership: t.ownership,
          is_active: t.is_active,
          design_schema: t.design_schema,
        })
        .eq('id', existing.id)
      console.log(`${t.slug}: ${error ? 'ERR ' + error.message : 'updated'}`)
    } else {
      const { error } = await db.from('types').insert(t)
      console.log(`${t.slug}: ${error ? 'ERR ' + error.message : 'inserted'}`)
    }
  }
}
main().catch((e) => { console.error(e); process.exit(1) })
