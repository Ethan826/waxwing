// The statistics of the performance comparison (scripts/perf-compare.mjs).
// The method is durable-effect's (its scripts/perf-stats.ts, 2026-12):
// time both versions in every round and report a difference only if every
// round agrees, a sign test. Implemented separately here, over many tests.
//
// If two versions are equally fast, one test is slower in all of n rounds
// with probability 1 in 2^n, if rounds are independent: 1 in 1,024 at ten
// rounds. The suite holds about a hundred tests, so six rounds (1 in 64)
// would raise false alarms in most runs. Hosted rounds need not be
// independent, so docs/engineering.md gives measured counts too. A
// difference must also reach `minimumChange`, so that a steady but tiny one
// is not reported.
export const minimumRounds = 6;
export const defaultRounds = 10;
export const minimumChange = 0.05;

// A test shorter than this on both sides is left out: scheduling noise
// dominates it.
export const shortestMs = 50;

export const median = values => {
  const sorted = [...values].sort((left, right) => left - right);
  const middle = sorted.length >> 1;
  return sorted.length % 2 === 1 ? sorted[middle]
    : (sorted[middle - 1] + sorted[middle]) / 2;
};

// Rounding must not push a change of exactly `minimumChange` below it.
const tolerance = 1e-9;

// 'unclear': the median change is large enough, but some round disagrees.
const verdictOf = (ratios, change) => {
  if (Math.abs(change) < minimumChange - tolerance) return 'no difference';
  if (ratios.every(ratio => ratio > 1)) return 'slower';
  return ratios.every(ratio => ratio < 1) ? 'faster' : 'unclear';
};

// Exactly one passing sample for each round, 1 to `rounds`, in order.
const usable = (samples, rounds) => samples.length === rounds
  && samples.every((sample, i) => sample.passed && sample.round === i + 1);

// One test's result. `base` and `head` hold its samples in round order,
// each { round, ms, passed }.
export const compareTest = (base, head, rounds) => {
  if (!usable(base, rounds) || !usable(head, rounds))
    return { verdict: 'not compared' };
  const baseMs = median(base.map(sample => sample.ms));
  const headMs = median(head.map(sample => sample.ms));
  if (baseMs < shortestMs && headMs < shortestMs)
    return { verdict: 'too short', baseMs, headMs };
  const ratios = base.map((sample, i) => head[i].ms / sample.ms);
  const change = median(ratios) - 1;
  return { verdict: verdictOf(ratios, change), baseMs, headMs, change,
    low: Math.min(...ratios) - 1, high: Math.max(...ratios) - 1 };
};

// Every test seen on either side, in name order. `samples` holds
// { side, round, test, ms, passed }.
export const compareAll = (samples, rounds) => {
  const names = [...new Set(samples.map(sample => sample.test))].sort();
  const of = (test, side) => samples
    .filter(sample => sample.test === test && sample.side === side)
    .sort((left, right) => left.round - right.round);
  return names.map(test => ({ test,
    ...compareTest(of(test, 'base'), of(test, 'head'), rounds) }));
};

const percent = change => `${change < 0 ? '' : '+'}${
  (100 * change).toFixed(1)}%`;
const row = ({ test, baseMs, headMs, change, low, high }) =>
  `| ${test.replaceAll('|', '\\|')} | ${baseMs.toFixed(0)} | `
  + `${headMs.toFixed(0)} | ${percent(change)} | ${percent(low)} to `
  + `${percent(high)} |`;
const table = results => ['| Test | Base ms | Head ms | Change | Rounds |',
  '| --- | ---: | ---: | ---: | --- |', ...results.map(row)];

// The report, as Markdown.
export const reportOf = (results, rounds) => {
  const having = verdict =>
    results.filter(result => result.verdict === verdict);
  const section = (title, found) => found.length === 0 ? []
    : [`### ${title}: ${found.length}`, '', ...table(found
      .sort((left, right) => right.change - left.change)), ''];
  const lost = having('not compared');
  const changes = results.filter(result => result.change !== undefined)
    .map(result => result.change);
  return [
    `Rounds: ${rounds}. Slower or faster means every round agreed and the `
      + `median change was at least ${100 * minimumChange}%.`, '',
    ...(changes.length === 0 ? [] : [`Median change over the ${
      changes.length} compared tests: ${percent(median(changes))}.`, '']),
    ...section('Slower', having('slower')),
    ...section('Faster', having('faster')),
    ...section('Unclear, some rounds disagreed', having('unclear')),
    ...(lost.length === 0 ? [] : [`### Not compared: ${lost.length}`, '',
      'These failed, were skipped or were missing in at least one round.',
      '',
      ...lost.map(result => `- ${result.test}`), '']),
    `No difference shown: ${having('no difference').length}. Too short to `
      + `compare (under ${shortestMs} ms on both sides): ${
        having('too short').length}.`
  ].join('\n');
};
