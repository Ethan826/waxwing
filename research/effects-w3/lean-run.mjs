// Lean's side of the W3 gate: the corpus theorem built with lake, and
// what the built theorem rests on.
import { spawnSync } from 'node:child_process'
import { fileURLToPath } from 'node:url'

const project = fileURLToPath(new URL('../composition-proofs/',
  import.meta.url))
const listingFile = fileURLToPath(new URL('Listing.lean',
  import.meta.url))
const outputLimit = 64 * 1024 * 1024

/** Runs lake in the proof project: `{ passed, output }`. */
export const lake = (...args) => {
  const run = spawnSync('lake', args, { cwd: project, encoding: 'utf8',
    maxBuffer: outputLimit })
  if (run.error) throw run.error
  return { passed: run.status === 0, output: `${run.stdout}${run.stderr}` }
}

/** The only axioms the corpus theorem may use. */
export const allowedAxioms = ['Classical.choice', 'Quot.sound', 'propext']
const statement = 'Effects.W3 Effects.W3.Corpus.C'

/** Runs the tracked listing program on the built corpus theorem. */
export const list = () => lake('env', 'lean', listingFile)

const entriesOf = (lines, word) => lines.filter(line =>
  line.startsWith(`${word} `)).map(line => line.slice(word.length + 1))
const countFault = (lines, word, entries) => {
  const stated = entriesOf(lines, `${word}s`)
  return stated.length === 1 && stated[0] === String(entries.length) ? []
    : [`the listing has ${entries.length} ${word} lines and states `
      + `${stated.join() || 'no count'}`]
}

/** What is wrong with a listing (Listing.lean), given the element
 * theorems expected, in order, and how many of them are outside the
 * claim: a sentence for each fault. */
export const listingFaults = (output, theorems, unread) => {
  const lines = output.split('\n')
  const elements = entriesOf(lines, 'element').map(line => line.split(' '))
  const found = elements.map(([name]) => name)
  const axioms = entriesOf(lines, 'axiom')
  const stated = entriesOf(lines, 'statement').join()
  const outside = elements.filter(([, reads]) => reads !== 'read')
  const missing = theorems.filter(name => !found.includes(name))
  const extra = found.filter(name => !theorems.includes(name))
  const refused = axioms.filter(name => !allowedAxioms.includes(name))
  return [
    ...stated === statement ? [] : [`the corpus theorem states ${stated}`],
    ...missing.length + extra.length === 0
      && found.length === theorems.length ? []
      : [`element theorems: missing ${missing.join(' ') || 'none'}, `
        + `unexpected ${extra.join(' ') || 'none'}, ${found.length} found`],
    ...outside.length === unread ? []
      : [`elements outside the claim: expected ${unread}, the proofs of `
        + `${outside.length} use Checked.unread`],
    ...refused.length === 0 ? [] : [`axioms used: ${refused.join(' ')}`],
    ...countFault(lines, 'element', elements),
    ...countFault(lines, 'axiom', axioms)]
}
