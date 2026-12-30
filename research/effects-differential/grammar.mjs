// The differential's input grammar (effects dossier §7's D5 grammar,
// §8 stage 1), fixed before any verdict was read. Every input is a
// neutral description, rendered once to PureScript (purescript.mjs)
// and once to Lean (lean.mjs):
//   term  'N' | 'M' | { join: [rigid mark numbers] }
//   type  { base: 'Int' | 'Bool' | 'Unit' } | { data: 0, args: [type] }
//         | { rigid: 0 } | { arrow: [type, row, type] }
//         | { handler: label, inference: row, clauses: row | null }
//         | { record: [[label, type]], tails: [tail] }  (amendment N8)
//   label { effect: 0 | 'Console' | 'Fail', args: [type], mark: term }
//   row   { labels: [label], tail: null | 0 }
// and `{ slot: name }` anywhere, a named hole that only lean.mjs
// renders (a Lean binder), for the wrappers both sides share.
//
// D5 as read here: the two effects are user effect 0 and Console, both
// without arguments, except `E0(Int)` and `E0(Bool)` in P1 (amendment
// N5 in units.mjs: D5 does not fix their arity); `Fail` carries one
// payload, of head Int or Bool; marks N, M and J{a} (a is rigid mark
// 0); tails closed or the rigid row 0. Two extensions beyond D5,
// stated before running: K, the keyless `Fail(α)` (α the rigid type
// 0), so that every keyless refusal is reached; and D, `Fail(D(Int))`
// and `Fail(D(Bool))` (D is data 0), one key with two payloads, so
// that the arguments readings can disagree. The unit table in
// units.mjs says which function runs on which table, and why the
// binary ones are narrowed.

const int = { base: 'Int' }
const bool = { base: 'Bool' }
const unit = { base: 'Unit' }

/** The mark terms: the six behind test/r0-a2-terms.test.mjs's 36
 * pairs, and the three D5 marks. */
export const sixTerms = ['N', 'M', { join: [] }, { join: [0] },
  { join: [1] }, { join: [0, 1] }]
export const marks = ['N', 'M', { join: [0] }]

const label = (effect, args, mark) => ({ effect, args, mark })
const kinds = {
  e0: mark => label(0, [], mark),
  console: mark => label('Console', [], mark),
  failInt: mark => label('Fail', [int], mark),
  failBool: mark => label('Fail', [bool], mark),
  keyless: mark => label('Fail', [{ rigid: 0 }], mark),
  failDInt: mark => label('Fail', [{ data: 0, args: [int] }], mark),
  failDBool: mark => label('Fail', [{ data: 0, args: [bool] }], mark),
  e0Int: mark => label(0, [int], mark),
  e0Bool: mark => label(0, [bool], mark)
}
/** The label makers amendment N9 reuses (grammar-recorded.mjs). */
export const recordedLabels = kinds
const coreKinds = ['e0', 'console', 'failInt', 'failBool']
const extensionKinds = ['keyless', 'failDInt', 'failDBool']

const everyMark = names => names.flatMap(name =>
  marks.map(mark => kinds[name](mark)))

/** D5's labels (12) and with extensions K and D (21). */
export const coreLabels = everyMark(coreKinds)
export const wideLabels = everyMark([...coreKinds, ...extensionKinds])

const extend = alphabet => sequence => alphabet.map(next =>
  [...sequence, next])
const sequencesUpTo = (alphabet, length) =>
  Array.from({ length }, (_, index) => index + 1).reduce(
    (found, size) => [...found, ...found.filter(sequence =>
      sequence.length === size - 1).flatMap(extend(alphabet))], [[]])

const tails = [null, 0]
const rowsOf = sequences => tails.flatMap(tail =>
  sequences.map(labels => ({ labels, tail })))

/** Rows of at most `length` labels over `alphabet`, both tails. */
export const rowsUpTo = (alphabet, length) =>
  rowsOf(sequencesUpTo(alphabet, length))

const usesExtension = row => row.labels.some(found =>
  wideLabels.indexOf(found) >= coreLabels.length)

/** U: the D5 rows with nullary user-effect labels (≤3 labels over the
 * 12, 3770; N5) and the rows of ≤2 labels over the 21 that use an
 * extension label (612). */
