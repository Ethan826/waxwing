// The manifest's drift run (case-selection design §2; step 1): today's
// build against the committed manifest (manifest.mjs). When the inputs'
// hashes (compiled.mjs `inputHashes`: the checked modules' import
// closure and the harness's own files) are the manifest's, the short
// run checks the pool's outcomes, the minimums and the pinned lists'
// reasons, in seconds. When one differs it runs in full: also the whole
// pool under coverage (no unpinned unreached block outside an approved
// class) and every compiled-JS mutant of today's modules (each killed
// or pinned, and every killed one still generated). Every check is in
// manifest-checks.mjs. The evidence and the hashes are injected, so the
// harness's own tests can run the full path on planted evidence.
import { inputHashes } from './compiled.mjs'
import { blockKey, poolUnreached } from './coverage.mjs'
import { checkMinimumRecord, checkMinimums, checkMutants, checkOutcomes,
  checkPinnedFile, checkReasons, checkUnits, checkUnreached, planOf }
  from './manifest-checks.mjs'
import { liveOutcomes, mutantFates, unitFacts } from './live.mjs'
import { admittedClass, approvedKeys, blockReasonByKey, mutantReason,
  retiredReason } from './pinned.mjs'

/** Today's evidence for the full run. */
export const todaysEvidence = {
  unreached: () => poolUnreached(),
  fates: live => mutantFates(live, true)
}

/** The full run's own checks: coverage and mutants, against `live`. */
export const fullChecks = async (manifest, live, evidence) => [
  ...checkUnreached(manifest, (await evidence.unreached()).map(block =>
    ({ key: blockKey(block), block })), admittedClass),
  ...checkMutants(manifest, await evidence.fates(live),
    key => retiredReason(key) !== null)]

/** The drift run: { plan, moved (input names whose hash differs),
 * failures }. `full` forces the full run. */
export const drift = async (manifest, { full = false,
  evidence = todaysEvidence, hashes = inputHashes() } = {}) => {
  const plan = full ? 'full' : planOf(manifest, hashes)
  const moved = ['tools', 'modules', 'harness'].flatMap(part => [...new Set([
    ...Object.keys(hashes[part]), ...Object.keys(manifest.inputs?.[part]
      ?? {})])].filter(name => hashes[part][name]
    !== manifest.inputs?.[part]?.[name]))
  const live = liveOutcomes()
  const failures = [...checkUnits(manifest, unitFacts),
    ...checkOutcomes(manifest, live),
    ...checkMinimumRecord(manifest, unitFacts),
    ...checkMinimums(manifest, live, unitFacts),
    ...checkReasons(manifest),
    ...checkPinnedFile(manifest, { block: blockReasonByKey,
      mutant: mutantReason, keys: approvedKeys }),
    ...plan === 'full' ? await fullChecks(manifest, live, evidence) : []]
  return { plan, moved, failures }
}
