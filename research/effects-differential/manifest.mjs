// The stage 1 differential's manifest (case-selection design §2, §3.7;
// step 1, node only): research/effects-differential/manifest-stage1.json,
// generated, never edited by hand. It holds every pool case's outcome
// (outcomes.mjs) with a SHA-256 digest per unit, per-unit minimums,
// the pinned unreached blocks and unkilled mutants with their approved
// reasons (pinned.mjs), the SHA-256 of each checked compiled module,
// the seed, and the selected cases (select.mjs). Run from the
// repository root, after `node scripts/build.mjs`:
//   node research/effects-differential/manifest.mjs
//     [--lower unit:count]… [--amend unit-or-key]…
//     [--reset-tier2 label]
// `--lower` approves one minimum falling (the owner's approval, one by
// one); `--amend` names a unit whose cases changed or which is gone (a
// labeled amendment), or a pinned entry the previous manifest lacks.
// A killed mutant may leave the inventory only with a reason in
// pinned.json `retired`. `--reset-tier2` drops every unit's previous
// tier 2 (a labeled amendment, recorded in `amendments`); otherwise
// tier 2 only grows. Generation stops on an unreached block
// or unkilled mutant with no approved reason, and on an unapproved
// lowered minimum. test/effects-differential-manifest.test.mjs checks
// the committed manifest against today's build.
// Minimums take effect only here, at regeneration (checkLowered);
// during drift, outcome equality already implies them.
// Inherent limit of the ordinal keys (`#k`, compiled.mjs `ordinalIn`):
// deleting a pinned block or mutant site and adding an identical one at
// the same place among its identical siblings moves the pin to the new
// one unnoticed.
import { existsSync, readFileSync, writeFileSync } from 'node:fs'
import { resolve } from 'node:path'
import { pathToFileURL } from 'node:url'
import { inputHashes, sha256 } from './compiled.mjs'
import { blockKey, caseBlocks, poolUnreached } from './coverage.mjs'
import { checkLowered, checkNewPins, countsOf, equalities, outcomesIn }
  from './manifest-checks.mjs'
import { liveOutcomes, mutantFates, unitFacts } from './live.mjs'
import { admittedClass, blockReason, mutantReason, retiredReason }
  from './pinned.mjs'
import { coverTier, elementsOf, sampleSize, sampleTier, seed }
  from './select.mjs'
import { casesOf, files } from './units.mjs'

/** The committed manifest's location. */
export const manifestUrl = new URL('manifest-stage1.json', import.meta.url)
/** The committed manifest, or null. */
export const readManifest = () => existsSync(manifestUrl)
  ? JSON.parse(readFileSync(manifestUrl, 'utf8')) : null

const command = 'node research/effects-differential/manifest.mjs'
const chunk = 64
const chunks = text => Array.from({ length: Math.ceil(text.length
  / chunk) }, (_, index) => text.slice(index * chunk, (index + 1) * chunk))

const pinnedEntry = (key, reason, admitted, missing) => {
  if (reason === null) missing.push(key)
  return { key, reason, admitted }
}

const killsByCase = (fates, name) => fates.reduce((found, fate) => {
  for (const index of fate.kills[name] ?? [])
    found.set(index, [...(found.get(index) ?? []), `mutant:${fate.key}`])
  return found
}, new Map())

// The previous tier 2, each case with its recorded reason, and every
// case whose outcome moved; none after `--reset-tier2`.
const keptOf = (previous, name, outcomes, amend, reset) => {
  const before = previous?.units?.[name]
  if (before === undefined || reset !== null) return []
  if (before.cases !== outcomes.length && !amend.includes(name))
    throw new Error(`${name}: its cases changed; drop its selection with `
      + `--amend ${name} (a labeled amendment)`)
  if (before.cases !== outcomes.length) return []
  const recorded = outcomesIn(before)
  const kept = before.selected.filter(entry => entry[1] === 2)
    .map(([index, , reason]) => [index, reason])
  const known = new Set(kept.map(([index]) => index))
  const changed = [...outcomes].flatMap((outcome, index) =>
    outcome === recorded[index] || known.has(index) ? []
      : [[index, 'its outcome changed at regeneration']])
  return [...kept, ...changed]
}

const unitEntry = (unit, outcomes, selection) => ({ cases: unit.cases,
  digest: sha256(outcomes),
  minimums: countsOf(outcomes, equalities.has(unit.family), unit.size),
  selected: selection, outcomes: chunks(outcomes) })

