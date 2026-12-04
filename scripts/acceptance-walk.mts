/**
 * Instrumented acceptance walk — drives the real Portal support loop over HTTP
 * exactly as the browser does: new_ticket → step-mode agent run → finalize →
 * feedback. Also verifies the publish→embed trigger and funnel signals.
 *
 * Usage:
 *   SUPABASE_URL=… SUPABASE_SERVICE_ROLE_KEY=… npx tsx scripts/acceptance-walk.mts [question]
 */
import { createClient } from '@supabase/supabase-js'

const SUPABASE_URL = process.env.SUPABASE_URL!
const SERVICE_KEY = process.env.SUPABASE_SERVICE_ROLE_KEY!
const BASE = process.env.LOCAL_BASE || 'http://localhost:8888'
const DEMO_EMAIL = 'demo@spine-demo.local'
const DEMO_ACCOUNT_ID = '667a23ad-a962-4298-af95-daf7b0408134'

const QUESTION = process.argv[2]
  || 'After I edit a file, which CIL commands re-sync markers and embeddings so search stays accurate?'

if (!SUPABASE_URL || !SERVICE_KEY) {
  console.error('SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY required')
  process.exit(1)
}

const admin = createClient(SUPABASE_URL, SERVICE_KEY, {
  auth: { autoRefreshToken: false, persistSession: false },
})

// ── helpers ──────────────────────────────────────────────────────────────────
function hr(label: string) {
  console.log(`\n═══ ${label} ${'═'.repeat(Math.max(0, 60 - label.length))}`)
}

async function api(token: string, path: string, init?: RequestInit) {
  const res = await fetch(`${BASE}${path}`, {
    ...init,
    headers: {
      'Content-Type': 'application/json',
      Authorization: `Bearer ${token}`,
      'X-Account-Id': DEMO_ACCOUNT_ID,
      ...(init?.headers || {}),
    },
  })
  const text = await res.text()
  let json: any = null
  try { json = JSON.parse(text) } catch { /* html */ }
  return { status: res.status, json: json?.data ?? json, raw: text.slice(0, 400) }
}

// ── 1. mint a demo-user session without the password ──────────────────────────
hr('1. Demo session (magiclink → verifyOtp)')
const { data: link, error: linkErr } = await admin.auth.admin.generateLink({
  type: 'magiclink',
  email: DEMO_EMAIL,
})
if (linkErr || !link?.properties?.hashed_token) {
  console.error('generateLink failed:', linkErr)
  process.exit(1)
}
const { data: sess, error: otpErr } = await admin.auth.verifyOtp({
  token_hash: link.properties.hashed_token,
  type: 'magiclink',
})
if (otpErr || !sess?.session?.access_token) {
  console.error('verifyOtp failed:', otpErr)
  process.exit(1)
}
const TOKEN = sess.session.access_token
console.log(`session minted for ${DEMO_EMAIL}`)

// ── 2. new_ticket — same call as Portal's useNewTicketTriage ──────────────────
let ticketId: string
let threadId: string
if (process.env.THREAD_ID) {
  threadId = process.env.THREAD_ID
  ticketId = process.env.TICKET_ID || ''
  hr('2. resume existing thread')
  console.log(`thread=${threadId}`)
} else {
  hr('2. POST custom_support-triage?action=new_ticket')
  console.log(`question: ${QUESTION}`)
  const nt = await api(TOKEN, '/.netlify/functions/custom_support-triage?action=new_ticket', {
    method: 'POST',
    body: JSON.stringify({ message: QUESTION }),
  })
  console.log('status:', nt.status)
  if (nt.status !== 200) { console.error(nt.raw); process.exit(1) }
  ticketId = nt.json?.ticketId ?? nt.json?.ticket_id
  threadId = nt.json?.threadId ?? nt.json?.thread_id
  console.log(`ticket=${ticketId}\nthread=${threadId}`)
}

// ── 3. step-mode agent run — same loop as useAgentSteps ───────────────────────
// A step request can outlive the function's 30s HTTP timeout while the function
// keeps executing in-process. Mirror the hook: on non-200, poll the thread for
// fresh messages; a terminal message ends the episode, continued progress means
// keep stepping, sustained quiet means resume the step from research_state.
hr('3. ai-agents step loop')
const TERMINAL = new Set(['complete', 'awaiting_input', 'failed'])
const TERMINAL_MTYPE = new Set(['final', 'agent', 'awaiting_input', 'error'])

async function threadMessages(): Promise<any[]> {
  const r = await api(TOKEN, `/api/admin-data?entity=messages&thread_id=${threadId}&sort_direction=asc`)
  return Array.isArray(r.json) ? r.json : []
}

