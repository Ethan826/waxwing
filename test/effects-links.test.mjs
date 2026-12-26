import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { dataText, dataUrl }
  from '../research/effects-links/export-lean.mjs';

// The H5 link tables (docs/plans/2026-12-26-h5e-h5f-links.md, L6): the
// committed Lean data are what the compiled code answers today, and they
// reach every form the model has. What this does not check: that the
// model gives the same answers. Only the Lean gate does, by
// Effects/Proofs/Links.lean, so rerun it after a new export.
const committed = readFileSync(dataUrl, 'utf8');

test('the committed link tables are what the code gives today', () => {
  assert.ok(committed === dataText(), 'rerun '
    + 'node research/effects-links/export-lean.mjs, then the Lean gate');
});

const section = name => committed.split(`\ndef ${name} `)[1]
  .split('\ndef ')[0];
const lacking = (text, forms) => forms.filter(form => !text.includes(form));

test('the written table reaches every form of a recorded type', () => {
  assert.deepEqual(lacking(section('written'), ['(.base .int)',
    '(.base .bool)', '(.base .text)', '(.base .unit)', '(.base (.data ',
    '(.var (.rigid ', '(.var (.flex ', '(.arrow ', '(.data ', '(.handler ',
    '(.record ', '(.app (.data ', '(.app (.handler ', '(.written .n)',
    '(.written .m)', '(.written (.j ', '(.at ', '(some (.rigid ',
    '(some (.fresh ', '(.record [] [])', '(.app (.data 2) [])']), []);
});

// Records out of order and nested, whole, once under each naming (the
// flexible form is `AtUse`'s): losing the order or the nesting on the way
// to Lean would leave every form above in place.
test('the written table keeps records out of order and nested', () => {
  const inputs = variable => [
    '((.record [(2, (.base .int)), (0, (.base .bool)), (1, (.base .text))] '
      + `[(.${variable} 2), (.${variable} 1)]),`,
    '((.record [(1, (.record [(4, (.base .unit)), (3, (.record [] '
      + `[(.${variable} 1)]))] [(.${variable} 2)])), (0, (.data 0 [] []))] `
      + '[]),'
  ];
  const times = form => section('written').split(form).length - 1;
  assert.deepEqual(inputs('rigid').map(times), [2, 2]);
  assert.deepEqual(inputs('flex').map(times), [1, 1]);
});

test('the holed table reaches every form settling reads', () => {
  assert.deepEqual(lacking(section('holed'), ['(.base (.data ',
    '(.var (.hole ', '(.var (.rigid ', '(.app (.data ',
    '(.app (.handler (.eff ', '(.app (.handler .fail)', '(.arrow ',
    '(.record [] [])', '[(.rigid 0), (.rigid 1), (.hole 0), (.hole 3)]',
    '[(.hole 0), (.rigid 0)]']), []);
});
