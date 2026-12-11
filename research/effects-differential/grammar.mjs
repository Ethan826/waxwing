// The differential's input grammar (effects dossier §7's D5 grammar,
// §8 stage 1), fixed before any verdict was read. Every input is a
// neutral description, rendered once to PureScript (purescript.mjs)
// and once to Lean (lean.mjs):
//   term  'N' | 'M' | { join: [rigid mark numbers] }
//   type  { base: 'Int' | 'Bool' | 'Unit' } | { data: 0, args: [type] }
//         | { rigid: 0 } | { arrow: [type, row, type] }
//         | { handler: label, inference: row, clauses: row | null }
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
