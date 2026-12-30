// The manifest's checks (case-selection design §2, §3.7), as functions
// of the manifest and today's evidence, so that the harness's own tests
// (test/effects-differential-harness.test.mjs) can plant each fault.
// Each returns a list of failures, one line each, naming the unit,
// block or mutant and what moved; an empty list passes.
import { isDeepStrictEqual } from 'node:util'
import { sha256 } from './compiled.mjs'

/** Families whose units compare a value with itself on the diagonal. */
export const equalities = new Set(['sameTerm', 'rowEqual', 'samePTy',
  'equal'])

/** A unit's outcomes in the manifest, one string. */
export const outcomesIn = entry => entry.outcomes.join('')

/** The per-unit counts that minimums pin: accepts, refusals, each
 * refusal index reached (by outcome character) and, for an equality
 * unit, accepts off the diagonal (`size` items in its table). */
export const countsOf = (outcomes, equality, size) => {
  const counts = { accepts: 0, refusals: 0, refusedAt: {} }
  if (equality) counts.offDiagonalAccepts = 0
  for (let index = 0; index < outcomes.length; index += 1) {
    const outcome = outcomes[index]
    if (outcome === '+') {
      counts.accepts += 1
      if (equality && Math.floor(index / size) !== index % size)
        counts.offDiagonalAccepts += 1
      continue
    }
    counts.refusals += 1
    if (outcome !== '-')
      counts.refusedAt[outcome] = (counts.refusedAt[outcome] ?? 0) + 1
  }
  return counts
}

/** Each pinned count, flattened: `accepts`, `refusedAt.3`, …. */
export const flatCounts = counts => Object.entries(counts).flatMap(
  ([name, value]) => typeof value === 'number' ? [[name, value]]
    : Object.entries(value).map(([key, count]) => [`${name}.${key}`,
      count]))

/** 'short' when the inputs' hashes (compiled.mjs `inputHashes`) are
 * the manifest's, else 'full'. */
export const planOf = (manifest, hashes) =>
  isDeepStrictEqual(manifest.inputs, hashes) ? 'short' : 'full'

/** The manifest's units against the generator's: names, order and case
 * counts. */
export const checkUnits = (manifest, units) => {
  const want = units.map(unit => `${unit.name} ${unit.cases}`)
  const have = Object.entries(manifest.units).map(([name, entry]) =>
    `${name} ${entry.cases}`)
  return isDeepStrictEqual(want, have) ? [] : ['the manifest\'s units '
    + `differ from the generator's: manifest ${have.length}, today `
    + `${want.length}; first difference ${want.find((line, index) =>
      line !== have[index]) ?? have[want.length]}`]
}

const firstMoved = (left, right) => {
  for (let index = 0; index < left.length; index += 1)
    if (left[index] !== right[index]) return index
  return -1
}

/** Every pool case's outcome against the manifest, with each unit's
 * digest of its record. */
export const checkOutcomes = (manifest, live) =>
  Object.entries(manifest.units).flatMap(([name, entry]) => {
    const recorded = outcomesIn(entry)
    const digestFails = sha256(recorded) === entry.digest ? []
      : [`${name}: the manifest's outcomes do not match its digest`]
    const today = live[name] ?? ''
    if (today === recorded) return digestFails
    const moved = [...today].filter((outcome, index) =>
      outcome !== recorded[index]).length
    const first = firstMoved(recorded, today)
    return [...digestFails, `${name}: ${moved} case outcomes moved; `
      + `first, case ${first}: manifest '${recorded[first]}', today `
      + `'${today[first]}'`]
  })

/** Each unit's pinned minimums against today's counts. */
export const checkMinimums = (manifest, live, units) =>
  units.flatMap(unit => {
    const counts = new Map(flatCounts(countsOf(live[unit.name] ?? '',
      equalities.has(unit.family), unit.size)))
    return flatCounts(manifest.units[unit.name]?.minimums ?? {})
      .filter(([name, minimum]) => (counts.get(name) ?? 0) < minimum)
      .map(([name, minimum]) => `${unit.name}: ${name} is `
        + `${counts.get(name) ?? 0}, below its minimum ${minimum}`)
  })

/** Each unit's minimums are the counts of its own recorded outcomes:
 * a deleted or edited minimum fails. During drift the minimums add
 * nothing to outcome equality (equal outcomes have equal counts); they
 * take effect only at regeneration, where `checkLowered` refuses a
 * fall without approval. This check keeps that record honest. */
