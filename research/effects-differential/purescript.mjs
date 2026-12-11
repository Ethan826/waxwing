// The PureScript rendering of a grammar description (grammar.mjs) and
// the compiled code's verdict on it (output/, built by `node
// scripts/build.mjs`). Verdicts are read through the wire arms
// (test/r0-wire.mjs `readerOf`), never by class name or field
// position. Rows reach `consumeCheck`, the Sites checks and
// `installCheck` through a package that binds an effect variable to
// each row and a position to each mark, which `underRow` and `under`
// read back unchanged.
// Input-side risk: values are built with the compiled constructors by
// argument position (`new Types.PData(owner, args, rows)`), so a src
// change that reorders two fields of one type would silently change the
// inputs while every check still passes; a renamed constructor or
// module fails loudly here. Verdicts are read through the wire arms.
import { readerOf } from '../../test/r0-wire.mjs'

const output = new URL('../../output/', import.meta.url)
/** One compiled module. */
export const load = name => import(new URL(`${name}/index.js`, output).href)

const Types = await load('Domain.Verdict.EffectPackage')
const Atom = await load('Domain.Recorded.Atom')
const Effect = await load('Domain.Recorded.Effect')
const Origin = await load('Domain.Recorded.Origin')
const Row = await load('Domain.Row')
const Maps = await load('Data.Map.Internal')
const Sets = await load('Data.Set')
const { Just, Nothing } = await load('Data.Maybe')
const { Tuple } = await load('Data.Tuple')
const { foldableArray } = await load('Data.Foldable')
const { ordString } = await load('Data.Ord')
const { nameOf, fieldOf } = await readerOf(load)

const markName = index => String.fromCharCode('a'.charCodeAt(0) + index)
/** A mark term; rigid mark i is named by the i-th letter. */
export const pursTerm = term => term === 'N' ? Types.TermN.value
  : term === 'M' ? Types.TermM.value
    : new Types.TermJ(Sets.fromFoldable(foldableArray)(ordString)(
      term.join.map(markName)))

const bases = { Int: Atom.IntBase, Bool: Atom.BoolBase,
  Unit: Atom.UnitBase }
/** An effect reference. */
export const effectOf = effect => effect === 'Fail' ? Row.FailEffect.value
  : effect === 'Console' ? Row.ConsoleEffect.value
    : new Row.UserEffect(effect)
const labelOf = label => ({ effect: effectOf(label.effect),
  args: label.args.map(pursType), mark: pursTerm(label.mark) })
const maybeOf = (value, render) => value === null ? Nothing.value
  : new Just(render(value))

/** A row: a fresh object for every label occurrence. */
export const pursRow = row => ({ labels: row.labels.map(labelOf),
  tail: maybeOf(row.tail, variable => new Types.PTailRigid(variable)) })

/** A type. */
export const pursType = type => {
  if ('base' in type) return new Types.PBase(bases[type.base].value)
  if ('data' in type)
    return new Types.PData(type.data, type.args.map(pursType), [])
  if ('rigid' in type) return new Types.PVar(new Atom.RigidVar(type.rigid))
  if ('arrow' in type) {
    const [parameter, row, result] = type.arrow
    return new Types.PArrow(pursType(parameter), pursRow(row),
      pursType(result))
  }
  return new Types.PHandler(labelOf(type.handler), {
    inference: pursRow(type.inference),
    clauses: maybeOf(type.clauses, pursRow) })
}

// Package keys: effect variables and positions named by small numbers
// and words, all at one path.
const path = { root: Origin.InBody.value, steps: [] }
const variable = index => new Effect.EffFresh(path,
  new Effect.EffInst(index))
const position = word => new Effect.Instantiated(path, word)
const mapOf = (ord, pairs) => Maps.fromFoldable(ord)(foldableArray)(
  pairs.map(([key, value]) => new Tuple(key, value)))

/** A context whose package binds effect variable i to rows[i] and the
 * position named w to marks[w]. */
export const contextOf = (rows, marks = {}) => ({ rigidMarks: [],
  package: { types: mapOf(Atom.ordVar, []), rows: mapOf(Atom.ordVar, []),
    effects: mapOf(Effect.ordEVar, rows.map((row, index) =>
      [variable(index), pursRow(row)])),
    marks: mapOf(Effect.ordPosition, Object.entries(marks).map(
      ([word, term]) => [position(word), pursTerm(term)])) } })

/** The recorded row that reads as effect variable i's image. */
export const variableRow = index => ({ labels: [],
  tail: new Just(variable(index)) })
/** The recorded mark at the position named `word`. */
export const markAt = word => new Effect.At(position(word))
/** The recorded position named `word`. */
export const positionOf = position
/** Effect variable i. */
export const effectVariable = variable

/** A `Judged` or `Checks` result: true when it is `Right`. */
export const accepted = result => nameOf(result) === 'Right'
