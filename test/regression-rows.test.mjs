import test from 'node:test';
import assert from 'node:assert/strict';
import { readdirSync } from 'node:fs';
import { allRows } from '../scripts/regression-rows.mjs';

// Every exported row group (`...Rows` in scripts/regression-*.mjs) must
// reach `allRows`: a group left out would shrink a whole verify and a split
// one alike, and neither would notice. perfRows runs under `npm run perf`.
// What it does not see: a row or group that is not exported.
const outside = new Set(['allRows', 'perfRows']);

/** The names of the rows in every group exported by the row files. */
const exportedGroups = async () => {
  const files = readdirSync('scripts')
    .filter(name => /^regression-.+\.mjs$/.test(name));
  const modules = await Promise.all(files.map(name =>
    import(`../scripts/${name}`)));
  return modules.flatMap(module => Object.entries(module))
    .filter(([name, value]) => /Rows$/.test(name) && Array.isArray(value)
      && !outside.has(name));
};

/** The groups with a row that `rows` lacks. */
const missingFrom = (rows, groups) => {
  const names = new Set(rows.map(row => row.name));
  return groups.filter(([, group]) => group.some(row => !names.has(row.name)))
    .map(([name]) => name);
};

test('every exported regression row group is run', async () => {
  const groups = await exportedGroups();
  assert.ok(groups.length >= 60, `only ${groups.length} groups found`);
  assert.deepEqual(missingFrom(allRows, groups), []);
});

test('a group left out of the list is found', async () => {
  const groups = await exportedGroups();
  const arith = new Set(groups.find(([name]) => name === 'arithRows')[1]);
  assert.deepEqual(missingFrom(allRows.filter(row => !arith.has(row)),
    groups), ['arithRows']);
});

test('row names are unique', () => {
  assert.equal(new Set(allRows.map(row => row.name)).size, allRows.length);
});
