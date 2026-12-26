// What the compiler recorded for one W3 element, as the trees
// lean-text.mjs reads from the generated modules, for the independent
// check (independent.mjs). Written from the model's definitions
// (Effects.Model.Recorded, Packages, Completion) and the compiler's
// types, not from the exporter, whose rendering and naming modules it
// must not import. A name is `['name', kind, key, value]`, `key` being
// the compiler's own identity for it and `value` the name itself; the
// check matches names to the export's numbers.
import { load } from '../../test/r0-generate-support.mjs'
import { identityOf, pairsOf, reader } from './wire.mjs'

const Recorded = await load('Domain.Recorded')
const { flexDomain } = await load('Features.Check.Strategy.Witness')
const { forcedTails } = await load('Features.Check.Strategy.Effects.Forced')
const { holeIndex } = await load('Domain.Recorded.Hole')
const Maps = await load('Data.Map.Internal')

const term = (head, ...given) => ['term', head, ...given]
const listOf = (items, tree) => ['list', ...items.map(item => tree(item))]
const record = (...parts) => ['record', ...parts]
const name = (kind, key) => ['name', kind, JSON.stringify(key), key]
const byIdentity = (kind, value) => ['name', kind, identityOf(value),
  value]
// `cases[wire](fields)` for a constructed value; an unlisted one throws.
const choose = (value, cases) => {
  const { wire, fields } = reader.read(value)
  if (cases[wire] === undefined) throw new Error(`unexpected ${wire}`)
  return cases[wire](fields)
}
const constant = tree => () => tree
const maybe = (value, nothing, just) => choose(value, {
  Nothing: () => nothing, Just: fields => just(fields.value) })
const named = tree => entry => ['pair',
  name('label', reader.fieldOf(entry, 'first')),
  tree(reader.fieldOf(entry, 'second'))]

const base = value => choose(value, { IntBase: constant(term('.int')),
  BoolBase: constant(term('.bool')), TextBase: constant(term('.text')),
  UnitBase: constant(term('.unit')),
  DataBase: ({ type }) => term('.data', name('type', type)) })
const effect = value => choose(value, {
  UserEffect: fields => term('.eff', name('effect', fields.effect)),
  FailEffect: constant(term('.fail')),
  ConsoleEffect: constant(term('.console')) })
const rigid = variable => term('.rigid', name('rigid', variable))

const flexible = value => byIdentity('flex', value)
const recordedVariable = value => choose(value, {
  RigidVar: fields => rigid(fields.variable),
  FreshVar: () => term('.flex', flexible(value)) })
const source = value => choose(value, {
  EffRigid: fields => rigid(fields.variable),
  EffFresh: () => term('.fresh', byIdentity('fresh', value)) })
const position = value => byIdentity('position', value)
const recordedMark = value => choose(value, {
  At: fields => term('.at', position(fields.position)),
  Written: ({ fixed }) => term('.written', choose(fixed, {
    FixedN: constant(term('.n')), FixedM: constant(term('.m')),
    FixedRigid: fields => term('.j', ['list', name('mark',
      fields.name)]) })) })

const imageVariable = value => choose(value, {
  RigidVar: fields => rigid(fields.variable),
  FreshVar: () => maybe(holeIndex(value), null, index =>
    term('.hole', ['number', index])) })
const imageTail = value => maybe(value, term('.closed'), tail =>
  choose(tail, { PTailHole: ({ index }) => term('.hole', ['number', index]),
    PTailRigid: fields => rigid(fields.variable) }))
const imageMark = value => choose(value, { TermN: constant(term('.n')),
  TermM: constant(term('.m')), TermJ: ({ marks }) => term('.j', listOf(
    pairsIn(marks), ([mark]) => name('mark', mark))) })

