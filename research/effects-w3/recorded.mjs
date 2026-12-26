// One W3 element's recorded side as Lean terms of Effects.Model.Recorded
// (`MTy`, `MRow`, `MObl`) and its problem as `Problem`
// (Effects.Model.Completion): the recorded obligations in order, the
// flexible type and record-row variables in `Ord Var` order with their
// sorts (Complete.purs `freshHoles`), and the forced tails with their
// sources (Forced.purs `forcedTails`). Names become numbers through the
// element's `names` (names.mjs); a value the model has no term for
// throws `Inexpressible` (names.mjs).
import { load } from '../../test/r0-generate-support.mjs'
import { inexpressible } from './names.mjs'
import { pairsOf, reader } from './wire.mjs'

const Recorded = await load('Domain.Recorded')
const Witness = await load('Features.Check.Strategy.Witness')
const { forcedTails } = await load('Features.Check.Strategy.Effects.Forced')
const Sets = await load('Data.Set')
const { ordVar } = await load('Domain.Recorded.Atom')
const { read } = reader

const list = items => `[${items.join(', ')}]`
const lower = wire => wire[0].toLowerCase() + wire.slice(1)

/** A base type (`Base`). */
export const baseOf = (names, base) => {
  const { wire, fields } = read(base)
  return wire === 'DataBase' ? `(.data ${names.type(fields.type)})`
    : { IntBase: '.int', BoolBase: '.bool', TextBase: '.text',
      UnitBase: '.unit' }[wire]
}
/** An effect reference (`ERef`). */
export const effectOf = (names, effect) => {
  const { wire, fields } = read(effect)
  return wire === 'UserEffect' ? `(.eff ${names.effect(fields.effect)})`
    : wire === 'FailEffect' ? '.fail' : '.console'
}
/** An effect variable (`ESrc`). */
export const sourceOf = (names, variable) => {
  const { wire, fields } = read(variable)
  return wire === 'EffRigid' ? `(.rigid ${names.rigid(fields.variable)})`
    : `(.fresh ${names.fresh(variable)})`
}
const optionOf = (maybe, render) => {
  const { wire, fields } = read(maybe)
  return wire === 'Nothing' ? 'none' : `(some ${render(fields.value)})`
}
const fixedOf = (names, fixed) => {
  const { wire, fields } = read(fixed)
  return wire === 'FixedRigid' ? `(.j [${names.mark(fields.name)}])`
    : wire === 'FixedN' ? '.n' : '.m'
}
const markOf = (names, mark) => {
  const { wire, fields } = read(mark)
  return wire === 'At' ? `(.at ${names.position(fields.position)})`
    : `(.written ${fixedOf(names, fields.fixed)})`
}
const varOf = (names, variable) => {
  const { wire, fields } = read(variable)
  return wire === 'RigidVar' ? `(.rigid ${names.rigid(fields.variable)})`
    : `(.flex ${names.flex(variable)})`
}
const labelOf = (names, label) => `⟨${effectOf(names, label.effect)}, `
  + `${list(label.args.map(type => typeOf(names, type)))}, `
  + `${markOf(names, label.mark)}⟩`
/** A recorded row (`MRow`). */
export const rowOf = (names, row) => `⟨${list(row.labels.map(label =>
  labelOf(names, label)))}, ${optionOf(row.tail, variable =>
  sourceOf(names, variable))}⟩`

const fieldOf = (names, field) => `(${names.label(reader.fieldOf(field,
  'first'))}, ${typeOf(names, reader.fieldOf(field, 'second'))})`

const types = {
  MBase: (names, fields) => `(.base ${baseOf(names, fields.base)})`,
  MVar: (names, fields) => `(.var ${varOf(names, fields.variable)})`,
  MArrow: (names, fields) => `(.arrow ${typeOf(names, fields.parameter)} `
    + `${rowOf(names, fields.row)} ${typeOf(names, fields.result)})`,
  MRecord: (names, fields) => `(.record ${list(fields.fields.map(field =>
    fieldOf(names, field)))} ${list(fields.rest.map(variable =>
    varOf(names, variable)))})`,
  MData: (names, fields) => `(.data ${names.type(fields.type)} `
    + `${list(fields.arguments.map(type => typeOf(names, type)))} `
    + `${list(fields.rows.map(row => rowOf(names, row)))})`,
  MHandler: (names, { label, rows }) => `(.handler `
    + `${effectOf(names, label.effect)} `
    + `${list(label.args.map(type => typeOf(names, type)))} `
    + `${markOf(names, label.mark)} ${rowOf(names, rows.inference)} `
    + `${optionOf(rows.clauses, row => rowOf(names, row))})`
}
/** A recorded type (`MTy`). */
export const typeOf = (names, type) => {
  const { wire, fields } = read(type)
  return types[wire](names, fields)
}

const obligations = {
  Equal: (names, fields) => `.equal ${typeOf(names, fields.left)} `
    + `${typeOf(names, fields.right)}`,
  Consume: (names, { consumption: use }) => `.consume `
    + `.${lower(reader.nameOf(use.site))} ${use.marks} ${use.bare} `
    + `${rowOf(names, use.source)} ${rowOf(names, use.target)}`,
  HandlerLit: (names, { literal }) => `.handlerLit `
    + `${names.position(literal.m)} ${list(literal.clauseRows.map(
      variable => sourceOf(names, variable)))}`,
  Install: (names, { installation: it }) => `.install `
    + `${names.position(it.frame)} ${typeOf(names, it.handler)} `
    + `${rowOf(names, it.ambient)}`,
  Defer: (names, { deferral }) => `.defer ${sourceOf(names, deferral.row)}`,
  Entry: (names, fields) => `.entry ${rowOf(names, fields.row)}`,
  FailConcrete: (names, fields) =>
    `.failConcrete ${typeOf(names, fields.payload)}`,
  Unsupported: () => '.unsupported'
}
/** A recorded obligation (`MObl`). */
export const obligationOf = (names, obligation) => {
  const { wire, fields } = read(obligation)
  return obligations[wire](names, fields)
}

/** The problem's recorded obligations, in recorded order. */
export const recordedObligations = problem =>
  Recorded.fields(problem).effects.obligations.map(placed => placed.value)

const sortOf = info => reader.nameOf(info.sort) === 'SortType' ? '.type'
  : '.row'
const flexOf = (names, problem) => {
  const domain = Witness.flexDomain(problem)
  return pairsOf(Recorded.fields(problem).vars).filter(([variable]) =>
    Sets.member(ordVar)(variable)(domain)).map(([variable, info]) =>
    `(${names.flex(variable)}, ${sortOf(info)})`)
}
const forcedOf = (names, forced) => {
  if (reader.nameOf(forced.forced) !== 'EffFresh')
    inexpressible('a rigid forced tail')
  return `(${names.fresh(forced.forced)}, `
    + `${sourceOf(names, forced.source)})`
}
/** The problem's part completion reads (`Problem`), as the items of its
 * two lists. */
export const problemOf = (names, problem) => ({
  flex: flexOf(names, problem),
  forced: forcedTails(problem).map(forced => forcedOf(names, forced)) })
