// The PureScript rendering of amendment N9's descriptions
// (grammar-recorded.mjs) and the calls on them: `equalCheck` and
// `failConcreteCheck` on recorded types, read through the shared
// package. As in purescript.mjs, values are built with the compiled
// constructors by argument position, so a reordered field in src would
// change the inputs unseen.
import { sharedPackage } from './grammar-recorded.mjs'
import { bases, effectOf, effectVariable, load, mapOf, maybeOf,
  positionOf, pursRow, pursTerm, pursType } from './purescript.mjs'

const Atom = await load('Domain.Recorded.Atom')
const Effect = await load('Domain.Recorded.Effect')
const Origin = await load('Domain.Recorded.Origin')
const Package = await load('Features.Check.Strategy.Effects.Package')
const { Tuple } = await load('Data.Tuple')

// Flexible variables, record rows apart from types, at a path no hole
// uses (Hole.purs `holeVar` has a step; this has none).
const path = { root: Origin.InBody.value, steps: [] }
const typeVariable = n => new Atom.FreshVar(path, new Atom.Param(n))
const rowVariable = n => new Atom.FreshVar(path, new Atom.Inst(n))
const position = n => positionOf(`mark ${n}`)

const letters = ['a', 'b']
const fixedOf = mark => mark === 'N' ? Effect.FixedN.value
  : mark === 'M' ? Effect.FixedM.value
    : new Effect.FixedRigid(letters[mark.join[0]])
const markOf = mark => typeof mark === 'object' && 'at' in mark
  ? new Effect.At(position(mark.at)) : new Effect.Written(fixedOf(mark))
const labelOf = label => ({ effect: effectOf(label.effect),
  args: label.args.map(recordedType), mark: markOf(label.mark) })
const rowOf = row => ({ labels: row.labels.map(labelOf),
  tail: maybeOf(row.tail, tail => 'rigid' in tail
    ? new Effect.EffRigid(tail.rigid) : effectVariable(tail.fresh)) })
const baseOf = base => typeof base === 'string' ? bases[base].value
  : new Atom.DataBase(base.data)
const recordTail = tail => 'rigid' in tail
  ? new Atom.RigidVar(tail.rigid) : rowVariable(tail.flex)

/** A recorded type, an `MTy`. */
export function recordedType(type) {
  if ('base' in type) return new Effect.MBase(baseOf(type.base))
  if ('rigid' in type) return new Effect.MVar(new Atom.RigidVar(type.rigid))
  if ('flex' in type) return new Effect.MVar(typeVariable(type.flex))
  if ('data' in type) return new Effect.MData(type.data,
    type.args.map(recordedType), type.rows.map(rowOf))
  if ('record' in type) return new Effect.MRecord(type.record.map(
    ([name, field]) => new Tuple(name, recordedType(field))),
  type.tails.map(recordTail))
  if ('handler' in type) return new Effect.MHandler(labelOf(type.handler), {
    inference: rowOf(type.inference), clauses: maybeOf(type.clauses, rowOf) })
  const [parameter, row, result] = type.arrow
  return new Effect.MArrow(recordedType(parameter), rowOf(row),
    recordedType(result))
}

const entries = (map, key, render) => Object.entries(map).map(
  ([name, image]) => [key(Number(name)), render(image)])
const recordRow = row => pursType(row).value0
const written = {
  types: mapOf(Atom.ordVar, entries(sharedPackage.types, typeVariable,
    pursType)),
  rows: mapOf(Atom.ordVar, entries(sharedPackage.rows, rowVariable,
    recordRow)),
  effects: mapOf(Effect.ordEVar, entries(sharedPackage.effects,
    effectVariable, pursRow)),
  marks: mapOf(Effect.ordPosition, entries(sharedPackage.marks, position,
    pursTerm))
}
const contextFor = found => ({ rigidMarks: [], package: found })
const asWritten = contextFor(written)
// Settled by the given build's Package, so that a fault planted in
// `settle` reaches the inputs; today's when none is given.
const today = contextFor(Package.settle(written))
const settledBy = given => given === undefined ? today
  : contextFor(given.settle(written))

/** `equalCheck` on the settled package. */
export const equal = (Equal, given) => {
  const settled = settledBy(given)
  return (_, [left, right]) => Equal.equalCheck(settled)(
    recordedType(left))(recordedType(right))
}
/** `failConcreteCheck` on the package, settled or as written. */
export const failConcrete = (Sites, given) => {
  const settled = settledBy(given)
  return (unit, type) => Sites.failConcreteCheck(
    unit.settled ? settled : asWritten)(recordedType(type))
}
