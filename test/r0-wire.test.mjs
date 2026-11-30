import test from 'node:test';
import assert from 'node:assert/strict';
import { load } from './r0-generate-support.mjs';
import { decisionText, effectsEncoder, refusalTextOf }
  from './r0-wire.mjs';

// PIN001 step 1 (Waxwing-8, ruling 7): each pinned walk's encoder
// (test/r0-wire.mjs) throws on a constructor no arm lists, naming it and
// the path where it was found, rather than writing it by its JavaScript
// name. Classes are matched, not names: Domain.Verdict's `Unsupported`
// is refused where Domain.Recorded.Effect's would be accepted.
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
    'flexEff'), /no arm for constructor Ff at flexEff\/0\/EffFresh\[1\]$/);
  assert.throws(() => encode([{ value: V.Unsupported.create([]) }],
    'obligations'),
  /no arm for constructor Unsupported at obligations\/0\/value$/);
  assert.deepEqual(encode([{ value: E.Unsupported.create(
    E.UnframedInstall.value) }], 'obligations'),
  [{ value: { Unsupported: [{ UnframedInstall: [] }] } }]);
});

// A Data.Map is read as [key, value] pairs by walking its tree, so a
// node's stray child fails with the encoder's path too.
test('the effects walk names a stray Map child and its path', () => {
  const node = Maps.Node.create(1)(1)('k')(0);
  assert.throws(() => encode([node(Maps.Leaf.value)(A.Ff.value)], 'table'),
    /no arm for constructor Ff at table\/0\/Node\[5\]$/);
  assert.throws(() => encode(node(node(A.Ff.value)(Maps.Leaf.value))(
    Maps.Leaf.value), 'table'),
  /no arm for constructor Ff at table\/Node\[4\]\/Node\[4\]$/);
  assert.throws(() => encode([node(Maps.Leaf.value)(null)], 'table'),
    /no arm for null at table\/0\/Node\[5\]$/);
  assert.throws(() => encode(node(undefined)(Maps.Leaf.value), 'table'),
    /no arm for undefined at table\/Node\[4\]$/);
  assert.deepEqual(encode(node(Maps.Leaf.value)(Maps.Leaf.value), 'table'),
    [['k', 0]]);
});

test('the decisions walk names an unlisted constructor and its path', () => {
  assert.throws(() => decided(Either.Left.create(F.MarkClash.value)),
    /no arm for constructor MarkClash at decision\/Left\[0\]$/);
  assert.equal(decided(Either.Right.create({ searchFaults: [],
    attempts: [V.Declined.create(V.OnlineSolver.value)(
      V.SecondSpread.value)] })),
  '{"Right":[{"searchFaults":[],"attempts":'
    + '[{"Declined":[{"OnlineSolver":[]},{"SecondSpread":[]}]}]}]}');
});

test('the refusals walk names an unlisted constructor and its path', () => {
  assert.throws(() => refusalText(F.Declined.create(Maps.Leaf.value)),
    /no arm for constructor Leaf at refusal\/Declined\[0\]$/);
  assert.throws(() => refusalText(S.ObligationFailed.create(
    { provenance: V.SecondSpread.value, check: 0 })),
  /constructor SecondSpread at refusal\/ObligationFailed\[0\]\/provenance$/);
  assert.equal(refusalText(F.Declined.create(
    E.OperationWithRow.create(1)(0))), 'Declined (OperationWithRow 1 0)');
  assert.equal(refusalText(F.UnreadImage.create(A.FreshVar.create(path)(
    A.Rest.value))), 'UnreadImage (FreshVar {"root":"InBody","steps":'
    + '[{"Named":["Block"]}]} Rest)');
});

// A constructor that gains a field fails too, instead of dropping it.
test('a value holding more fields than its arm reads is refused', () => {
  const grown = Object.assign(Object.create(E.EffRigid.prototype),
    { value0: 1, value1: 2 });
  assert.throws(() => encode([grown], 'flexEff'),
    /EffRigid holds 2 fields, its arm reads 1 at flexEff\/0$/);
});
