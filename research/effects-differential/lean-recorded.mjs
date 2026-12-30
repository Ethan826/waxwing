// The Lean rendering of amendment N9's descriptions
// (grammar-recorded.mjs): recorded types as Recorded.lean `MTy`, and
// the shared package as Packages.lean `Pkg`. A record field's label is
// its index in `fieldLabels`, as in lean.mjs.
import { fieldLabels } from './grammar.mjs'
import { bases, effectOf, leanRow, leanTerm, leanType, list }
  from './lean.mjs'

const markOf = mark => typeof mark === 'object' && 'at' in mark
  ? `(.at ${mark.at})` : `(.written ${leanTerm(mark)})`
const variableOf = variable => 'rigid' in variable
  ? `(.rigid ${variable.rigid})` : `(.flex ${variable.flex})`
const tailOf = tail => tail === null ? 'none'
  : 'rigid' in tail ? `(some (.rigid ${tail.rigid}))`
    : `(some (.fresh ${tail.fresh}))`
const typesOf = types => list(types.map(leanRecorded))
const labelOf = label => `⟨${effectOf(label.effect)}, `
  + `${typesOf(label.args)}, ${markOf(label.mark)}⟩`
const rowOf = row => `⟨${list(row.labels.map(labelOf))}, `
  + `${tailOf(row.tail)}⟩`
const baseOf = base => typeof base === 'string' ? bases[base]
  : `(.data ${base.data})`
const fieldOf = render => ([name, type]) =>
  `(${fieldLabels.indexOf(name)}, ${render(type)})`

const handlerOf = ({ handler, inference, clauses }) =>
  `(.handler ${effectOf(handler.effect)} ${typesOf(handler.args)} `
  + `${markOf(handler.mark)} ${rowOf(inference)} `
  + `${clauses === null ? 'none' : `(some ${rowOf(clauses)})`})`

/** A recorded type, an `MTy`. */
export function leanRecorded(type) {
  if ('base' in type) return `(.base ${baseOf(type.base)})`
  if ('rigid' in type || 'flex' in type) return `(.var ${variableOf(type)})`
  if ('data' in type)
    return `(.data ${type.data} ${typesOf(type.args)} `
      + `${list(type.rows.map(rowOf))})`
  if ('record' in type)
    return `(.record ${list(type.record.map(fieldOf(leanRecorded)))} `
      + `${list(type.tails.map(variableOf))})`
  if ('handler' in type) return handlerOf(type)
  const [parameter, row, result] = type.arrow
  return `(.arrow ${leanRecorded(parameter)} ${rowOf(row)} `
    + `${leanRecorded(result)})`
}

const imageTail = tail => 'rigid' in tail ? `.rigid ${tail.rigid}`
  : `.hole ${tail.hole}`
const recordRow = row => `⟨${list(row.record.map(fieldOf(leanType)))}, `
  + `${list(row.tails.map(imageTail))}⟩`
const entries = (map, render) => list(Object.entries(map).map(
  ([name, image]) => `(${name}, ${render(image)})`))

/** The definition of a package by name. */
export const leanPackage = (name, found) => `
/-- The package recorded types are read through (N9). -/
def ${name} : Pkg where
  types := ${entries(found.types, leanType)}
  rows := ${entries(found.rows, recordRow)}
  effects := ${entries(found.effects, leanRow)}
  marks := ${entries(found.marks, leanTerm)}
`
