import test from 'node:test';
import assert from 'node:assert/strict';
import { load } from './r0-generate-support.mjs';
import { decisionText, effectsEncoder, refusalTextOf, wireText }
  from './r0-wire.mjs';
import { none, wireProblems } from './r0-wire-fields.mjs';
import { armsOf } from './r0-wire-table.mjs';
import { legacyDecisionText, legacyEffectsEncoder, legacyRefusalTextOf }
  from './r0-wire-legacy.mjs';

// PIN001 (Waxwing-8 step 1, ruling 7; Waxwing-9 step 2, ruling 11): each
// pinned walk's encoder (test/r0-wire.mjs) throws on a constructor no
// arm lists, naming it and the path where it was found, rather than
// writing it by its JavaScript name. Classes are matched, not names:
// Domain.Verdict's `Unsupported` is refused where Domain.Recorded
// .Effect's would be accepted. A path names a constructor's field by its
// wire name and field name (`EffFresh/role`); a map node's subtrees are
// `Node/left` and `Node/right`.
const E = await load('Domain.Recorded.Effect');
const O = await load('Domain.Recorded.Origin');
const A = await load('Domain.Recorded.Atom');
const V = await load('Domain.Verdict');
const S = await load('Domain.Verdict.Search');
const F = await load('Features.Check.Strategy.ReadBack.Fault');
const Either = await load('Data.Either');
const Maps = await load('Data.Map.Internal');
const encode = await effectsEncoder(load);
const decided = await decisionText(load);
const refusalText = await refusalTextOf(load);

const path = { root: O.InBody.value, steps: [O.Named.create('Block')] };

test('the effects walk names an unlisted constructor and its path', () => {
  assert.throws(() => encode([E.EffFresh.create(path)(A.Ff.value)],
    'flexEff'), /no arm for constructor Ff at flexEff\/0\/EffFresh\/role$/);
  assert.throws(() => encode([{ value: V.Unsupported.create([]) }],
    'obligations'),
  /no arm for constructor Unsupported at obligations\/0\/value$/);
  assert.deepEqual(encode([{ value: E.Unsupported.create(
    E.UnframedInstall.value) }], 'obligations'),
  [{ value: { Unsupported: { kind: { UnframedInstall: {} } } } }]);
});

// Ruling 5: `undefined` reaching a walk throws, naming its path; every
// object's keys are written sorted.
test('the effects walk refuses undefined and sorts keys', () => {
  assert.throws(() => encode([{ value: undefined }], 'obligations'),
    /no value \(undefined\) at obligations\/0\/value$/);
  assert.deepEqual(Object.keys(encode({ b: 1, a: 2, c: 3 }, 'x')),
    ['a', 'b', 'c']);
  assert.equal(JSON.stringify(encode(E.Opened.create(path)(2), 'p')),
    '{"Opened":{"parameter":2,"path":{"root":{"InBody":{}},'
      + '"steps":[{"Named":{"name":"Block"}}]}}}');
});

// A Data.Map is read as [key, value] pairs by walking its tree, so a
// node's stray child fails with the encoder's path too.
test('the effects walk names a stray Map child and its path', () => {
  const node = Maps.Node.create(1)(1)('k')(0);
  assert.throws(() => encode([node(Maps.Leaf.value)(A.Ff.value)], 'table'),
    /no arm for constructor Ff at table\/0\/Node\/right$/);
  assert.throws(() => encode(node(node(A.Ff.value)(Maps.Leaf.value))(
    Maps.Leaf.value), 'table'),
  /no arm for constructor Ff at table\/Node\/left\/Node\/left$/);
  assert.throws(() => encode([node(Maps.Leaf.value)(null)], 'table'),
    /no arm for null at table\/0\/Node\/right$/);
  assert.throws(() => encode(node(undefined)(Maps.Leaf.value), 'table'),
    /no arm for undefined at table\/Node\/left$/);
  assert.deepEqual(encode(node(Maps.Leaf.value)(Maps.Leaf.value), 'table'),
    [['k', 0]]);
});

// Owner ruling 3: the decisions' walk writes a Map as pairs too.
test('the decisions walk names an unlisted constructor and its path', () => {
  assert.throws(() => decided(Either.Left.create(F.MarkClash.value)),
    /no arm for constructor MarkClash at decision\/Left\/value$/);
  assert.equal(decided(Either.Right.create({ searchFaults: [],
    attempts: [V.Declined.create(V.OnlineSolver.value)(
      V.SecondSpread.value)] })),
  '{"Right":{"value":{"attempts":[{"Declined":{"reason":'
    + '{"SecondSpread":{}},"strategy":{"OnlineSolver":{}}}}],'
    + '"searchFaults":[]}}}');
  const node = Maps.Node.create(1)(1)('k')(0);
  assert.equal(decided(node(Maps.Leaf.value)(Maps.Leaf.value)),
    '[["k",0]]');
});

