// The independent check that the generated Lean data is what the compiler
// recorded (fast-checker review 2026-12-13, item (b)). It reads the
// modules' text back (lean-text.mjs), builds the compiler's side anew
// (compiled-tree.mjs) and compares each element whole: the problem, the
// recorded obligations in order (all chunks joined) and the package.
// Names agree when one renaming per kind of name, one-to-one over the
// element, takes the compiler's names to the export's numbers. It also
// checks that the corpus theorem's list holds each corpus declaration
// with a package exactly once.
//
// The numbers must also keep the compiler's order where the model sorts
// by them (order.mjs), and the text may hold nothing but the exporter's
// forms (lean-forms.mjs), so that Lean reads what this file reads.
//
// It shares with the exporter, so that a fault in any of these would show
// in neither:
// - corpus.mjs, which chooses the declarations and runs the compiler, and
//   the compiler's result objects themselves;
// - `Recorded.fields`, and the reading of an obligation as
//   `effects.obligations[i].value`;
// - the wire readers of wire.mjs: `reader`, `identityOf` and `pairsOf`,
//   the last checked against the size each compiled map reports;
// - the compiled functions `flexDomain`, `forcedTails` and `holeIndex`: a
//   wrong `forcedTails` would weaken both sides' problem;
// - the compiled orders, which the exporter also sorts names by.
// It compares the parts of a record the model has, not all the compiler
// records. It does not read the indices `I` and `Icu`: the kernel checks
// those against the package.
import { compiledTree } from './compiled-tree.mjs'
import { namespacesOf } from './lean-forms.mjs'
import { parseTerm, resolved } from './lean-text.mjs'
import { orderFaults } from './order.mjs'

const textLimit = 120
const shown = tree => JSON.stringify(tree).slice(0, textLimit)

// The first place two trees differ, or null. `renaming` holds, for each
// kind of name, both directions of the matches so far.
const difference = (expected, found, renaming, path = 'element') => {
  const differs = () => `${path}: the compiler has ${shown(expected)}, `
    + `the export ${shown(found)}`
  if (!Array.isArray(expected) || !Array.isArray(found))
    return expected === found ? null : differs()
  if (expected[0] === 'name') {
    const [, kind, key, value] = expected
    if (found[0] !== 'number') return differs()
    renaming[kind] ??= { numbers: new Map(), keys: new Map(),
      matched: new Map() }
    const { numbers, keys, matched } = renaming[kind]
    if (!numbers.has(key) && !keys.has(found[1])) {
      numbers.set(key, found[1])
      keys.set(found[1], key)
      matched.set(value, found[1])
    }
    return numbers.get(key) === found[1] ? null : differs()
  }
  if (expected.length !== found.length)
    return `${path}: the compiler has ${expected.length - 1} parts, `
      + `the export ${found.length - 1}`
  for (let at = 0; at < expected.length; at += 1) {
    const inner = difference(expected[at], found[at], renaming,
      `${path}.${at}`)
    if (inner !== null) return inner
  }
  return null
}

const prefix = 'Effects.W3.'
// The names the corpus theorem's list joins, group by group.
const listedElements = spaces => {
  const bodyOf = (space, name) => {
    const found = spaces.get(`${prefix}${space}`)?.definitions.get(name)
    if (found === undefined) throw new Error(`${space} has no ${name}`)
    return parseTerm(found)
  }
  const joined = tree => tree[0] === 'join'
    ? [...joined(tree[1]), ...joined(tree[2])]
    : tree[0] === 'list' ? tree.slice(1) : [tree]
  const inside = (tree, suffix) => {
    if (tree[0] !== 'term' || tree.length !== 2 || !tree[1].endsWith(suffix))
      throw new Error(`unexpected ${shown(tree)} in the corpus`)
    return tree[1].slice(0, -suffix.length)
  }
  return joined(bodyOf('Corpus', 'C')).flatMap(group =>
    joined(bodyOf(inside(group, '.C'), 'C')).map(element =>
      inside(element, '.element')))
}
const repeated = items => items.filter((item, at) =>
  items.indexOf(item) !== at)
