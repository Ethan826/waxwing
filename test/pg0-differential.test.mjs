import test from 'node:test';
import assert from 'node:assert/strict';
import { readdirSync, readFileSync } from 'node:fs';
import { families } from '../research/pg0/grammar.mjs';
import { runAll, sharesOf } from '../research/pg0/compiled.mjs';
import { directory, leanFiles } from '../research/pg0/export-lean.mjs';

// P-G0 Part B (docs/plans/2026-12-29-pg0-comparison.md): the compiled
// `checkSubstitution` against its Lean model, on a fixed list of cases.
// research/pg0/export-lean.mjs writes the compiled answers as Lean data,
// and one generated theorem per family says that the model gives the same
// answers. This test regenerates those files in memory and compares them
// byte for byte with the committed ones, so a code change that moves an
// answer fails here.
// What it does not check: that the Lean proofs hold on the files. Files
// regenerated from wrong answers pass this test; only the Lean gate
// (research/composition-proofs/README.md) compares the answers with the
// model, so it must be rerun after any regeneration. Nor does it plant
// the faults of §5: research/pg0/mutants.mjs does, by hand.
const root = new URL('../research/composition-proofs/', import.meta.url);
const handwritten = ['Cases', 'Model', 'ModelProofs', 'TableProofs'];
const found = runAll();
const generated = leanFiles(found);

// Accepted, not generic, undefined, refused, and set apart because a
// requirement is open. A change here is a change of the list of cases or
// of the compiled check.
const shares = {
  reflexive: [2950, 0, 9571, 0, 0],
  equal: [502, 0, 10681, 6958, 0],
  lacks: [667, 0, 226, 1539, 0],
  disjoint: [791, 0, 771, 3302, 0],
  printable: [204, 0, 388, 1928, 116],
  comparable: [204, 0, 388, 1392, 652],
  generic: [25, 8, 0, 0, 0],
  whole: [499, 921, 1721, 734, 125],
  added: [20, 0, 7, 9, 0]
};

test('each family has its number of cases with each answer', () => {
  const counted = Object.fromEntries(Object.entries(found)
    .map(([name, answers]) => [name, sharesOf(answers)]));
  assert.deepEqual(counted, shares);
});

test('the committed Lean files are what the compiled check gives', () => {
  for (const [path, text] of Object.entries(generated))
    assert.ok(readFileSync(new URL(path, root), 'utf8') === text,
      `${path} differs from a fresh export: rerun `
      + 'node research/pg0/export-lean.mjs');
});

test('each family has a unit that the App library imports', () => {
  const main = readFileSync(
    new URL('Composition/App/Main.lean', root), 'utf8').split('\n');
  for (const name of Object.keys(families)) {
    const unit = `Units${name[0].toUpperCase()}${name.slice(1)}`;
    assert.ok(generated[`${directory}${unit}.lean`]
      ?.includes(`theorem ${name}_agrees`), `${name} has no unit`);
    assert.ok(main.includes(
      `import Composition.App.Differential.${unit}`),
    `Composition/App/Main.lean does not import ${unit}`);
  }
});

test('the directory holds no other Lean file', () => {
  const expected = [...Object.keys(generated),
    ...handwritten.map(name => `${directory}${name}.lean`)].sort();
  const present = readdirSync(new URL(directory, root))
    .filter(name => name.endsWith('.lean'))
    .map(name => `${directory}${name}`).sort();
  assert.deepEqual(present, expected);
});
