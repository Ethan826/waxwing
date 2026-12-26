// The W3 corpus gate's parts that need no Lean (research/effects-w3): the
// independent check of the exported data, the pin comparison, the
// failure on a repeated package key, and the reading of Lean's listing.
import test from 'node:test'
import assert from 'node:assert/strict'
import { namedDeclarations } from '../research/effects-w3/corpus.mjs'
import { elementOf } from '../research/effects-w3/element.mjs'
import { elementTexts, exportFiles, manifestFile }
  from '../research/effects-w3/export-lean.mjs'
import { compareExport } from '../research/effects-w3/independent.mjs'
import { allowedAxioms, listingFaults }
  from '../research/effects-w3/lean-run.mjs'
import { inOrder, recordsTree, reversed, subjects, unreadChunk,
  unsupportedTree } from '../research/effects-w3/mutant-edits.mjs'
import { digestOf, factsOf, outcomesOf, pinDifferences, readPins }
  from '../research/effects-w3/pins.mjs'

const declarations = await namedDeclarations(subjects)
const files = exportFiles(declarations)
const listed = JSON.parse(files.find(({ name }) =>
  name === manifestFile).text)
const obligationCount = 47

const changed = (file, from, to) => files.map(one => {
  if (one.name !== file) return one
  assert.ok(one.text.includes(from), `the export has no ${from}`)
  return { ...one, text: one.text.replace(from, () => to) }
})
const differencesIn = (mutated, list = listed) =>
  compareExport(declarations, mutated, list).differences

test('the exported data is what the compiler recorded', () => {
  const { differences, counts } = compareExport(declarations, files, listed)
  assert.deepEqual(differences, [])
  assert.deepEqual(counts, { packages: 3, obligations: obligationCount,
    withRecords: 1, none: 0 })
})

