// The recorded problem of every corpus declaration, pinned by digest
// (R0 Task 7.1b, D1 spec §3.5: the generator's port onto `Gen` and
// `Elab` keeps every `RecordedProblem` byte-identical). Per resolving
// program of the pinned corpus (test/r0-corpus.mjs), a SHA-256 of each
// declaration's name and its canonical bytes (test/r0-canonical.mjs
// `encodeProblem`, entry arrays in recorded order), or of its
// generation fault's name. Shared by the serial test and the pin script
// (scripts/r0-problem-pin.mjs); the pin was taken from Task 3.2's
// generator before the port. Since the 7.1b review (Minor 1) the pin
// also covers RT8's inline probes (`rt8Sources`, R022) and the window's
// defect probes (R020, FX032), which carry no corpus origin; those were
// added after the port, with the corpus digests unchanged.
import { createHash } from 'node:crypto';
import { readFileSync } from 'node:fs';
import { join } from 'node:path';
import { encodeProblem } from './r0-canonical.mjs';
import { repoRoot } from './r0-corpus.mjs';
import { generatedOrThrow, load, resolved }
  from './r0-generate-support.mjs';
import { rt8Sources } from './r0-rt8-run.mjs';
import { readerOf } from './r0-wire.mjs';
import { defectProbes } from './r0-shadow-known.mjs';

export const problemsFile = 'test/fixtures/r0/problems.json';
export const pinCommand = 'node scripts/r0-problem-pin.mjs';

const Generate = await load('Features.Check.Generate');
const Inputs = await load('Features.Check.Generate.Inputs');
// PIN002 (Waxwing-10): a generation result and its fault named through
// the wire arms (test/r0-wire.mjs `readerOf`), never by class name or
// position.
const { nameOf, fieldOf } = await readerOf(load);

const bytesOf = (tables, signatures, decl) => {
  const result = Generate.generate(tables)(signatures)(decl);
  if (nameOf(result) !== 'Right')
    return `fault:${nameOf(fieldOf(result, 'value'))}`;
  return encodeProblem(generatedOrThrow(result, decl.name));
};

const digestOf = program => {
  const { tables, signatures } = Inputs.generationInputs(program);
  const hash = createHash('sha256');
  for (const decl of program.functions)
    hash.update(`${decl.name}\n${bytesOf(tables, signatures, decl)}\n`);
  return hash.digest('hex');
};

const programOf = source => {
  try { return resolved(source); } catch { return null; }
};

export const problemTable = async () => {
  const digests = {};
  let declarations = 0;
  for (const { origin, source } of [...await rt8Sources(),
    ...defectProbes]) {
    const program = programOf(source);
    if (program === null) continue;
    declarations += program.functions.length;
    digests[origin] = digestOf(program);
  }
  return { programs: Object.keys(digests).length, declarations, digests };
};

export const pinnedProblems = () =>
  JSON.parse(readFileSync(join(repoRoot, problemsFile), 'utf8'));
