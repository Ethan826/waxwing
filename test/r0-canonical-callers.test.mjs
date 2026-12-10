import test, { after } from 'node:test';
import assert from 'node:assert/strict';
import { spawnSync } from 'node:child_process';
import { cpSync, mkdtempSync, rmSync, statSync } from 'node:fs';
import { tmpdir } from 'node:os';
import { dirname, join } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { stableStringify } from './r0-canonical-text.mjs';
import { load } from './r0-generate-support.mjs';
import { fieldSource, witnessFrom } from './r0-witness-support.mjs';

// BACKLOG PIN004, correction F1: a caller given a loader
// (test/r0-witness-support.mjs `witnessFrom`, through
// test/r0-online-support.mjs `onlineFrom`) decodes the values of that
// build, made through the caller from source, and importing it loads
// nothing from this checkout's output/. The independent build is a copy
// of output/'s compiled modules in a temporary directory: every module
// it loads, transitively, is the copy's, with classes of its own. The
// caller runs in a child process whose resolve hook refuses any module
// under this checkout's output/, so a caller (or a module it imports,
// such as test/r0-canonical-decode.mjs) that touched ../output fails
// the child with "loaded from the checkout's output/: <url>"; the last
// test shows the hook catching exactly that import.
const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const output = join(root, 'output');
const href = file => pathToFileURL(file).href;
const scratch = mkdtempSync(join(tmpdir(), 'waxwing-second-build-'));
after(() => rmSync(scratch, { recursive: true, force: true }));
const copy = join(scratch, 'output');
cpSync(output, copy, { recursive: true,
  filter: source => statSync(source).isDirectory() || source.endsWith('.js') });

// A child process with the hook, running `body` (module code).
const guarded = body => spawnSync(process.execPath, ['--input-type=module',
  '--eval', `import { registerHooks } from 'node:module';
const forbidden = ${JSON.stringify(`${href(output)}/`)};
registerHooks({ resolve: (specifier, context, nextResolve) => {
  const found = nextResolve(specifier, context);
  if (found.url.startsWith(forbidden))
    throw new Error("loaded from the checkout's output/: " + found.url);
  return found;
} });
${body}`], { cwd: root, encoding: 'utf8', maxBuffer: 1 << 26 });

// `field`'s recorded problem and the support's `Int`, made and decoded
// by a witness support (the same text as the child's below).
const decodedBy = witness => {
  const { online } = witness;
  const problem = online.problemOf(online.programOf(fieldSource), 'field');
  return stableStringify({ problem: online.canonicalOf(problem),
    int: witness.decodeType(witness.int) });
};
const support = href(join(root, 'test/r0-witness-support.mjs'));
const text = href(join(root, 'test/r0-canonical-text.mjs'));

test('the copy is another build: classes of its own', async () => {
  const ours = await load('Domain.Recorded.Atom');
  const theirs = await import(`${href(copy)}/Domain.Recorded.Atom/index.js`);
  assert.notEqual(theirs.Arrow, ours.Arrow);
  assert.notEqual(theirs.FreshVar, ours.FreshVar);
});

test('witnessFrom decodes its own build, loading nothing from output/',
  async () => {
    const found = guarded(`
const { fieldSource, witnessFrom } = await import(${JSON.stringify(support)});
const { stableStringify } = await import(${JSON.stringify(text)});
const copy = ${JSON.stringify(href(copy))};
const witness = await witnessFrom(name =>
  import(copy + '/' + name + '/index.js'));
const { online } = witness;
const problem = online.problemOf(online.programOf(fieldSource), 'field');
process.stdout.write(stableStringify({ problem: online.canonicalOf(problem),
  int: witness.decodeType(witness.int) }));`);
    assert.equal(found.status, 0, found.stderr);
    const expected = decodedBy(await witnessFrom(load));
    assert.ok(JSON.parse(expected).problem.vars.length > 0,
      'the problem records variables');
    assert.equal(found.stdout, expected);
  });

test('the hook refuses the checkout-bound decoder', () => {
  const found = guarded(`await import(${JSON.stringify(
    href(join(root, 'test/r0-canonical-decode.mjs')))});`);
  assert.notEqual(found.status, 0);
  assert.match(found.stderr, /loaded from the checkout's output\/: file:/);
});
