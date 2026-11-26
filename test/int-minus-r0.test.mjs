// D001 plan, Task 3: `-` through the R0 sites. No resolving corpus
// program uses `-`, so the corpus-wide R0 checks never reach `Minus`;
// these do. Generation builds the operator written (not `+`), and the
// read-back and the static walk name its operands at the step `Sub`
// (recorder-rules.md E7), as generation records them.
import test from 'node:test';
import assert from 'node:assert/strict';
import { load, resolved } from './r0-generate-support.mjs';
import { generatedMinus, minusSource, operatorOf }
  from './int-minus-generated.mjs';

const Checked = await load('Domain.Checked.Internal');
const Origin = await load('Domain.Recorded.Origin');
const Walk = await load('Features.Check.Strategy.ReadBack.Walk');
const { expressions } = await load('Features.Check.Generate.Static.Walk');
const { Binary, Minus } = await load('Domain.Arithmetic');
const { Just } = await load('Data.Maybe');

test('the generator\'s checked tree of `x - 1` holds Binary Minus',
  async () => {
    const node = await generatedMinus(load);
    assert.equal(operatorOf(node), 'Minus');
    assert.equal(node.value0.value1.value0.node.constructor.name, 'Local');
    assert.equal(node.value0.value2.value0.node.constructor.name,
      'Integer');
  });

const expr = node => new Checked.Expr({ ty: null, span: null, node });
const left = expr(new Checked.Local(0));
const right = expr(new Checked.Integer(1));
const difference = expr(new Checked.Arith(new Binary(Minus.value, left,
  right)));
const named = text => new Origin.Named(text);
const found = steps => {
  const result = Walk.nodeAt(new Walk.AtExpr(difference))(steps.map(named));
  return result instanceof Just ? result.value0.value0 : undefined;
};

test('the read-back reaches `-`\'s operands at Sub/left and Sub/right',
  () => {
    assert.equal(found(['Sub', 'left']), left);
    assert.equal(found(['Sub', 'right']), right);
    assert.equal(found(['Add', 'left']), undefined);
    assert.equal(found(['Sub', 'middle']), undefined);
  });

test('the static walk labels `-`\'s operands Sub', () => {
  const decl = resolved(minusSource).functions.find(found =>
    found.name === 'f');
  const body = Origin.Path({ root: Origin.InBody.value, steps: [] });
  const walked = expressions(body)(decl.body).map(pair =>
    pair.value0.steps.map(step => step.value0));
  assert.deepEqual(walked, [[], ['Sub', 'left'], ['Sub', 'right']]);
});
