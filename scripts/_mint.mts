import { createClient } from '@supabase/supabase-js'
import * as dotenv from 'dotenv'
import * as fs from 'fs'
dotenv.config({ path: '/Users/thistle/CascadeProjects/spine-ia/.env' })
const email = process.argv[2]
const out = process.argv[3]
const admin = createClient(process.env.SUPABASE_URL!, process.env.SUPABASE_SERVICE_ROLE_KEY!, { auth: { persistSession: false } })
const { data: link } = await admin.auth.admin.generateLink({ type: 'magiclink', email })
const token = (link as any)?.properties?.hashed_token
const { data: sess, error } = await admin.auth.verifyOtp({ type: 'magiclink', token_hash: token } as any)
if (error) { console.error(error.message); process.exit(1) }
fs.writeFileSync(out, sess.session!.access_token)
console.log(email, '-> token expires', new Date((sess.session!.expires_at ?? 0) * 1000).toISOString())
