// The inputs of the H5 link tables (docs/plans/2026-12-26-h5e-h5f-links.md,
// L6), as compiled values. `written`: types a declaration may write, over
// its variables, each read under the three namings of Generate.Marked.
// `holed`: recorded types with holes, for the settling defaults. Fixed by
// hand to reach every constructor of the model's `MTy` and `RT`, fields
// and tails out of order, nested records, a data type with row arguments
// only, and hole tails beside rigid ones; test/effects-links.test.mjs
// checks that reach on the exported Lean text.
import { load, resolved } from '../../test/r0-generate-support.mjs'

const T = await load('Domain.Type')
const Row = await load('Domain.Row')
const Atom = await load('Domain.Recorded.Atom')
const { holeVar } = await load('Domain.Recorded.Hole')
const { Just, Nothing } = await load('Data.Maybe')
const { Tuple } = await load('Data.Tuple')
const Inputs = await load('Features.Check.Generate.Inputs')

/** Tables that declare the types 0, 1 and 2 the inputs name. */
export const { tables } = Inputs.generationInputs(resolved(
  'type A = A; type B = B; type C = C; fn main(): Unit = ();'))

const [int, bool, text, unit] = [T.TInt, T.TBool, T.TText, T.TUnit].map(
  constructor => constructor.value)
const variable = index => new T.TVar(index)
const data = (id, given = [], rows = []) => new T.TData(id, given, rows)
const { Plain, NoFail } = Row
const named = new Row.MarkVariable('k')
const label = (effect, given, mark) => new Row.Label(effect, given, mark)
const user = (id, given = [], mark = Plain.value) =>
  label(new Row.UserEffect(id), given, mark)
const row = (labels, tail = null) => new Row.Row(labels,
  tail === null ? Nothing.value : new Just(tail))
const pure = row([])
const arrow = (parameter, effects, result) =>
  new T.TFun(parameter, effects, result)
const handler = (given, inference) =>
  new T.THandler(given, { inference, clauses: Nothing.value })
const fieldsOf = fields => Object.entries(fields).map(([name, value]) =>
  new Tuple(name, value))
const record = (fields, tails = []) =>
  new T.TRecord({ fields: fieldsOf(fields), tails })

const fail = payload => label(Row.FailEffect.value, [payload], Plain.value)
const busy = row([user(0), user(1, [variable(0)], NoFail.value),
  fail(record({ a: int })), label(Row.ConsoleEffect.value, [], Plain.value)],
3)

/** Types as written, over the variables 0 to 3 (3 an effect row's). */
export const written = [
  int, bool, text, unit, variable(0), variable(1),
  data(0), data(1, [int, variable(1)]), data(2, [], [busy]),
  data(1, [data(0), data(2, [], [pure])], [row([user(0, [], named)])]),
  arrow(int, pure, bool), arrow(variable(0), busy, variable(1)),
  arrow(int, busy, arrow(arrow(unit, pure, text), pure, data(0))),
  handler(user(0, [], named), pure),
  handler(user(1, [variable(0), record({ b: int, a: bool }, [2])]), busy),
  handler(fail(int), row([], 3)),
  record({}), record({}, [2]), record({ b: int, a: variable(0) }),
  record({ c: int, a: bool, b: text }, [2, 1]),
  record({ b: record({ z: unit, y: record({}, [1]) }, [2]), a: data(0) }),
  record({ b: arrow(record({ b: int, a: int }), busy, int) }, [1])
]

const base = constructor => new Atom.Base(constructor.value)
const [int$, bool$, text$, unit$] = [Atom.IntBase, Atom.BoolBase,
  Atom.TextBase, Atom.UnitBase].map(base)
const rigid = index => new Atom.RigidVar(index)
const hole = index => new Atom.TVar(holeVar(index))
const applied = (id, given) => new Atom.App(new Atom.DataHead(id), given)
const row$ = (fields, tails = []) =>
  new Atom.Record(fieldsOf(fields), tails)

/** Recorded types whose holes settling replaces or drops. */
export const holed = [
  int$, bool$, text$, unit$, new Atom.Base(new Atom.DataBase(0)),
  hole(0), hole(7), new Atom.TVar(rigid(0)),
  applied(1, []), applied(1, [hole(0), new Atom.TVar(rigid(1)), hole(1)]),
  new Atom.App(new Atom.HandlerHead(new Row.UserEffect(1)),
    [hole(2), text$]),
  new Atom.App(new Atom.HandlerHead(Row.FailEffect.value),
    [applied(1, [hole(0)])]),
  new Atom.Arrow(hole(0), new Atom.Arrow(new Atom.TVar(rigid(0)), hole(1))),
  row$({}), row$({}, [holeVar(0)]), row$({}, [rigid(0)]),
  row$({ a: hole(0), b: int$ }, [rigid(0), rigid(1), holeVar(0),
    holeVar(3)]),
  row$({ b: hole(0), a: bool$ }, [holeVar(0), rigid(0)]),
  row$({ a: row$({ b: hole(1) }, [holeVar(2)]) }, [rigid(2)]),
  new Atom.Arrow(row$({ a: applied(2, [row$({}, [holeVar(4)])]) }), unit$)
]