// Owner ruling 4: the refusals' walk writes the same JSON form.
test('the refusals walk names an unlisted constructor and its path', () => {
  assert.throws(() => refusalText(F.Declined.create(V.OnlineSolver.value)),
    /no arm for constructor OnlineSolver at refusal\/Declined\/kind$/);
  assert.throws(() => refusalText(S.ObligationFailed.create(
    { provenance: V.SecondSpread.value, check: 0 })),
  /constructor SecondSpread at refusal\/ObligationFailed\/at\/provenance$/);
  assert.equal(refusalText(F.Declined.create(
    E.OperationWithRow.create(1)(0))),
  '{"Declined":{"kind":{"OperationWithRow":{"effect":1,"operation":0}}}}');
  assert.equal(refusalText(F.UnreadImage.create(A.FreshVar.create(path)(
    A.Rest.value))), '{"UnreadImage":{"variable":{"FreshVar":{"path":'
    + '{"root":{"InBody":{}},"steps":[{"Named":{"name":"Block"}}]},'
    + '"role":{"Rest":{}}}}}}');
});

// Owner rulings 3 and 4: the refusals' walk writes a Map as ascending
// pairs too (no pinned refusal holds one today), and a stray child
// fails with its path.
test('the refusals walk writes a Map as pairs', () => {
  const node = key => Maps.Node.create(1)(1)(key)(0);
  const map = node('b')(node('a')(Maps.Leaf.value)(Maps.Leaf.value))(
    node('c')(Maps.Leaf.value)(Maps.Leaf.value));
  assert.equal(refusalText(F.Declined.create(map)),
    '{"Declined":{"kind":[["a",0],["b",0],["c",0]]}}');
  assert.equal(refusalText(F.Declined.create(Maps.Leaf.value)),
    '{"Declined":{"kind":[]}}');
  assert.throws(() => refusalText(F.Declined.create(
    node('k')(Maps.Leaf.value)(V.OnlineSolver.value))),
  /constructor OnlineSolver at refusal\/Declined\/kind\/Node\/right$/);
});

// Ruling 5: keys in default string order even where integer-like, which
// an object alone would put first in numeric order ("2" before "10").
test('every walk writes integer-like keys in string order', () => {
  const record = { 2: 'two', 10: 'ten', b: 'b', a: 'a' };
  const written = '{"10":"ten","2":"two","a":"a","b":"b"}';
  assert.equal(wireText(encode(record, 'x')), written);
  assert.equal(decided(record), written);
  assert.equal(refusalText(record), written);
  assert.equal(wireText([{ 2: [], 10: null }]), '[{"10":null,"2":[]}]');
});

// Review round 2, F3: a plain record is known by its prototype, so a
// field named `constructor` is a field like any other (and a record of
// null prototype is a record).
test('every walk writes a record holding a `constructor` field', () => {
  const record = { constructor: 'c', a: 1 };
  const written = '{"a":1,"constructor":"c"}';
  assert.equal(wireText(encode(record, 'x')), written);
  assert.equal(decided(record), written);
  assert.equal(refusalText(record), written);
  assert.equal(decided(Object.assign(Object.create(null), { b: 1 })),
    '{"b":1}');
});

// F4: every index is visited, so a hole fails as `undefined` does, with
// its index in the path, never written as `[0,,1]`.
test('every walk refuses an array hole, naming its index', () => {
  const holed = () => [0, , 1];
  assert.throws(() => encode(holed(), 'x'),
    /no value \(undefined\) at x\/1$/);
  assert.throws(() => decided({ list: holed() }),
    /no value \(undefined\) at decision\/list\/1$/);
  assert.throws(() => refusalText(holed()),
    /no value \(undefined\) at refusal\/1$/);
  assert.throws(() => wireText(holed()), /wireText cannot write undefined$/);
});

// A constructor that gains a field fails too, instead of dropping it.
test('a value holding more fields than its arm reads is refused', () => {
  const grown = Object.assign(Object.create(E.EffRigid.prototype),
    { value0: 1, value1: 2 });
  assert.throws(() => encode([grown], 'flexEff'),
    /EffRigid holds 2 fields, its arm reads 1 at flexEff\/0$/);
});

