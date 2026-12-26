import { spawnSync } from 'node:child_process';
import { appendFileSync, mkdtempSync, readFileSync, rmSync, writeFileSync }
  from 'node:fs';
import { tmpdir } from 'node:os';
import { join, resolve } from 'node:path';
import { pathToFileURL } from 'node:url';
import { perfFiles } from './perf.mjs';
import { compareAll, defaultRounds, minimumRounds, reportOf }
  from './perf-stats.mjs';

// Compares the compiler's speed in two built trees on one machine:
//   node scripts/perf-compare.mjs <base-dir> <head-dir> [rounds]
// Both trees must hold the same tests and differ only in the compiler
// (docs/engineering.md, "Performance comparison"). Each round runs every
// perf file in both trees, one straight after the other, and alternates
// which goes first. One round before them is not counted: it fills Go's
// build cache. The report goes to stdout, and to the job summary on GitHub.
//
// A slowdown does not fail the run (author, 2026-12-25: report only). Exit
// 1 means that nothing could be compared, 2 that the arguments are bad.
const here = name => new URL(name, import.meta.url);
const maximumRounds = 100;

const parse = args => {
  const [base, head, text = String(defaultRounds), ...rest] = args;
  const rounds = /^\d{1,3}$/.test(text) ? Number(text) : 0;
  if (head === undefined || rest.length > 0 || rounds < minimumRounds
    || rounds > maximumRounds) return undefined;
  return { base: resolve(base), head: resolve(head), rounds };
};

const linesOf = path => readFileSync(path, 'utf8').split('\n')
  .filter(line => line !== '').map(line => JSON.parse(line));

// One perf file run in one tree: a sample for each top-level test.
const runFile = (scratch, dir, file, env) => {
  const out = join(scratch, 'samples');
  writeFileSync(out, '');
  const ran = spawnSync(process.execPath, ['--test', '--test-concurrency=1',
    `--test-reporter=${here('./perf-reporter.mjs').href}`,
    `--test-reporter-destination=${out}`, file], { cwd: dir,
    env: { ...process.env, ...env, NODE_OPTIONS:
      `--import=${here('./perf-clock.mjs').href}` } });
  if (ran.error) throw ran.error;
  return linesOf(out).map(({ name, passed, ms }) =>
    ({ test: `${file.replace('test/', '')}: ${name}`, passed, ms }));
};

// All samples. Round 0 is the uncounted one.
const measure = ({ base, head, rounds }, files, scratch) => {
  const dirs = { base, head };
  const plant = process.env.WAXWING_PERF_PLANT ?? '0';
  const envs = { base: { WAXWING_PERF_PLANT: '0' },
    head: { WAXWING_PERF_PLANT: plant } };
  const samples = [];
  for (let round = 0; round <= rounds; round += 1) {
    console.error(`round ${round} of ${rounds}`);
    files.forEach((file, i) => {
      const order = (round + i) % 2 === 0 ? ['base', 'head']
        : ['head', 'base'];
      for (const side of order)
        for (const sample of runFile(scratch, dirs[side], file, envs[side]))
          if (round > 0) samples.push({ ...sample, side, round });
    });
  }
  return samples;
};

const main = job => {
  const scratch = mkdtempSync(join(tmpdir(), 'waxwing-perf-'));
  try {
    const files = perfFiles(join(job.head, 'test'))
      .map(path => path.slice(job.head.length + 1));
    const results = compareAll(measure(job, files, scratch), job.rounds);
    const report = reportOf(results, job.rounds);
    console.log(report);
    if (process.env.GITHUB_STEP_SUMMARY)
      appendFileSync(process.env.GITHUB_STEP_SUMMARY, `${report}\n`);
    return results.some(result => result.change !== undefined) ? 0 : 1;
  } finally {
    rmSync(scratch, { recursive: true, force: true });
  }
};

if (import.meta.url === pathToFileURL(process.argv[1]).href) {
  const job = parse(process.argv.slice(2));
  if (job === undefined) {
    console.error('usage: perf-compare.mjs <base-dir> <head-dir> [rounds], '
      + `rounds from ${minimumRounds} to ${maximumRounds}`);
    process.exitCode = 2;
  } else process.exitCode = main(job);
}
