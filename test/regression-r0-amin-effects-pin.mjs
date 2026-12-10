// R0 a-min tranche 1 regression probe for the effect pin (Task 14),
// spread into test/regression-r0-amin.mjs. It computes the pin's own
// digests (test/r0-effects-pin-run.mjs `effectsTable`) for the programs
// of the pinned corpus that mention `fail`, with the compiler under
// test, and compares them to test/fixtures/r0/effects.json, as the
// serial pin test does for the whole corpus. The pin is only read.
// The pin helpers load lazily: they read the corpus module under
// research/ (test/r0-corpus.mjs), which a test-tree row's clone does not
// hold (scripts/regression-run.mjs `testTreeInputs`), and this module is
// loaded with every other probe.
import { encoderFor } from './r0-effects-canonical.mjs';
import { readerOf, wireText } from './r0-wire.mjs';
import { fail, passed, shape, toolkit }
  from './regression-r0-amin-support.mjs';

const sampleSize = 12;

// The compiler under test's build, its one-level reader included
// (PIN002, Waxwing-10 ruling 8): the pin's `fault:` names and this
// probe's own resolution read that build's classes through the wire
// arms, never by class name or position.
const buildOf = async context => {
  const { load } = await toolkit(context);
  const Parse = await load('Format.Parse');
  const Resolve = await load('Features.Resolve');
  const reader = await readerOf(load);
  const { nameOf, fieldOf } = reader;
  const program = source => {
    const parsed = Parse.parse(source);
    if (nameOf(parsed) !== 'Right') return null;
    const named = Resolve.resolve(fieldOf(parsed, 'value'));
    return nameOf(named) === 'Right' ? fieldOf(named, 'value') : null;
  };
  return { program,
    Generate: await load('Features.Check.Generate'),
    Inputs: await load('Features.Check.Generate.Inputs'),
    Recorded: await load('Domain.Recorded'),
    Elaborating: await load('Domain.Elaborating'),
    encode: await encoderFor(load), write: wireText, reader };
};

export const effectsPinProbes = {
  'r0-amin-effects-pin-obligation': async context => {
    const { effectsTable, movedKeys, pinnedEffects, sourcesOf } =
      await import('./r0-effects-pin-run.mjs');
    const sources = (await sourcesOf())
      .filter(({ source }) => source.includes('fail')).slice(0, sampleSize);
    if (sources.length < sampleSize) fail(`only ${sources.length} samples`);
    const found = await effectsTable(await buildOf(context), sources);
    // The pin's rows for the sampled programs, so a declaration dropped
    // from one of them counts as removed.
    const sampled = key => sources.some(({ origin }) =>
      key.startsWith(`${origin}#`));
    const pinned = Object.fromEntries(Object.entries(pinnedEffects()
      .digests).filter(([key]) => sampled(key)));
    const { added, removed, changed } = movedKeys(pinned, found.digests);
    const moved = [...added, ...removed, ...changed];
    if (moved.length > 0)
      fail(`effect pin: ${moved.length} of ${found.declarations} sampled `
        + `declarations moved, the first ${shape(moved[0])}`);
    passed(context);
  }
};
