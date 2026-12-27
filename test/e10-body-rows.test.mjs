import test from 'node:test';
import assert from 'node:assert/strict';
import { load } from './r0-generate-support.mjs';
import { e10Programs } from './e10-programs.mjs';
import { packagesFrom } from './e10-packages.mjs';
import { r0E10Rows } from '../scripts/regression-r0-e10.mjs';

// E10 at each place a body's row is written (docs/plans/
// 2026-12-27-e10-body-rows.md, parts 1 and 2). The planted faults are in
// scripts/regression-r0-e10.mjs.
const { compile } = await load('Program.Compile');
const { wire } = await load('Format.Diagnostic');
const { judged, exhaustive, somePasses } = await packagesFrom(load);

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

test('each place has a planted fault on both sides', () => {
  const names = new Set(r0E10Rows.map(row => row.name));
  for (const side of ['live', 'recorded'])
    for (const place of ['function', 'with', 'handle', 'lambda', 'defer',
      'clause'])
      assert.ok(names.has(`r0-e10-${side}-${place}`), `${side} ${place}`);
  assert.equal(names.size, 12);
});
