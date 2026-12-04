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

function generateValidationSchema(designSchema: any) {
  const validationSchema: any = { fields: {} }
  if (!designSchema?.fields) return validationSchema

  for (const [fieldName, fieldDef] of Object.entries(designSchema.fields)) {
    const field = fieldDef as any
    const validationField: any = {
      data_type: field.data_type,
      required: field.required,
    }
    if (field.validation) Object.assign(validationField, field.validation)
    if (field.options) validationField.options = field.options
    validationSchema.fields[fieldName] = validationField
  }
  return validationSchema
}

async function run() {
  const { data: types, error } = await db
    .from('types')
    .select('id, slug, design_schema')
    .like('slug', 'ao_%')

  if (error) {
    console.error('fetch error:', error.message)
    return
  }

  for (const type of types || []) {
    const validation = generateValidationSchema(type.design_schema)
    const { error: upErr } = await db
      .from('types')
      .update({ validation_schema: validation })
      .eq('id', type.id)
    if (upErr) {
      console.error(`  ${type.slug}: ${upErr.message}`)
    } else {
      console.log(`  ${type.slug}: validation_schema generated`)
    }
  }
}

run().catch(console.error)
