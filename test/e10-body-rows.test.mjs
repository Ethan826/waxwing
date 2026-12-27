import test from 'node:test';
import assert from 'node:assert/strict';
import { load } from './r0-generate-support.mjs';
import { e10Programs } from './e10-probes.mjs';
import { packagesFrom } from './e10-packages.mjs';
import { bodyTargets, strayTargets } from './e10-ambient.mjs';
import { shape } from './regression-r0-amin-support.mjs';
import { allRows } from '../scripts/regression-rows.mjs';

// E10 at each place a body's row is written (docs/plans/
// 2026-12-27-e10-body-rows.md, parts 1 and 2). The planted faults are in
// scripts/regression-r0-e10.mjs.
const { compile } = await load('Program.Compile');
const { wire } = await load('Format.Diagnostic');
const Maps = await load('Data.Map.Internal');
const Unfoldable = await load('Data.Unfoldable');
const entries = map => Maps.toUnfoldable(Unfoldable.unfoldableArray)(map)
  .map(pair => [shape(pair.value0), shape(pair.value1)]);
const { judged, exhaustive, somePasses, cases } = await packagesFrom(load);

const codeOf = source => {
  const result = compile(source);
  return result.constructor.name === 'Right' ? 'accepted'
    : wire(result.value0).code;
};
// Up to this many packages, the search is compared with one that drops
// nothing.
const comparedSize = 1000;

for (const { place, bad, good, name, labels } of e10Programs) {
  test(`${place}: the live checker refuses only the bad program`, () => {
    assert.equal(codeOf(bad), 'E_EFFECT');
    assert.equal(codeOf(good), 'accepted');
  });

  test(`${place}: a package passes only for the near miss`, () => {
    const { passing, whole, refusals, size } = judged(bad, name, labels);
    assert.equal(passing, 0);
    assert.ok(whole > 0, 'no whole package was judged');
    // Refused for an obligation, not for a malformed record or package.
    assert.deepEqual(Object.keys(refusals), ['ObligationFailed']);
    assert.equal(somePasses(good, name, labels), true);
    if (size > comparedSize) return;
    for (const source of [bad, good])
      assert.equal(judged(source, name, labels).passing,
        exhaustive(source, name, labels).passing);
  });
}

test('the recorded table holds the row a consuming body names', () => {
  const compared = new Set();
  for (const { place, bad, good, name } of e10Programs)
    for (const source of [bad, good]) {
      const { effects } = cases.problemOf(source, name);
      for (const target of bodyTargets(effects, entries))
        compared.add(target.place);
      assert.deepEqual(strayTargets(effects, entries), [], place);
    }
  // Every one of the six places is compared in some program.
  assert.deepEqual([...compared].sort(),
    ['clause', 'defer', 'function', 'handle', 'lambda', 'with']);
});

test('each place has a planted fault on both sides', () => {
  const names = new Set(allRows.map(row => row.name));
  const places = ['function', 'with', 'handle', 'lambda', 'clause'];
  for (const name of ['fx-defer-unified', 'r0-e10-live-defer-consumes',
    'r0-e10-recorded-defer', 'r0-e10-recorded-table',
    ...places.flatMap(place =>
      [`r0-e10-live-${place}`, `r0-e10-recorded-${place}`])])
    assert.ok(names.has(name), name);
});
