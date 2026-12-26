// The exporter's expected status of one W3 element: whether every
// recorded obligation reads through the completed package P_cu, as the
// compiled code reads it (Complete.purs `complete`, Package.purs
// `under` and `underRow`, the marks map), with the obligation forms
// that have no reading in the model (Effects.Model.Recorded `oblOf`):
// `Unsupported`, and `Install` of a recorded type that is not a handler
// type. The validator is not called. The Lean check compares this with
// the model's `oblsOf` on every element, so a disagreement between the
// code's reading and the model's fails the gate.
import { load } from '../../test/r0-generate-support.mjs'
import { reader } from './wire.mjs'

const Complete = await load('Features.Check.Strategy.Effects.Complete')
const { completedPackage } = await load('Domain.Verdict.EffectPackage')
const { under, underRow } = await load(
  'Features.Check.Strategy.Effects.Package')
const Maps = await load('Data.Map.Internal')
const { ordPosition } = await load('Domain.Recorded.Effect')
const { Just } = await load('Data.Maybe')

const some = maybe => reader.nameOf(maybe) === 'Just'
const variableRow = variable => ({ labels: [], tail: new Just(variable) })

const readings = {
  Equal: (pcu, fields) => some(under(pcu)(fields.left))
    && some(under(pcu)(fields.right)),
  Consume: (pcu, { consumption: use }) => some(underRow(pcu)(use.source))
    && some(underRow(pcu)(use.target)),
  HandlerLit: (pcu, { literal }) =>
    some(Maps.lookup(ordPosition)(literal.m)(pcu.marks))
    && literal.clauseRows.every(variable =>
      some(underRow(pcu)(variableRow(variable)))),
  Install: (pcu, { installation: it }) =>
    reader.nameOf(it.handler) === 'MHandler'
    && some(Maps.lookup(ordPosition)(it.frame)(pcu.marks))
    && some(under(pcu)(it.handler)) && some(underRow(pcu)(it.ambient)),
  Defer: (pcu, { deferral }) => some(underRow(pcu)(variableRow(
    deferral.row))),
  Entry: (pcu, fields) => some(underRow(pcu)(fields.row)),
  FailConcrete: (pcu, fields) => some(under(pcu)(fields.payload)),
  Unsupported: () => false
}

/** The compiled code's completion of `pkg` for `problem`. */
export const completed = (problem, pkg) =>
  completedPackage(Complete.complete(problem)(pkg))

/** Whether every obligation of `obligations` reads through the completed
 * package `pcu`. */
export const readsAll = (pcu, obligations) =>
  obligations.every(obligation => {
    const { wire, fields } = reader.read(obligation)
    return readings[wire](pcu, fields)
  })
