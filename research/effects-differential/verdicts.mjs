// The compiled code's verdict on each case of a unit (units.mjs), one
// runner per function family. Each runner renders the case's
// description through purescript.mjs and calls the exported function
// that reaches the code under test:
// - holds, sameTerm, grouped: themselves (Term.purs, Rows.purs);
// - rowEqual: `samePTy` on the reading's wrapper (grammar.mjs), which
//   calls `rowEqual` with the real comparator and that reading;
// - samePTy: itself (Equal.purs);
// - consumed: `consumeCheck`, flags from Record.purs `siteFlags`;
// - framed: `installCheck` on a recorded `MHandler`;
// - HandlerLit, Defer, Entry: `handlerLitCheck` (one clause row),
//   `deferCheck`, `entryCheck`.
import { installed, wrappers } from './grammar.mjs'
import { accepted, contextOf, effectOf, effectVariable, load, markAt,
  positionOf, pursRow, pursTerm, pursType, variableRow }
  from './purescript.mjs'
import { groupsOf } from './grouped.mjs'

const Term = await load('Features.Check.Strategy.Effects.Term')
const Rows = await load('Features.Check.Strategy.Effects.Rows')
const Equal = await load('Features.Check.Strategy.Effects.Equal')
const Consume = await load('Features.Check.Strategy.Effects.Consume')
const Sites = await load('Features.Check.Strategy.Effects.Sites')
const Record = await load('Features.Check.Strategy.Effects.Record')
const Effect = await load('Domain.Recorded.Effect')
const { Just, Nothing } = await load('Data.Maybe')

const empty = contextOf([])
const sameTypes = (left, right) =>
  accepted(Equal.samePTy(empty)(pursType(left))(pursType(right)))

const groupedOf = row => {
  const rendered = pursRow(row)
  return groupsOf(rendered.labels, Rows.grouped(rendered))
}

// Lean's constructor name to SiteKind, payloads 0.
const siteKind = site => {
  const name = site[0].toUpperCase() + site.slice(1)
  return ['AtStage', 'ClauseIntoR', 'ClauseIntoC'].includes(name)
    ? new Effect[name](0) : Effect[name].value
}

const consumed = (site, [source, target]) => {
  const kind = siteKind(site)
  const flags = Record.siteFlags(kind)
  return accepted(Consume.consumeCheck(contextOf([source, target]))({
    site: kind, source: variableRow(0), target: variableRow(1),
    marks: flags.marks, bare: flags.bare }))
}

// The handler's R is variable 0 and its C, if owned, variable 1; the
// ambient row is variable 2; its mark is at the position `own`. The
// grammar's installed handlers have no arguments.
const recordedLabel = label => ({ effect: effectOf(label.effect),
  args: [], mark: markAt('own') })
const framed = (unit, [clauses, ambient]) => {
  const handler = installed[unit.ownership](unit.own, clauses)
  const owned = handler.clauses !== null
  const context = contextOf([handler.inference, handler.clauses ?? {
    labels: [], tail: null }, ambient], { own: unit.own,
    frame: unit.frame })
  const recorded = new Effect.MHandler(recordedLabel(handler.handler), {
    inference: variableRow(0),
    clauses: owned ? new Just(variableRow(1)) : Nothing.value })
  return accepted(Sites.installCheck(context)({
    frame: positionOf('frame'), handler: recorded,
    ambient: variableRow(2) }))
}

// Amendment N7 (units.mjs): R, C and the one clause row share
// variable 0.
const handlerLit = (own, row) => accepted(Sites.handlerLitCheck(
  contextOf([row], { own }))({ m: positionOf('own'),
  inference: effectVariable(0), clauses: effectVariable(0),
  clauseRows: [effectVariable(0)] }))

/** The runner of each family: a unit and one case to the verdict. */
export const runners = {
  holds: (_, [lower, upper]) => Term.holds(pursTerm(lower))(
    pursTerm(upper)),
  sameTerm: (_, [left, right]) => Term.sameTerm(pursTerm(left))(
    pursTerm(right)),
  grouped: (_, row) => groupedOf(row),
  defer: (_, row) => accepted(Sites.deferCheck(contextOf([row]))({
    row: effectVariable(0), enclosing: variableRow(0) })),
  entry: (_, row) => accepted(Sites.entryCheck(contextOf([row]))(
    variableRow(0))),
  handlerLit: (unit, row) => handlerLit(unit.own, row),
  rowEqual: (unit, [left, right]) => sameTypes(
    wrappers[unit.reading](left), wrappers[unit.reading](right)),
  samePTy: (_, [left, right]) => sameTypes(left, right),
  consume: (unit, pair) => consumed(unit.site, pair),
  framed
}
