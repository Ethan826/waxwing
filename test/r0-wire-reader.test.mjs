import test from 'node:test';
import assert from 'node:assert/strict';
import { load } from './r0-generate-support.mjs';
import { readerOf, readerOver } from './r0-wire.mjs';

// BACKLOG PIN002 (Waxwing-10 rulings 7 and 12): the one-level reader
// (test/r0-wire.mjs) names a value by its arm's wire name and reads its
// fields by their names, never by JavaScript class name or position.
// A class built here, as PureScript builds one (`value0`, `value1`),
// whose runtime name differs from its wire name.
class RuntimePair {
  constructor(first, second) {
    this.value0 = first;
    this.value1 = second;
  }
}
class Unlisted {}

const { read, nameOf, fieldOf } = readerOver({
  'Test.Pair': [[RuntimePair, 'WirePair', ['left', 'right']]] });

test('the reader gives the wire name, not the class name', () => {
  const value = new RuntimePair(1, 2);
  assert.equal(RuntimePair.name, 'RuntimePair');
  assert.equal(nameOf(value), 'WirePair');
  assert.equal(read(value).wire, 'WirePair');
});

test('the reader gives each field by its name', () => {
  const value = new RuntimePair('first payload', 'second payload');
  assert.deepEqual(read(value).fields,
    { left: 'first payload', right: 'second payload' });
  assert.equal(fieldOf(value, 'left'), 'first payload');
  assert.equal(fieldOf(value, 'right'), 'second payload');
  assert.throws(() => fieldOf(value, 'value0'),
    /r0-wire: WirePair has no field value0$/);
});

// Shallow: a nested value of a class no table lists is returned as the
// same object, never walked or refused.
test('the reader returns a nested value as it is', () => {
  const inner = new Unlisted();
  const value = new RuntimePair(inner, null);
  assert.equal(fieldOf(value, 'left'), inner);
  assert.equal(read(value).fields.left, inner);
});

test('the reader refuses an unlisted class, naming it', () => {
  assert.throws(() => nameOf(new Unlisted()),
    /r0-wire: no arm for constructor Unlisted at read$/);
  assert.throws(() => read({ constructor: { name: 'Right' }, value0: 1 }),
    /r0-wire: no arm for constructor Right at read$/);
  assert.throws(() => read(null), /no arm for null at read$/);
});

// A build's reader reads that build's classes: `Either`, and a type
// only the readers list (Features.Check.Decide.Reading).
test('a build reader reads its own classes', async () => {
  const reader = await readerOf(load);
  const { Left, Right } = await load('Data.Either');
  const Reading = await load('Features.Check.Decide.Reading');
  const payload = { any: 'record' };
  assert.deepEqual(reader.read(new Right(payload)),
    { wire: 'Right', fields: { value: payload } });
  assert.equal(reader.fieldOf(new Left(payload), 'value'), payload);
  assert.equal(reader.nameOf(Reading.RefusedHeuristic.value),
    'RefusedHeuristic');
});
