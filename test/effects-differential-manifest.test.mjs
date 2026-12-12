import test from 'node:test'
import assert from 'node:assert/strict'
import { drift } from '../research/effects-differential/drift.mjs'
import { readManifest } from '../research/effects-differential/manifest.mjs'

// The effects differential's manifest (docs/plans/2026-12-11-
// differential-case-selection.md, step 1; the open audit's F1):
// research/effects-differential/manifest-stage1.json records every
// pool case's outcome (verdict and refusal index), per-unit minimums,
// the pinned unreached blocks and unkilled compiled-JS mutants with
// their approved reasons, and the checked modules' hashes. This test
// runs research/effects-differential/drift.mjs against it: the short
// run when every module hash matches (outcomes, minimums, reasons), the
// full run when one moved (also coverage and every mutant). A failure
// names the unit, block or mutant and what moved.
// What it does not check: the Lean side (the byte drift test,
// effects-differential.test.mjs, and the Lean gate do); a deliberate
// edit to the manifest, pinned.json or a minimum (review does); faults
// that neither coverage nor the check-site mutants model (design §5).
// After a full run that passes, regenerating the manifest records the
// new hashes and returns the test to the short run.
test('today\'s build meets the stage 1 manifest', async t => {
  const manifest = readManifest()
  assert.ok(manifest !== null, 'no manifest: run node '
    + 'research/effects-differential/manifest.mjs')
  const { plan, moved, failures } = await drift(manifest)
  t.diagnostic(`plan ${plan}${moved.length > 0
    ? `; module hashes moved: ${moved.join(', ')}` : ''}`)
  assert.deepEqual(failures, [])
})
