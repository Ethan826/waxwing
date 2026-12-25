import { relative } from 'node:path';

// A node:test reporter for scripts/verify-parts.mjs: one JSON line for each
// test file, holding the runner's own counts for it. The run's overall
// summary has no file and is left out.
export default async function* report(source) {
  for await (const { type, data } of source) {
    if (type !== 'test:summary' || data.file === undefined) continue;
    const name = relative(process.cwd(), data.file).replaceAll('\\', '/');
    yield `${JSON.stringify({ name, success: data.success,
      counts: data.counts })}\n`;
  }
}
