// Rewrites pinned.json from today's corpus: a reviewed change. It exports
// everything and runs the independent check, whose failure stops it, but
// not Lean.
// `node research/effects-w3/pin.mjs`
import { corpusDeclarations } from './corpus.mjs'
import { exportFiles, manifestFile } from './export-lean.mjs'
import { compareExport } from './independent.mjs'
import { factsOf, writePins } from './pins.mjs'

const declarations = await corpusDeclarations()
const files = exportFiles(declarations.filter(({ stage }) =>
  stage === 'package'))
const { differences, counts } = compareExport(declarations, files,
  JSON.parse(files.find(({ name }) => name === manifestFile).text))
if (differences.length > 0) {
  console.error(differences.join('\n'))
  process.exit(1)
}
const facts = factsOf(declarations, counts, files)
writePins(facts)
console.log(JSON.stringify(facts, null, 2))
