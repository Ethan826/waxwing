// Re-pins the digest of every corpus declaration's recorded effect
// problem (amin tranche 1, Task 14; test/r0-effects-pin-run.mjs) in
// test/fixtures/r0/effects.json. Needs a built output/. The pin test
// only reads; a moved digest is a changed obligation, so re-pin only
// with that change reviewed (the moved declarations listed in the
// commit message and docs/progress.md). `provenance` names the last
// re-pin and the encoding's format: PIN001 step 2 (Waxwing-9) moved
// every generated declaration (3,072 by the pre-session count; a
// generation fault's digest, `fault:<name>`, does not move), the named
// wire format only (test/r0-wire.mjs), no obligation changed.
//
//   node scripts/r0-effects-pin.mjs
import { writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { repoRoot } from '../test/r0-corpus.mjs';
import { effectsFile, effectsTable, healthyBuild, sourcesOf }
  from '../test/r0-effects-pin-run.mjs';

const provenance = 'PIN001 step 2 (waxwing-9), 2026-11-30: each digest is '
  + 'the SHA-256 of the effect problem in the named wire format '
  + '(test/r0-wire.mjs); format only, no obligation changed';

const table = await effectsTable(await healthyBuild(), await sourcesOf());
writeFileSync(join(repoRoot, effectsFile),
  `${JSON.stringify({ provenance, ...table }, null, 1)}\n`);
console.log(`Pinned ${table.declarations} effect problems of `
  + `${table.programs} programs in ${effectsFile}.`);
