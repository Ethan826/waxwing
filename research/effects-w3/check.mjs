// The W3 corpus gate: W3 (Effects.Statements.Written) on every corpus
// declaration whose effect read-back returns a package. W3 is
// EXPERIMENTALLY CHECKED, AWAITING PROOF. It exports the compiled
// compiler's data as Lean, compares the export with the compiler anew
// (independent.mjs), compares the pinned facts (pins.mjs), builds the
// corpus theorem, confirms from the built proofs which element theorems
// and axioms it rests on and how many elements are outside the claim,
// and confirms that the files on disk are still the ones checked. One
// run at a time (lock.mjs). Exits nonzero on any failure.
// `node research/effects-w3/check.mjs` checks the whole corpus (hosted
// runners: one module needs 3.4 GB).
// `node research/effects-w3/check.mjs --only origin#name ...` checks the
// named elements, without the pins, which are the corpus's.
import { corpusDeclarations, namedDeclarations } from './corpus.mjs'
import { exportFiles, filesOnDisk, manifestFile, writeFiles }
  from './export-lean.mjs'
import { compareExport } from './independent.mjs'
import { lake, list, listingFaults } from './lean-run.mjs'
import { takeLock } from './lock.mjs'
import { digestOf, factsOf, pinDifferences, readPins } from './pins.mjs'

const stopOn = (step, faults) => {
  if (faults.length === 0) {
    console.log(`W3 ${step}: ok`)
    return
  }
  console.error(`W3 ${step} FAILED:\n${faults.join('\n')}`)
  process.exit(1)
}
const lakeFaults = ({ passed, output }) => passed ? [] : [output]

const [option, ...wanted] = process.argv.slice(2)
const partial = option !== undefined
if (partial && (option !== '--only' || wanted.length === 0)) {
  console.error('usage: check.mjs [--only origin#name ...]')
  process.exit(1)
}

takeLock()
const declarations = partial ? await namedDeclarations(wanted)
  : await corpusDeclarations()
const files = exportFiles(declarations.filter(({ stage }) =>
  stage === 'package'))
writeFiles(files)
const elements = JSON.parse(files.find(({ name }) =>
  name === manifestFile).text)
const { differences, counts } = compareExport(declarations, files, elements)
stopOn('independent check', differences)
if (!partial) stopOn('pins', pinDifferences(readPins(),
  factsOf(declarations, counts, files)))
stopOn('build', lakeFaults(lake('build', 'Effects.W3.Corpus')))
const listing = list()
stopOn('listing', lakeFaults(listing))
// In a full run the pin, compared above, fixes `counts.none`.
stopOn('theorems and axioms', listingFaults(listing.output,
  elements.map(({ theorem }) => theorem), counts.none))
stopOn('files on disk', digestOf(filesOnDisk(files)) === digestOf(files)
  ? [] : ['the generated files changed while Lean ran'])
const checked = `${counts.packages} elements, ${counts.obligations} `
  + `obligations, ${counts.none} outside the claim`
console.log(partial
  ? `W3 PARTIAL RUN, not the corpus: ${checked}`
  : `W3 holds on the whole corpus: ${checked}`)
