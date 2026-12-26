// A node:test reporter for scripts/perf-compare.mjs: one JSON line for each
// top-level test, with its duration as the runner measured it, and one for
// each nested test marked skip or todo. A marked test has not passed.
const isMarked = data => data.skip !== undefined || data.todo !== undefined;

export default async function* report(source) {
  for await (const { type, data } of source) {
    if (type !== 'test:pass' && type !== 'test:fail') continue;
    if (data.nesting !== 0 && !isMarked(data)) continue;
    const passed = type === 'test:pass' && !isMarked(data);
    yield `${JSON.stringify({ name: data.name, nesting: data.nesting,
      passed, ms: data.details.duration_ms })}\n`;
  }
}
