import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { dirname, join } from 'node:path';
import { fileURLToPath } from 'node:url';

// BACKLOG PIN002 (Waxwing-10 ruling 12): the fixture readers name
// values through the wire arms (test/r0-wire.mjs `readerOf`), never by
// JavaScript class name (`constructor.name`) or field position
// (`.value0`, `.value1`, …). A text check, comments included: it reads
// each file as text and finds the two forms as written, so it is blind
// to aliasing (`const c = value.constructor; c.name`) and to computed
// property names (`value['value' + 1]`, `value[key]`); review covers
// those. Rule 1 (AGENTS.md; owner ruling 2026-12-09) limits it to the
// readers whose output is written to or compared against a committed
// fixture, listed here; a test comparing live values within one commit
// may read the runtime layout, and PIN005 lists the known exceptions.
// PIN004 (Waxwing-11) added the canonical decoder, the census walk, the
// effects boundary run, the honest stages and `finishedWith`; its
// correction round moved the decoder's body to
// test/r0-canonical-decoder.mjs.
const root = join(dirname(fileURLToPath(import.meta.url)), '..');

const fixtureReaders =['test/r0-decide-support.mjs',
  'test/r0-rt8-account.mjs', 'test/r0-rt8-refusals.mjs',
  'test/r0-rt8-run.mjs', 'test/r0-online-support.mjs',
  'test/r0-shadow-run.mjs', 'test/r0-census-classify.mjs',
  'test/r0-census-erased.mjs', 'test/r0-t2-replacement-losses-run.mjs',
  'test/r0-t2-gap-verdicts-run.mjs', 'test/r0-t2-honest-report.mjs',
  'test/r0-effects-pin-run.mjs', 'test/r0-problem-pin-run.mjs',
  'test/r0-generate-support.mjs',
  'test/regression-r0-amin-effects-pin.mjs', 'test/r0-canonical-decode.mjs',
  'test/r0-census-walk.mjs', 'test/r0-effects-boundary-run.mjs',
  'test/r0-t2-honest-stages.mjs', 'test/r0-t2-finished-with.mjs',
  'test/r0-canonical-decoder.mjs',
  'research/effects-differential/grouped.mjs',
  'research/effects-differential/purescript.mjs',
  'research/effects-differential/verdicts.mjs',
  'research/effects-differential/export-lean.mjs'];

// Every match of `pattern` in a file's whole text, not line by line, so a
// form split across lines (`row.\n  value1`) is found; each as
// `line: text`, the text being the whole lines the match spans.
const hits = (text, pattern) =>
  [...text.matchAll(new RegExp(pattern.source, 'g'))].map(match => {
    const start = text.lastIndexOf('\n', match.index) + 1;
    const end = text.indexOf('\n', match.index + match[0].length);
    const line = text.slice(0, match.index).split('\n').length;
    return `${line}: ${text.slice(start, end < 0 ? undefined : end)
      .replace(/\s+/g, ' ').trim()}`;
  });

const found = pattern => fixtureReaders.flatMap(file =>
  hits(readFileSync(join(root, file), 'utf8'), pattern)
    .map(hit => `${file}:${hit}`));

// `.constructor.name` and `?.constructor?.name`, spaces or a newline
// beside either dot.
const byClass = /constructor\s*\??\.\s*name\b/;

test('no fixture reader names a value by its class name', () => {
  assert.deepEqual(found(byClass), []);
});

// The whole property name: `.value1` and `.value12`, not a named record
// field that merely starts so (`.value1Label`, `.value0$`).
const positional = /\.\s*value\d+(?![\w$])/;

test('no fixture reader reads a field by position', () => {
  assert.deepEqual(found(positional), []);
});

// The two checks see what they look for: planted text of each form,
// optional chaining and a newline after the dot included, and named
// fields they must let pass. Through `hits`, as the files are read.
const caught = (text, pattern) => hits(text, pattern).length > 0;

test('the layout patterns match the forms they refuse', () => {
  for (const text of ['  if (named.constructor.name !== \'Right\')',
    '  return row?.constructor?.name;', '  row.constructor\n    .name',
    '  row.constructor.\n    name', '  row?.constructor\n    ?.name'])
    assert.ok(caught(text, byClass), text);
  for (const text of ['  return result.value0;',
    'const [, held] = [found.value1];', '  return wide.value12',
    '  return row?.value1;', '  return row.\n    value1;',
    '  return row\n    .value1;', '  return row?.\n    value0;'])
    assert.ok(caught(text, positional), text);
  for (const text of ['  entry.value.kind', '  return row.value1Label;',
    '  return row.value0_old + row.value2$;', '  row.\n    value1Label'])
    assert.ok(!caught(text, positional), text);
  assert.ok(!caught('  row.constructorName', byClass));
});
