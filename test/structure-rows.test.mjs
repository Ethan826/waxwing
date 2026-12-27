import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { filesUnder } from '../scripts/structure.mjs';
import { rowFindings, rowFloor, watched } from '../scripts/structure-rows.mjs';
import { facts } from '../output/Style.Rows/index.js';

// The body-row gate (scripts/structure-rows.mjs): the real src passes, and
// a new writer of a body's row, of each form, fails.
const sources = Object.fromEntries(filesUnder('src').filter(file =>
  file.endsWith('.purs')).map(file => [file, readFileSync(file, 'utf8')]));
const parsed = facts(watched);
const read = new Map();
const cached = () => source => {
  if (!read.has(source)) read.set(source, parsed(source));
  return read.get(source);
};
const findings = (edits, floor) =>
  rowFindings({ ...sources, ...edits }, cached, floor);
const appended = (file, text) => ({ [file]: `${sources[file]}\n${text}\n` });
const live = 'src/Features/Check/Match.purs';
const generated = 'src/Features/Check/Generate/Pattern.purs';
const root = 'src/Features/Check/Generate.purs';
const oneFinding = (edits, pattern) => {
  const found = findings(edits);
  assert.equal(found.length, 1, JSON.stringify(found));
  assert.match(found[0], pattern);
};

test('the real src passes the body-row gate', () => {
  assert.deepEqual(findings({}), []);
});

test('a new writer of the live row fails, in each form', () => {
  const wanted = /Check\.Match seventh `current` \(\w+\) .* 1 times, allowed 0/;
  for (const writer of ['seventh env row = env { current = row }',
    'seventh env row = env { "current" = row }',
    'seventh env row = env { inner { current = row } }',
    'seventh row = { current: row }',
    'seventh current = { current }',
    'seventh = _ { current = _ }'])
    oneFinding(appended(live, writer), wanted);
});

test('a new writer of the recorded row fails, in each form', () => {
  for (const [writer, subject] of [
    ['seventh context row = context { ambient = row }', 'ambient'],
    ['seventh path row = enter path row', 'enter'],
    ['seventh path row = Ambient.enter path row', 'enter'],
    ['seventh path row = ambientAt path row', 'ambientAt'],
    ['seventh path row = effected [ AmbientAt path row ]', 'AmbientAt']])
    oneFinding(appended(generated, writer), new RegExp(
      `Pattern seventh \`${subject}\` .* 1 times, allowed 0`));
});

test('the root module of generation is watched too', () => {
  oneFinding(appended(root, 'seventh path row = enter path row'),
    /Check\.Generate seventh `enter` .* 1 times, allowed 0/);
});

test('a second writer in a listed declaration, or a lost one, fails', () => {
  const file = 'src/Features/Check/Lambda.purs';
  const line = '        , current = row\n';
  assert.equal(sources[file].split(line).length, 2);
  oneFinding({ [file]: sources[file].replace(line, '') },
    /checkLambda `current` \(update\) appears 0 times, allowed 1/);
  const twice = '        , current = (env { current = row }).current\n';
  oneFinding({ [file]: sources[file].replace(line, twice) },
    /checkLambda `current` \(update\) appears 2 times, allowed 1/);
});

test('near misses pass: reads, patterns, other labels and names', () => {
  assert.deepEqual(findings(appended(live,
    'nearby env = env.current\n\nclose { current } = current\n\n'
    + 'other env row = env { currents = row }\n\n'
    + '-- env { current = row }\nword = "env { current = row }"')), []);
  // Outside generation `enter` is another function.
  assert.deepEqual(findings(appended(live, 'nearby = enter')), []);
});

test('an unparsed module and a short scan fail', () => {
  oneFinding({ [live]: 'module Broken where\n\nx = = 1\n' },
    /Match\.purs does not parse/);
  const found = rowFindings({}, cached);
  assert.ok(found.includes(`body-row gate read 0 modules, floor ${rowFloor}`));
});
