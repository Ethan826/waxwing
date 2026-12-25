import { writeFileSync } from 'node:fs';
import { allRows } from './regression-rows.mjs';
import { exitCodeFor, runRegression } from './regression-run.mjs';
// Each row restores one defect in its own isolated copy of the sources.
// One plain-purs baseline is compiled per run; each row clones it (APFS
// copy-on-write, else an ordinary copy), edits the clone's sources, and
// compiles incrementally. test/regression-incremental.test.mjs proves that
// equals a from-scratch compile. A failing row's compile and probe output
// is saved under .build/regression-failed before its directory is removed.
// Rows run in a bounded pool (scripts/regression-pool.mjs): at most
// min(6, cores - 2) at once, or WAXWING_REGRESSION_JOBS=<n> (1 is
// sequential). Every row runs even when one fails; failing rows are named
// at the end and the exit status is 1.
// `node scripts/regression.mjs [name…]` proves only the named rows; an
// unknown name is an error (exit 1).
// WAXWING_REGRESSION_RECORD=<file> also writes there the rows whose proofs
// finished, for scripts/verify-parts-check.mjs.
const record = process.env.WAXWING_REGRESSION_RECORD;
const report = outcome => {
  if (record !== undefined) writeFileSync(record, JSON.stringify(outcome));
};
const failed = await runRegression(allRows, process.argv.slice(2), undefined,
  { report });
process.exitCode = exitCodeFor(failed);
