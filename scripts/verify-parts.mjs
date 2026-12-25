// Verify split into parts, so that hosted runners can share one run
// (docs/engineering.md, "Hosted checks"). `node scripts/verify.mjs <part>`
// runs every gate and then only that part's share of one phase. With no
// part, verify runs everything. scripts/verify-parts-check.mjs shows
// afterwards that the parts together ran each item exactly once.
//
// Items are dealt out in turn (item i goes to share i mod n), so each item
// has one share by construction. The check does not rely on that: it
// compares what the test runner reported with a list it builds itself.

export const phases = ['parallel', 'serial', 'regression'];

// How many shares each phase has. The five parts, with the Lean gates one
// at a time, stay within the six jobs one push may run at once (author,
// 2026-12-25).
export const shares = { parallel: 1, serial: 2, regression: 2 };

export const partNames = phases.flatMap(phase =>
  Array.from({ length: shares[phase] }, (_, i) => `${phase}-${i + 1}`));

export const recordRoot = '.build/verify-part';

export const deal = (items, count, index) =>
  items.filter((_, i) => i % count === index);

// The part named on the command line, or undefined for a whole verify.
export const partFrom = args => {
  if (args.length === 0) return undefined;
  if (args.length > 1 || !partNames.includes(args[0]))
    throw new Error(`usage: verify.mjs [${partNames.join(' | ')}]`);
  const [phase, number] = args[0].split('-');
  return { name: args[0], phase, index: Number(number) - 1 };
};

// The items of `phase` that `part` runs: all of them for a whole verify,
// none when the part belongs to another phase.
export const shareOf = (part, phase, items) => {
  if (part === undefined) return items;
  return part.phase === phase
    ? deal(items, shares[phase], part.index) : [];
};

// Every part's items, from the full lists: `{ parallel, serial,
// regression }`, each an array of names.
export const planOf = lists => Object.fromEntries(partNames.map(name => {
  const part = partFrom([name]);
  return [name, shareOf(part, part.phase, lists[part.phase])];
}));

const reporter = './scripts/verify-reporter.mjs';

// A part also records the runner's own summary of each file. The spec
// reporter keeps the usual output.
export const reporterArgs = part => part === undefined ? [] : [
  '--test-reporter=spec', '--test-reporter-destination=stdout',
  `--test-reporter=${reporter}`,
  `--test-reporter-destination=${recordRoot}/${part.name}.ran`
];