test('the independent check sees a changed obligation', () => {
  const [found] = differencesIn(changed('Small0.lean',
    'def c0 : List MObl := [.equal ', 'def c0 : List MObl := [.entry '))
  assert.match(found, /functions\.wxw#map: element\.2\.1/)
})

test('the independent check sees a dropped obligation', () => {
  const text = files[0].text
  const first = text.indexOf('def c0 : List MObl := [')
  const comma = text.indexOf(',\n', first)
  const kept = `${text.slice(0, first)}def c0 : List MObl := [${
    text.slice(comma + 1)}`
  const [found] = differencesIn([{ ...files[0], text: kept },
    ...files.slice(1)])
  assert.match(found, /element\.2: the compiler has \d+ parts/)
})

test('obligations in any other form than joined chunks are refused', () => {
  assert.match(differencesIn(changed('Small0.lean', 'List.flatten [c0]',
    'c0')).join(), /not joined chunks/)
})

test('a numeral that JavaScript would round is refused', () => {
  for (const numeral of ['9007199254740993', '01'])
    assert.match(differencesIn(changed('Small0.lean', '(.flex 0)',
      `(.flex ${numeral})`)).join(), /not plain and exact/)
})

test('the independent check sees one name written as two', () => {
  const [found] = differencesIn(changed('Small0.lean', '(.flex 0)',
    '(.flex 99)'))
  assert.match(found, /functions\.wxw#map: element/)
})

test('the independent check sees a missing or repeated element', () => {
  const missing = differencesIn(changed('Group0.lean',
    ',\n  E2.element', ''))
  assert.deepEqual(missing,
    ['the corpus theorem does not list the elements, in order'])
  const twice = differencesIn(changed('Group0.lean', 'E1.element',
    'E0.element'))
  assert.ok(twice.includes('an element is listed twice'))
  const unlisted = differencesIn(files, listed.slice(0, 1))
  assert.ok(unlisted.some(found => found.includes('no exported element')))
})

test('a repeated package key stops the export and names the element',
  () => {
    const [{ at }] = declarations
    const parts = elementOf(declarations[0], 100)
    const types = [parts.P.types[0], ...parts.P.types]
    assert.throws(() => elementTexts(at, { ...parts,
      P: { ...parts.P, types } }),
    { message: `W3 export: ${at}: a package key is repeated` })
  })

test('the pin comparison reports each fact that changed', () => {
  const facts = factsOf([{ stage: 'effects', fault: 'UnreadImage' }],
    { packages: 2 }, files)
  assert.deepEqual(facts.readFaults, { UnreadImage: 1 })
  assert.deepEqual(pinDifferences(facts, facts), [])
  assert.deepEqual(pinDifferences(facts, { ...facts, packages: 1 }),
    ['packages: pinned 2, found 1'])
  assert.equal(pinDifferences(readPins(), facts).length > 0, true)
})

test('the digest covers names, order and content', () => {
  const digest = digestOf(files)
  const renamed = files.map((one, at) => at === 0
    ? { ...one, name: 'Other.lean' } : one)
  assert.equal(digestOf(exportFiles(declarations)), digest)
  assert.notEqual(digestOf([...files].reverse()), digest)
  assert.notEqual(digestOf(renamed), digest)
  assert.notEqual(digestOf(changed('Small0.lean', '.equal', '.entry')),
    digest)
})

test('labels must be numbered in the compiler\'s order', () => {
  const differencesAfter = edit => compareExport(declarations, files.map(one =>
    one.name === 'Small0.lean' ? { ...one, text: edit(one.text) } : one),
  listed, recordsTree).differences
  assert.deepEqual(differencesAfter(inOrder), [])
  assert.deepEqual(differencesAfter(reversed), [`${subjects[2]}: `
    + 'the label numbers do not keep the compiler\'s order'])
})

test('text the exporter does not write is a difference', () => {
  const opened = 'open Effects Effects.W3Gate\n'
  const planted = ['local instance : OfNat Nat 1 := ⟨0⟩\n',
    'import Lean\n', '-- a comment\n']
  for (const text of planted)
    assert.match(differencesIn(changed('Small0.lean', opened,
      `${opened}${text}`))[0], /^Small0\.lean: unexpected/)
  assert.match(differencesIn(changed('Small0.lean', 'def P : Pkg',
    'instance : OfNat Nat 1 := ⟨0⟩\ndef P : Pkg'))[0],
  /^Small0\.lean: unexpected text instance/)
  assert.match(differencesIn(changed('Small0.lean', 'def P : Pkg',
    '@[instance] def P : Pkg'))[0], /unexpected text @\[instance\]/)
  assert.match(differencesIn(changed('Small0.lean', '(.flex 0)',
    '(.flex Nat.zero)'))[0], /a term may not use Nat\.zero/)
})

test('an unread chunk is counted from the element\'s proof', () => {
  const withChunk = name => compareExport(declarations, files.map(one =>
    one.name === 'Small0.lean'
      ? { ...one, text: unreadChunk(name)(one.text) } : one), listed,
  unsupportedTree)
  assert.equal(withChunk('ok0').counts.none, 1)
  assert.match(withChunk('okay0').differences[0], /unexpected theorem okay0/)
})

test('the outcomes digest names each source, stage and reason', () => {
  const outcomes = [{ at: 'a', stage: 'parse', fault: 'x' },
    { at: 'b#f', stage: 'effects', fault: 'UnreadImage' }]
  const digest = outcomesOf(outcomes)
  const moved = [{ ...outcomes[0] }, { ...outcomes[1], at: 'c#f' }]
  const other = [{ ...outcomes[0], fault: 'y' }, outcomes[1]]
  assert.notEqual(outcomesOf(moved), digest)
  assert.notEqual(outcomesOf(other), digest)
  assert.notEqual(outcomesOf(outcomes.slice(1)), digest)
})

test('the listing must give the expected theorems and axioms', () => {
  const theorems = listed.map(({ theorem }) => theorem)
  const report = (names, axioms, reads = 'read') => [
    'statement Effects.W3 Effects.W3.Corpus.C',
    ...names.map(name => `element ${name} ${reads}`),
    `elements ${names.length}`, ...axioms.map(name => `axiom ${name}`),
    `axioms ${axioms.length}`].join('\n')
  const sound = report(theorems, allowedAxioms)
  assert.deepEqual(listingFaults(sound, theorems, 0), [])
  assert.match(listingFaults(report(theorems.slice(1), []), theorems, 0)[0],
    /missing Effects\.W3\.E0\.w3/)
  assert.deepEqual(listingFaults(report(theorems, ['sorryAx']), theorems, 0),
    ['axioms used: sorryAx'])
  assert.deepEqual(listingFaults(sound.replace(/\naxioms? .*/g, ''),
    theorems, 0), ['the listing has 0 axiom lines and states no count'])
  assert.match(listingFaults(report(theorems, [], 'unread'), theorems,
    0)[0], /3 use Checked\.unread/)
})
