import { execFileSync } from 'node:child_process';
import { existsSync, readFileSync, readdirSync } from 'node:fs';
import { splitTestNames } from './perf.mjs';
import { allRows } from './regression-rows.mjs';
import { partNames } from './verify-parts.mjs';

// Shows that the parts of a split verify together ran every test file and
// every regression row exactly once:
//   node scripts/verify-parts-check.mjs <dir>
// <dir> holds the two files each part wrote under .build/verify-part:
// <part>.ran, what the runner reported, and <part>.json, written last and
// naming the commit. The lists compared against are built here from this
// checkout, not read from the parts, and not through the code that deals
// the items out: a fault there must not hide the item it drops.
//
// What it does not catch: a test file deleted from the repository, which
// shrinks a whole verify in the same way, and a forged record.

const clean = ['failed', 'cancelled', 'skipped', 'todo'];

// Findings about one test file's summary, as the runner reported it.
const fileFindings = (part, { name, success, counts }) => [
  ...(success ? [] : [`${part}: ${name} did not pass`]),
  ...(counts.tests > 0 ? [] : [`${part}: ${name} ran no tests`]),
  ...clean.filter(key => counts[key] !== 0)
    .map(key => `${part}: ${name} has ${counts[key]} ${key}`)
];

const entryFindings = (part, entry) => entry.marked === undefined
  ? fileFindings(part, entry)
  : [`${part}: "${entry.marked}" is ${entry.as}`];

// A regression record lists only finished proofs, so a failed row shows up
// as one that did not run.
const ranFindings = (part, ran) => Array.isArray(ran)
  ? ran.flatMap(entry => entryFindings(part, entry)) : [];

export const itemsOf = ran =>
  Array.isArray(ran) ? ran.filter(entry => entry.marked === undefined)
    .map(entry => entry.name) : ran.proved;

const timesIn = items => {
  const times = new Map();
  for (const item of items) times.set(item, (times.get(item) ?? 0) + 1);
  return times;
};

// Every way the records fall short of the full `lists`; empty when the parts
// `names` cover them. `records` maps a part's name to { commit, ran }.
export const findingsOf = (lists, names, records, commit) => {
  const present = names.filter(name => records[name] !== undefined);
  const expected = Object.values(lists).flat();
  const times = timesIn(present.flatMap(name => itemsOf(records[name].ran)));
  const known = new Set(expected);
  return [
    ...names.filter(name => records[name] === undefined)
      .map(name => `${name}: no finished record`),
    ...present.filter(name => records[name].commit !== commit)
      .map(name => `${name}: ran ${records[name].commit}, not ${commit}`),
    ...present.flatMap(name => ranFindings(name, records[name].ran)),
    ...expected.filter(item => !times.has(item))
      .map(item => `${item} did not run`),
    ...[...times].filter(([, count]) => count > 1)
      .map(([item, count]) => `${item} ran ${count} times`),
    ...[...times.keys()].filter(item => !known.has(item))
      .map(item => `${item} is not in this checkout`)
  ];
};

// The full lists, from the checkout in the current directory.
export const listsHere = () => {
  const files = splitTestNames(readdirSync('test').sort()).routine
    .map(name => `test/${name}`);
  const isSerial = name => name.endsWith('.serial.test.mjs');
  return { parallel: files.filter(name => !isSerial(name)),
    serial: files.filter(isSerial),
    regression: allRows.map(row => row.name) };
};

const jsonLines = text => text.split('\n').filter(line => line !== '')
  .map(line => JSON.parse(line));

// A part's record, or undefined unless both of its files are there.
export const recordIn = (dir, name) => {
  const [ran, done] = [`${dir}/${name}.ran`, `${dir}/${name}.json`];
  if (!existsSync(ran) || !existsSync(done)) return undefined;
  const text = readFileSync(ran, 'utf8');
  return { commit: JSON.parse(readFileSync(done, 'utf8')).commit,
    ran: name.startsWith('regression') ? JSON.parse(text)
      : jsonLines(text) };
};

if (import.meta.main) {
  const [dir] = process.argv.slice(2);
  if (dir === undefined) throw new Error('usage: verify-parts-check.mjs <dir>');
  const commit = execFileSync('git', ['rev-parse', 'HEAD'],
    { encoding: 'utf8' }).trim();
  const records = Object.fromEntries(partNames
    .map(name => [name, recordIn(dir, name)]));
  const findings = findingsOf(listsHere(), partNames, records, commit);
  findings.forEach(finding => console.error(finding));
  if (findings.length > 0) process.exit(1);
  const tests = partNames.flatMap(name => records[name].ran)
    .reduce((sum, entry) => sum + (entry.counts?.tests ?? 0), 0);
  console.log(`Verified in ${partNames.length} parts at ${commit}: `
    + `${partNames.map(name =>
      `${name} ${itemsOf(records[name].ran).length}`).join(', ')}; `
    + `${tests} tests; each item ran exactly once.`);
}
