// The compiled text the manifest depends on (output/, built by `node
// scripts/build.mjs`): its SHA-256, the top-level declaration that
// holds an offset, the import closure of the checked modules, and the
// form in which block and mutant text is keyed. Loads no compiled
// module (the coverage child imports it before coverage starts).
import { createHash } from 'node:crypto'
import { existsSync, readdirSync, readFileSync } from 'node:fs'
import { tokenizer } from 'acorn'
import { checkedModules, moduleName } from './checked.mjs'

const output = new URL('../../output/', import.meta.url)
const here = new URL('./', import.meta.url)
const tests = new URL('../../test/', import.meta.url)
/** A compiled module's URL. */
export const moduleUrl = name => new URL(`${name}/index.js`, output)
/** A compiled module's text. */
export const moduleText = name => readFileSync(moduleUrl(name), 'utf8')

/** SHA-256 of a text, hex. */
export const sha256 = text => createHash('sha256').update(text)
  .digest('hex')

const loadPattern = /load\('([^']+)'\)/g
const importPattern = /from "\.\.\/([^/"]+)\/index\.js"/g
const importsOf = name => [...moduleText(name).matchAll(importPattern)]
  .map(match => match[1])

/** The compiled modules the harness loads by name: every call of
 * `load` with a quoted module name in the harness's files
 * (harnessFiles below), and the
 * checked modules. test/effects-differential-inputs.test.mjs checks,
 * with a load hook, that everything the harness loads is in their
 * closure. */
export const harnessRoots = () => [...new Set([
  ...checkedModules.map(moduleName),
  ...harnessFiles().flatMap(([file, root]) => [...readFileSync(
    new URL(file, root), 'utf8').matchAll(loadPattern)]
    .map(match => match[1]))])].sort()

/** The import closure of the harness's roots: module name to its
 * imports. */
export const importGraph = () => {
  const graph = new Map()
  const visit = name => {
    if (graph.has(name)) return
    graph.set(name, importsOf(name))
    graph.get(name).forEach(visit)
  }
  harnessRoots().forEach(visit)
  return graph
}

const foreign = name => new URL(`${name}/foreign.js`, output)
const moduleHash = name => sha256(moduleText(name)
  + (existsSync(foreign(name)) ? readFileSync(foreign(name), 'utf8')
    : ''))
const harnessFiles = () => [
  ...readdirSync(here).filter(file => /\.(mjs|json)$/.test(file)
    && !file.startsWith('manifest-stage')).map(file => [file, here]),
  ...readdirSync(tests).filter(file => /^r0-wire.*\.mjs$/.test(file)
    && !file.endsWith('.test.mjs')).map(file => [file, tests])]

const acornVersion = JSON.parse(readFileSync(new URL(
  '../../node_modules/acorn/package.json', import.meta.url), 'utf8'))
  .version

/** The short run's key: SHA-256 of every compiled module in the
 * harness roots' import closure (with its foreign file), of the
 * harness's own files (this directory's code and pinned.json, and the
 * wire readers), by name, and the versions of node and acorn. Any
 * change makes the drift run full. */
export const inputHashes = () => ({
  tools: { node: process.version, acorn: acornVersion },
  modules: Object.fromEntries([...importGraph().keys()].sort()
    .map(name => [name, moduleHash(name)])),
  harness: Object.fromEntries(harnessFiles().sort().map(([file, root]) =>
    [file, sha256(readFileSync(new URL(file, root), 'utf8'))]))
})

/** Code with whitespace between tokens collapsed to one space (none
 * where the source has none), comments dropped, string literals kept
 * as written but for source positions: the form in which block and
 * mutant text is keyed. Text acorn cannot tokenize throws. */
export const normalized = text => {
  let written = ''
  let last = null
  for (const token of tokenizer(text, { ecmaVersion: 'latest',
    sourceType: 'module' })) {
    if (last !== null && token.start > last) written += ' '
    written += text.slice(token.start, token.end)
    last = token.end
  }
  return written.replace(position, '(line …)')
}

// The compiler writes a source position into each pattern-match
// failure; a key leaves it out, so an edit elsewhere in the source
// moves no key.
const position = /\(line \d+, column \d+ - line \d+, column \d+\)/g
const escaped = text => text.replace(/[.*+?^${}()|[\]\\]/g, '\\$&')
/** The ordinal of the span `raw` at `start` among the spans of
 * [from, to) with the same text up to whitespace and source
 * positions, counted from 1 in
 * source order: identical siblings keep distinct keys. */
export const ordinalIn = (text, from, to, start, raw) => {
  const core = raw.trim()
  const at = start + raw.indexOf(core)
  const pattern = new RegExp(core.split(position).map(part =>
    part.split(/\s+/).map(escaped).join('\\s+')).join(position.source),
  'g')
  return [...text.slice(from, to).matchAll(pattern)].filter(match =>
    from + match.index <= at).length
}

const declaration = /^(?:var|const|let) ([A-Za-z_$][\w$']*) =/gm
/** A text's top-level declarations, as [offset, name], ascending. */
export const declarationsOf = text => [...text.matchAll(declaration)]
  .map(match => [match.index, match[1]])
/** The top-level declaration holding `offset`: [start, end, name], or
 * the module's head before the first. */
export const declarationAt = (declarations, offset, length) => {
  const index = declarations.findLastIndex(([start]) => start <= offset)
  if (index < 0)
    return [0, declarations[0]?.[0] ?? length, '(module)']
  return [declarations[index][0], declarations[index + 1]?.[0] ?? length,
    declarations[index][1]]
}

/** The compiled modules whose instances depend on `target`: itself
 * and every module that imports it, directly or not, among the checked
 * modules' import closure. */
export const dependentsOf = target => {
  const graph = importGraph()
  const found = new Set([target])
  let grown = true
  while (grown) {
    grown = false
    for (const [name, imports] of graph)
      if (!found.has(name) && imports.some(item => found.has(item))) {
        found.add(name)
        grown = true
      }
  }
  return found
}
