import { describe, it, expect } from 'vitest'
import { readFileSync } from 'fs'
import { join } from 'path'

// Presence guard for the always-on attribution markers
// (decision spine-framework:0040-framework-attribution-markers). Every
// marker lives in a framework-owned file so it ships with install and
// upgrade — a removal or rename is a deliberate change to the record,
// not a routine edit.

const REPO = join(__dirname, '../../..')

const read = (p: string) => readFileSync(join(REPO, p), 'utf8')

describe('framework attribution markers', () => {
  const html = read('.framework/index.html')

  it('stamps the generator meta tag in index.html', () => {
    expect(html).toContain('<meta name="generator" content="Spine Framework" />')
  })

  it('stamps the source comment in index.html', () => {
    expect(html).toContain('<!-- Built with Spine Framework | https://spine-framework.com -->')
  })

  it('marks the html element with data-framework', () => {
    expect(html).toMatch(/<html[^>]*data-framework="spine-framework"/)
  })

  it('sends X-Powered-By in the shipped netlify.toml headers', () => {
    expect(read('netlify.toml')).toContain('X-Powered-By = "Spine Framework"')
  })

  it('sends X-Powered-By on function responses via the shared json() helper', () => {
    // Netlify [[headers]] does not reach function responses — verified on
    // the dev deploy. The shared response constructor is the fallback
    // decided in 0040 so /api/* carries the marker too.
    expect(read('.framework/functions/_shared/middleware.ts')).toContain(
      "'X-Powered-By': 'Spine Framework'"
    )
  })

  it('serves a machine-readable marker at /spine-framework.json', () => {
    const marker = JSON.parse(read('.framework/public/spine-framework.json'))
    expect(marker).toEqual({
      generator: 'Spine Framework',
      url: 'https://spine-framework.com',
    })
  })

  it('ships humans.txt crediting Spine Framework', () => {
    const humans = read('.framework/public/humans.txt')
    expect(humans).toContain('Spine Framework')
    expect(humans).toContain('https://spine-framework.com')
  })

  it('carries no version string in any marker', () => {
    const markers = [
      '<meta name="generator" content="Spine Framework" />',
      'X-Powered-By = "Spine Framework"',
      read('.framework/public/spine-framework.json'),
    ]
    for (const m of markers) expect(m).not.toMatch(/\d+\.\d+\.\d+/)
  })
})