/** A fresh manifest, given the previous one and the approvals. */
export const generate = async (previous, { lower = [], amend = [],
  reset = null }) => {
  const live = liveOutcomes()
  const missing = []
  const unreached = poolUnreached().map(block => pinnedEntry(
    blockKey(block), blockReason(block), admittedClass(block), missing))
  const fates = await mutantFates(live, false)
  const unkilled = fates.filter(fate => !fate.killed).map(fate =>
    pinnedEntry(fate.key, mutantReason(fate.key), false, missing))
  const today = new Set(fates.map(fate => fate.key))
  const gone = (previous?.killed ?? []).filter(key => !today.has(key)
    && retiredReason(key) === null)
  if (missing.length > 0 || gone.length > 0)
    throw new Error(['no approved reason (pinned.json) for:', ...missing,
      ...gone.map(key => `killed mutant gone (retired): ${key}`)]
      .join('\n'))
  const pins = checkNewPins(previous, { unreached, unkilled }, amend)
  if (pins.length > 0) throw new Error(pins.join('\n'))
  const blocks = caseBlocks()
  const units = Object.fromEntries(unitFacts.map(unit => {
    const outcomes = live[unit.name]
    const forUnit = { units: blocks.units[unit.name],
      signatures: blocks.signatures }
    const cover = coverTier(elementsOf(forUnit, outcomes,
      killsByCase(fates, unit.name)), keptOf(previous, unit.name,
      outcomes, amend, reset))
    const sample = sampleTier(unit.name, casesOf(unitOf(unit.name)),
      outcomes).map(index => [index, 3, 'seeded sample'])
    return [unit.name, unitEntry(unit, outcomes, [...cover.map(
      ([index, reason]) => [index, 2, reason]), ...sample])]
  }))
  const lowered = checkLowered(previous, Object.fromEntries(Object
    .entries(units).map(([name, entry]) => [name, entry.minimums])), lower,
  amend)
  if (lowered.length > 0) throw new Error(lowered.join('\n'))
  return { about: `GENERATED by ${command}; do not edit. The effects `
    + 'differential\'s stage 1 manifest (docs/plans/2026-12-11-'
    + 'differential-case-selection.md, step 1).', seed, sampleSize,
  outcomeAlphabet: '+ accepted; - false or Nothing; 0-9A-Z refused at '
    + 'check 0-35; a-z refused at check 0-25 with limit',
  amendments: [...previous?.amendments ?? [],
    ...reset === null ? [] : [`tier 2 reset: ${reset}`]],
  inputs: inputHashes(), cases: unitFacts.reduce((sum, unit) =>
    sum + unit.cases, 0),
  digest: sha256(Object.entries(units).map(([name, entry]) =>
    `${name} ${entry.digest}`).join('\n')),
  mutants: { generated: fates.length, killed: fates.filter(fate =>
    fate.killed).length }, unreached, unkilled,
  killed: fates.filter(fate => fate.killed).map(fate => fate.key).sort(),
  units }
}

const unitOf = name => Object.values(files).flat().find(unit =>
  unit.name === name)
// Objects one key a line; arrays of plain values on one line, except
// arrays of strings (a unit's outcome lines), one a line.
const layout = (value, indent = '') => {
  const inner = `${indent}  `
  if (Array.isArray(value)) {
    const plain = value.every(item => item === null
      || typeof item !== 'object')
    const lines = value.length > 1
      && value.every(item => typeof item === 'string')
    if (plain && !lines) return JSON.stringify(value)
    return `[\n${value.map(item => inner + layout(item, inner))
      .join(',\n')}\n${indent}]`
  }
  if (value === null || typeof value !== 'object')
    return JSON.stringify(value)
  return `{\n${Object.entries(value).map(([key, item]) =>
    `${inner}${JSON.stringify(key)}: ${layout(item, inner)}`)
    .join(',\n')}\n${indent}}`
}

const flags = (name, argv) => argv.flatMap((item, index) =>
  item === name ? [argv[index + 1]] : [])

const main = async () => {
  const argv = process.argv.slice(2)
  const manifest = await generate(readManifest(), {
    lower: flags('--lower', argv), amend: flags('--amend', argv),
    reset: flags('--reset-tier2', argv)[0] ?? null })
  writeFileSync(manifestUrl, `${layout(manifest)}\n`)
}

if (import.meta.url === pathToFileURL(resolve(process.argv[1])).href)
  await main()
