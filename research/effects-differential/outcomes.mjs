// Each case's outcome, one character, for the manifest's pool record
// (manifest.mjs): the verdict and, for a refusal, the index of the
// check that refused it (the code's `Left { check, limit }`, spec §9's
// last column), which the Lean data does not carry.
//   '+'        accepted: `Right`, `true`, or `grouped`'s `Just`
//   '-'        `false`, or `grouped`'s `Nothing` (no index exists)
//   '0'…'Z'    refused at check 0…35, an ordinary failure
//   'a'…'z'    refused at check 0…25 with `limit` (Definition 4.2)
// Answers are read through the wire arms (test/r0-wire.mjs `readerOf`):
// the Either and Maybe by wire name and field, the failure as the plain
// record it is.
import { readerOf } from '../../test/r0-wire.mjs'
import { load } from './purescript.mjs'
import { callsOver, todays } from './verdicts.mjs'

const { nameOf, fieldOf } = await readerOf(load)
const ordinary = '0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ'
const limited = 'abcdefghijklmnopqrstuvwxyz'

const refusal = failure => {
  const alphabet = failure.limit ? limited : ordinary
  if (!Number.isInteger(failure.check) || failure.check < 0
    || failure.check >= alphabet.length)
    throw new Error(`outcomes: check index ${failure.check} has no `
      + 'character')
  return alphabet[failure.check]
}

/** One answer's character: a Boolean, a Maybe or an Either. */
export const outcomeOf = answer => {
  if (typeof answer === 'boolean') return answer ? '+' : '-'
  const name = nameOf(answer)
  if (name === 'Right' || name === 'Just') return '+'
  if (name === 'Nothing') return '-'
  if (name === 'Left') return refusal(fieldOf(answer, 'value'))
  throw new Error(`outcomes: unexpected answer ${name}`)
}

/** A character's reading: accepted, or refused at `check` (null when
 * the answer carries no index), with `limit`. */
export const readOutcome = character => {
  if (character === '+') return { accepted: true }
  if (character === '-') return { accepted: false, check: null }
  const plain = ordinary.indexOf(character)
  return plain >= 0 ? { accepted: false, check: plain, limit: false }
    : { accepted: false, check: limited.indexOf(character), limit: true }
}

/** Outcome functions over the given checked modules: family to (unit,
 * case) to character. */
export const outcomesOver = modules => Object.fromEntries(
  Object.entries(callsOver(modules)).map(([family, call]) =>
    [family, (unit, item) => outcomeOf(call(unit, item))]))

/** Outcome functions over today's build. */
export const outcomes = outcomesOver(todays)
