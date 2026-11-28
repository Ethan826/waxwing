// D001 plan, Task 4: the JavaScript mirrors that read `Arith`, on `*`, as
// test/int-minus-mirrors.test.mjs does for `-`. The translator records E7
// for `x * 2` at the step `Mul` with the generator's entries
// (recorder-rules.md E7), the census walk visits both operands, and the
// elaboration mirror names the step `Mul` and refuses a resolved and a
// checked tree that hold different operators.
import test from 'node:test';
import assert from 'node:assert/strict';
import { generated, load, resolved, ruleEntries }
  from './r0-generate-support.mjs';
import { translated, typeAt } from './r0-translator-support.mjs';
import { expressionsOf } from './r0-census-walk.mjs';
import { sitesOf } from './r0-elab-walk.mjs';
import { timesSource } from './int-times-generated.mjs';

const R = await load('Domain.Resolved');
const Checked = await load('Domain.Checked.Internal');
const { Binary, Minus, Plus, Times } = await load('Domain.Arithmetic');

test('the translator records E7 for `x * 2` as the generator does',
  () => {
    const mine = translated(timesSource).f;
    const theirs = generated(timesSource).problem;
    const entries = ruleEntries(mine, 'E7');
    assert.equal(entries.length, 2);
    assert.deepEqual(entries.map(entry => entry[1]),
      [['body'], ['body']]);
    assert.deepEqual(entries, ruleEntries(theirs, 'E7'));
    for (const side of ['left', 'right'])
      assert.deepEqual(typeAt(mine, `body:Mul/${side}`), { base: 'Int' });
    assert.throws(() => typeAt(mine, 'body:Add/left'), /in types/);
    assert.throws(() => typeAt(mine, 'body:Sub/left'), /in types/);
  });

test('the census walk visits both operands of a `*`', () => {
  const decl = resolved(timesSource).functions.find(found =>
    found.name === 'f');
  const visited = expressionsOf(decl.body);
  assert.equal(visited.length, 3);
  assert.ok(visited[0] instanceof R.Arith);
  assert.equal(visited[0].value1.value0, Times.value);
  assert.ok(visited.includes(visited[0].value1.value1), 'left operand');
  assert.ok(visited.includes(visited[0].value1.value2), 'right operand');
});

// Hand-built trees: the elaboration mirror reads only constructor
// names, a checked node's `ty` and `node`, and the operands.
const resolvedOf = operator => ({ body: new R.Arith(null,
  new Binary(operator.value, new R.Local(null, 0),
    new R.Integer(null, 2))) });
const checkedExpr = node => new Checked.Expr({ ty: 'τ', span: null, node });
const checkedOf = operator => ({ body: checkedExpr(new Checked.Arith(
  new Binary(operator.value, checkedExpr(new Checked.Local(0)),
    checkedExpr(new Checked.Integer(2))))) });
const keysOf = sites => sites.map(site => JSON.parse(site.key));

test('the elaboration mirror names `*`\'s operands at Mul', () => {
  assert.deepEqual(keysOf(sitesOf(resolvedOf(Times), checkedOf(Times))), [
    ['NodeType', ['InBody']],
    ['NodeType', ['InBody', 'Mul', 'left']],
    ['NodeType', ['InBody', 'Mul', 'right']]]);
});

test('the elaboration mirror refuses `*` beside `+` or `-`', () => {
  for (const [other, otherName] of [[Plus, 'Plus'], [Minus, 'Minus']]) {
    assert.throws(() => sitesOf(resolvedOf(Times), checkedOf(other)),
      new RegExp(`no arm for Times \\(checked: ${otherName}\\)`));
    assert.throws(() => sitesOf(resolvedOf(other), checkedOf(Times)),
      new RegExp(`no arm for ${otherName} \\(checked: Times\\)`));
  }
});
