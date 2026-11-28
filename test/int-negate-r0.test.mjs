// D001 plan, Task 5: unary minus through the R0 sites, as
// test/int-times-r0.test.mjs does for `*`. Generation builds `Negate`
// (not a binary operation), and the read-back and the static walk name
// its one operand at `Neg/operand` (recorder-rules.md E7, the `Neg e`
// row), as generation records it.
import test from 'node:test';
import assert from 'node:assert/strict';
import { load, resolved } from './r0-generate-support.mjs';
import { generatedNegate, negateShapeOf, negateSource }
  from './int-negate-generated.mjs';

const Checked = await load('Domain.Checked.Internal');
const Origin = await load('Domain.Recorded.Origin');
const Walk = await load('Features.Check.Strategy.ReadBack.Walk');
const { expressions } = await load('Features.Check.Generate.Static.Walk');
const { Negate } = await load('Domain.Arithmetic');
const { Just } = await load('Data.Maybe');

test('the generator\'s checked tree of `-x` holds Arith (Negate x)',
  async () => {
    const node = await generatedNegate(load);
    assert.equal(negateShapeOf(node), 'Negate');
    assert.equal(node.value0.value0.value0.node.constructor.name, 'Local');
  });

const expr = node => new Checked.Expr({ ty: null, span: null, node });
const operand = expr(new Checked.Local(0));
const negation = expr(new Checked.Arith(new Negate(operand)));
const named = text => new Origin.Named(text);
const found = steps => {
  const result = Walk.nodeAt(new Walk.AtExpr(negation))(steps.map(named));
  return result instanceof Just ? result.value0.value0 : undefined;
};

test('the read-back reaches unary minus\'s operand at Neg/operand', () => {
  assert.equal(found(['Neg', 'operand']), operand);
  assert.equal(found(['Neg', 'left']), undefined);
  assert.equal(found(['Add', 'left']), undefined);
  assert.equal(found(['Sub', 'left']), undefined);
  assert.equal(found(['Mul', 'left']), undefined);
});

test('the static walk labels unary minus\'s operand Neg/operand', () => {
  const decl = resolved(negateSource).functions.find(found =>
    found.name === 'f');
  const body = Origin.Path({ root: Origin.InBody.value, steps: [] });
  const walked = expressions(body)(decl.body).map(pair =>
    pair.value0.steps.map(step => step.value0));
  assert.deepEqual(walked, [[], ['Neg', 'operand']]);
});
