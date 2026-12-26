// One W3 element as Lean source: the problem `pr`, the package `P` the
// compiler read back, its index `I`, the completed index `Icu` (the
// compiled code's own completion, Complete.purs, not a second one
// written here), the recorded obligations in chunks, and the kernel
// checks. Effects/Proofs/W3/ turns passing checks into `W3` on the
// element. A chunk's expected status is the compiled code's reading
// (status.mjs), so a disagreement with the model fails the check.
import { numbered } from './names.mjs'
import { packageOf } from './package.mjs'
import { obligationOf, problemOf, recordedObligations }
  from './recorded.mjs'
import { completed, readsAll } from './status.mjs'
import { trieOf, trieText } from './index.mjs'

// Long literals are cut into definitions of this many items.
const itemsPerDefinition = 200
const list = items => `[${items.join(',\n  ')}]`
const slices = (items, size) => Array.from(
  { length: Math.ceil(items.length / size) },
  (_, index) => items.slice(index * size, (index + 1) * size))
const pair = ([key, value]) => `(${key}, ${value})`
const mapTypes = { types: 'HTy', rows: 'RecRow', effects: 'HRow',
  marks: 'Term' }

const definitions = () => {
  const texts = []
  const define = (stem, type) => text => {
    const name = `${stem}${texts.length}`
    texts.push(`def ${name} : ${type} := ${text}`)
    return name
  }
  return { texts, define }
}
const listText = (items, define) => items.length <= itemsPerDefinition
  ? list(items) : `(${slices(items, itemsPerDefinition).map(slice =>
    define(list(slice))).join(' ++ (')}${')'.repeat(
    Math.ceil(items.length / itemsPerDefinition))}`

/** The element's rendered parts: `flex` and `forced` item texts, the
 * package `P` and completed package `Pcu` as [key, text] maps, and the
 * obligations' texts with the compiled code's reading of each chunk. */
export const elementOf = ({ problem, package: pkg }, chunkSize) => {
  const pcu = completed(problem, pkg)
  const recorded = recordedObligations(problem)
  const parts = numbered(names => ({ ...problemOf(names, problem),
    P: packageOf(names, pkg), Pcu: packageOf(names, pcu),
    obligations: recorded.map(one => obligationOf(names, one)) }))
  return { ...parts, chunks: slices(parts.obligations, chunkSize),
    reads: slices(recorded, chunkSize).map(chunk => readsAll(pcu, chunk)) }
}

/** The definitions `pr`, `P`, `I` and `Icu`. */
export const dataText = element => {
  const { texts, define } = definitions()
  const lists = Object.entries(mapTypes).map(([map, type]) =>
    listText(element.P[map].map(pair), define('p', `List (Nat × ${type})`)))
  const tries = pkg => Object.entries(mapTypes).map(([map, type]) =>
    trieText(trieOf(pkg[map]), itemsPerDefinition,
      define('t', `NT ${type}`)))
  const problem = [listText(element.flex, define('f',
    'List (Nat × VSort)')), listText(element.forced, define('g',
    'List (Nat × ESrc)'))]
  const index = tries(element.P)
  const done = tries(element.Pcu)
  return [...texts, `def pr : Problem := ⟨${problem.join(', ')}⟩`,
    `def P : Pkg := ⟨${lists.join(', ')}⟩`,
    `def I : Idx := ⟨${index.join(', ')}⟩`,
    `def Icu : Idx := ⟨${done.join(', ')}⟩`].join('\n')
}

// The model folds over a whole package map, so the kernel's recursion is
// as deep as the map is long; Lean's default limit stops at some
// thousands of entries. This raises a resource limit only.
const deep = 'set_option maxRecDepth 1000000 in\n'
/** The check that `I` indexes `P`. */
export const indexedText = `${deep}theorem indexed : `
  + 'indexes P I = true := by decide +kernel'
/** The check that `Icu` is the completed index. */
export const completesText = `${deep}theorem completes :\n    `
  + 'idxBEq (completeI pr I) Icu = true := by decide +kernel'

/** Chunk `at`: its obligations and its status check. An obligation nests
 * as deep as its types do, about 250 in the corpus's type-depth fixture. */
export const chunkText = (element, at) => [
  `${deep}def c${at} : List MObl := ${list(element.chunks[at])}`,
  `${deep}theorem ok${at} : chunkStatus (trieReader Icu) c${at} =`,
  `    ${element.reads[at] ? 'some true' : 'none'} := by decide +kernel`
].join('\n')

/** The element as the corpus lists it, and `W3` on it from its checks. */
export const finalText = element => {
  const names = element.chunks.map((_, at) => `c${at}`)
  const passed = element.reads.reduceRight((rest, reads, at) =>
    `(.${reads ? 'written' : 'unread'} ok${at} ${rest})`, '.nil')
  // The proof nests once per chunk, 401 deep in the largest element.
  return ['def element : Problem × List MObl × Pkg :=',
    `  (pr, List.flatten [${names.join(', ')}], P)`,
    `${deep}theorem w3 : W3 [element] :=`,
    `  w3_of_chunks (cs := [${names.join(', ')}]) indexed completes`,
    `    ${passed}`].join('\n')
}
