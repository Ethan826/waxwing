// The Lean rendering of a grammar description (grammar.mjs), as the
// terms of Effects/Model: `Term`, `Ty`, `Lab`, `ERow`. A `{ slot }`
// renders as its name, so a wrapper renders as a Lean function body.
// Record field labels are numbered by their index in grammar.mjs's
// `fieldLabels`, which is in the code's String order (X25); record
// tails keep their numbers, rigids in VarId order and holes in the
// order of their `holeVar` numbers, both as `Ord Var` sorts them (X26).
import { fieldLabels } from './grammar.mjs'
import { leanRecorded } from './lean-recorded.mjs'

/** A Lean list of rendered items. */
export const list = items => `[${items.join(', ')}]`
const slotted = (value, render) => value !== null
  && typeof value === 'object' && 'slot' in value ? value.slot
  : render(value)

const termOf = term => term === 'N' ? '.n' : term === 'M' ? '.m'
  : `(.j ${list(term.join.map(String))})`
/** A mark term. */
export const leanTerm = term => slotted(term, termOf)

/** The base types by name. */
export const bases = { Int: '.int', Bool: '.bool', Unit: '.unit',
  Text: '.text' }
/** An effect reference. */
export const effectOf = effect => effect === 'Fail' ? '.fail'
  : effect === 'Console' ? '.console' : `(.eff ${effect})`

const typeOf = type => {
  if ('base' in type) return `(.base ${bases[type.base]})`
  if ('data' in type)
    return `(.data ${type.data} ${list(type.args.map(leanType))} `
      + `${list((type.rows ?? []).map(leanRow))})`
  if ('rigid' in type) return `(.var (.rigid ${type.rigid}))`
  if ('hole' in type) return `(.var (.hole ${type.hole}))`
  if ('record' in type) return recordOf(type)
  if ('arrow' in type) {
    const [parameter, row, result] = type.arrow
    return `(.arrow ${leanType(parameter)} ${leanRow(row)} `
      + `${leanType(result)})`
  }
  return handlerOf(type)
}
const fieldOf = ([name, type]) =>
  `(${fieldLabels.indexOf(name)}, ${leanType(type)})`
const recordTailOf = tail => 'rigid' in tail ? `.rigid ${tail.rigid}`
  : `.hole ${tail.hole}`
const recordOf = type => `(.record ${list(type.record.map(fieldOf))} `
  + `${list(type.tails.map(recordTailOf))})`
const clausesOf = clauses => clauses === null ? 'none'
  : `(some ${leanRow(clauses)})`
const handlerOf = type => `(.handler ${effectOf(type.handler.effect)} `
  + `${list(type.handler.args.map(leanType))} ${leanTerm(type.handler.mark)} `
  + `${leanRow(type.inference)} ${clausesOf(type.clauses)})`
/** A type. */
export const leanType = type => slotted(type, typeOf)

const labelOf = label => `⟨${effectOf(label.effect)}, `
  + `${list(label.args.map(leanType))}, ${leanTerm(label.mark)}⟩`
const tailOf = tail => tail === null ? '.closed'
  : typeof tail === 'number' ? `(.rigid ${tail})` : `(.hole ${tail.hole})`
const rowOf = row => `⟨${list(row.labels.map(labelOf))}, `
  + `${tailOf(row.tail)}⟩`
/** A row. */
export const leanRow = row => slotted(row, rowOf)
/** A row tail. */
export const leanTail = tailOf

const heads = { Int: '.int', Bool: '.bool', Unit: '.unit', Text: '.text' }
const headOf = head => typeof head === 'string' ? heads[head]
  : `(.data ${head.data})`
/** A label key (grouped.mjs's description) as a `LabelKey`. */
export const leanKey = key => 'effect' in key
  ? `(.eff ${effectOf(key.effect)})` : `(.fail ${headOf(key.fail)})`

/** A table item of the given Lean sort. */
export const leanItem = (sort, item) => sort === 'Term' ? leanTerm(item)
  : sort === 'Ty' ? leanType(item)
    : sort === 'MTy' ? leanRecorded(item) : leanRow(item)
