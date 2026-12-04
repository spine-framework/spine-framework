#!/usr/bin/env node
import * as fs from 'fs'
import * as crypto from 'crypto'
import * as path from 'path'

const REPO_ROOT = process.env.CIL_REPO_ROOT || process.cwd()

function parseAttributes(raw: string): Record<string, string> {
  const attrs: Record<string, string> = {}
  const regex = /(\w+)=["']([^"']*)["']/g
  let m: RegExpExecArray | null
  while ((m = regex.exec(raw)) !== null) {
    attrs[m[1]] = m[2]
  }
  return attrs
}

interface Marker {
  stable_id: string
  start_line: number
  end_line: number
  type: string
  identity: string
  parent: string
}

function extractMarkers(content: string): Marker[] {
  const lines = content.split('\n')
  const markers: Marker[] = []
  const stack: { line: number; attrs: Record<string, string> }[] = []

  for (let i = 0; i < lines.length; i++) {
    const trimmed = lines[i].trim()
    const beginMatch =
      trimmed.match(/^(?:\/\/|--|#)\s*CIL\[BEGIN\s+(.+)\]$/)
      || trimmed.match(/^<!--\s*CIL\[BEGIN\s+(.+)\]\s*-->$/)
    const endMatch =
      trimmed.match(/^(?:\/\/|--|#)\s*CIL\[END\s+stable_id="([^"]+)"\]$/)
      || trimmed.match(/^<!--\s*CIL\[END\s+stable_id="([^"]+)"\]\s*-->$/)

    if (beginMatch) {
      const attrs = parseAttributes(beginMatch[1])
      stack.push({ line: i + 1, attrs })
    } else if (endMatch && stack.length > 0) {
      const opened = stack.pop()!
      markers.push({
        stable_id: endMatch[1],
        start_line: opened.line,
        end_line: i + 1,
        type: opened.attrs.type || 'unknown',
        identity: opened.attrs.identity || '',
        parent: opened.attrs.parent || 'none',
      })
    }
  }

  return markers
}

function main() {
  const relPath = process.argv[2]
  if (!relPath) {
    console.error('Usage: npx tsx scripts/cil-extract-markers.ts <relative-file-path>')
    process.exit(1)
  }

  const filePath = path.join(REPO_ROOT, relPath)
  if (!fs.existsSync(filePath)) {
    console.error(`File not found: ${filePath}`)
    process.exit(1)
  }

  const content = fs.readFileSync(filePath, 'utf-8')
  const fileHash = crypto.createHash('sha256').update(content, 'utf8').digest('hex')
  const markers = extractMarkers(content)

  console.log(JSON.stringify({ file_hash: fileHash, markers }, null, 2))
}

main()