// Recorded types and package images have one shape; they differ in their
// variables, marks and tails, and in the prefix of their wire names.
const shape = (prefix, { variable, mark, tail, recordParts }) => {
  const type = value => choose(value, {
    [`${prefix}Base`]: fields => term('.base', base(fields.base)),
    [`${prefix}Var`]: fields => term('.var', variable(fields.variable)),
    [`${prefix}Arrow`]: fields => term('.arrow', type(fields.parameter),
      row(fields.row), type(fields.result)),
    [`${prefix}Record`]: fields => term('.record',
      ...recordRow(recordParts(fields)).slice(1)),
    [`${prefix}Data`]: fields => term('.data', name('type', fields.type),
      listOf(fields.arguments, type), listOf(fields.rows, row)),
    [`${prefix}Handler`]: ({ label, rows }) => term('.handler',
      effect(label.effect), listOf(label.args, type), mark(label.mark),
      row(rows.inference), maybe(rows.clauses, term('none'), clauses =>
        term('some', row(clauses)))) })
  const row = value => record(listOf(value.labels, label =>
    record(effect(label.effect), listOf(label.args, type),
      mark(label.mark))), tail(value.tail))
  const recordRow = ({ fields, tails }) => record(listOf(fields,
    named(type)), listOf(tails, variable))
  return { type, row, recordRow }
}
const recorded = shape('M', { variable: recordedVariable,
  mark: recordedMark, tail: value => maybe(value, term('none'), variable =>
    term('some', source(variable))),
  recordParts: ({ fields, rest }) => ({ fields, tails: rest }) })
const image = shape('P', { variable: imageVariable, mark: imageMark,
  tail: imageTail, recordParts: ({ row }) => row })

const site = value => {
  const wire = reader.nameOf(value)
  return term(`.${wire[0].toLowerCase()}${wire.slice(1)}`)
}
const flag = value => term(String(value))
const obligation = value => choose(value, {
  Equal: ({ left, right }) => term('.equal', recorded.type(left),
    recorded.type(right)),
  Consume: ({ consumption: { site: at, marks, bare, source: from,
    target } }) => term('.consume', site(at), flag(marks), flag(bare),
    recorded.row(from), recorded.row(target)),
  HandlerLit: ({ literal }) => term('.handlerLit', position(literal.m),
    listOf(literal.clauseRows, source)),
  Install: ({ installation: { frame, handler, ambient } }) => term(
    '.install', position(frame), recorded.type(handler),
    recorded.row(ambient)),
  Defer: ({ deferral }) => term('.defer', source(deferral.row)),
  Entry: ({ row }) => term('.entry', recorded.row(row)),
  FailConcrete: ({ payload }) => term('.failConcrete',
    recorded.type(payload)),
  Unsupported: constant(term('.unsupported')) })

const sort = value => choose(value, { SortType: constant(term('.type')),
  SortRow: constant(term('.row')) })
// A map's bindings as the wire reader gives them, counted against the
// size the compiled map itself reports.
const pairsIn = map => {
  const pairs = pairsOf(map)
  const size = Maps.size(map)
  if (pairs.length !== size)
    throw new Error(`the reader gives ${pairs.length} of ${size} bindings`)
  return pairs
}
const problemTree = problem => {
  const domain = new Set(pairsIn(flexDomain(problem)).map(([variable]) =>
    identityOf(variable)))
  const flex = pairsIn(Recorded.fields(problem).vars).filter(
    ([variable]) => domain.has(identityOf(variable)))
  return record(listOf(flex, ([variable, info]) => ['pair',
    flexible(variable), sort(info.sort)]),
  listOf(forcedTails(problem), ({ forced, source: from }) => ['pair',
    byIdentity('fresh', forced), source(from)]))
}
const bindings = (map, key, value) => listOf(pairsIn(map), ([k, v]) =>
  ['pair', key(k), value(v)])
const freshKey = value => byIdentity('fresh', value)

/** The element the compiler recorded: its problem, its obligations in
 * order and the package read back, as the generated `element` states
 * them. */
export const compiledTree = ({ problem, package: pkg }) => ['pair',
  problemTree(problem),
  listOf(Recorded.fields(problem).effects.obligations, placed =>
    obligation(placed.value)),
  record(bindings(pkg.types, flexible, image.type),
    bindings(pkg.rows, flexible, image.recordRow),
    bindings(pkg.effects, freshKey, image.row),
    bindings(pkg.marks, position, imageMark))]
