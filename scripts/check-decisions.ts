// Release-gate entry point for decision-record validation. The unit suite
// runs the same validator non-strict (warnings); `npm run verify:decisions`
// runs this script with --strict so an unapproved `status: proposed` record
// fails the release gate for real — the strictProposed option existing is
// not enforcement; this invocation is.
//
// usage: tsx scripts/check-decisions.ts [--strict] [--root <dir>]

import { resolve } from 'node:path'
import { pathToFileURL } from 'node:url'
import { validateDecisions } from '../.framework/cli/lib/decision-records.ts'

export function main(argv: string[]): number {
  const strict = argv.includes('--strict')
  const rootIdx = argv.indexOf('--root')
  const root = rootIdx >= 0 ? resolve(argv[rootIdx + 1]) : process.cwd()

  const { problems } = validateDecisions(root, { strictProposed: strict })
  for (const p of problems) {
    console.log(`${p.level === 'error' ? '✗' : '⚠'} ${p.file}: ${p.message}`)
  }
  const errors = problems.filter(p => p.level === 'error')
  if (errors.length) {
    console.error(`\n❌ ${errors.length} decision-record error(s)`)
    return 1
  }
  console.log(`\n✅ decision records clean (${problems.length} warning(s)${strict ? ', strict mode' : ''})`)
  return 0
}

if (process.argv[1] && import.meta.url === pathToFileURL(resolve(process.argv[1])).href) {
  process.exit(main(process.argv.slice(2)))
}
