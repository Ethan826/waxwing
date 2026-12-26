// A node:test reporter for scripts/perf-compare.mjs: one JSON line for each
// top-level test, with its duration as the runner measured it.
export default async function* report(source) {
  for await (const { type, data } of source) {
    if (type !== 'test:pass' && type !== 'test:fail') continue;
    if (data.nesting !== 0) continue;
    yield `${JSON.stringify({ name: data.name, passed: type === 'test:pass',
      ms: data.details.duration_ms })}\n`;
  }
}
