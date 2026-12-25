import assert from 'node:assert/strict';
import { existsSync, mkdirSync, readdirSync, readFileSync, rmSync,
  writeFileSync } from 'node:fs';
import { spawnSync } from 'node:child_process';
import { checkStructure } from './structure.mjs';
import { conditionsLine } from './verify-conditions.mjs';
import { splitTestNames } from './perf.mjs';
import { parallelTestArgs, scheduleLine, testConcurrency }
  from './verify-schedule.mjs';
import { partFrom, recordRoot, reporterArgs, shareOf }
  from './verify-parts.mjs';
import { allRows } from './regression-rows.mjs';
// Read first, so a malformed setting stops before the long build.
const concurrency = testConcurrency();
// `verify.mjs <part>` runs every gate and one share of one phase, for the
// hosted runners. With no argument, verify runs everything.
const part = partFrom(process.argv.slice(2));
mkdirSync('.build', { recursive: true });
if (part !== undefined) {
  rmSync(recordRoot, { recursive: true, force: true });
  mkdirSync(recordRoot, { recursive: true });
}
const run = (command, args) => {
  const result = spawnSync(command, args, { stdio: 'inherit' });
  assert.ifError(result.error);
  assert.equal(result.status, 0, `${command} failed`);
};
const purs = spawnSync('purs', ['--version'], { encoding: 'utf8' });
assert.ifError(purs.error);
assert.equal(purs.status, 0);
assert.equal(purs.stdout.trim(), '0.15.16',
  'use the pinned PureScript compiler');
const spago = spawnSync('spago', ['--version'], { encoding: 'utf8' });
assert.ifError(spago.error);
assert.equal(spago.status, 0);
assert.equal(spago.stdout.trim(), '1.0.4', 'use the pinned Spago');
const tidy = spawnSync('purs-tidy', ['--version'], { encoding: 'utf8' });
assert.ifError(tidy.error);
assert.equal(tidy.status, 0);
assert.equal((tidy.stdout + tidy.stderr).trim(), 'v0.11.1',
  'use the pinned formatter');
// The clock gate parses test sources with acorn (docs/dependencies.md).
const acornManifest = 'node_modules/acorn/package.json';
assert.ok(existsSync(acornManifest), 'acorn is not installed; run `npm ci`');
assert.equal(JSON.parse(readFileSync(acornManifest, 'utf8')).version,
  '8.19.0', 'use the pinned acorn; run `npm ci`');
run('purs-tidy', ['check', 'src', 'tools/style/src']);
run('node', ['scripts/build.mjs']);
run('node', ['scripts/strict-rebuild.mjs']);
assert.deepEqual(await checkStructure(), [], 'structural gates');
run('node', ['scripts/width.mjs']);
// Every test file runs; a hand-kept list could silently omit a new one.
// `*.serial.test.mjs` files build Go or do other heavy work, so they run
// after the parallel phase, one file at a time, rather than under the
// parallel runner's load (user, 2026-10-09). `*.perf.test.mjs` files hold
// absolute time bounds and run only under `npm run perf`
// (scripts/perf.mjs); verify excludes them by name and counts them below
// (docs/engineering.md, "Verification contract").
const serialSuffix = '.serial.test.mjs';
const names = splitTestNames(readdirSync('test').sort());
const perfCount = names.perf.length;
const testFiles = names.routine.map(name => `test/${name}`);
const isSerial = name => name.endsWith(serialSuffix);
const allTests = testFiles.filter(name => !isSerial(name));
assert.ok(allTests.length > 0, 'no test files found');
const tests = shareOf(part, 'parallel', allTests);
const serialTests = shareOf(part, 'serial', testFiles.filter(isSerial));
const rows = shareOf(part, 'regression', allRows.map(row => row.name));
if (tests.length > 0) {
  console.log(conditionsLine('parallel'));
  console.log(scheduleLine('parallel'));
  run('node', [...reporterArgs(part), ...parallelTestArgs(tests, concurrency)]);
}
if (serialTests.length > 0) {
  console.log(conditionsLine('serial'));
  console.log(scheduleLine('serial'));
  run('node', [...reporterArgs(part), '--test', '--test-concurrency=1',
    ...serialTests]);
}
// No names means every row to regression.mjs, so an empty share must not
// reach it.
if (rows.length > 0) {
  console.log(conditionsLine('regression'));
  console.log(scheduleLine('regression'));
  if (part !== undefined)
    process.env.WAXWING_REGRESSION_RECORD = `${recordRoot}/${part.name}.ran`;
  run('node', ['scripts/regression.mjs',
    ...(part === undefined ? [] : rows)]);
}
// Written last, so a part that stopped early leaves no finished record.
if (part !== undefined) {
  const head = spawnSync('git', ['rev-parse', 'HEAD'], { encoding: 'utf8' });
  assert.equal(head.status, 0, head.stderr);
  writeFileSync(`${recordRoot}/${part.name}.json`,
    JSON.stringify({ part: part.name, commit: head.stdout.trim() }));
}
console.log(part === undefined
  ? 'Verified compiler, gates, executable programs, rejection '
    + 'diagnostics, properties, and regression proofs.'
  : `Verified the gates and part ${part.name} only.`);
console.log(`Performance qualification was not run: ${perfCount} files ` +
  'under npm run perf.');