export const unaryRows = [...rowsUpTo(coreLabels, 3),
  ...rowsUpTo(wideLabels, 2).filter(usesExtension)]

/** P1: one label of the 21 or of `E0(Int)`, `E0(Bool)` at the three
 * marks (27 labels; N5), or none, either tail (56). */
export const oneLabel = rowsUpTo([...wideLabels,
  ...everyMark(['e0Int', 'e0Bool'])], 1)
/** P2: ≤2 labels over six shapes: rank order and marks (E0 at N and
 * M), a third key with a join (Console at J{a}), one key with two
 * payloads, the keyless label (86). */
export const twoLabels = rowsUpTo([kinds.e0('N'), kinds.e0('M'),
  kinds.console({ join: [0] }), kinds.failDInt('N'), kinds.failDBool('M'),
  kinds.keyless('N')], 2)
/** P3: ≤3 labels over E0 at N and M and Console at N: ranks and
 * Definition 4.2's counts (80). */
export const threeLabels = rowsUpTo([kinds.e0('N'), kinds.e0('M'),
  kinds.console('N')], 3)

const closed = labels => ({ labels, tail: null })
/** Q: the rows inside T2's handler types (8). */
export const innerRows = [closed([]), closed([kinds.e0('N')]),
  closed([kinds.e0('M')]), closed([kinds.e0({ join: [0] })]),
  closed([kinds.failDInt('N')]), closed([kinds.failDBool('N')]),
  closed([kinds.keyless('N')]), { labels: [], tail: 0 }]

const handler = (effect, args, mark, inference, clauses) =>
  ({ handler: label(effect, args, mark), inference, clauses })
const argumentLists = sequencesUpTo([int, bool], 2)

/** T1: Int, Bool, and the handler types of effect 0 or Console, ≤2
 * arguments over Int and Bool, any D5 mark, R = ⟨⟩, no C (44). */
export const headTypes = [int, bool, ...[0, 'Console'].flatMap(effect =>
  argumentLists.flatMap(args => marks.map(mark =>
    handler(effect, args, mark, closed([]), null))))]
/** T2: handler types of effect 0, no arguments, mark N, R in Q, C
 * absent or in Q (72). */
export const rowTypes = innerRows.flatMap(inference =>
  [null, ...innerRows].map(clauses =>
    handler(0, [], 'N', inference, clauses)))

/** rowEqual's three readings, each reached through `samePTy` with the
 * real comparator: an arrow's row (with marks), R of handler types
 * owning ⟨⟩ (marks ignored), and C with R = ⟨⟩ (bare). */
export const wrappers = {
  withMarks: row => ({ arrow: [unit, row, unit] }),
  marksIgnored: row => handler(0, [], 'N', row, closed([])),
  bare: row => handler(0, [], 'N', closed([]), row)
}

/** The handler an Install installs: effect 0, no arguments, its own
 * mark, and C owned (R = ⟨⟩) or not (C is R, rule J); amendment N6. */
export const installed = {
  unowned: (own, clauses) => handler(0, [], own, clauses, null),
  owned: (own, clauses) => handler(0, [], own, closed([]), clauses)
}

/** The consumption sites with Lean's constructor names; payloads 0. */
export const sites = ['atCall', 'atPerform', 'atApply', 'atPipe',
  'atStage', 'atCallback', 'atFail', 'atDefer', 'atDeferredRow',
  'clauseIntoR', 'installR', 'clauseIntoC', 'atInstalledC']
/** One site per distinct reading of Sites.lean `siteReading`. */
export const representativeSites = ['atCall', 'atDefer', 'installR',
  'clauseIntoC', 'atInstalledC']

// Amendment N8 (units.mjs), records: a record type is
//   { record: [[field label, type]], tails: [{ rigid: k } | { hole: n }] }
// with field labels among `fieldLabels`, fields and tails in the order
// written. A record tail is a declared row rigid (`RigidVar k`) or a
// record-row hole (Hole.purs `holeVar n`). A type may also be
// `{ hole: n }`, the type hole `holeVar n` (amendment N8a).

/** The record field labels, in the code's String order; lean.mjs
 * numbers a label by its index here (X25). */
export const fieldLabels = ['a', 'b', 'c']

const record = (fields, tails = []) => ({ record: fields, tails })
const rigidTail = k => ({ rigid: k })
const holeTail = n => ({ hole: n })
const arrowOf = row => ({ arrow: [unit, row, unit] })
const nothing = closed([])
const oneE0 = mark => closed([kinds.e0(mark)])

