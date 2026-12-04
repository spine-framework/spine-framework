import { describe, it, expect } from 'vitest'
import { readFileSync } from 'fs'
import { join } from 'path'

// docs/plans/ is internal working material and must never ship. It is
// currently unreachable on every channel — npm's `files` field is an
// allowlist that grants only docs/articles/, export-standalone copies no
// docs/ at all, and docs-manifest.json stamps only living:* classes
// (docs/plans is point-in-time). The one place a future edit could leak
// it is broadening the npm allowlist — this test makes that a deliberate
// change, not an accident.

const REPO = join(__dirname, '../../..')

const pkg = JSON.parse(readFileSync(join(REPO, 'package.json'), 'utf8'))

const docGrants = (pkg.files as string[]).filter(
  f => !f.startsWith('!') && (f === 'docs' || f.startsWith('docs/'))
)

describe('npm files allowlist', () => {
  it('grants nothing under docs/ except docs/articles/', () => {
    expect(docGrants).toEqual(['docs/articles/'])
  })
})