// Ruling 11: wire names unique per type, field names per arm; the real
// tables hold, and a planted duplicate of either fails.
test('wire and field names are unique; a planted duplicate fails', async () => {
  assert.deepEqual(wireProblems(await armsOf(load)), []);
  const planted = { 'T.Type': [[Object, 'One', ['left', 'right']],
    [Object, 'One', ['value', 'value']], [Object, 'two', ['Bad']]] };
  assert.deepEqual(wireProblems(planted), ['T.Type: wire name One twice',
    'T.Type/One: field value twice', 'T.Type: wire name two not '
      + 'capitalized', 'T.Type/two: field Bad not lower camel']);
});

// PIN003: a name that is not a string is refused, naming the type, the
// arm and the value, before the spelling and uniqueness checks, which
// coerce: `null` beside `"null"` would pass them as two fields (one
// key once written), and `['Just']` as a capitalized wire name.
test('a field name that is not a string is refused first', () => {
  const planted = { 'T.Type': [[Object, 'One', [null, 'null']]] };
  assert.deepEqual(wireProblems(planted),
    ['T.Type/One: field name not a string (object null)']);
});

test('a wire name that is not a string is refused first', () => {
  const named = { toString: () => 'Just' };
  assert.deepEqual(wireProblems({ 'T.Type': [[Object, ['Just'], ['value']],
    [Object, named, none]] }), [
    'T.Type, arm 0: wire name not a string (object [ \'Just\' ])',
    'T.Type, arm 1: wire name not a string (object { toString: '
      + '[Function: toString] })']);
});

// The diagnostic does not go through JSON, which would show `[Infinity]`
// as `[null]` and an object with `toJSON` as that method's result.
test('a name JSON misrepresents shows its own value', () => {
  const posing = { toJSON: () => 'Just' };
  assert.deepEqual(wireProblems({ 'T.Type': [[Object, [Infinity], none],
    [Object, [null], none], [Object, posing, none],
    [Object, 'One', [[posing]]]] }), [
    'T.Type, arm 0: wire name not a string (object [ Infinity ])',
    'T.Type, arm 1: wire name not a string (object [ null ])',
    'T.Type, arm 2: wire name not a string (object { toJSON: '
      + '[Function: toJSON] })',
    'T.Type/One: field name not a string (object [ { toJSON: '
      + '[Function: toJSON] } ])']);
});

// A sparse list's hole is a slot `filter` skips; it is refused by slot.
test('an empty field slot is refused, naming its slot', () => {
  const planted = { 'T.Type': [[Object, 'One', ['first', , 'third']]] };
  assert.deepEqual(wireProblems(planted),
    ['T.Type/One: field name not a string (slot 1 empty)']);
});

// The diagnostic shows the value where JSON cannot: a BigInt (which it
// refuses) and a non-finite number (which it writes as `null`).
test('a BigInt or non-finite name shows its value', () => {
  assert.deepEqual(wireProblems({ 'T.Type': [[Object, 'One', [1n, 2n]],
    [Object, Infinity, [NaN]]] }), [
    'T.Type/One: field name not a string (bigint 1n)',
    'T.Type/One: field name not a string (bigint 2n)',
    'T.Type, arm 1: wire name not a string (number Infinity)',
    'T.Type/number Infinity: field name not a string (number NaN)']);
});

// The legacy encoders (test/r0-wire-legacy.mjs) still write step 1's
// positional form, for comparisons against historical records.
test('the legacy encoders write the positional form', async () => {
  const legacyEncode = await legacyEffectsEncoder(load);
  const legacyRefusal = await legacyRefusalTextOf(load);
  const legacyDecided = await legacyDecisionText(load);
  assert.deepEqual(legacyEncode([{ value: E.Unsupported.create(
    E.UnframedInstall.value) }], 'obligations'),
  [{ value: { Unsupported: [{ UnframedInstall: [] }] } }]);
  assert.equal(legacyRefusal(F.Declined.create(
    E.OperationWithRow.create(1)(0))), 'Declined (OperationWithRow 1 0)');
  assert.equal(legacyRefusal(F.UnreadImage.create(A.FreshVar.create(path)(
    A.Rest.value))), 'UnreadImage (FreshVar {"root":"InBody","steps":'
    + '[{"Named":["Block"]}]} Rest)');
  assert.equal(legacyDecided(Maps.Node.create(1)(1)('k')(0)(
    Maps.Leaf.value)(Maps.Leaf.value)),
  '{"Node":[1,1,"k",0,{"Leaf":[]},{"Leaf":[]}]}');
});
