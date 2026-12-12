// The owner-approved reasons behind the manifest's two pinned lists
// (case-selection design §2.3, §2.4; decision 10): blocks of the
// checked modules that the whole pool leaves unreached, and
// compiled-JS mutants (mutants.mjs) the pool does not kill. The entries
// are data, in pinned.json; the one admitted class is here. The
// generator (manifest.mjs) pins only what is unreached or unkilled
// today and has a reason; anything else stops generation, and the
// drift test fails on any unreached block or unkilled mutant the
// manifest does not pin. An entry is added only with the owner's
// approval, one by one; entries may be removed freely. Keys are the
// manifest's: module, top-level declaration, then text with whitespace
// collapsed and source positions dropped (compiled.mjs `normalized`).
// pinned.json's `declarations` pin a declaration no unit calls: its one
// block, the whole function, whatever its text.
import { readFileSync } from 'node:fs'

const data = JSON.parse(readFileSync(new URL('pinned.json',
  import.meta.url), 'utf8'))
const reasonOf = name => {
  if (!Object.hasOwn(data.reasons, name))
    throw new Error(`pinned.json: no reason named ${name}`)
  return data.reasons[name]
}

const throwOnly =
  /^; throw new Error\("Failed pattern match at [^"]*"\s*\+\s*\[[^\]]*\]\);$/

/** Classes of unreached block admitted by pattern (decision 10). */
export const blockClasses = [{ name: 'pattern-match failure throw',
  pattern: throwOnly,
  reason: 'pattern-match failure throw: the compiler\'s fallback after '
    + 'an exhaustive match, unreachable for any well-typed input '
    + '(admitted as a class, decision 10)' }]

const named = (table, key) => Object.hasOwn(table, key)
  ? reasonOf(table[key]) : null

/** Whether an unreached block belongs to an approved class. */
export const admittedClass = block =>
  blockClasses.some(entry => entry.pattern.test(block.text))

/** The approved reason for an unreached block, or null. */
export const blockReason = block => {
  const own = named(data.blocks, `${block.module}.${block.function}: `
    + `${block.text} #${block.ordinal}`)
  if (own !== null) return own
  const whole = block.text.startsWith('function') ? named(
    data.declarations, `${block.module}.${block.function}`) : null
  if (whole !== null) return whole
  const found = blockClasses.find(entry => entry.pattern.test(block.text))
  return found === undefined ? null : found.reason
}

/** The approved reason for an unkilled mutant, or null: its own key,
 * else its key without the kind, which covers every kind. */
export const mutantReason = key => named(data.mutants, key)
  ?? named(data.mutants, key.replace(/ \[(pass|negate|flip)\]$/, ''))

/** The approved reason a killed mutant may leave the inventory, or
 * null. */
export const retiredReason = key => named(data.retired, key)

const keyPattern = /^([^.]+)\.([^:]+): (.*) #(\d+)$/s
/** The approved reason for an unreached block given by its manifest
 * key (coverage.mjs `blockKey`), or null. */
export const blockReasonByKey = key => {
  const found = key.match(keyPattern)
  return found === null ? null : blockReason({ module: found[1],
    function: found[2], text: found[3], ordinal: Number(found[4]) })
}

/** pinned.json's own keys: single blocks and mutants (a mutant key may
 * omit the kind). */
export const approvedKeys = { blocks: Object.keys(data.blocks),
  mutants: Object.keys(data.mutants) }
