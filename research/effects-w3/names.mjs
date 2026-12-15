// The numbering of one W3 element's names (effects dossier, round 2:
// the model writes names as `Nat`). Each kind of name has its own
// table, numbered from 0 in order of first use; two values get one
// number exactly when their identities (wire.mjs `identityOf`, or the
// value itself for a number or string) are equal, so the export keeps
// equality and distinctness of names. Hole numbers are not renumbered:
// completion numbers its fresh holes from the largest input hole
// (Complete.purs `nextHole`), and the model reads the same numbers.
import { identityOf } from './wire.mjs'

/** An export the model has no term for; `reason` says which value. */
export class Inexpressible extends Error {}

/** Throws `Inexpressible` naming `what`. */
export const inexpressible = what => {
  throw new Inexpressible(`no model term for ${what}`)
}

const plainKey = value => JSON.stringify(value)
const table = keyOf => {
  const numbers = new Map()
  return value => {
    const key = keyOf(value)
    if (!numbers.has(key)) numbers.set(key, numbers.size)
    return numbers.get(key)
  }
}

/** A fresh set of tables: `rigid` (declared type and effect variables,
 * by VarId), `flex` (flexible type and record-row variables), `fresh`
 * (fresh effect variables), `position` (mark positions), `mark` (rigid
 * mark names), `type`, `effect` (declared types and effects, by id) and
 * `label` (record labels). */
export const namesOf = () => ({ rigid: table(plainKey),
  flex: table(identityOf), fresh: table(identityOf),
  position: table(identityOf), mark: table(plainKey),
  type: table(plainKey), effect: table(plainKey), label: table(plainKey) })
