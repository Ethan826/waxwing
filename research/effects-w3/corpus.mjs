// The W3 gate's input C (effects statements round 2, §2.3, "W3, the
// gate"): every corpus declaration whose effect read-back returns a
// package, whether or not the validator accepts it. The corpus is the
// effects pin's (test/r0-effects-pin-run.mjs `sourcesOf`: RT8's pinned
// corpus, its R022 probes and the window's defect probes), every
// declaration of every source that resolves. A declaration's package
// is read as Online.purs `packaged` reads it: generation records its
// problem, today's checker rechecks it (`recheck`), the type read-back
// runs (`readBack`) and `readEffects` reads the package from the
// rechecked declaration's mark store and trace. The validator is never
// called. Results are read through the wire arms (test/r0-wire.mjs
// `readerOf`), never by class name or field position.
import { load, resolved } from '../../test/r0-generate-support.mjs'
import { sourcesOf } from '../../test/r0-effects-pin-run.mjs'
import { readerOf } from '../../test/r0-wire.mjs'

const Generate = await load('Features.Check.Generate')
const Inputs = await load('Features.Check.Generate.Inputs')
const Elaborating = await load('Domain.Elaborating')
const Function = await load('Features.Check.Function')
const { functional } = await load('Features.Check.Functional')
const ReadBack = await load('Features.Check.Strategy.ReadBack')
const Package = await load('Features.Check.Strategy.ReadBack.Package')
const { nameOf, fieldOf } = await readerOf(load)

const programOf = source => {
  try { return resolved(source) } catch { return null }
}
const right = result => nameOf(result) === 'Right'
const valueOf = result => fieldOf(result, 'value')

// How far one declaration got: `generation` (its problem was not
// recorded), `recheck` (today's checker refused it), `readBack` (the
// type read-back broke), `effects` (`readEffects` gave a read fault,
// kept as `fault`), or `package` (with `problem` and `package`).
const readDeclaration = (holders, program, inputs, decl) => {
  const generated = Generate.generate(inputs.tables)(inputs.signatures)(
    decl)
  if (!right(generated)) return { stage: 'generation' }
  const problem = Elaborating.problem(valueOf(generated))
  const rechecked = Function.recheck(holders)(program)(decl)
  if (!right(rechecked)) return { stage: 'recheck' }
  const found = valueOf(rechecked)
  const made = ReadBack.readBack(problem)(found.function)
  if (!right(made)) return { stage: 'readBack' }
  const read = Package.readEffects(problem)(valueOf(made))(found.function)(
    found.state.subst.marks)(found.trace)
  return right(read) ? { stage: 'package', problem, package: valueOf(read) }
    : { stage: 'effects', fault: valueOf(read) }
}

/** Every declaration of every resolving corpus source, in corpus and
 * declaration order: `{ at, stage, problem?, package?, fault? }`, `at`
 * being `origin#declaration` as the R0 pins key it. `sources` defaults
 * to the effects pin's corpus. */
export const corpusDeclarations = async (sources = null) => {
  const found = []
  for (const { origin, source } of sources ?? await sourcesOf()) {
    const program = programOf(source)
    if (program === null) continue
    const inputs = Inputs.generationInputs(program)
    const holders = functional(program.ctors)
    for (const decl of program.functions)
      found.push({ at: `${origin}#${decl.name}`,
        ...readDeclaration(holders, program, inputs, decl) })
  }
  return found
}
