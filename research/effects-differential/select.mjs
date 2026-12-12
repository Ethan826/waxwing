// The selected cases of each unit (case-selection design §1, §3.2),
// recorded in the manifest; in step 1 nothing reads them yet and Lean
// still checks every case.
// - Tier 2, coverage: greedy set cover (Chvátal 1979; Harrold, Gupta
//   and Soffa 1993) over each case's elements: the blocks it reaches
//   (coverage.mjs), its outcome (each refusal index and accept, MC/DC
//   n+1: Chilenski and Miller 1994) and the mutants it kills (DeMillo,
//   Lipton and Sayward 1978). Cases with equal elements are one class,
//   represented by the first. The tier only grows: a regeneration starts
//   from the previous tier 2 (`kept`).
// - Tier 3, sample: the first `sampleSize` cases by SHA-256 rank of the
//   seed, the unit's name and the case's description (bottom-k: Cohen
//   and Kaplan 2007; Duran and Ntafos 1984), half accepts where the
//   unit has enough.
import { sha256 } from './compiled.mjs'

/** Each case's tier 2 elements in one unit: its reached branch nodes
 * (`blocks`: the unit's signature index per case and each signature's
 * keys, coverage.mjs `caseBlocks`), its outcome, and the mutants it
 * kills (`kills`: case index to `mutant:` elements). */
export const elementsOf = (blocks, outcomes, kills) => outcomes.split('')
  .map((outcome, index) => new Set([
    ...blocks.signatures[blocks.units[index]].map(key => `block:${key}`),
    `outcome:${outcome}`, ...(kills.get(index) ?? [])]))

/** The seed of the sample, fixed before any run (decision 11). */
export const seed = 'effects-differential-1'
/** Sampled cases per unit (decision 11). */
export const sampleSize = 64

const classesOf = elements => {
  const seen = new Map()
  elements.forEach((set, index) => {
    const key = [...set].sort().join('\n')
    if (!seen.has(key)) seen.set(key, { index, set })
  })
  return [...seen.values()]
}

const kindOf = element => element.split(':')[0]
const describe = gained => Object.entries(gained.reduce((counts,
  element) => ({ ...counts, [kindOf(element)]:
  (counts[kindOf(element)] ?? 0) + 1 }), {}))
  .map(([kind, count]) => `${kind} ${count}`).join(', ')

/** Tier 2 of one unit: `elements[k]` is case k's set of element keys
 * (`block:`, `outcome:`, `mutant:`); `kept` the cases to keep, as
 * [case, reason]. Returns [case, reason] pairs, kept ones first. */
export const coverTier = (elements, kept = []) => {
  const left = new Set(elements.flatMap(set => [...set]))
  const chosen = kept.map(([index, reason]) => [index, reason])
  for (const [index] of kept) for (const element of elements[index])
    left.delete(element)
  const classes = classesOf(elements)
  while (left.size > 0) {
    let best = null
    let gain = 0
    for (const candidate of classes) {
      let count = 0
      for (const element of candidate.set) if (left.has(element)) count += 1
      if (count > gain) [best, gain] = [candidate, count]
    }
    const gained = [...best.set].filter(element => left.has(element))
    gained.forEach(element => left.delete(element))
    chosen.push([best.index, `covers ${describe(gained)}`])
  }
  return chosen
}

const rank = (name, item) => sha256(`${seed}\n${name}\n`
  + JSON.stringify(item))

/** Tier 3 of one unit: case indexes, by rank. */
export const sampleTier = (name, cases, outcomes) => {
  const ranked = cases.map((item, index) => ({ index,
    rank: rank(name, item) }))
    .sort((left, right) => left.rank < right.rank ? -1 : 1)
  const accepts = ranked.filter(entry => outcomes[entry.index] === '+')
    .slice(0, sampleSize / 2)
  const taken = new Set(accepts.map(entry => entry.index))
  const rest = ranked.filter(entry => !taken.has(entry.index))
    .slice(0, sampleSize - accepts.length)
  return [...accepts, ...rest].map(entry => entry.index)
    .sort((left, right) => left - right)
}
