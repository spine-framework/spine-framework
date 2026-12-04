/**
 * Provision (or reset) the Spine interactive demo account.
 *
 * Creates an isolated demo tenant (`spine-demo`), a demo auth user, and the
 * account-scoped trigger rows the AI → human → knowledge loop depends on —
 * the same trigger set Cortex seeds and the dev account carries. With
 * `--reset` it wipes the demo account's runtime records (items, threads,
 * messages, links, watchers) so a new visitor starts clean.
 *
 * Usage:
 *   SUPABASE_URL=… SUPABASE_SERVICE_ROLE_KEY=… DEMO_PASSWORD=… \
 *     npx tsx scripts/provision-demo.mts [--reset] [--password=<new>]
 *
 * Env:
 *   SUPABASE_URL / SUPABASE_SERVICE_ROLE_KEY  — required
 *   DEMO_EMAIL     — default demo@spine-demo.local
 *   DEMO_PASSWORD  — required on first provision; ignored on --reset unless
 *                    --password is passed to rotate it
 */
import { createClient } from '@supabase/supabase-js'

const SUPABASE_URL = process.env.SUPABASE_URL!
const SUPABASE_SERVICE_ROLE_KEY = process.env.SUPABASE_SERVICE_ROLE_KEY!
const DEMO_EMAIL = process.env.DEMO_EMAIL || 'demo@spine-demo.local'
const DEMO_PASSWORD = process.env.DEMO_PASSWORD || ''
const RESET = process.argv.includes('--reset')
const ROTATE = process.argv.find(a => a.startsWith('--password='))?.split('=')[1]

if (!SUPABASE_URL || !SUPABASE_SERVICE_ROLE_KEY) {
  console.error('SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY are required')
  process.exit(1)
}

const db = createClient(SUPABASE_URL, SUPABASE_SERVICE_ROLE_KEY, {
  auth: { autoRefreshToken: false, persistSession: false }
})

const RUNTIME_TABLES = ['watchers', 'links', 'attachments', 'messages', 'threads', 'items']

// The demo's event triggers ship as platform-global seed rows
// (custom/apps/demo/seed/triggers.json via `seed-app demo`). The trigger
// engine does not scope by account_id, so NULL-account rows fire for every
// tenant — no per-account clone is needed and one would double-fire.
const EXPECTED_TRG_TRIGGERS = 7

async function ensureAccount(): Promise<string> {
  const { data: existing } = await db.from('accounts').select('id').eq('slug', 'spine-demo').maybeSingle()
  if (existing?.id) return existing.id
  const { data: acctType } = await db.from('types').select('id').eq('kind', 'account').eq('slug', 'account').maybeSingle()
  if (!acctType?.id) throw new Error('account type not found')
  const { data, error } = await db.from('accounts')
    .insert({ slug: 'spine-demo', display_name: 'Spine Demo', type_id: acctType.id, is_active: true, data: { is_demo: true } })
    .select('id').single()
  if (error) throw error
  return data.id
}

async function ensureAuthUser(): Promise<string> {
  const { data: list } = await db.auth.admin.listUsers()
  const existing = list?.users?.find(u => u.email === DEMO_EMAIL)
  if (existing) {
    if (ROTATE) {
      const { error } = await db.auth.admin.updateUserById(existing.id, { password: ROTATE })
      if (error) throw error
      console.log(`rotated password for ${DEMO_EMAIL}`)
    }
    return existing.id
  }
  if (!DEMO_PASSWORD) {
    console.error('DEMO_PASSWORD required to create the demo user')
    process.exit(1)
  }
  const { data, error } = await db.auth.admin.createUser({
    email: DEMO_EMAIL,
    password: DEMO_PASSWORD,
    email_confirm: true,
    user_metadata: { full_name: 'Demo User', is_demo: true },
  })
  if (error) throw error
  console.log(`created auth user ${DEMO_EMAIL}`)
  return data.user.id
}

async function ensurePerson(accountId: string, authUid: string): Promise<void> {
  const { data: role } = await db.from('roles').select('id').eq('slug', 'system_admin').maybeSingle()
  const { data: person } = await db.from('people').select('id, account_id, role_id').eq('auth_uid', authUid).maybeSingle()
  if (person?.id) {
    const { error } = await db.from('people')
      .update({ account_id: accountId, role_id: role?.id ?? person.role_id, status: 'active', is_active: true, updated_at: new Date().toISOString() })
      .eq('id', person.id)
    if (error) throw error
    return
  }
  const { data: pType } = await db.from('types').select('id, design_schema, validation_schema').eq('kind', 'person').eq('slug', 'person').maybeSingle()
  const { error } = await db.from('people').insert({
    auth_uid: authUid,
    email: DEMO_EMAIL,
    full_name: 'Demo User',
    account_id: accountId,
    type_id: pType?.id,
    role_id: role?.id,
    status: 'active',
    is_active: true,
    design_schema: pType?.design_schema ?? {},
    validation_schema: pType?.validation_schema ?? {},
  })
  if (error) throw error
}

async function ensureTriggers(_accountId: string): Promise<void> {
  const { data: seeded, error } = await db.from('triggers')
    .select('id').is('account_id', null).eq('is_active', true).not('event_type', 'is', null)
  if (error) throw error
  const count = seeded?.length ?? 0
  if (count < EXPECTED_TRG_TRIGGERS) {
    console.warn(`only ${count}/${EXPECTED_TRG_TRIGGERS} global triggers present — run: npx spine-framework seed-app demo`)
    return
  }
  console.log(`triggers verified: ${count} active global trigger(s)`)
}

async function resetAccount(accountId: string): Promise<void> {
  for (const table of RUNTIME_TABLES) {
    const { error, count } = await db.from(table).delete({ count: 'exact' }).eq('account_id', accountId)
    if (error) console.warn(`reset ${table}: ${error.message}`)
    else console.log(`reset ${table}: ${count ?? 0} rows`)
  }
  // Embeddings for demo-account documents are account-scoped too.
  const { error } = await db.from('embeddings').delete().eq('account_id', accountId)
  if (error) console.warn(`reset embeddings: ${error.message}`)
}

async function main() {
  const accountId = await ensureAccount()
  const authUid = await ensureAuthUser()
  await ensurePerson(accountId, authUid)
  await ensureTriggers(accountId)
  if (RESET) await resetAccount(accountId)
  console.log(`\nDemo account ready: spine-demo (${accountId})`)
  console.log(`Login: ${DEMO_EMAIL}${ROTATE || (!RESET && DEMO_PASSWORD) ? ' / (password set)' : ''}`)
  if (!RESET) console.log('Re-run with --reset to wipe demo runtime records between visitors.')
}

main().catch(err => { console.error(err); process.exit(1) })
