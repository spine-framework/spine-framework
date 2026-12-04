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

async function run() {
  // Check roles table constraints
  const { data: roles } = await db.from('roles').select('id, slug, app_id').eq('slug', 'member').limit(5)
  console.log('member roles:', JSON.stringify(roles, null, 2))

  // Check link_types columns
  const { data: lt, error: lterr } = await db.from('link_types').select('*').limit(1)
  if (lterr) console.log('link_types error:', lterr.message)
  else console.log('link_types sample keys:', lt?.[0] ? Object.keys(lt[0]) : 'empty')

  // Check ai_agents columns
  const { data: agents, error: aerr } = await db.from('ai_agents').select('*').limit(1)
  if (aerr) console.log('ai_agents error:', aerr.message)
  else console.log('ai_agents sample keys:', agents?.[0] ? Object.keys(agents[0]) : 'empty')

  // Check prompt_configs columns
  const { data: pc, error: perr } = await db.from('prompt_configs').select('*').limit(1)
  if (perr) console.log('prompt_configs error:', perr.message)
  else console.log('prompt_configs sample keys:', pc?.[0] ? Object.keys(pc[0]) : 'empty')
}

run().catch(console.error)
