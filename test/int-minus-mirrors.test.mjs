// D001 plan, Task 3: the three JavaScript mirrors that read `Arith`,
// on `-`. No resolving corpus program uses `-`, so the corpus-wide
// checks (RT1, the census, the elaboration positions) never hand them a
// `Minus`; these do. The translator records E7 for `x - 1` at the step
// `Sub` with the generator's entries (recorder-rules.md E7), the census
// walk visits both operands, and the elaboration mirror names the step
// `Sub` and refuses a resolved and a checked tree that hold different
// operators.
import test from 'node:test';
import assert from 'node:assert/strict';
import { generated, load, resolved, ruleEntries }
  from './r0-generate-support.mjs';
import { translated, typeAt } from './r0-translator-support.mjs';
import { expressionsOf } from './r0-census-walk.mjs';
import { sitesOf } from './r0-elab-walk.mjs';
import { minusSource } from './int-minus-generated.mjs';

const R = await load('Domain.Resolved');
const Checked = await load('Domain.Checked.Internal');
const { Binary, Minus, Plus } = await load('Domain.Arithmetic');

test('the translator records E7 for `x - 1` as the generator does',
  () => {
    const mine = translated(minusSource).f;
    const theirs = generated(minusSource).problem;
    const entries = ruleEntries(mine, 'E7');
    assert.equal(entries.length, 2);
    assert.deepEqual(entries.map(entry => entry[1]),
      [['body'], ['body']]);
    assert.deepEqual(entries, ruleEntries(theirs, 'E7'));
    for (const side of ['left', 'right'])
      assert.deepEqual(typeAt(mine, `body:Sub/${side}`), { base: 'Int' });
    assert.throws(() => typeAt(mine, 'body:Add/left'), /in types/);
  });

test('the census walk visits both operands of a `-`', () => {
  const decl = resolved(minusSource).functions.find(found =>
    found.name === 'f');
  const visited = expressionsOf(decl.body);
  assert.equal(visited.length, 3);
  assert.ok(visited[0] instanceof R.Arith);
  assert.equal(visited[0].value1.value0, Minus.value);
  assert.ok(visited.includes(visited[0].value1.value1), 'left operand');
  assert.ok(visited.includes(visited[0].value1.value2), 'right operand');
});

// Hand-built trees: the elaboration mirror reads only constructor
// names, a checked node's `ty` and `node`, and the operands.
const resolvedOf = operator => ({ body: new R.Arith(null,
  new Binary(operator.value, new R.Local(null, 0),
    new R.Integer(null, 1))) });
const checkedExpr = node => new Checked.Expr({ ty: 'τ', span: null, node });
const checkedOf = operator => ({ body: checkedExpr(new Checked.Arith(
  new Binary(operator.value, checkedExpr(new Checked.Local(0)),
    checkedExpr(new Checked.Integer(1))))) });
const keysOf = sites => sites.map(site => JSON.parse(site.key));

test('the elaboration mirror names `-`\'s operands at Sub', () => {
  assert.deepEqual(keysOf(sitesOf(resolvedOf(Minus), checkedOf(Minus))), [
    ['NodeType', ['InBody']],
    ['NodeType', ['InBody', 'Sub', 'left']],
    ['NodeType', ['InBody', 'Sub', 'right']]]);
});

test('the elaboration mirror refuses operators that differ', () => {
  assert.throws(() => sitesOf(resolvedOf(Minus), checkedOf(Plus)),
    /no arm for Minus \(checked: Plus\)/);
  assert.throws(() => sitesOf(resolvedOf(Plus), checkedOf(Minus)),
    /no arm for Plus \(checked: Minus\)/);
});