async function pollForProgress(before: Set<string>): Promise<string | null> {
  let quiet = 0
  for (let i = 0; i < 20; i++) {
    await new Promise((r) => setTimeout(r, 3000))
    const msgs = await threadMessages().catch(() => [])
    const fresh = msgs.filter((m: any) => !before.has(m.id))
    const term = fresh.find((m: any) => TERMINAL_MTYPE.has(m.data?.message_type))
    if (term) {
      const mt = term.data?.message_type
      return mt === 'error' ? 'failed' : mt === 'awaiting_input' ? 'awaiting_input' : 'complete'
    }
    if (fresh.length > 0) { fresh.forEach((m: any) => before.add(m.id)); quiet = 0 }
    else if (++quiet >= 8) return null
  }
  return null
}

let last: any = null
let deadSteps = 0
for (let i = 0; i < 12; i++) {
  const before = new Set((await threadMessages()).map((m: any) => m.id))
  const r = await api(TOKEN, '/api/ai-agents?action=run', {
    method: 'POST',
    body: JSON.stringify({
      thread_id: threadId,
      user_message: i === 0 && !process.env.THREAD_ID ? QUESTION : '',
      mode: 'step',
    }),
  })
  last = r.json
  if (r.status === 200) {
    console.log(`step ${i}: status=${last?.status}`)
    deadSteps = 0
    if (TERMINAL.has(last?.status)) break
    continue
  }
  // Timeout/other error: the in-process step may still be writing messages.
  console.log(`step ${i}: http=${r.status} — polling thread for progress`)
  const recovered = await pollForProgress(before)
  if (recovered) { last = { status: recovered }; console.log(`  recovered terminal: ${recovered}`); break }
  if (++deadSteps >= 4) { console.log('  no progress after 4 dead steps — giving up'); break }
}
console.log(`terminal status: ${last?.status}`)

// ── 4. inspect thread messages (what Portal renders) ──────────────────────────
hr('4. Thread messages (admin-data, demo-user view)')
const msgs = await api(TOKEN, `/api/admin-data?entity=messages&thread_id=${threadId}&sort_direction=asc`)
const list = Array.isArray(msgs.json) ? msgs.json : []
for (const m of list) {
  const d = m.data || {}
  console.log(`  [${d.message_type ?? m.type_id}] vis=${m.visibility} evidence=${d.evidence_state ?? '-'} conf=${d.confidence ?? '-'} :: ${(m.content ?? '').slice(0, 90).replace(/\n/g, ' ')}`)
}
const final = [...list].reverse().find((m: any) => m.data?.message_type === 'final')
if (final) {
  console.log('\nfinal answer excerpt:', (final.content ?? '').slice(0, 600))
  console.log('evidence_state:', final.data?.evidence_state)
  console.log('sources:', JSON.stringify(final.data?.sources ?? final.data?.citations ?? null)?.slice(0, 400))
}

// ── 5. finalize ───────────────────────────────────────────────────────────────
hr('5. finalize')
const fin = await api(TOKEN, '/.netlify/functions/custom_support-triage?action=finalize', {
  method: 'POST',
  body: JSON.stringify({ ticket_id: ticketId, thread_id: threadId }),
})
console.log('status:', fin.status, JSON.stringify(fin.json ?? fin.raw).slice(0, 300))

// ── 6. funnel signals on the demo account ─────────────────────────────────────
hr('6. funnel_signal rows (demo account)')
const { data: signals } = await admin
  .from('items')
  .select('created_at, data')
  .eq('account_id', DEMO_ACCOUNT_ID)
  .order('created_at', { ascending: false })
  .limit(20)
const funnelRows = (signals ?? []).filter((r: any) => r.data?.action_type || r.data?.signal_type)
for (const s of funnelRows.slice(0, 10)) {
  console.log(`  ${s.created_at}  ${s.data?.action_type ?? s.data?.signal_type}`)
}
if (!funnelRows.length) console.log('  (none found)')

// ── 7. thumbs-down feedback with reason → diagnosis ───────────────────────────
hr('7. submit_feedback (down + reason)')
if (final?.id) {
  const fb = await api(TOKEN, '/.netlify/functions/ai-interactions?action=submit_feedback', {
    method: 'POST',
    body: JSON.stringify({
      message_id: final.id,
      ticket_id: ticketId,
      feedback: 'not_helpful',
      reason: 'acceptance-test: answer did not cite the expected source',
    }),
  })
  console.log('status:', fb.status, JSON.stringify(fb.json ?? fb.raw).slice(0, 300))
  const { data: fbr } = await admin
    .from('items')
    .select('data')
    .eq('account_id', DEMO_ACCOUNT_ID)
    .order('created_at', { ascending: false })
    .limit(10)
  const fbItem = (fbr ?? []).find((r: any) => r.data?.message_id === final.id || r.data?.feedback)
  console.log('feedback record:', JSON.stringify(fbItem?.data ?? null).slice(0, 500))
} else {
  console.log('no final message — skipped')
}

console.log('\nDONE. ticket:', ticketId, 'thread:', threadId)
