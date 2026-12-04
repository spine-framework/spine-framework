import { createClient } from '@supabase/supabase-js'
import { readFileSync, existsSync } from 'fs'
import { join } from 'path'

function loadEnv() {
  const envPath = join(process.cwd(), '.env')
  if (!existsSync(envPath)) return
  const lines = readFileSync(envPath, 'utf8').split('\n')
  for (const line of lines) {
    const trimmed = line.trim()
    if (!trimmed || trimmed.startsWith('#')) continue
    const eqIdx = trimmed.indexOf('=')
    if (eqIdx === -1) continue
    const key = trimmed.slice(0, eqIdx).trim()
    const val = trimmed.slice(eqIdx + 1).trim()
    if (key && !(key in process.env)) process.env[key] = val
  }
}

loadEnv()

const db = createClient(process.env.SUPABASE_URL!, process.env.SUPABASE_SERVICE_ROLE_KEY!, {
  auth: { persistSession: false },
})

async function testConflict(table: string, conflict: string, row: any) {
  const { error } = await db.from(table).upsert(row, { onConflict: conflict })
  if (error) {
    console.log(`  ${table} onConflict='${conflict}': ${error.message}`)
  } else {
    console.log(`  ${table} onConflict='${conflict}': OK`)
  }
}

async function run() {
  const appId = '85302e62-64be-4455-9dda-53f9bc3ae852'

  // Test ai_agents conflicts
  console.log('ai_agents:')
  await testConflict('ai_agents', 'name', { name: 'test_agent', app_id: appId })
  await testConflict('ai_agents', 'id', { id: '00000000-0000-0000-0000-000000000001', name: 'test_agent', app_id: appId })
  await testConflict('ai_agents', 'app_id,name', { name: 'test_agent', app_id: appId })

  // Test prompt_configs conflicts
  console.log('prompt_configs:')
  await testConflict('prompt_configs', 'app_id,slug', { slug: 'test_pc', name: 'Test', app_id: appId })

  // Test types conflicts
  console.log('types:')
  await testConflict('types', 'kind,slug', { kind: 'item', slug: 'test_type', name: 'Test' })
  await testConflict('types', 'app_id,kind,slug', { kind: 'item', slug: 'test_type', name: 'Test', app_id: appId })
}

run().catch(console.error)