const holeType = n => ({ hole: n })
// Amendment N8a: a type hole inside an arrow field, as its parameter
// (holes 0 and 1) or its result.
const holeArrows = [
  record([['a', { arrow: [holeType(0), nothing, unit] }]]),
  record([['a', { arrow: [unit, oneE0('N'), holeType(0)] }]]),
  record([['a', { arrow: [holeType(1), nothing, unit] }]])
]

/** R: record types for `samePTy` (32): empty, closed, open, duplicate
 * labels, fields and tails out of order, nested to three levels, arrow
 * fields with a closed or labeled row, hole tails, Int (a non-record
 * against every record), and N8a's type holes in arrow fields. */
export const recordTypes = [
  record([]),
  record([['a', int]]),
  record([['a', bool]]),
  record([['b', int]]),
  record([['a', int], ['b', bool]]),
  record([['b', bool], ['a', int]]),
  record([['a', int], ['a', bool]]),
  record([['a', bool], ['a', int]]),
  record([['a', int]], [rigidTail(0)]),
  record([['a', int]], [rigidTail(1)]),
  record([['a', int]], [rigidTail(0), rigidTail(1)]),
  record([['a', int]], [rigidTail(1), rigidTail(0)]),
  record([], [rigidTail(0)]),
  record([['a', int]], [holeTail(0)]),
  record([['a', int]], [rigidTail(0), holeTail(0)]),
  record([['a', int]], [holeTail(0), rigidTail(0)]),
  record([['a', record([['b', int]])]]),
  record([['a', record([['b', bool]])]]),
  record([['a', record([['b', record([['c', int]])]])]]),
  record([['a', record([['b', record([['c', bool]])]])]]),
  record([['a', record([['b', record([['c', int], ['a', int]])]])]]),
  record([['a', record([['b', record([['a', int], ['c', int]])]])]]),
  record([['a', arrowOf(nothing)]]),
  record([['a', arrowOf(oneE0('N'))]]),
  record([['a', arrowOf(oneE0('M'))]]),
  record([['a', arrowOf(nothing)]], [holeTail(0)]),
  record([['a', int], ['b', arrowOf(oneE0('N'))]]),
  record([['b', arrowOf(oneE0('N'))], ['a', int]]),
  int,
  ...holeArrows
]

const failWith = (payload, mark) => label('Fail', [payload], mark)
/** The record-payload labels (6): `Fail` keyed by a closed record's
 * sorted labels (one key with two payloads; equal payloads written in
 * two orders at two marks; the empty record) and keyless with an open
 * record. */
export const recordLabels = [
  failWith(record([['a', int]]), 'N'),
  failWith(record([['a', bool]]), 'M'),
  failWith(record([['b', bool], ['a', int]]), 'N'),
  failWith(record([['a', int], ['b', bool]]), 'M'),
  failWith(record([]), 'N'),
  failWith(record([['a', int]], [rigidTail(0)]), 'N')
]

/** PR: rows of at most two record-payload labels, either tail
 * (2 × (1 + 6 + 36) = 86). */
export const recordRows = rowsUpTo(recordLabels, 2)

const failIn = payload => arrowOf(closed([failWith(payload, 'N')]))
const closedA = record([['a', int]])
const openA = record([['a', int]], [rigidTail(0)])

/** W (amendment N8a): types for well-keyedness (8), each holding `Fail`
 * labels in arrow fields of records: keyed by a closed or empty record
 * payload, keyless with an open one, at depth through a nested record
 * and through a payload's own field, a record with no labels, and the
 * keyless `Fail(α)`. Hole-free: Lean's `wkTy` keys a payload as
 * written, the code settles it first (MalformedTerms.purs:93), and a
 * settled type has no hole. */
export const wellKeyedTypes = [
  record([['a', failIn(closedA)]]),
  record([['a', failIn(openA)]]),
  record([['a', failIn(record([]))]]),
  record([['a', record([['b', failIn(openA)]])]]),
  record([['a', failIn(record([['b', failIn(openA)]]))]]),
  record([['a', failIn(record([['b', failIn(closedA)]]))]]),
  openA,
  arrowOf(closed([kinds.keyless('N')]))
]
