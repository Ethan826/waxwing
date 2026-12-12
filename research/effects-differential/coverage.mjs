// V8 block coverage of the checked modules (case-selection design §2.2,
// §2.3; node:inspector, no dependency), read in a child process
// (coverage-run.mjs) so that coverage starts before the modules load.
// A block is a maximal span of a module's text whose innermost reported
// range has the same count, as V8's precise block coverage reports it
// (match arms, guards, inlined && and ||, closures). It cannot see
// decisions inside helpers (`check`, `maybe`, `any`, `traverse`): the
// outcomes and the mutants carry those.
// V8 leaves out a function that has not run since the last reset, so
// every function of the text (found by acorn, already a dependency)
// starts at count 0 and takes V8's count only where V8 reports it.
// Coverage starts before any checked module loads, so module
// initializers are measured; a checked module missing from V8's report
// throws rather than being skipped.
// An unreached block is keyed by the top-level declaration holding it
// and its text, whitespace collapsed; spans of punctuation only are
// dropped.
import { spawnSync } from 'node:child_process'
import { parse } from 'acorn'
import { fileURLToPath } from 'node:url'
import { declarationAt, declarationsOf, normalized, ordinalIn, sha256 }
  from './compiled.mjs'

const runner = fileURLToPath(new URL('coverage-run.mjs', import.meta.url))
const punctuation = /^[\s{}();,]*$/

const isNode = value => typeof value?.type === 'string'
const childrenOf = node => Object.values(node).flatMap(value =>
  Array.isArray(value) ? value.filter(isNode) : isNode(value) ? [value]
    : [])

/** Every function's span in a module text, as a V8 range of count 0. */
export const functionSpans = text => {
  const spans = []
  const visit = node => {
    if (node.type.includes('Function'))
      spans.push({ startOffset: node.start, endOffset: node.end,
        count: 0, written: true })
    childrenOf(node).forEach(visit)
  }
  visit(parse(text, { ecmaVersion: 'latest', sourceType: 'module' }))
  return spans
}

// Outer ranges first; on one span, V8's report after the written zero.
const nesting = (left, right) => left.startOffset - right.startOffset
  || right.endOffset - left.endOffset
  || Number(right.written ?? false) - Number(left.written ?? false)

/** A script's per-character counts: each character takes its innermost
 * range's count, a function V8 did not report counting 0. */
export const countsOf = (text, functions, spans = functionSpans(text)) => {
  const counts = new Float64Array(text.length).fill(-1)
  ;[...spans, ...functions.flatMap(entry => entry.ranges)].sort(nesting)
    .forEach(range => counts.fill(range.count, range.startOffset,
      Math.min(range.endOffset, text.length)))
  return counts
}

/** The maximal spans whose count `chosen` accepts, as [start, end]. */
export const spansOf = (counts, chosen) => {
  const spans = []
  let start = -1
  for (let at = 0; at <= counts.length; at += 1) {
    const inside = at < counts.length && chosen(counts[at])
    if (inside && start < 0) start = at
    if (!inside && start >= 0) {
      spans.push([start, at])
      start = -1
    }
  }
  return spans
}

/** A module's unreached blocks: { module, function, text, ordinal },
 * `ordinal` the block's place among the declaration's spans with the
 * same raw text (compiled.mjs `ordinalIn`). */
export const unreachedIn = (module, text, functions) => {
  const declarations = declarationsOf(text)
  return spansOf(countsOf(text, functions), count => count === 0)
    .filter(([start, end]) => !punctuation.test(text.slice(start, end)))
    .map(([start, end]) => {
      const [from, to, name] = declarationAt(declarations, start,
        text.length)
      const raw = text.slice(start, end)
      return { module, function: name, text: normalized(raw),
        ordinal: ordinalIn(text, from, to, start, raw) }
    })
}

/** Every checked module's unreached blocks from one V8 report
 * (`scripts`: module name to its functions), over the inventory
 * `texts` (module name to text): a module the report lacks throws. */
export const unreachedOver = (texts, scripts) => [...texts].flatMap(
  ([name, text]) => {
    if (!scripts.has(name))
      throw new Error(`coverage: checked module ${name} is missing from `
        + 'V8\'s report')
    return unreachedIn(name, text, scripts.get(name))
  }).sort((left, right) => blockKey(left) < blockKey(right) ? -1 : 1)

// The syntax nodes whose reach selection records: every statement,
// each side of a conditional, and the right operand of && and ||.
const branches = (node, parent) => node.type.endsWith('Statement')
  || parent?.type === 'ConditionalExpression' && node !== parent.test
  || parent?.type === 'LogicalExpression' && node === parent.right

/** The selection elements of a module text: [offset, key] for each
 * branch node inside a function, keyed as pins are (declaration,
 * normalized text, here by SHA-256, and ordinal among the declaration's
 * nodes with the same text), so the keys depend on the text alone. */
export const blockNodes = (module, text) => {
  const declarations = declarationsOf(text)
  const found = []
  const visit = (node, parent, nested) => {
    if (nested && branches(node, parent)) found.push(node)
    childrenOf(node).forEach(child => visit(child, node,
      nested || node.type.includes('Function')))
  }
  visit(parse(text, { ecmaVersion: 'latest', sourceType: 'module' }), null,
    false)
  const seen = new Map()
  return found.sort((left, right) => left.start - right.start
    || right.end - left.end).map(node => {
    const [, , name] = declarationAt(declarations, node.start, text.length)
    const base = `${module}.${name}: ${sha256(normalized(text.slice(
      node.start, node.end))).slice(0, 16)}`
    seen.set(base, (seen.get(base) ?? 0) + 1)
    return [node.start, `${base} #${seen.get(base)}`]
  })
}

/** A block's key in the manifest. */
export const blockKey = block =>
  `${block.module}.${block.function}: ${block.text} #${block.ordinal}`

// V8's optimizing tiers can inline a function and leave its block
// counters unreached for a case that ran it: measured, two selection
// passes over the same build disagreed on 29 of the defer and entry
// cases (branches of Handler `check`). The child runs on the
// interpreter and baseline compiler only (`--max-opt=0`).
const v8Flags = ['--max-opt=0']

const childRun = (mode, plant, only) => {
  const result = spawnSync(process.execPath, [...v8Flags, runner, mode,
    JSON.stringify(plant ?? null), JSON.stringify(only ?? null)],
  { encoding: 'utf8', maxBuffer: 1 << 30 })
  if (result.status !== 0)
    throw new Error(`coverage-run ${mode} failed: ${result.stderr}`)
  return JSON.parse(result.stdout)
}

/** The whole pool under coverage: every unreached block, sorted by
 * key. For the harness's own tests, `plant` ({ module, text }) loads
 * that checked module from the given text in place of output/'s, and
 * `only` (unit names) runs those units alone. */
export const poolUnreached = (plant, only) => childRun('pool', plant, only)

/** Each case's reached blocks (for selection): per unit, each case's
 * signature index, and each signature's reached block keys
 * (`blockNodes`). `only`, a list of unit names, limits the run. */
export const caseBlocks = only => childRun('cases', undefined, only)
