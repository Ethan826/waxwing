// Amendment N9 (BACKLOG FX037, 1 and 2; owner approval 2026-12-29),
// written and committed before any of its verdicts was read. It adds:
// - DT, data types, and DR, rows of `Fail` labels keyed by them. Stage
//   1 had one data type, D, always with one argument and no rows, so
//   owner and shape always agreed.
// - E, recorded types read through one package, SP, for `equalCheck`
//   and `failConcreteCheck`, which no unit called.
// The descriptions are grammar.mjs's, with these additions:
//   type  { data: k, args: [type], rows: [row] }
//   row   tail may also be { hole: n } (`PTailHole n`), in SP only
// A recorded type (`MTy`; Lean `MTy`) is written the same way, but:
//   type  { flex: n } is a flexible variable, SP's `types` entry n
//   label mark may also be { at: n }, SP's `marks` entry n; a written
//         join has exactly one rigid mark (`FixedRigid`)
//   row   { labels, tail: null | { rigid: k } | { fresh: n } }, the
//         last SP's `effects` entry n
//   record tail { rigid: k } | { flex: n }, SP's `rows` entry n
// Every number UNBOUND is absent from SP, so a type naming it cannot
// be read: the code refuses at check 0 and the model has no reading.
//
// Units (units.mjs), 8 units and 18,121 cases (with N9a, 21,062):
// - samePTy on DT's pairs; rowEqual's three readings on DR's pairs;
//   wellKeyed on DT (a keyless `Fail` in a data type's row).
// - equal on E's pairs, on SP settled, as the code requires of its
//   caller (Equal.purs; Validate.purs `certifyPackage`). The model
//   reads through SP as written and settles by filling every effect
//   hole with the empty row (Holes.lean `fillTy`).
// - failConcrete on E twice: on SP settled, and on SP as written,
//   because the check settles the payload itself (Sites.purs). The
//   model's answer is one for both.
// Left out: consume and framed on DR (they take keys from the same
// `key` as rowEqual); a `FailConcrete` package other than SP; how
// generation and I3 decide which types are recorded.
//
// Amendment N9a (2026-12-29), chosen AFTER N9's verdicts were read, from
// a review that planted faults in Package.purs `under` and `settle` and
// found several that no case noticed. SP gains images with holes inside
// data types, arrows, handlers and label arguments, a rigid tail 1 and a
// second record row; E gains 17 types that read them, name other
// effects, marks and rigid tails, or repeat a field at two types.
import { recordedLabels, rowsUpTo } from './grammar.mjs'

const UNBOUND = 9
const int = { base: 'Int' }
const bool = { base: 'Bool' }
const unit = { base: 'Unit' }
const closed = (...labels) => ({ labels, tail: null })
const { e0, e0Int, failInt, keyless } = recordedLabels
const data = (owner, args = [], rows = []) => ({ data: owner, args, rows })
const record = (fields, tails = []) => ({ record: fields, tails })
const arrow = (parameter, row, result) => ({ arrow: [parameter, row,
  result] })
const handler = (label, inference, clauses = null) => ({ handler: label,
  inference, clauses })

/** DT: owners 0 and 1; no, one or two arguments; no, one or two rows;
 * nested; and Int (22). */
export const dataTypes = [
  data(0), data(1),
  data(0, [int]), data(1, [int]), data(0, [bool]),
  data(0, [int, int]), data(0, [int, bool]), data(0, [bool, int]),
  data(0, [], [closed()]), data(0, [], [closed(), closed()]),
  data(0, [], [closed(e0('N'))]), data(0, [], [closed(e0('M'))]),
  data(0, [], [{ labels: [], tail: 0 }]),
  data(0, [], [closed(e0('N')), closed()]),
  data(0, [], [closed(), closed(e0('N'))]),
  data(0, [int], [closed()]), data(1, [int], [closed()]),
  data(0, [data(0, [int])]), data(0, [data(1, [int])]),
  data(0, [], [closed(failInt('N'))]), data(0, [], [closed(keyless('N'))]),
  int
]

const failWith = (payload, mark) => ({ effect: 'Fail', args: [payload],
  mark })
/** DR: rows of at most two of five `Fail` labels, either tail (62):
 * two owners are two keys; one owner in four shapes is one key. */
export const dataRows = rowsUpTo([
  failWith(data(0, [int]), 'N'), failWith(data(1, [int]), 'N'),
  failWith(data(0), 'N'), failWith(data(0, [int], [closed()]), 'M'),
  failWith(data(0, [], [closed(e0('N'))]), 'N')], 2)

/** SP: the package E is read through, each map from number to image,
 * with holes of every sort. */
