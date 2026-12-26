// Recorded plain types (`RTExpr`) as the model's `RT` (Effects/Model/
// Packages.lean). The model's `eraseM` writes a flexible variable `v` as
// `hole v` (Effects/Model/Erased.lean, note F6), so `variableOf` says
// what a fresh variable is numbered: by the table's names, or, for a
// hole, by its own number. Values are read through the wire arms.
import { load } from '../../test/r0-generate-support.mjs'
import { readerOf } from '../../test/r0-wire.mjs'
import { baseOf, effectOf } from '../effects-w3/recorded.mjs'

const reader = await readerOf(load)
const { holeIndex } = await load('Domain.Recorded.Hole')
const list = items => `[${items.join(', ')}]`

/** A fresh variable numbered as the marked side numbers it. */
export const asFlexible = (names, variable) => names.flex(variable)
/** A hole by its own number; any other fresh variable is an error. */
export const asHole = (_, variable) => {
  const found = reader.read(holeIndex(variable))
  if (found.wire !== 'Just') throw new Error('not a hole')
  return found.fields.value
}

/** `RTExpr` to `RT`. */
export const plainOf = variableOf => (names, type) => {
  const again = inner => plainOf(variableOf)(names, inner)
  const variable = value => reader.nameOf(value) === 'RigidVar'
    ? `(.rigid ${names.rigid(reader.fieldOf(value, 'variable'))})`
    : `(.hole ${variableOf(names, value)})`
  const headOf = value => {
    const { wire, fields } = reader.read(value)
    return wire === 'DataHead' ? `(.data ${names.type(fields.type)})`
      : `(.handler ${effectOf(names, fields.effect)})`
  }
  const field = pair => `(${names.label(reader.fieldOf(pair, 'first'))}, `
    + `${again(reader.fieldOf(pair, 'second'))})`
  const forms = {
    Base: ({ base }) => `(.base ${baseOf(names, base)})`,
    TVar: found => `(.var ${variable(found.variable)})`,
    App: ({ head, arguments: given }) => `(.app ${headOf(head)} `
      + `${list(given.map(again))})`,
    Arrow: ({ parameter, result }) =>
      `(.arrow ${again(parameter)} ${again(result)})`,
    Record: ({ fields, rest }) => `(.record ${list(fields.map(field))} `
      + `${list(rest.map(variable))})`
  }
  const { wire, fields } = reader.read(type)
  return forms[wire](fields)
}
