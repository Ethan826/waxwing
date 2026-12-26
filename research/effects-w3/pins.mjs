// The W3 gate's pinned facts (pinned.json; the author approved them on
// 2026-12-26): how many packages, obligations, packages with records and
// `none` elements the corpus has, its read faults by kind, one digest of
// every source's and declaration's outcome (corpus.mjs), so that what is
// left out is pinned by name and reason, and one digest of every
// generated file, names, order and content. The data
// itself is not kept, so the digest is what shows a change in it.
import { createHash } from 'node:crypto'
import { readFileSync, writeFileSync } from 'node:fs'
import { fileURLToPath } from 'node:url'

const pinFile = fileURLToPath(new URL('pinned.json', import.meta.url))

/** One SHA-256 over the files' names, byte lengths and contents. */
export const digestOf = files => {
  const hash = createHash('sha256')
  for (const { name, text } of files)
    hash.update(`${name}\n${Buffer.byteLength(text)}\n${text}\n`)
  return hash.digest('hex')
}

/** One SHA-256 over every source and declaration in corpus order: its
 * name, the stage it reached and the fault or refusal there. */
export const outcomesOf = declarations => {
  const hash = createHash('sha256')
  for (const { at, stage, fault } of declarations)
    hash.update(`${JSON.stringify([at, stage, fault ?? null])}\n`)
  return hash.digest('hex')
}

/** The facts to pin. `counts` are the independent check's. */
export const factsOf = (declarations, counts, files) => {
  const readFaults = {}
  for (const { fault } of declarations.filter(({ stage }) =>
    stage === 'effects'))
    readFaults[fault] = (readFaults[fault] ?? 0) + 1
  return { ...counts, readFaults: Object.fromEntries(Object.entries(
    readFaults).sort(([left], [right]) => left < right ? -1 : 1)),
  outcomes: outcomesOf(declarations), digest: digestOf(files) }
}

/** The keys at which two sets of facts differ, as sentences. */
export const pinDifferences = (pinned, found) => [...new Set([
  ...Object.keys(pinned), ...Object.keys(found)])].filter(key =>
  JSON.stringify(pinned[key]) !== JSON.stringify(found[key])).map(key =>
  `${key}: pinned ${JSON.stringify(pinned[key])}, `
    + `found ${JSON.stringify(found[key])}`)

export const readPins = () => JSON.parse(readFileSync(pinFile, 'utf8'))
export const writePins = facts =>
  writeFileSync(pinFile, `${JSON.stringify(facts, null, 2)}\n`)