const sameList = (left, right) =>
  JSON.stringify(left) === JSON.stringify(right)

const mentionsRecord = tree => Array.isArray(tree)
  && ((tree[0] === 'term' && tree[1] === '.record')
    || tree.some(mentionsRecord))
// Whether an element's proof leaves a chunk unread. Lean refuses a proof
// that says so of a chunk that reads, or the reverse.
const unread = space => space.theorems.get('w3')?.proof.includes(
  '.unread ') ?? false

// The recorded obligations of an export, from `List.flatten [c0, ...]`.
// Any other form is refused, not read as an empty list.
const joinedChunks = tree => {
  const [kind, head, chunks, ...rest] = tree
  if (kind !== 'term' || head !== 'List.flatten' || rest.length > 0
    || chunks?.[0] !== 'list'
    || chunks.slice(1).some(chunk => chunk[0] !== 'list'))
    throw new Error(`the obligations are not joined chunks: ${shown(tree)}`)
  return ['list', ...chunks.slice(1).flatMap(chunk => chunk.slice(1))]
}

// One element's differences: its data, its numbering, its statement.
const elementDifferences = (expected, space) => {
  const exported = resolved(space, 'element')
  exported[2] = joinedChunks(exported[2])
  const renaming = {}
  const first = difference(expected, exported, renaming)
  return [...first === null ? orderFaults(renaming) : [first],
    ...space.theorems.get('w3')?.states === 'W3 [element]' ? []
      : ['its theorem is not W3 [element]']]
}

const listDifferences = (packages, listed, inCorpus) => {
  const ats = listed.map(({ at }) => at)
  return [
    ...sameList(packages.map(({ at }) => at), ats) ? []
      : ['the elements listed are not the corpus declarations with a '
        + 'package, in order'],
    ...sameList(inCorpus, listed.map(({ name }) => name)) ? []
      : ['the corpus theorem does not list the elements, in order'],
    ...repeated(ats).length + repeated(inCorpus).length === 0 ? []
      : ['an element is listed twice']]
}

const compared = (declarations, files, listed, treeOf) => {
  const spaces = namespacesOf(files.filter(({ name }) =>
    name.endsWith('.lean')))
  const packages = declarations.filter(({ stage }) => stage === 'package')
  const differences = listDifferences(packages, listed,
    listedElements(spaces))
  const counts = { packages: packages.length, obligations: 0,
    withRecords: 0, none: 0 }
  const names = new Map(listed.map(({ at, name }) => [at, name]))
  for (const found of packages) {
    const space = spaces.get(`${prefix}${names.get(found.at)}`)
    if (space === undefined) {
      differences.push(`${found.at}: no exported element`)
      continue
    }
    const expected = treeOf(found)
    differences.push(...elementDifferences(expected, space).map(one =>
      `${found.at}: ${one}`))
    counts.obligations += expected[2].length - 1
    counts.withRecords += mentionsRecord(expected) ? 1 : 0
    counts.none += unread(space) ? 1 : 0
  }
  return { differences, counts }
}

/** Compares the generated `files` (`{ name, text }`) and the list of
 * elements `listed` (`{ at, name }`) with the corpus `declarations`.
 * Gives `differences`, each a sentence, and `counts` taken from the
 * compiler's side, but for `none`, which is the elements whose proof
 * leaves a chunk unread; the listing (lean-run.mjs) finds that number
 * again in the built proofs. Text that cannot be read is a difference.
 * `treeOf` gives the compiler's side; the mutants put known records
 * there. */
export const compareExport = (declarations, files, listed,
  treeOf = compiledTree) => {
  try {
    return compared(declarations, files, listed, treeOf)
  } catch (error) {
    return { differences: [error.message], counts: null }
  }
}
