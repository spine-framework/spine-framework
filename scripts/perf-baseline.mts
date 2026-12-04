/**
 * Perf baseline harness — drives the real demo support loop over HTTP and
 * decomposes where the time goes. Run BEFORE and AFTER optimization phases;
 * the numbers are the plan's regression gate for "faster without quality loss".
 *
 * Measures:
 *   - new_ticket → ticket+thread returned          (server-side provisioning)
 *   - kick → terminal agent message visible         (episode wall time)
 *   - per-step timings inside the episode           (step-mode granularity)
 *   - finalize                                      (post-episode work)
 *   - span decomposition from `logs`                (retrieve / inference /
 *                                                    save_message / request tax)
 *
 * Usage:
 *   SUPABASE_URL=… SUPABASE_SERVICE_ROLE_KEY=… \
 *     npx tsx scripts/perf-baseline.mts [question]
 *
 * Optional env:
 *   LOCAL_BASE=http://localhost:8888   (default)
 *   DEMO_EMAIL / DEMO_ACCOUNT_ID       (override fixtures)
 *   MODE=step|episode                  (default step — mirrors the client hook;
 *                                       episode relies on in-process detach)
 */
import { createClient } from '@supabase/supabase-js'

const SUPABASE_URL = process.env.SUPABASE_URL!
const SERVICE_KEY = process.env.SUPABASE_SERVICE_ROLE_KEY!
const BASE = process.env.LOCAL_BASE || 'http://localhost:8888'
const DEMO_EMAIL = process.env.DEMO_EMAIL || 'demo@spine-demo.local'
const DEMO_ACCOUNT_ID = process.env.DEMO_ACCOUNT_ID || '667a23ad-a962-4298-af95-daf7b0408134'
const MODE = (process.env.MODE || 'step') as 'step' | 'episode'

const QUESTION = process.argv[2]
  || 'After I edit a file, which CIL commands re-sync markers and embeddings so search stays accurate?'

if (!SUPABASE_URL || !SERVICE_KEY) {
  console.error('SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY required')
  process.exit(1)
}

const admin = createClient(SUPABASE_URL, SERVICE_KEY, {
  auth: { autoRefreshToken: false, persistSession: false },
})

const t0Run = Date.now()
const marks: { label: string; ms: number }[] = []
let lastMark = t0Run
function mark(label: string) {
  const now = Date.now()
  marks.push({ label, ms: now - lastMark })
  lastMark = now
  console.log(`  [+${((now - t0Run) / 1000).toFixed(1)}s] ${label}: ${now - lastMark === 0 ? '' : ''}${((marks.at(-1)!.ms) / 1000).toFixed(2)}s`)
}

async function api(token: string, path: string, init?: RequestInit) {
  const t0 = Date.now()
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
  return { status: res.status, json: json?.data ?? json, ms: Date.now() - t0, raw: text.slice(0, 300) }
}

// ── session ───────────────────────────────────────────────────────────────────
console.log(`perf-baseline — ${new Date().toISOString()}`)
console.log(`base=${BASE} mode=${MODE}`)
console.log(`question: ${QUESTION}\n`)

const { data: link } = await admin.auth.admin.generateLink({ type: 'magiclink', email: DEMO_EMAIL })
const { data: sess } = await admin.auth.verifyOtp({ token_hash: link!.properties!.hashed_token!, type: 'magiclink' })
const TOKEN = sess!.session!.access_token
mark('session mint')

// ── new_ticket ────────────────────────────────────────────────────────────────
const nt = await api(TOKEN, '/.netlify/functions/custom_demo-triage?action=new_ticket', {
  method: 'POST',
  body: JSON.stringify({ message: QUESTION }),
})
if (nt.status !== 200) { console.error('new_ticket failed:', nt.raw); process.exit(1) }
const ticketId = nt.json?.ticketId ?? nt.json?.ticket_id
const threadId = nt.json?.threadId ?? nt.json?.thread_id
console.log(`ticket=${ticketId}\nthread=${threadId}`)
mark('new_ticket')

// ── episode ───────────────────────────────────────────────────────────────────
const TERMINAL = new Set(['complete', 'awaiting_input', 'failed'])
const TERMINAL_MTYPE = new Set(['final', 'agent', 'awaiting_input', 'error'])

async function threadMessages(): Promise<any[]> {
  const r = await api(TOKEN, `/api/admin-data?entity=messages&thread_id=${threadId}&sort_direction=asc`)
  return Array.isArray(r.json) ? r.json : []
}

let terminalStatus: string | null = null
let stepTimings: number[] = []
let pollMs = 0

