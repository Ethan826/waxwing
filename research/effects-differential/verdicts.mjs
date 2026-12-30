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
// - wellKeyed: no keyless `Fail` in MalformedTerms.purs `keyedParts`
//   (lines 65-70) by `keylessFail` (lines 89-93), I3 (j), on a package
//   binding one type (amendment N8a);
// - equal, failConcrete: `equalCheck` and `failConcreteCheck` on
//   recorded types read through one package (recorded.mjs, N9);
// - HandlerLit, Defer, Entry: `handlerLitCheck` (one clause row),
//   `deferCheck`, `entryCheck`.
// `callsOver` makes the calls over a given set of the checked modules,
// so that the manifest's mutant check (mutants.mjs) can run the same
// calls over a mutated build; `runners` reads today's build's answers
// as the Lean data records them.
import { installed, wrappers } from './grammar.mjs'
import { accepted, contextOf, effectOf, effectVariable, load, markAt,
  positionOf, pursRow, pursTerm, pursType, typePackage, variableRow }
  from './purescript.mjs'
import { groupsOf } from './grouped.mjs'
import { equal, failConcrete } from './recorded.mjs'
import { readerOf } from '../../test/r0-wire.mjs'

import { checkedModules, moduleName } from './checked.mjs'

export { checkedModules, moduleName }

const Record = await load('Features.Check.Strategy.Effects.Record')
const Effect = await load('Domain.Recorded.Effect')
const MalformedTerms =
  await load('Features.Check.Strategy.Effects.MalformedTerms')
const { Just, Nothing } = await load('Data.Maybe')

const empty = contextOf([])

// Lean's constructor name to SiteKind, payloads 0.
const siteKind = site => {
  const name = site[0].toUpperCase() + site.slice(1)
  return ['AtStage', 'ClauseIntoR', 'ClauseIntoC'].includes(name)
    ? new Effect[name](0) : Effect[name].value
}

const consumed = Consume => (unit, [source, target]) => {
  const kind = siteKind(unit.site)
  const flags = Record.siteFlags(kind)
  return Consume.consumeCheck(contextOf([source, target]))({
    site: kind, source: variableRow(0), target: variableRow(1),
    marks: flags.marks, bare: flags.bare })
}

// The handler's R is variable 0 and its C, if owned, variable 1; the
// ambient row is variable 2; its mark is at the position `own`. The
// grammar's installed handlers have no arguments.
const recordedLabel = label => ({ effect: effectOf(label.effect),
  args: [], mark: markAt('own') })
const framed = Sites => (unit, [clauses, ambient]) => {
  const handler = installed[unit.ownership](unit.own, clauses)
  const owned = handler.clauses !== null
  const context = contextOf([handler.inference, handler.clauses ?? {
    labels: [], tail: null }, ambient], { own: unit.own,
    frame: unit.frame })
  const recorded = new Effect.MHandler(recordedLabel(handler.handler), {
    inference: variableRow(0),
    clauses: owned ? new Just(variableRow(1)) : Nothing.value })
  return Sites.installCheck(context)({
    frame: positionOf('frame'), handler: recorded,
    ambient: variableRow(2) })
}

// Amendment N7 (units.mjs): R, C and the one clause row share
// variable 0.
const handlerLit = Sites => (unit, row) => Sites.handlerLitCheck(
  contextOf([row], { own: unit.own }))({ m: positionOf('own'),
  inference: effectVariable(0), clauses: effectVariable(0),
  clauseRows: [effectVariable(0)] })

// Amendment N8a: MalformedTerms is not a checked module (checked.mjs),
// so every build's call reads today's; its answer is a Boolean. Each
// part `keyedParts` finds is a tuple, read through the wire arms.
const wire = await readerOf(load)
const wellKeyed = (_, type) => !MalformedTerms.keyedParts(
  typePackage(type)).some(found => MalformedTerms.keylessFail(
  wire.fieldOf(found, 'second')))

const sameTypes = Equal => (left, right) =>
  Equal.samePTy(empty)(pursType(left))(pursType(right))

/** Each family's call over the given modules (by short name): a unit
 * and one case to the compiled function's own answer, unread (`Package`,
 * not a checked module, is given only by a mutant that reaches it): a
 * Boolean (holds, sameTerm, wellKeyed), a Maybe (grouped) or a `Judged`. */
export const callsOver = ({ Term, Rows, Equal, Consume, Sites,
  Package }) => ({
  holds: (_, [lower, upper]) => Term.holds(pursTerm(lower))(
    pursTerm(upper)),
  sameTerm: (_, [left, right]) => Term.sameTerm(pursTerm(left))(
    pursTerm(right)),
  grouped: (_, row) => Rows.grouped(pursRow(row)),
  defer: (_, row) => Sites.deferCheck(contextOf([row]))({
    row: effectVariable(0), enclosing: variableRow(0) }),
  entry: (_, row) => Sites.entryCheck(contextOf([row]))(variableRow(0)),
  handlerLit: handlerLit(Sites),
  rowEqual: (unit, [left, right]) => sameTypes(Equal)(
    wrappers[unit.reading](left), wrappers[unit.reading](right)),
  samePTy: (_, [left, right]) => sameTypes(Equal)(left, right),
  consume: consumed(Consume),
  framed: framed(Sites),
  equal: equal(Equal, Package),
  failConcrete: failConcrete(Sites, Package),
  wellKeyed
})

/** Today's build's checked modules, by short name. */
export const todays = Object.fromEntries(await Promise.all(
  checkedModules.map(async name => [name, await load(moduleName(name))])))
const calls = callsOver(todays)
const plain = new Set(['holds', 'sameTerm', 'wellKeyed'])

// `groupsOf` finds each label by identity, so the row is rendered once.
const groupedOf = (_, row) => {
  const rendered = pursRow(row)
  return groupsOf(rendered.labels, todays.Rows.grouped(rendered))
}

/** The runner of each family: a unit and one case to the verdict. */
export const runners = Object.fromEntries(Object.entries(calls).map(
  ([family, call]) => [family, family === 'grouped' ? groupedOf
    : plain.has(family) ? call
      : (unit, item) => accepted(call(unit, item))]))
