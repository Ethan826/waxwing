import test from 'node:test';
import assert from 'node:assert/strict';
import { readdirSync, readFileSync } from 'node:fs';
import { dataFiles, generatedDirectories }
  from '../research/effects-differential/export-lean.mjs';

// The effects dossier's model-to-code differential (§8, stage 1):
// research/effects-differential/export-lean.mjs writes the compiled
// PureScript's verdicts into Lean data, which Effects/Proofs/
// Differential checks against the Lean transcriptions by kernel
// `decide`, one generated theorem per unit. This test regenerates the
// data and the unit theorems in memory and compares them byte for byte
// with the files in the working tree, and checks that the generated
// directories hold no other .lean file. So a code change that moves a
// verdict fails here, and so does a unit added to the generator without
// its data and theorem regenerated.
// What it does not check (inherent): that the Lean proofs hold on the
// files it compares. Regenerating the data makes this test pass with no
// Lean check at all, so after any regeneration the Lean gate must be
// rerun (research/composition-proofs/README.md, the effects gate);
// only that run checks the new verdicts against the transcriptions.
const root = new URL('../research/composition-proofs/', import.meta.url);
const leanIn = directory => readdirSync(new URL(directory, root))
  .filter(name => name.endsWith('.lean'))
  .map(name => `${directory}${name}`);
const inside = path => generatedDirectories.some(directory =>
  path.startsWith(directory) && !path.slice(directory.length)
    .includes('/'));

test('the committed differential files are what the code gives today',
  () => {
    const generated = dataFiles();
    const committed = generatedDirectories.flatMap(leanIn).sort();
    assert.deepEqual(committed,
      Object.keys(generated).filter(inside).sort());
    for (const [path, text] of Object.entries(generated))
      assert.ok(readFileSync(new URL(path, root), 'utf8') === text,
        `${path} differs from a fresh export: rerun `
        + 'node research/effects-differential/export-lean.mjs');
  });
