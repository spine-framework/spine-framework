// Repair CIL chunk markers in source files to match AST proposals.
// Strips all CIL[BEGIN]/CIL[END] markers, re-derives chunk boundaries from the
// TypeScript AST (mirroring .framework/mcp/tools/cil/validate.ts proposeAstChunks),
// re-inserts paired markers, keeps existing CIL[DOC-*] comment blocks attached to
// the declaration immediately below them, and inserts minimal DOC scaffolds for
// chunks that lack any DOC tags.
//
// Usage: node scripts/cil-repair-markers.mjs <file1> [file2 ...]
import fs from 'node:fs'
import path from 'node:path'
import ts from 'typescript'

const REPO = process.cwd()
const markerRe = /^\s*\/\/\s*CIL\[(BEGIN|END)\s/
const beginRe = /^\s*\/\/\s*CIL\[BEGIN\s/
const endRe = /^\s*\/\/\s*CIL\[END\s/
const docRe = /^\s*\/\/\s*CIL\[DOC-/

function detectLanguage(fp) {
  if (fp.endsWith('.tsx')) return 'typescriptreact'
  if (fp.endsWith('.ts')) return 'typescript'
  if (fp.endsWith('.jsx')) return 'javascriptreact'
  if (fp.endsWith('.js')) return 'javascript'
  return 'typescript'
}

// Mirror of proposeAstChunks in .framework/mcp/tools/cil/validate.ts
function proposeAstChunks(content, canonicalPath, language) {
  const proposals = []
  const scriptKind =
    language === 'typescript' ? ts.ScriptKind.TS :
    language === 'typescriptreact' ? ts.ScriptKind.TSX :
    language === 'javascript' ? ts.ScriptKind.JS :
    ts.ScriptKind.JSX
  const sourceFile = ts.createSourceFile(canonicalPath, content, ts.ScriptTarget.Latest, true, scriptKind)
  const imports = sourceFile.statements.filter(s => ts.isImportDeclaration(s))
  let headerStart = 1
  let headerEnd = 1
  if (imports.length > 0) {
    headerStart = sourceFile.getLineAndCharacterOfPosition(imports[0].getStart(sourceFile)).line + 1
    headerEnd = sourceFile.getLineAndCharacterOfPosition(imports[imports.length - 1].getEnd()).line + 1
  }
  proposals.push({ stable_id: `${canonicalPath}:module_header:module_header`, identity: 'module_header', type: 'module_header', line_start: headerStart, line_end: headerEnd })
  function addSymbol(name, type, node) {
    const start = sourceFile.getLineAndCharacterOfPosition(node.getStart(sourceFile)).line + 1
    const end = sourceFile.getLineAndCharacterOfPosition(node.getEnd()).line + 1
    proposals.push({ stable_id: `${canonicalPath}:${name.toLowerCase()}:${type}`, identity: name, type, line_start: start, line_end: end })
  }
  ts.forEachChild(sourceFile, (node) => {
    if (ts.isFunctionDeclaration(node) && node.name) addSymbol(node.name.text, 'function', node)
    else if (ts.isClassDeclaration(node) && node.name) addSymbol(node.name.text, 'class', node)
    else if (ts.isInterfaceDeclaration(node) && node.name) addSymbol(node.name.text, 'interface', node)
    else if (ts.isTypeAliasDeclaration(node) && node.name) addSymbol(node.name.text, 'type', node)
    else if (ts.isVariableStatement(node)) {
      for (const decl of node.declarationList.declarations) {
        if (ts.isIdentifier(decl.name)) { addSymbol(decl.name.text, 'constant', node); break }
      }
    }
  })
  return proposals
}

// innerCodeBoundary equivalent — first/last line inside [start,end] that is not
// a marker, a DOC tag, or blank. Used to sanity-check the result.
function innerCode(lines, s, e) {
  const re = /^\s*(?:\/\/|--|#)\s*CIL\[(BEGIN|END)\s+stable_id=/
  while (s <= e && (re.test(lines[s - 1]) || docRe.test(lines[s - 1]) || lines[s - 1].trim() === '')) s++
  while (e >= s && (re.test(lines[e - 1]) || docRe.test(lines[e - 1]) || lines[e - 1].trim() === '')) e--
  return { start: s, end: e }
}

function docScaffold(p) {
  const file = p.stable_id.split(':')[0]
  const kindWord = p.type === 'module_header' ? 'module' : `${p.identity} ${p.type}`
  const lines = [
  ]
  if (p.type === 'module_header') {
  } else {
  }
  return lines
}

function repair(filePath) {
  const abs = path.join(REPO, filePath)
  const original = fs.readFileSync(abs, 'utf-8')
  const canonical = `~/${filePath.replace(/^\//, '')}`
  const language = detectLanguage(filePath)

  // 1. Strip BEGIN/END marker lines and any previously-inserted scaffold DOC
  //    blocks (a scaffold block is a contiguous run of CIL[DOC-*] lines whose
  //    RESPONSIBILITY says "Implements the ..."). Keep real DOC tags.
  const rawLines = original.split('\n')
  const scaffoldIdx = new Set()
  {
    let i = 0
    while (i < rawLines.length) {
      if (docRe.test(rawLines[i])) {
        let j = i
        const block = []
        while (j < rawLines.length && docRe.test(rawLines[j])) { block.push(rawLines[j]); j++ }
        const isScaffold =
          block.some(l => /responsibility="Implements the /.test(l)) &&
          block.some(l => /score="0\.8"/.test(l)) &&
          !block.some(l => /DOC-VECTOR/.test(l))
        if (isScaffold) {
          for (let k = i; k < j; k++) scaffoldIdx.add(k)
        }
        i = j
      } else i++
    }
  }
  const stripped = rawLines.filter((l, idx) => !markerRe.test(l) && !scaffoldIdx.has(idx))
  const strippedContent = stripped.join('\n')

  // 2. Proposals on the stripped content.
  const proposals = proposeAstChunks(strippedContent, canonical, language)
  if (proposals.length === 0) { console.log(`SKIP ${filePath}: no proposals`); return false }
  const importsCount = strippedContent.split('\n').filter(l => /^import\s/.test(l)).length

  // 3. For each proposal, decide insert points in stripped-line coordinates.
  //    BEGIN goes above the contiguous block of CIL[DOC-*]/comment lines that
  //    sits immediately above line_start (belongs to this decl), else at
  //    line_start. For module_header, BEGIN goes at the top of the leading
  //    comment/doc block (start of file preamble).
  const inserts = [] // {lineIdx(0-based position BEFORE which), lines: string[]}
  const ends = []    // {afterLine(1-based), line}
  const usedRanges = []

  // module_header only when the file has imports (repo convention: files
  // without imports have no module_header chunk).
  const header = proposals[0]
  const importsExist = importsCount > 0
  const hBegin = 1
  if (importsExist) {
  }

  // Other proposals: compute BEGIN positions first so module_header END can
  // never overlap the first sibling.
  const siblingBegins = []
  for (const p of proposals.slice(1)) {
    let beginAt = p.line_start
    let j = p.line_start - 2
    let hasDocBlock = false
    while (j >= 0 && docRe.test(stripped[j])) { hasDocBlock = true; j-- }
    if (hasDocBlock) beginAt = j + 2
    siblingBegins.push({ p, beginAt, hasDocBlock })
  }

  // END after last import line.
  if (importsExist) {
    // module doc scaffold if the header region lacks DOC tags
    const preambleEnd = Math.min(header.line_end, stripped.length)
    let hasDoc = false
    for (let k = 0; k < preambleEnd; k++) if (docRe.test(stripped[k])) { hasDoc = true; break }
    if (!hasDoc) {
      inserts.push({ before: hBegin + 1, lines: docScaffold(header).concat(['']) })
    }
  }

  // Sibling markers — BEGIN and any scaffold go in ONE insert so the scaffold
  // lands between BEGIN and the declaration (not inside the decl body).
  for (const { p, beginAt, hasDocBlock } of siblingBegins) {
    inserts.push({ before: beginAt, lines: hasDocBlock ? [markerLine] : [markerLine, ...docScaffold(p)] })
  }

  // 5. Apply edits: process inserts+ends bottom-up on stripped lines.
  const ops = []
  for (const ins of inserts) ops.push({ pos: ins.before, kind: 'insert', lines: ins.lines })
  for (const e of ends) ops.push({ pos: e.after + 1, kind: 'insert', lines: [e.line] })
  ops.sort((a, b) => b.pos - a.pos)
  const out = stripped.slice()
  for (const op of ops) {
    out.splice(op.pos - 1, 0, ...op.lines)
  }
  const result = hoistHeaderComments(out.join('\n').split('\n'), canonical).join('\n')

  // 6. Sanity: re-run proposals on result? Line numbers shift; instead verify
  //    inner code boundaries roughly match by reparsing markers.
  fs.writeFileSync(abs, result)
  console.log(`REPAIRED ${filePath}: ${proposals.length} chunks`)
  return true
}

// The validator treats any non-marker/non-DOC/non-blank line inside
// module_header as "inner code" and expects it to equal the import range.
// JSDoc/plain comment blocks inside the header must be hoisted above BEGIN.
function hoistHeaderComments(lines, canonical) {
  const beginIdx = lines.findIndex(l => l.includes(`CIL[BEGIN stable_id="${canonical}:module_header:module_header"`))
  if (beginIdx === -1) return lines
  const endIdx = lines.findIndex((l, i) => i > beginIdx && l.includes(`CIL[END stable_id="${canonical}:module_header:module_header"`))
  if (endIdx === -1) return lines
  const inside = lines.slice(beginIdx + 1, endIdx)
  const keep = []
  const hoist = []
  let inImport = false
  for (const l of inside) {
    const t = l.trim()
    if (inImport) {
      keep.push(l)
      if (t.includes(' from ') || t.endsWith(';') || t.endsWith('}') && /from\s+['"]/.test(t)) inImport = false
      continue
    }
    if (docRe.test(l) || t === '') { keep.push(l); continue }
    if (/^import\s/.test(t)) {
      keep.push(l)
      if (!(t.includes(' from ') || t.endsWith(';'))) inImport = true
      continue
    }
    hoist.push(l)
  }
  if (hoist.length === 0) return lines
  return [...lines.slice(0, beginIdx), ...hoist, lines[beginIdx], ...keep, ...lines.slice(endIdx)]
}

const files = process.argv.slice(2)
for (const f of files) {
  try { repair(f) } catch (e) { console.log(`FAIL ${f}: ${e.message}`) }
}
