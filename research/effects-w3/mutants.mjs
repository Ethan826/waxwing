// Faults put into the exported data of three small elements, each naming
// the check that must catch it. Every mutant goes through Lean on the
// mutated module and through the independent comparison, so the run also
// shows which checks do not see a fault: W3 says nothing of base types,
// for one. Where Lean must catch it, Lean must also have found the named
// theorem's own statement false, not failed in some other way.
// `node research/effects-w3/mutants.mjs` (needs Lean; small modules)
import { readFileSync, rmSync, writeFileSync } from 'node:fs'
import { namedDeclarations } from './corpus.mjs'
import { directory, exportFiles, manifestFile, writeFiles }
  from './export-lean.mjs'
import { compareExport } from './independent.mjs'
import { lake, list, listingFaults } from './lean-run.mjs'
import { takeLock } from './lock.mjs'
import { changedImage, edited, firstObligation, inOrder, recordsTree,
  repeatedMarkKey, repeatedTypeKey, reversed, rigidToHole, subjects,
  swappedPackages, unreadChunk, unsupportedTree } from './mutant-edits.mjs'

const label = (effect, mark = '.n') => `⟨${effect}, [], (.written ${mark})⟩`
const consume = (source, target) => '.consume .atCall true true '
  + `⟨[${source.join(', ')}], none⟩ ⟨[${target.join(', ')}], none⟩,`
const [keyless, keyed] = ['.fail', '(.eff 0)'].map(effect => label(effect))
const small = 'Small0.lean'

/** Each mutant: the file it edits, the edit, the check that must catch
 * it (`independent`, `listing` or the Lean theorem that must be false),
 * and the compiler's side when it is not the elements' own. */
const mutants = [
  ['a consume whose fail label the target lacks', small,
    firstObligation(consume([keyless], [])), 'ok0'],
  ['a keyed label with one rank partner of two lost', small,
    firstObligation(consume([keyed, keyed], [keyed])), 'ok0'],
  ['a rigid target turned into a hole', small, rigidToHole, 'ok0'],
  ['one changed Icu entry', small, changedImage('Icu'), 'completes'],
  ['one changed I entry', small, changedImage('I'), 'indexed'],
  ['a repeated type key', small, repeatedTypeKey, 'indexed'],
  ['a repeated mark key', small, repeatedMarkKey, 'indexed'],
  ['a dropped obligation', small, firstObligation(''), 'independent'],
  ['an equal between unlike base types', small, firstObligation(
    '.equal (.base .int) (.base .bool),'), 'independent'],
  ['two elements\' packages swapped', small, swappedPackages,
    'independent'],
  ['a missing element', 'Group0.lean', text => edited(edited(text,
    'E1.element,\n  ', ''), 'w3_cons E1.w3 (w3_cons E2.w3 (w3_nil))',
  'w3_cons E2.w3 (w3_nil)'), 'independent'],
  ['a local instance ahead of the data', small, text => edited(text,
    'Effects.W3Gate\n', 'Effects.W3Gate\n\nlocal instance : OfNat Nat 1 := '
      + '⟨0⟩\n'), 'independent'],
  ['two unlike records, labels in order', small, inOrder, 'ok0',
    recordsTree],
  ['the same records, label numbers reversed', small, reversed,
    'independent', recordsTree],
  ['an unread chunk under a renamed theorem', small,
    unreadChunk('okay0'), 'listing', unsupportedTree]
]

const flat = text => text.replace(/\s+/g, ' ').trim()
const statementAt = (lines, line) => {
  const start = lines.slice(0, line).findLastIndex(one =>
    /^(theorem|def) /.test(one))
  const text = flat(lines.slice(start, line + 1).join('\n'))
  const [, name, states] = /^\w+ (\w+) : (.*?) :=/.exec(text) ?? []
  return { name, states }
}
const falsehood = new RegExp(':(\\d+):\\d+: error: Tactic `decide` proved '
  + 'that the proposition\\n([^]*?)\\nis false', 'g')
// The theorems whose own statement Lean's kernel found false.
const falseTheorems = (text, output) => {
  const lines = text.split('\n')
  return [...output.matchAll(falsehood)].map(([, line, said]) =>
    [statementAt(lines, Number(line)), flat(said)]).filter(
    ([{ states }, said]) => states === said).map(([{ name }]) => name)
}

takeLock()
const declarations = await namedDeclarations(subjects)
const files = exportFiles(declarations)
const listed = JSON.parse(files.find(({ name }) =>
  name === manifestFile).text)
const theorems = listed.map(({ theorem }) => theorem)
const build = () => {
  const { passed, output } = lake('build', 'Effects.W3.Corpus')
  if (!passed) throw new Error(output)
}
// The mutated file built in place of the real one, and its listing.
const listingCatches = (file, text) => {
  const path = `${directory}${file}`
  const original = readFileSync(path, 'utf8')
  writeFileSync(path, text)
  build()
  const { passed, output } = list()
  writeFileSync(path, original)
  if (!passed) throw new Error(output)
  return listingFaults(output, theorems, 0).some(fault =>
    fault.startsWith('elements outside the claim'))
}
const caughtBy = (file, change, expected, treeOf) => {
  const mutated = files.map(one => one.name === file
    ? { ...one, text: change(one.text) } : one)
  const { text } = mutated.find(({ name }) => name === file)
  const { differences } = compareExport(declarations, mutated, listed,
    treeOf)
  writeFileSync(`${directory}Mutant.lean`, text)
  const { passed, output } = lake('env', 'lean', 'Effects/W3/Mutant.lean')
  rmSync(`${directory}Mutant.lean`)
  const failed = falseTheorems(text, output)
  if (!passed && failed.length === 0) throw new Error(output)
  return [...new Set([...failed,
    ...expected === 'listing' && listingCatches(file, text)
      ? ['listing'] : [],
    ...differences.length > 0 ? ['independent'] : []])]
}

writeFiles(files)
build()
const same = text => text
const baseline = [small, 'Group0.lean'].flatMap(file =>
  caughtBy(file, same, 'listing'))
let missed = baseline.length
if (missed > 0) console.log(`the unchanged data fails: ${baseline}`)
for (const [name, file, change, expected, treeOf] of mutants) {
  const caught = caughtBy(file, change, expected, treeOf)
  const met = caught.includes(expected)
  missed += met ? 0 : 1
  console.log(`${met ? 'caught' : 'MISSED'}: ${name}; expected `
    + `${expected}; caught by ${caught.join(', ') || 'nothing'}`)
}
if (missed > 0) process.exitCode = 1