export const sharedPackage = {
  types: { 0: int, 1: { hole: 0 }, 2: { rigid: 0 }, 3: data(0, [int]),
    4: record([['a', int]], [{ rigid: 0 }]),
    5: record([['b', int]], [{ hole: 1 }]),
    6: arrow(unit, { labels: [e0('N')], tail: { hole: 0 } }, unit),
    7: data(0, [{ hole: 4 }]),
    8: arrow({ hole: 5 }, closed(), { hole: 6 }),
    10: handler({ ...e0('N'), args: [{ hole: 7 }] },
      { labels: [], tail: { hole: 2 } }),
    11: data(0, [], [{ labels: [], tail: { hole: 3 } }]),
    12: arrow(unit, { labels: [], tail: 1 }, unit) },
  rows: { 0: record([['a', int]]), 1: record([], [{ hole: 2 }]),
    2: record([['b', { hole: 3 }]], [{ rigid: 1 }]),
    3: record([['a', bool]]) },
  effects: { 0: closed(e0('N')), 1: { labels: [], tail: { hole: 1 } },
    2: { labels: [e0({ join: [0] })], tail: 0 } },
  marks: { 0: 'N', 1: 'M', 2: { join: [0] } }
}

const flex = n => ({ flex: n })
const at = n => ({ at: n })
const tailed = (tail, ...labels) => ({ labels, tail })
const fresh = n => ({ fresh: n })
const rigid = k => ({ rigid: k })
const over = row => arrow(unit, row, unit)

const leaves = [int, bool, unit, { base: 'Text' }, { base: { data: 0 } },
  rigid(0), rigid(1), ...[0, 1, 2, 3, 4, 5, 6, UNBOUND].map(flex)]
const datas = [data(0), data(0, [int]), data(1, [int]), data(0, [bool]),
  data(0, [flex(0)]), data(0, [flex(1)]), data(0, [flex(UNBOUND)]),
  data(0, [int, int]), data(0, [], [closed()]),
  data(0, [], [closed(e0('N'))]), data(0, [], [tailed(fresh(0))]),
  data(0, [], [tailed(fresh(1))]), data(0, [], [tailed(fresh(UNBOUND))])]
const arrows = [over(closed()), over(closed(e0('N'))),
  over(closed(e0(at(0)))), over(closed(e0(at(1)))),
  over(closed(e0(at(2)))), over(closed(e0(at(UNBOUND)))),
  over(tailed(fresh(0))), over(tailed(fresh(1))), over(tailed(fresh(2))),
  over(tailed(fresh(UNBOUND))), over(tailed(rigid(0), e0({ join: [0] }))),
  over(tailed(fresh(0), e0('M'))), over(closed(e0('M'), e0('N'))),
  over(closed(e0Int('N'))),
  over(closed({ ...e0('N'), args: [flex(0)] })),
  arrow(int, closed(), unit), arrow(unit, closed(), int),
  arrow(unit, closed(e0('N')), over(closed())),
  arrow(unit, closed(), over(closed(e0('N')))),
  arrow(over(closed()), closed(e0('N')), unit)]
const records = [record([]), record([['a', int]]),
  record([], [flex(0)]), record([['a', int]], [flex(1)]),
  record([['a', flex(0)]]), record([['a', flex(UNBOUND)]]),
  record([['a', int]], [flex(0)]), record([['a', int], ['a', int]]),
  record([['b', int], ['a', int]]), record([['a', int], ['b', int]]),
  record([['a', int]], [flex(2)]), record([], [flex(2), flex(0)]),
  record([['a', int], ['b', int]], [rigid(1)]),
  record([], [rigid(1), rigid(0)]), record([], [rigid(0), rigid(1)]),
  record([], [flex(UNBOUND)])]
const handlers = [handler(e0('N'), closed()), handler(e0(at(0)), closed()),
  handler(e0(at(1)), closed()), handler(e0(at(UNBOUND)), closed()),
  handler(e0('N'), closed(e0('N'))), handler(e0('N'), tailed(fresh(0))),
  handler(e0('N'), closed(), closed(e0('N'))),
  handler(e0('N'), closed(), tailed(fresh(0))),
  handler(e0('N'), closed(), closed()),
  handler(e0('N'), tailed(fresh(1)), tailed(fresh(1))),
  handler(e0('N'), closed(), tailed(fresh(UNBOUND))),
  handler(e0Int('N'), closed()),
  handler({ ...e0('N'), args: [flex(1)] }, closed())]

// Amendment N9a's types (17).
const amended = [...[7, 8, 10, 11, 12].map(flex),
  arrow(int, closed(), int), over(tailed(rigid(0))), over(tailed(rigid(1))),
  over(closed(e0({ join: [0] }))), over(closed(e0({ join: [1] }))),
  over(closed(failInt('N'))), over(closed({ ...e0('N'), effect: 1 })),
  over(closed({ ...e0('N'), effect: 'Console' })),
  record([['a', int]], [flex(3)]), record([['a', bool]], [flex(0)]),
  record([], [flex(0), flex(3)]), record([], [flex(3), flex(0)])]

/** E: recorded types (94): every form of `MTy`, written out and read
 * through each kind of entry of SP, bound and not. */
export const recordedTypes = [...leaves, ...datas, ...arrows, ...records,
  ...handlers, ...amended]
