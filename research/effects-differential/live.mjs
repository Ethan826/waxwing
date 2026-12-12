// Today's evidence for the manifest (manifest.mjs): every pool case's
// outcome (outcomes.mjs) and every compiled-JS mutant's fate
// (mutants.mjs), measured against today's outcomes.
import { casesOf, files, tables } from './units.mjs'
import { outcomes } from './outcomes.mjs'
import { mutantOutcomes, mutantsToday, reaches } from './mutants.mjs'

/** Every unit, in the generator's order. */
export const units = Object.values(files).flat()

/** Each unit's name, family, case count and table size. */
export const unitFacts = units.map(unit => ({ name: unit.name,
  family: unit.family, cases: casesOf(unit).length,
  size: tables[unit.table].size }))

/** Each unit's outcomes, one character per case, by unit name. */
export const liveOutcomes = (over = outcomes) => Object.fromEntries(
  units.map(unit => [unit.name, casesOf(unit).map(item =>
    over[unit.family](unit, item)).join('')]))

// The cases of `unit` whose outcome under the mutant differs; with
// `early`, the first only.
const killsIn = (over, unit, baseline, early) => {
  const found = []
  const cases = casesOf(unit)
  for (let index = 0; index < cases.length; index += 1)
    if (over[unit.family](unit, cases[index]) !== baseline[index]) {
      found.push(index)
      if (early) break
    }
  return found
}

/** One mutant's fate against `baseline` (unit name to outcomes):
 * `killed`, the cases that kill it by unit (with `early`, the first
 * killing case only), or the error it threw. */
export const fateOf = async (mutant, baseline, early) => {
  const { outcomes: over, scope } = await mutantOutcomes(mutant)
  const kills = {}
  try {
    for (const unit of units) {
      if (!reaches(scope, unit)) continue
      const found = killsIn(over, unit, baseline[unit.name], early)
      if (found.length > 0) kills[unit.name] = found
      if (early && found.length > 0) break
    }
  } catch (error) {
    return { key: mutant.key, killed: true, threw: String(error.message),
      kills }
  }
  return { key: mutant.key, killed: Object.keys(kills).length > 0, kills }
}

/** Every mutant of today's modules, with its fate. */
export const mutantFates = async (baseline, early) => {
  const fates = []
  for (const mutant of mutantsToday())
    fates.push(await fateOf(mutant, baseline, early))
  return fates
}