if (MODE === 'episode') {
  const kick = await api(TOKEN, '/api/ai-agents?action=run', {
    method: 'POST',
    body: JSON.stringify({ thread_id: threadId, user_message: QUESTION, mode: 'episode' }),
  })
  mark(`episode kick (http ${kick.status}, status=${kick.json?.status})`)
  for (let i = 0; i < 90; i++) {
    await new Promise((r) => setTimeout(r, 1000))
    const tP = Date.now()
    const msgs = await threadMessages().catch(() => [])
    pollMs += Date.now() - tP
    const term = msgs.find((m: any) => TERMINAL_MTYPE.has(m.data?.message_type))
    if (term) { terminalStatus = term.data?.message_type === 'error' ? 'failed' : 'complete'; break }
  }
  mark(`episode → terminal (${terminalStatus}, incl ${(pollMs / 1000).toFixed(1)}s polling)`)
} else {
  const before = new Set((await threadMessages()).map((m: any) => m.id))
  for (let i = 0; i < 12; i++) {
    const tS = Date.now()
    const r = await api(TOKEN, '/api/ai-agents?action=run', {
      method: 'POST',
      body: JSON.stringify({ thread_id: threadId, user_message: i === 0 ? QUESTION : '', mode: 'step' }),
    })
    stepTimings.push(Date.now() - tS)
    console.log(`  step ${i}: http=${r.status} status=${r.json?.status} ${(stepTimings.at(-1)! / 1000).toFixed(2)}s`)
    if (r.status === 200 && TERMINAL.has(r.json?.status)) { terminalStatus = r.json.status; break }
    if (r.status !== 200) {
      // in-process step may still be writing — watch briefly
      for (let j = 0; j < 15; j++) {
        await new Promise((res) => setTimeout(res, 2000))
        const tP = Date.now()
        const msgs = await threadMessages().catch(() => [])
        pollMs += Date.now() - tP
        const fresh = msgs.filter((m: any) => !before.has(m.id))
        const term = fresh.find((m: any) => TERMINAL_MTYPE.has(m.data?.message_type))
        if (term) { terminalStatus = term.data?.message_type === 'error' ? 'failed' : 'complete'; break }
      }
      if (terminalStatus) break
    }
  }
  mark(`step-mode episode → terminal (${terminalStatus}, ${stepTimings.length} steps)`)
}

// ── finalize ──────────────────────────────────────────────────────────────────
const fin = await api(TOKEN, '/.netlify/functions/custom_demo-triage?action=finalize', {
  method: 'POST',
  body: JSON.stringify({ ticket_id: ticketId, thread_id: threadId }),
})
mark(`finalize (http ${fin.status})`)

// ── span decomposition from logs ──────────────────────────────────────────────
console.log('\n═══ span decomposition (from logs table) ═══')
const { data: spans } = await admin
  .from('logs')
  .select('span_name, duration_ms, started_at, metadata')
  .eq('source_type', 'span')
  .gte('started_at', new Date(t0Run - 5000).toISOString())
  .order('started_at', { ascending: true })

if (!spans?.length) {
  console.log('  (no spans found — check logs table access)')
} else {
  const groups = new Map<string, { n: number; total: number; max: number }>()
  for (const s of spans) {
    const name = s.span_name || 'unknown'
    const g = groups.get(name) || { n: 0, total: 0, max: 0 }
    g.n++; g.total += s.duration_ms || 0; g.max = Math.max(g.max, s.duration_ms || 0)
    groups.set(name, g)
  }
  const rows = [...groups.entries()]
    .sort((a, b) => b[1].total - a[1].total)
  console.log(`  ${'span'.padEnd(34)} ${'n'.padStart(4)} ${'total'.padStart(9)} ${'mean'.padStart(8)} ${'max'.padStart(8)}`)
  for (const [name, g] of rows.slice(0, 30)) {
    console.log(`  ${name.padEnd(34)} ${String(g.n).padStart(4)} ${(g.total / 1000).toFixed(2).padStart(8)}s ${(g.total / g.n).toFixed(0).padStart(7)}ms ${g.max.toFixed(0).padStart(7)}ms`)
  }
  const reqTotal = rows.filter(([n]) => n === 'request').reduce((s, [, g]) => s + g.total, 0)
  const dbTotal = rows.filter(([n]) => n.startsWith('db.')).reduce((s, [, g]) => s + g.total, 0)
  console.log(`\n  request-span total: ${(reqTotal / 1000).toFixed(1)}s   db-span total: ${(dbTotal / 1000).toFixed(1)}s   spans seen: ${spans.length}`)
}

// ── summary ───────────────────────────────────────────────────────────────────
console.log('\n═══ wall-clock legs ═══')
let cum = 0
for (const m of marks) { cum += m.ms; console.log(`  ${m.label.padEnd(58)} ${(m.ms / 1000).toFixed(2).padStart(8)}s`) }
console.log(`  ${'TOTAL'.padEnd(58)} ${(cum / 1000).toFixed(2).padStart(8)}s`)
console.log(`\nterminal=${terminalStatus} steps=${stepTimings.length} poll_overhead=${(pollMs / 1000).toFixed(1)}s`)
console.log(`ticket=${ticketId} thread=${threadId}`)
