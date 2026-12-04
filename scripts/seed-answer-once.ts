#!/usr/bin/env tsx
/**
 * Manual seed script for custom/apps/answer-once.
 * Mirrors the seedApp logic in .framework/cli/commands/install-app.ts
 * without requiring an npm publish.
 */
import { createClient } from '@supabase/supabase-js'
import { readFileSync, existsSync } from 'fs'
import { join, resolve } from 'path'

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

const PROJECT_ROOT = resolve(process.cwd())
const APP_DIR = join(PROJECT_ROOT, 'custom/apps/answer-once')
const APP_SLUG = 'answer-once'

const SUPABASE_URL = process.env.SUPABASE_URL
const SERVICE_ROLE_KEY = process.env.SUPABASE_SERVICE_ROLE_KEY

if (!SUPABASE_URL || !SERVICE_ROLE_KEY) {
  console.error('SUPABASE_URL and SUPABASE_SERVICE_ROLE_KEY must be set')
  process.exit(1)
}

const db = createClient(SUPABASE_URL, SERVICE_ROLE_KEY, {
  auth: { persistSession: false },
})

interface SeedEntry {
  file: string
  table: string
  conflict: string
  inject_app_id?: boolean
  ignore_duplicates?: boolean
  permissions_patch?: boolean
}

async function main() {
  const manifest = JSON.parse(readFileSync(join(APP_DIR, 'manifest.json'), 'utf8'))

  const { data: appRow, error: appErr } = await db
    .from('apps')
    .upsert(
      {
        slug: APP_SLUG,
        name: manifest.name ?? APP_SLUG,
        description: manifest.description ?? '',
        version: manifest.version ?? '1.0.0',
        nav_items: manifest.nav_items ?? [],
        app_type: 'custom',
        source: 'npm',
        is_active: true,
        route_prefix: manifest.route_prefix ?? '/' + APP_SLUG,
        renderer: manifest.renderer ?? 'custom',
        prod_domain: manifest.prod_domain ?? null,
        prod_domains: manifest.prod_domains ?? null,
        preview_route_prefix: manifest.preview_route_prefix ?? null,
        prod_route_prefix: manifest.prod_route_prefix ?? null,
        required_roles: manifest.required_roles ?? [],
        min_role: manifest.required_roles?.[0] ?? null,
        config: manifest.config ?? undefined,
        metadata: manifest.metadata ?? undefined,
      },
      { onConflict: 'slug' }
    )
    .select('id')
    .single()

  if (appErr || !appRow?.id) {
    console.error(`Could not upsert app row: ${appErr?.message ?? 'no id returned'}`)
    process.exit(1)
  }

  const appId = appRow.id
  console.log(`App registered (id: ${appId})`)

  const seedEntries: SeedEntry[] = Array.isArray(manifest.seed) ? manifest.seed : []

  for (const entry of seedEntries) {
    const filePath = join(APP_DIR, entry.file)
    if (!existsSync(filePath)) {
      console.log(`  ${entry.file} not found, skipping`)
      continue
    }

    let records: Record<string, any>[]
    try {
      records = JSON.parse(readFileSync(filePath, 'utf8'))
    } catch {
      console.warn(`  Could not parse ${entry.file}, skipping`)
      continue
    }

    if (!Array.isArray(records) || records.length === 0) {
      console.log(`  ${entry.file} is empty, skipping`)
      continue
    }

    const injectAppId = entry.inject_app_id !== false
    console.log(`  Seeding ${records.length} record(s) from ${entry.file} -> ${entry.table}...`)

    for (const record of records) {
      const row = injectAppId ? { ...record, app_id: appId } : { ...record }
      const { error } = await db
        .from(entry.table)
        .upsert(row, {
          onConflict: entry.conflict,
          ignoreDuplicates: entry.table === 'types' || entry.ignore_duplicates === true,
        })
      if (error) {
        const label = record.slug ?? record.name ?? JSON.stringify(record).slice(0, 40)
        console.warn(`    ${entry.table} "${label}": ${error.message}`)
      }
    }

    console.log(`  ${entry.table} seeded`)
  }

  console.log('Done.')
}

main().catch((err) => {
  console.error(err)
  process.exit(1)
})
