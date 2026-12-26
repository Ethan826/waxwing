import { afterEach, beforeEach } from 'node:test';

// Loaded into each test process by scripts/perf-compare.mjs, never by
// `npm run perf` or verify. The perf files stop at time limits set for one
// machine; on another they would stop early and do less work. Here
// `performance.now` runs a thousand times slow, so those limits do not
// fire. The runner times each test with a clock of its own.
// Not covered: limits read from Date.now, and `go build` kill timers.
const slowdown = 1000;
const real = performance.now.bind(performance);
performance.now = () => real() / slowdown;

// WAXWING_PERF_PLANT=0.05 makes each test 5% longer by waiting after it, to
// measure which slowdowns the comparison finds. Only in the process that
// runs a perf file: in a compiler that a test starts, the hooks would write
// test output among the diagnostics.
const isPerfFile = (process.argv[1] ?? '').endsWith('.perf.test.mjs');
const planted = isPerfFile ? Number(process.env.WAXWING_PERF_PLANT ?? 0) : 0;
if (planted > 0) {
  let started = 0;
  beforeEach(() => { started = real(); });
  afterEach(() => {
    const end = real() + planted * (real() - started);
    while (real() < end);
  });
}
