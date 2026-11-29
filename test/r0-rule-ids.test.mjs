import test from 'node:test';
import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { join, dirname, resolve } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';

// Waxwing-6: the recorder's rule ids are named values of opaque types
// (src/Domain/Recorded/Rule.purs). Each family's number is a newtype
// whose constructor the module keeps, so the 45 values below are the
// only rule ids outside it. This test holds the table to T-R0b §3
// (research/division-campaign/r0/recorder-rules.md): Sig1-Sig10 at
// :262-271, E1-E28 at :280-288, :333-345 and :411-417 (E7 has two rows,
// :333-334, so the families compare as sets), P1-P7 at :392-398.
const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const output = pathToFileURL(resolve(root,
  process.env.WAXWING_OUTPUT ?? 'output'));
const load = name => import(`${output.href}/${name}/index.js`);
const Rule = await load('Domain.Recorded.Rule');
const Origin = await load('Domain.Recorded.Origin');

const range = count => Array.from({ length: count }, (_, i) => i + 1);
const spec =
  { SigRule: range(10), ExprRule: range(28), PatternRule: range(7) };

const names = {
  SigRule: ['rigidsRule', 'parametersRule', 'bodyResultRule',
    'writtenLacksRule', 'writtenDisjointRule', 'impliedLacksRule',
    'joinedRule', 'passedRule', 'requirementsRule', 'entryRule'],
  ExprRule: ['literalRule', 'localRule', 'functionRefRule', 'ctorRefRule',
    'callRule', 'constructRule', 'arithmeticRule', 'concatRule',
    'interpolateRule', 'compareRule', 'ifRule', 'matchRule', 'lambdaRule',
    'applyRule', 'pipeRule', 'blockRule', 'performRule', 'builtinRefRule',
    'builtinCallRule', 'handlerRule', 'withRule', 'handleRule', 'failRule',
    'recordLiteralRule', 'recordExtensionRule', 'fieldAccessRule',
    'recordUpdateRule', 'recordRemovalRule'],
  PatternRule: ['wildcardRule', 'bindRule', 'literalPatternRule',
    'ctorPatternRule', 'closedRecordRule', 'ignoredRestRule',
    'namedRestRule']
};
const families = Object.keys(names);
const familyOf = value =>
  families.find(family => value instanceof Rule[family]);

// Every exported value that is a rule id, read from the compiled module.
const exported = Object.entries(Rule)
  .filter(([, value]) => familyOf(value) !== undefined);

test('the module exports the 45 named rule ids and no other', () => {
  assert.deepEqual(exported.map(([name]) => name).sort(),
    families.flatMap(family => names[family]).sort());
});

test('each name is of its family, at its spec number', () => {
  for (const family of families)
    names[family].forEach((name, index) => {
      assert.equal(familyOf(Rule[name]), family, name);
      assert.equal(Rule[name].value0, index + 1, name);
    });
});

test('the 45 rule ids are distinct', () => {
  const keys = exported.map(([, value]) =>
    `${familyOf(value)} ${value.value0}`);
  assert.equal(new Set(keys).size, 45);
});

test("each family's numbers are exactly the spec's set", () => {
  for (const family of families) {
    const numbers = exported.filter(([, value]) => familyOf(value) === family)
      .map(([, value]) => value.value0);
    assert.deepEqual([...new Set(numbers)].sort((a, b) => a - b),
      spec[family], family);
  }
});

// The outer constructors are re-exported by Domain.Recorded.Origin, where
// the JavaScript encoders and decoders read them.
test('Origin re-exports the outer constructors', () => {
  for (const family of families)
    assert.equal(Origin[family], Rule[family], family);
});

// The source export list names the newtypes without constructors, so no
// module outside Domain.Recorded.Rule can make a number.
const source = readFileSync(
  join(root, 'src', 'Domain', 'Recorded', 'Rule.purs'), 'utf8');
const header = /^module Domain\.Recorded\.Rule\n  \(([^]*?)\n  \) where$/m;
const listed = header.exec(source);

test('the export list exposes no newtype constructor', () => {
  assert.ok(listed, 'the export list is found');
  const items = listed[1].split(',').map(item => item.trim());
  for (const number of ['SigNumber', 'ExprNumber', 'PatternNumber'])
    assert.ok(items.includes(number), number);
  assert.deepEqual(items.filter(item => item.includes('(')),
    ['RuleId(..)']);
  for (const number of ['SigNumber', 'ExprNumber', 'PatternNumber'])
    assert.equal(Rule[number], undefined, number);
});
