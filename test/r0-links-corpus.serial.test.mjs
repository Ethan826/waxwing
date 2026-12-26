import test from 'node:test';
import assert from 'node:assert/strict';
import { canonicalType, fromRecorded, namingsAt }
  from './r0-links-written.mjs';
import { load } from './r0-generate-support.mjs';
import { linksFrom } from './r0-links-support.mjs';
import { sourcesOf } from './r0-effects-pin-run.mjs';

// H5e and H5f over the corpus (docs/plans/2026-12-26-h5e-h5f-links.md).
// L1: lowering gives the same Go with every effect row and mark blanked.
// L2: and with every hole settled as the validator settles it (which
// drops rows too). L4: every type a program writes, marked and then
// erased, is its plain recorded form, under each naming. Corpus-wide,
// hence serial. The counts are pinned so that a smaller corpus, or a
// program no longer compared, fails here.
const links = await linksFrom(load);
const { Inputs, Marked } = {
  Inputs: await load('Features.Check.Generate.Inputs'),
  Marked: await load('Features.Check.Generate.Marked')
};
const sources = await sourcesOf();
const text = lowered => lowered.go ?? JSON.stringify(lowered.refused);

const pinned = { checked: 771, lowered: 755 };

const programs = sources.flatMap(({ origin, source }) => {
  const program = links.checkedOf(source);
  return program === null ? []
    : [{ origin, blank: links.blanked(program),
      today: links.lowered(program) }];
});

test('the corpus is the size the design counted', () => {
  assert.equal(programs.length, pinned.checked);
  assert.equal(programs.filter(({ today }) => 'go' in today).length,
    pinned.lowered);
});

test('L1: lowering reads no effect row and no mark', t => {
  let rows = 0;
  let marks = 0;
  const wrong = programs.filter(({ blank, today }) => {
    rows += blank.rows;
    marks += blank.marks;
    return text(links.lowered(blank.program)) !== text(today);
  });
  t.diagnostic(`${rows} rows and ${marks} marks blanked`);
  assert.ok(rows > 0 && marks > 0);
  assert.deepEqual(wrong.map(({ origin }) => origin), []);
});

test('L2: lowering gives a hole the default the validator gives it', t => {
  let holes = 0;
  const wrong = programs.filter(({ origin, blank: { program }, today }) => {
    // Rows first (L1): a declaration's own row can hold a hole, and
    // `settled` works on types, which hold no row.
    const settled = links.settledProgram(program);
    holes += links.holeCount(program);
    assert.equal(links.holeCount(settled), 0, origin);
    return text(links.lowered(settled)) !== text(today);
  });
  t.diagnostic(`${holes} holes outside effect rows settled`);
  assert.ok(holes > 0);
  assert.deepEqual(wrong.map(({ origin }) => origin), []);
});

test('L4: a written type, marked and erased, is its recorded form', t => {
  const found = {};
  const wrong = [];
  for (const { origin, source } of sources) {
    const program = links.resolvedOf(source);
    if (program === null) continue;
    const { tables } = Inputs.generationInputs(program);
    for (const type of links.writtenTypes(program))
      for (const [name, naming, variable] of namingsAt(Marked)) {
        const marked = Marked.marked(tables)(naming)(type);
        const outcome = marked.constructor.name === 'Right' ? 'compared'
          : marked.value0.constructor.name;
        const key = `${name} ${outcome}`;
        found[key] = (found[key] ?? 0) + 1;
        if (outcome === 'compared' && canonicalType(marked.value0)
          !== fromRecorded(type, variable)) wrong.push(`${origin} ${name}`);
      }
  }
  t.diagnostic(JSON.stringify(found));
  assert.deepEqual(wrong.slice(0, 10), []);
  // Every written type reads under every naming.
  assert.deepEqual(Object.keys(found).sort(), ['AtUse compared',
    'Declared compared', 'InAnnotation compared']);
});
