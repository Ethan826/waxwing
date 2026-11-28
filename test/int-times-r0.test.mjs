// D001 plan, Task 4: `*` through the R0 sites, as test/int-minus-r0.test.mjs
// does for `-`. Generation builds the operator written (not `+`), and the
// read-back and the static walk name its operands at the step `Mul`
// (recorder-rules.md E7), as generation records them.
import test from 'node:test';
import assert from 'node:assert/strict';
import { load, resolved } from './r0-generate-support.mjs';
import { generatedTimes, timesSource } from './int-times-generated.mjs';
import { operatorOf } from './int-minus-generated.mjs';

const Checked = await load('Domain.Checked.Internal');
const Origin = await load('Domain.Recorded.Origin');
const Walk = await load('Features.Check.Strategy.ReadBack.Walk');
const { expressions } = await load('Features.Check.Generate.Static.Walk');
const { Binary, Times } = await load('Domain.Arithmetic');
const { Just } = await load('Data.Maybe');

test('the generator\'s checked tree of `x * 2` holds Binary Times',
  async () => {
    const node = await generatedTimes(load);
    assert.equal(operatorOf(node), 'Times');
    assert.equal(node.value0.value1.value0.node.constructor.name, 'Local');
    assert.equal(node.value0.value2.value0.node.constructor.name,
      'Integer');
  });

const expr = node => new Checked.Expr({ ty: null, span: null, node });
const left = expr(new Checked.Local(0));
const right = expr(new Checked.Integer(2));
const product = expr(new Checked.Arith(new Binary(Times.value, left,
  right)));
const named = text => new Origin.Named(text);
const found = steps => {
  const result = Walk.nodeAt(new Walk.AtExpr(product))(steps.map(named));
  return result instanceof Just ? result.value0.value0 : undefined;
};

test('the read-back reaches `*`\'s operands at Mul/left and Mul/right',
  () => {
    assert.equal(found(['Mul', 'left']), left);
    assert.equal(found(['Mul', 'right']), right);
    assert.equal(found(['Add', 'left']), undefined);
    assert.equal(found(['Sub', 'right']), undefined);
    assert.equal(found(['Mul', 'middle']), undefined);
  });

test('the static walk labels `*`\'s operands Mul', () => {
  const decl = resolved(timesSource).functions.find(found =>
    found.name === 'f');
  const body = Origin.Path({ root: Origin.InBody.value, steps: [] });
  const walked = expressions(body)(decl.body).map(pair =>
    pair.value0.steps.map(step => step.value0));
  assert.deepEqual(walked, [[], ['Mul', 'left'], ['Mul', 'right']]);
});
