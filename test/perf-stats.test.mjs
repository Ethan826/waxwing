import test from 'node:test';
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { compareAll, compareTest, median, reportOf }
  from '../scripts/perf-stats.mjs';

const rounds = 6;
const times = list => list.map(ms => ({ ms, passed: true }));
const steady = ms => times(Array.from({ length: rounds }, () => ms));
const verdict = (base, head) => compareTest(base, head, rounds).verdict;

test('the median of an odd and of an even count', () => {
  assert.equal(median([3, 1, 2]), 2);
  assert.equal(median([4, 1, 3, 2]), 2.5);
});

test('slower and faster need every round and the minimum change', () => {
  assert.equal(verdict(steady(100), steady(110)), 'slower');
  assert.equal(verdict(steady(100), steady(90)), 'faster');
  assert.equal(verdict(steady(100), steady(104)), 'no difference');
  assert.equal(verdict(steady(100), steady(96)), 'no difference');
  assert.equal(verdict(steady(100), steady(100)), 'no difference');
});

test('one round that disagrees withholds the verdict', () => {
  assert.equal(verdict(steady(100), times([120, 120, 120, 120, 120, 99])),
    'no difference');
  assert.equal(verdict(steady(100), times([80, 80, 80, 80, 80, 101])),
    'no difference');
});

test('rounds are paired, so a slow round slows both sides', () => {
  const base = times([100, 200, 100, 200, 100, 200]);
  const head = times([110, 220, 110, 220, 110, 220]);
  assert.equal(verdict(base, head), 'slower');
});

test('a failed or missing sample means not compared', () => {
  const failed = [...steady(100).slice(1), { ms: 100, passed: false }];
  assert.equal(verdict(steady(100), failed), 'not compared');
  assert.equal(verdict(failed, steady(100)), 'not compared');
  assert.equal(verdict(steady(100), steady(100).slice(1)), 'not compared');
  assert.equal(verdict([], steady(100)), 'not compared');
});

test('a very short test is left out', () => {
  assert.equal(verdict(steady(20), steady(40)), 'too short');
});

const sampled = (name, side, ms) => Array.from({ length: rounds }, (_, i) =>
  ({ test: name, side, round: rounds - i, ms, passed: true }));

test('the report names what changed and what was not compared', () => {
  const report = reportOf(compareAll([...sampled('a|b', 'base', 100),
    ...sampled('a|b', 'head', 150), ...sampled('gone', 'base', 100),
    ...sampled('same', 'base', 100), ...sampled('same', 'head', 100)],
  rounds), rounds);
  assert.match(report, /### Slower: 1\n/);
  assert.match(report, /Median change over the 2 compared tests: \+25\.0%/);
  assert.match(report, /\| a\\\|b \| 100 \| 150 \| \+50\.0% \|/);
  assert.match(report, /### Not compared: 1\n[^]*\n- gone\n/);
  assert.match(report, /No difference shown: 1\./);
  assert.doesNotMatch(report, /### Faster/);
});

test('bad arguments are refused before anything runs', () => {
  for (const args of [[], ['a'], ['a', 'b', '5'], ['a', 'b', '101'],
    ['a', 'b', '6x'], ['a', 'b', '6', 'c']]) {
    const ran = spawnSync(process.execPath,
      ['scripts/perf-compare.mjs', ...args], { encoding: 'utf8' });
    assert.equal(ran.status, 2, args.join(' '));
    assert.match(ran.stderr, /^usage: perf-compare\.mjs/);
  }
});
