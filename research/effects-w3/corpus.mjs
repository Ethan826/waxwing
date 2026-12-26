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
import { load } from '../../test/r0-generate-support.mjs'
import { sourcesOf } from '../../test/r0-effects-pin-run.mjs'
import { readerOf } from '../../test/r0-wire.mjs'
import { reader } from './wire.mjs'

const { parse } = await load('Format.Parse')
const { resolve } = await load('Features.Resolve')
const { message } = await load('Format.Diagnostic')
const Generate = await load('Features.Check.Generate')
const Inputs = await load('Features.Check.Generate.Inputs')
const Elaborating = await load('Domain.Elaborating')
const Function = await load('Features.Check.Function')
const { functional } = await load('Features.Check.Functional')
const ReadBack = await load('Features.Check.Strategy.ReadBack')
const Package = await load('Features.Check.Strategy.ReadBack.Package')
const { nameOf, fieldOf } = await readerOf(load)

const right = result => nameOf(result) === 'Right'
const valueOf = result => fieldOf(result, 'value')

// A read fault's kind; a declined read adds what was declined.
const faultKind = fault => {
  const { wire, fields } = reader.read(fault)
  return wire === 'Declined' ? `Declined ${reader.nameOf(fields.kind)}`
    : wire
}

// A refusal has no code of its own, so its rendered message is its kind.
const refusalOf = result => message(valueOf(result).problem)

// How far one declaration got: `generation` (its problem was not
// recorded), `recheck` (today's checker refused it), `readBack` (the
// type read-back broke), `effects` (`readEffects` gave a read fault,
// its kind kept as `fault`), or `package` (with `problem` and `package`).
const readDeclaration = (holders, program, inputs, decl) => {
  const generated = Generate.generate(inputs.tables)(inputs.signatures)(
    decl)
  if (!right(generated))
    return { stage: 'generation', fault: nameOf(valueOf(generated)) }
  const problem = Elaborating.problem(valueOf(generated))
  const rechecked = Function.recheck(holders)(program)(decl)
  if (!right(rechecked))
    return { stage: 'recheck', fault: refusalOf(rechecked) }
  const found = valueOf(rechecked)
  const made = ReadBack.readBack(problem)(found.function)
  if (!right(made)) return { stage: 'readBack', fault: valueOf(made) }
  const read = Package.readEffects(problem)(valueOf(made))(found.function)(
    found.state.subst.marks)(found.trace)
  return right(read) ? { stage: 'package', problem, package: valueOf(read) }
    : { stage: 'effects', fault: faultKind(valueOf(read)) }
}

// A source's program, or the stage that refused it. Both stages answer
// with an Either, so anything thrown is a defect and ends the run.
const readSource = source => {
  const parsed = parse(source)
  if (!right(parsed)) return { stage: 'parse', fault: refusalOf(parsed) }
  const program = resolve(valueOf(parsed))
  return right(program) ? { stage: 'resolved', program: valueOf(program) }
    : { stage: 'resolve', fault: refusalOf(program) }
}

/** Every corpus source in order, each followed by its declarations: a
 * source as `{ at, stage, fault? }`, `at` its origin and `stage` one of
 * `parse`, `resolve` (refused there) and `resolved`; a declaration as
 * `{ at, stage, problem?, package?, fault? }`, `at` being
 * `origin#declaration` as the R0 pins key it. `sources` defaults to the
 * effects pin's corpus. */
export const corpusDeclarations = async (sources = null) => {
  const found = []
  for (const { origin, source } of sources ?? await sourcesOf()) {
    const { stage, fault, program } = readSource(source)
    found.push({ at: origin, stage, fault })
    if (program === undefined) continue
    const inputs = Inputs.generationInputs(program)
    const holders = functional(program.ctors)
    for (const decl of program.functions)
      found.push({ at: `${origin}#${decl.name}`,
        ...readDeclaration(holders, program, inputs, decl) })
  }
  return found
}

/** The declarations named `origin#declaration`. Only their sources are
 * read, so a few cost little; a name with no package is an error. */
export const namedDeclarations = async wanted => {
  const sources = (await sourcesOf()).filter(({ origin }) =>
    wanted.some(at => at.startsWith(`${origin}#`)))
  const found = (await corpusDeclarations(sources)).filter(({ at }) =>
    wanted.includes(at))
  const missing = wanted.filter(at => !found.some(one =>
    one.at === at && one.stage === 'package'))
  if (missing.length > 0)
    throw new Error(`W3: no package for ${missing.join(', ')}`)
  return found
}
