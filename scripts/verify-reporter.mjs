import { relative } from 'node:path';

// A node:test reporter for scripts/verify-parts.mjs: one JSON line for each
// test file, holding the runner's own counts for it, and one for each test
// or suite marked skip or todo. The counts leave out a skipped suite (Node
// 26.6.0), so the marks are recorded from the events. The run's overall
// summary has no file and is left out.
const isMarked = (type, data) => (type === 'test:pass' || type === 'test:fail')
  && (data.skip !== undefined || data.todo !== undefined);

export default async function* report(source) {
  for await (const { type, data } of source) {
    if (isMarked(type, data)) {
      yield `${JSON.stringify({ marked: data.name,
        as: data.skip === undefined ? 'todo' : 'skipped' })}\n`;
    }
    if (type !== 'test:summary' || data.file === undefined) continue;
    const name = relative(process.cwd(), data.file).replaceAll('\\', '/');
    yield `${JSON.stringify({ name, success: data.success,
      counts: data.counts })}\n`;
  }
}
