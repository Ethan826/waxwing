// The numbering of one W3 element's names (effects dossier, round 2:
// the model writes names as `Nat`). Each kind of name has its own
// table; two values get one number exactly when their identities
// (wire.mjs `identityOf`, or the value itself for a number or string)
// are equal, so the export keeps equality and distinctness of names.
// The model sorts by number, so the kinds the compiled code sorts by
// are numbered in the code's own order (records X25, X26): labels in
// String order, flexible variables in `Ord Var` order, rigids in VarId
// order. Fresh effect variables and mark positions follow their `Ord`
// too, so that a package's keys ascend and the Lean check for repeated
// keys is one pass. The other kinds are numbered by first use. An
// element is therefore rendered twice: once to collect its names, once
// with the sorted numbering (`numbered`). Hole numbers are never
// changed: completion numbers its fresh holes from the largest input
// hole (Complete.purs `nextHole`), and the model reads the same numbers.
import { load } from '../../test/r0-generate-support.mjs'
import { identityOf, pairsOf } from './wire.mjs'

/** An export the model has no term for; `reason` says which value. */
export class Inexpressible extends Error {}

/** Throws `Inexpressible` naming `what`. */
export const inexpressible = what => {
  throw new Inexpressible(`no model term for ${what}`)
}

const plainKey = value => JSON.stringify(value)
const { ordVar } = await load('Domain.Recorded.Atom')
const { ordEVar, ordPosition } = await load('Domain.Recorded.Effect')
const Sets = await load('Data.Set')
const { foldableArray } = await load('Data.Foldable')

// The code's own order: a Data.Set's members ascend by its `Ord`.
const ordered = ord => values => pairsOf(Sets.fromFoldable(foldableArray)(
  ord)(values)).map(([member]) => member)
const ascending = values => [...values].sort((left, right) =>
  left < right ? -1 : left > right ? 1 : 0)
const asUsed = values => values

const table = (keyOf, sorted) => {
  const numbers = new Map()
  const values = []
  const numberOf = value => {
    const key = keyOf(value)
    if (!numbers.has(key)) {
      numbers.set(key, numbers.size)
      values.push(value)
    }
    return numbers.get(key)
  }
  const renumbered = () => {
    const next = table(keyOf, sorted)
    sorted(values).forEach(next.numberOf)
    return next
  }
  return { numberOf, renumbered }
}

const kinds = {
  rigid: [plainKey, ascending], flex: [identityOf, ordered(ordVar)],
  fresh: [identityOf, ordered(ordEVar)],
  position: [identityOf, ordered(ordPosition)],
  mark: [plainKey, asUsed], type: [plainKey, asUsed],
  effect: [plainKey, asUsed], label: [plainKey, ascending]
}
const namesOver = tables => Object.fromEntries(Object.entries(tables).map(
  ([kind, { numberOf }]) => [kind, numberOf]))

/** `render(names)` under the sorted numbering. `names` has one function
 * per kind: `rigid` (declared type and effect variables, by VarId),
 * `flex` (flexible type and record-row variables), `fresh` (fresh
 * effect variables), `position` (mark positions), `mark` (rigid mark
 * names), `type`, `effect` (declared types and effects, by id) and
 * `label` (record labels). */
export const numbered = render => {
  const used = Object.fromEntries(Object.entries(kinds).map(
    ([kind, [keyOf, sorted]]) => [kind, table(keyOf, sorted)]))
  render(namesOver(used))
  return render(namesOver(Object.fromEntries(Object.entries(used).map(
    ([kind, names]) => [kind, names.renumbered()]))))
}
