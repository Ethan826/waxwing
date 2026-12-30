// The differential's per-unit theorems, generated from the same unit
// list as the data (units.mjs), so that every unit has exactly one
// theorem and each theorem names its own unit, in the data and in the
// mismatch table, by construction. Written to research/composition-
// proofs/Effects/Proofs/Differential/Units/, with Units.lean importing
// them all. The definitions they use (Agree.lean, Checks.lean,
// Mismatches.lean) and the non-vacuity theorems stay hand-written.
import { files } from './units.mjs'

// The Lean statement of each family's units (Checks.lean) and the
// lemma that turns its Boolean check into it (Agree.lean).
const statements = { holds: 'HoldsExact', sameTerm: 'SameTermExact',
  grouped: 'GroupedExact', defer: 'DeferExact', entry: 'EntryExact',
  handlerLit: 'LitExact', rowEqual: 'RowEqualExact',
  samePTy: 'SamePTyExact', consume: 'ConsumeExact', framed: 'FramedExact',
  wellKeyed: 'WellKeyedExact', equal: 'EqualExact',
  failConcrete: 'FailConcreteExact' }
const lemmaOf = family => family === 'grouped' ? 'agree_exact'
  : 'bits_exact'

// Units per theorem file: kernel `decide` on 13 consume units takes
// about 20 s; smaller files build in parallel.
const chunkUnits = 13

const theoremText = unit => `
theorem ${unit.name}_agrees :
    ${statements[unit.family]} Data.${unit.name}
      (misAt ${unit.family}Mismatches "${unit.name}") :=
  ${lemmaOf(unit.family)} (by decide +kernel)
`

const chunksOf = units => Array.from(
  { length: Math.ceil(units.length / chunkUnits) }, (_, index) =>
    units.slice(index * chunkUnits, (index + 1) * chunkUnits))
const moduleNames = (name, count) => count === 1 ? [name]
  : Array.from({ length: count }, (_, index) => `${name}_${index}`)

const unitsFile = (header, name, units) => `${header(
  `One theorem per unit of Effects/Differential/Data${name}.lean: the `
  + 'Lean transcription agrees with the recorded verdict on every case '
  + 'outside the unit\'s mismatch list and disagrees on every case in it.',
  ['Effects.Proofs.Differential.Mismatches'])}${
  units.map(theoremText).join('')}
end Effects.Differential
`

/** The generated theorem modules, by path below research/composition-
 * proofs, and the index module importing them. `header(what,
 * imports)` writes the GENERATED header and opens the namespace. */
export const theoremFiles = header => {
  const modules = Object.entries(files).flatMap(([name, units]) => {
    const chunks = chunksOf(units)
    return moduleNames(name, chunks.length).map((module, index) =>
      [module, unitsFile(header, name, chunks[index])])
  })
  const index = `${header('Every generated unit theorem.',
    modules.map(([module]) =>
      `Effects.Proofs.Differential.Units.${module}`))}
end Effects.Differential
`
  return {
    ...Object.fromEntries(modules.map(([module, text]) =>
      [`Effects/Proofs/Differential/Units/${module}.lean`, text])),
    'Effects/Proofs/Differential/Units.lean': index
  }
}