export const checkMinimumRecord = (manifest, units) =>
  units.flatMap(unit => {
    const entry = manifest.units[unit.name]
    if (entry === undefined) return []
    const want = countsOf(outcomesIn(entry), equalities.has(unit.family),
      unit.size)
    return isDeepStrictEqual(entry.minimums, want) ? []
      : [`${unit.name}: its minimums are not the counts of its recorded `
        + `outcomes (want ${JSON.stringify(want)}, manifest `
        + `${JSON.stringify(entry.minimums ?? null)})`]
  })

/** Today's unreached blocks ({ key, block }) against the pinned list;
 * `admitted(block)` is true for a block of an approved class
 * (pinned.mjs, decision 10). */
export const checkUnreached = (manifest, found, admitted) => {
  const pinned = new Set(manifest.unreached.map(entry => entry.key))
  return found.filter(({ key, block }) => !pinned.has(key)
    && !admitted(block))
    .map(({ key }) => `unreached block not pinned: ${key}`)
}

/** Today's mutants' fates against the manifest: every unkilled one is
 * pinned, and every mutant the manifest records as killed is still
 * generated, unless `retired(key)` (an approved reason, pinned.json). */
export const checkMutants = (manifest, fates, retired) => {
  const pinned = new Set(manifest.unkilled.map(entry => entry.key))
  const today = new Set(fates.map(fate => fate.key))
  const missing = fates.length === 0 ? ['no mutants were generated: the '
    + 'check sites were not found'] : []
  return [...missing, ...fates.filter(fate => !fate.killed
    && !pinned.has(fate.key))
    .map(fate => `mutant not killed by the pool and not pinned: `
      + fate.key),
  ...manifest.killed.filter(key => !today.has(key) && !retired(key))
    .map(key => `killed mutant no longer generated: ${key}`)]
}

/** Every pinned entry carries a reason. */
export const checkReasons = manifest => [...manifest.unreached,
  ...manifest.unkilled].filter(entry => typeof entry.reason !== 'string'
  || entry.reason.length === 0)
  .map(entry => `pinned without a reason: ${entry.key}`)

/** The manifest's pins against pinned.json (`pins`: `block(key)` and
 * `mutant(key)` give today's approved reason or null, `keys` its own
 * block and mutant keys): every pin's reason is today's approved one,
 * and every approved key is pinned (a mutant key without its kind
 * matches any kind). Removing an approval, or a stale one, fails. */
export const checkPinnedFile = (manifest, pins) => {
  const differs = (list, reasonOf) => manifest[list].filter(entry =>
    reasonOf(entry.key) !== entry.reason).map(entry => `pinned ${list} `
    + `entry differs from pinned.json: ${entry.key}`)
  const blocks = new Set(manifest.unreached.map(entry => entry.key))
  const mutants = manifest.unkilled.map(entry => entry.key)
  const stale = [...pins.keys.blocks.filter(key => !blocks.has(key)),
    ...pins.keys.mutants.filter(key => !mutants.some(pinned =>
      pinned === key || pinned.startsWith(`${key} [`)))]
  return [...differs('unreached', pins.block),
    ...differs('unkilled', pins.mutant),
    ...stale.map(key => `pinned.json entry not pinned in the manifest: `
      + key)]
}

/** Regeneration: a fresh minimum below the previous one needs the
 * owner's approval, `unit:count` in `approvals`; a unit the previous
 * manifest has and the fresh one lacks needs `unit` in `amend`. */
export const checkLowered = (previous, fresh, approvals, amend = []) => {
  const names = [...new Set([...Object.keys(previous?.units ?? {}),
    ...Object.keys(fresh)])]
  return names.flatMap(name => {
    const before = previous?.units?.[name]?.minimums
    if (before === undefined) return []
    if (fresh[name] === undefined)
      return amend.includes(name) ? [] : [`${name}: the unit is gone `
        + `with its minimums; approve with --amend ${name}`]
    const now = new Map(flatCounts(fresh[name]))
    return flatCounts(before).filter(([count, minimum]) =>
      (now.get(count) ?? 0) < minimum
      && !approvals.includes(`${name}:${count}`))
      .map(([count, minimum]) => `${name}: ${count} would fall from `
        + `${minimum} to ${now.get(count) ?? 0}; approve with --lower `
        + `${name}:${count}`)
  })
}

/** Regeneration: a pinned entry the previous manifest lacks needs its
 * key in `amend`, whatever pinned.json says; `admitted` entries (an
 * approved class) are exempt. With no previous manifest, none does. */
export const checkNewPins = (previous, fresh, amend) => previous === null
  ? [] : ['unreached', 'unkilled'].flatMap(list => {
    const before = new Set(previous[list].map(entry => entry.key))
    return fresh[list].filter(entry => !before.has(entry.key)
      && !entry.admitted && !amend.includes(entry.key))
      .map(entry => `new pinned ${list} entry; approve with --amend: `
        + entry.key)
  })
