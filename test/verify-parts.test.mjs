import test from 'node:test';
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { mkdtempSync, readFileSync, rmSync, writeFileSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { join } from 'node:path';
import { deal, partFrom, partNames, planOf, reporterArgs, shareOf }
  from '../scripts/verify-parts.mjs';
import { findingsOf, itemsOf, listsHere }
  from '../scripts/verify-parts-check.mjs';

const lists = { parallel: ['test/a', 'test/b', 'test/c'],
  serial: ['test/s1', 'test/s2', 'test/s3'],
  regression: ['r1', 'r2', 'r3', 'r4', 'r5'] };
const plan = planOf(lists);
const passed = name => ({ name, success: true, counts: { tests: 2,
  passed: 2, failed: 0, cancelled: 0, skipped: 0, todo: 0 } });
const goodRecords = () => Object.fromEntries(partNames.map(name =>
  [name, { commit: 'abc', ran: name.startsWith('regression')
    ? { proved: [...plan[name]] }
    : plan[name].map(passed) }]));
const findingsAfter = change => {
  const records = goodRecords();
  change(records);
  return findingsOf(lists, partNames, records, 'abc');
};

test('dealing gives each item to exactly one share', () => {
  const items = Array.from({ length: 11 }, (_, i) => i);
  for (const count of [1, 2, 3, 12]) {
    const dealt = Array.from({ length: count }, (_, i) =>
      deal(items, count, i)).flat();
    assert.deepEqual(dealt.sort((a, b) => a - b), items, `${count} shares`);
  }
});

test('no part means the whole verify; an unknown part is refused', () => {
  assert.equal(partFrom([]), undefined);
  assert.deepEqual(shareOf(undefined, 'serial', lists.serial), lists.serial);
  assert.deepEqual(reporterArgs(undefined), []);
  for (const bad of [['serial'], ['serial-3'], ['serial-0'], ['x-1'], [''],
    ['serial-1', 'serial-2']])
    assert.throws(() => partFrom(bad), /usage: verify\.mjs/, bad.join());
});

test('the real plan covers the real lists', () => {
  const here = listsHere();
  assert.ok(here.parallel.length > 0 && here.serial.length > 0);
  assert.deepEqual(Object.values(planOf(here)).flat().sort(),
    Object.values(here).flat().sort());
  assert.ok(Object.values(planOf(here)).every(items => items.length > 0));
});

test('the hosted workflow runs exactly the parts', () => {
  const text = readFileSync('.github/workflows/verify.yml', 'utf8');
  const listed = text.match(/^ +part: \[(.+)\]$/m)[1].split(', ');
  assert.deepEqual(listed, partNames);
  assert.ok(!/continue-on-error/.test(text));
  assert.deepEqual(text.match(/^ +if: .+$/gm).map(line => line.trim()),
    ['if: always()']);
});

test('complete records have no findings', () => {
  assert.deepEqual(findingsAfter(() => {}), []);
});

const faults = {
  'a missing part': [records => { delete records['serial-2']; },
    ['serial-2: no finished record', 'test/s2 did not run']],
  'a file the runner never reported': [records => {
    records['parallel-1'].ran.pop(); }, ['test/c did not run']],
  'an item that no part was dealt': [records => {
    records['regression-1'].ran.proved = ['r1', 'r5']; },
  ['r3 did not run']],
  'a row run by two parts': [records => {
    records['regression-1'].ran.proved.push('r2'); }, ['r2 ran 2 times']],
  'an unexpected file': [records => {
    records['serial-1'].ran.push(passed('test/x')); },
  ['test/x is not in this checkout']],
  'another commit': [records => { records['serial-1'].commit = 'old'; },
    ['serial-1: ran old, not abc']],
  'a row that did not finish': [records => {
    records['regression-2'].ran.proved.pop(); }, ['r4 did not run']],
  'a skipped suite': [records => {
    records['serial-1'].ran.push({ marked: 'later', as: 'skipped' }); },
  ['serial-1: "later" is skipped']],
  'a skipped test': [records => {
    records['serial-1'].ran[0].counts.skipped = 1; },
  ['serial-1: test/s1 has 1 skipped']],
  'a file with no tests': [records => {
    records['serial-1'].ran[0].counts.tests = 0; },
  ['serial-1: test/s1 ran no tests']],
  'a file that did not pass': [records => {
    records['serial-1'].ran[0].success = false; },
  ['serial-1: test/s1 did not pass']]
};
for (const [name, [change, expected]] of Object.entries(faults))
  test(`the check refuses ${name}`, () => {
    assert.deepEqual(findingsAfter(change), expected);
  });

// Node reports no summary for a file that fails to load, so such a file is
// absent from the record and the check finds that it did not run.
test('the reporter leaves out a file that fails to load', t => {
  const dir = mkdtempSync(join(tmpdir(), 'waxwing-parts-'));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  const write = (name, text) => writeFileSync(join(dir, name), text);
  write('good.test.mjs', "import t from 'node:test';\nt('a', () => {});\n"
    + "t.describe('b', { skip: true }, () => {});\n");
  write('broken.test.mjs', "import './absent.mjs';\n");
  const env = { ...process.env };
  delete env.NODE_TEST_CONTEXT;
  const reporter = join(process.cwd(), 'scripts/verify-reporter.mjs');
  const run = spawnSync(process.execPath, [`--test-reporter=${reporter}`,
    '--test-reporter-destination=ran', '--test', 'good.test.mjs',
    'broken.test.mjs'], { cwd: dir, env, encoding: 'utf8' });
  assert.equal(run.status, 1, run.stderr);
  const ran = readFileSync(join(dir, 'ran'), 'utf8').trim().split('\n')
    .map(line => JSON.parse(line));
  assert.deepEqual(itemsOf(ran), ['good.test.mjs']);
  assert.ok(ran.some(entry => entry.marked === 'b'
    && entry.as === 'skipped'));
  assert.deepEqual(findingsOf(
    { parallel: ['good.test.mjs', 'broken.test.mjs'] }, ['one'],
    { one: { commit: 'abc', ran } }, 'abc'),
  ['one: "b" is skipped', 'broken.test.mjs did not run']);
});
