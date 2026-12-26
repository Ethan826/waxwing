// Whether the export numbered names in the order the compiler sorts them
// by. The model sorts record fields by label number and record tails by
// variable number (Effects.Model `sortFields`, `tvarLe`) and then
// compares records position by position, so a renaming that is one-to-one
// but changes the order can change a verdict. The compiler sorts with
// `sortWith fst` on label strings and `sort` on `Var` (Package.purs
// `under`, Equal.purs); this file sorts the compiler's own names with
// the same compiled `sort` and orders, and asks that the numbers ascend.
// The other kinds of name are only compared for equality.
import { load } from '../../test/r0-generate-support.mjs'

const { sort } = await load('Data.Array')
const { ordInt, ordString } = await load('Data.Ord')
const { ordVar } = await load('Domain.Recorded.Atom')

const orders = { label: ordString, rigid: ordInt, flex: ordVar }

/** The kinds in `renaming` whose numbers do not follow the compiler's
 * order, as sentences. `renaming[kind].matched` maps each compiler name
 * to its number. */
export const orderFaults = renaming => Object.entries(orders).filter(
  ([kind, order]) => {
    const matched = renaming[kind]?.matched ?? new Map()
    const numbers = sort(order)([...matched.keys()]).map(value =>
      matched.get(value))
    return numbers.some((number, at) => at > 0 && number <= numbers[at - 1])
  }).map(([kind]) => `the ${kind} numbers do not keep the compiler's order`)
