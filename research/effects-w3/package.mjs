// One W3 element's input package P_in as a Lean `Pkg`
// (Effects.Model.Packages): its type, record-row, effect and mark maps,
// each as [key, image] pairs in ascending key order, with images as `HTy`,
// `RecRow`, `HRow` and `Term`. Names are numbered through the element's `names`
// (names.mjs); a hole keeps its number. A value the model has no term
// for (a flexible variable that is not a hole inside an image; an effect
// key that is not a fresh variable)
// throws `Inexpressible`.
import { load } from '../../test/r0-generate-support.mjs'
import { inexpressible } from './names.mjs'
import { baseOf, effectOf } from './recorded.mjs'
import { pairsOf, reader } from './wire.mjs'

const { holeIndex } = await load('Domain.Recorded.Hole')
const { read } = reader
const list = items => `[${items.join(', ')}]`

const holeOf = variable => {
  const { wire, fields } = read(holeIndex(variable))
  return wire === 'Just' ? fields.value : null
}
// A type variable inside an image (`TVar`): a declared rigid or a hole.
const tvarOf = (names, variable) => {
  if (reader.nameOf(variable) === 'RigidVar')
    return `(.rigid ${names.rigid(reader.fieldOf(variable, 'variable'))})`
  const hole = holeOf(variable)
  return hole === null ? inexpressible('a flexible variable in an image')
    : `(.hole ${hole})`
}
const tailOf = (names, maybe) => {
  if (reader.nameOf(maybe) === 'Nothing') return '.closed'
  const { wire, fields } = read(reader.fieldOf(maybe, 'value'))
  return wire === 'PTailHole' ? `(.hole ${fields.index})`
    : `(.rigid ${names.rigid(fields.variable)})`
}
const termOf = (names, term) => {
  const { wire, fields } = read(term)
  return wire === 'TermJ' ? `(.j ${list(pairsOf(fields.marks).map(
    ([name]) => names.mark(name)))})` : wire === 'TermN' ? '.n' : '.m'
}
const labelOf = (names, label) => `⟨${effectOf(names, label.effect)}, `
  + `${list(label.args.map(type => typeOf(names, type)))}, `
  + `${termOf(names, label.mark)}⟩`
const rowOf = (names, row) => `⟨${list(row.labels.map(label =>
  labelOf(names, label)))}, ${tailOf(names, row.tail)}⟩`
const optionOf = (names, maybe) => reader.nameOf(maybe) === 'Nothing'
  ? 'none' : `(some ${rowOf(names, reader.fieldOf(maybe, 'value'))})`

const types = {
  PBase: (names, fields) => `(.base ${baseOf(names, fields.base)})`,
  PVar: (names, fields) => `(.var ${tvarOf(names, fields.variable)})`,
  PArrow: (names, fields) => `(.arrow ${typeOf(names, fields.parameter)} `
    + `${rowOf(names, fields.row)} ${typeOf(names, fields.result)})`,
  PRecord: (names, { row }) => `(.record ${list(row.fields.map(field =>
    fieldOf(names, field)))} ${list(row.tails.map(variable =>
    tvarOf(names, variable)))})`,
  PData: (names, fields) => `(.data ${names.type(fields.type)} `
    + `${list(fields.arguments.map(type => typeOf(names, type)))} `
    + `${list(fields.rows.map(row => rowOf(names, row)))})`,
  PHandler: (names, { label, rows }) => `(.handler `
    + `${effectOf(names, label.effect)} `
    + `${list(label.args.map(type => typeOf(names, type)))} `
    + `${termOf(names, label.mark)} ${rowOf(names, rows.inference)} `
    + `${optionOf(names, rows.clauses)})`
}
/** A package type (`HTy`). */
export const typeOf = (names, type) => {
  const { wire, fields } = read(type)
  return types[wire](names, fields)
}

const fieldOf = (names, field) => `(${names.label(reader.fieldOf(field,
  'first'))}, ${typeOf(names, reader.fieldOf(field, 'second'))})`
const recordOf = (names, row) => `⟨${list(row.fields.map(field =>
  fieldOf(names, field)))}, ${list(row.tails.map(variable =>
  tvarOf(names, variable)))}⟩`
const effectKey = (names, variable) => reader.nameOf(variable) === 'EffFresh'
  ? names.fresh(variable) : inexpressible('a rigid effect key')
const entries = (map, key, value) => pairsOf(map).map(
  ([k, v]) => [key(k), value(v)])

/** The package's four maps, each as [key, Lean image] pairs. */
export const packageOf = (names, pkg) => ({
  types: entries(pkg.types, names.flex, type => typeOf(names, type)),
  rows: entries(pkg.rows, names.flex, row => recordOf(names, row)),
  effects: entries(pkg.effects, variable => effectKey(names, variable),
    row => rowOf(names, row)),
  marks: entries(pkg.marks, names.position, term => termOf(names, term)) })
