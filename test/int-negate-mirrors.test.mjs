// D001 plan, Task 5: the JavaScript mirrors that read `Arith`, on unary
// minus, as test/int-times-mirrors.test.mjs does for `*`. The translator
// records E7's `Neg` entry for `-x` with the generator's entries
// (recorder-rules.md E7, `Neg e`), the census walk visits the operand,
// the path resolver reads `Neg/operand`, and the elaboration mirror names
// the step `Neg` and refuses a `Negate` paired with a `Binary`.
import test from 'node:test';
import assert from 'node:assert/strict';
import { generated, load, resolved, ruleEntries }
  from './r0-generate-support.mjs';
import { translated, typeAt } from './r0-translator-support.mjs';
import { expressionsOf } from './r0-census-walk.mjs';
import { sitesOf } from './r0-elab-walk.mjs';
import { nodeAt, nodesOf } from './r0-generate-paths.mjs';
import { negateSource } from './int-negate-generated.mjs';

const R = await load('Domain.Resolved');
const Checked = await load('Domain.Checked.Internal');
const { Binary, Minus, Negate, Plus, Times } =
  await load('Domain.Arithmetic');

const declOf = source => resolved(source).functions.find(found =>
  found.name === 'f');

test('the translator records E7 for `-x` as the generator does', () => {
  const mine = translated(negateSource).f;
  const theirs = generated(negateSource).problem;
  const entries = ruleEntries(mine, 'E7');
  assert.equal(entries.length, 1);
  assert.deepEqual(entries.map(entry => entry[1]), [['body']]);
  assert.deepEqual(entries, ruleEntries(theirs, 'E7'));
  assert.deepEqual(typeAt(mine, 'body:Neg/operand'), { base: 'Int' });
  assert.throws(() => typeAt(mine, 'body:Neg/left'), /in types/);
  assert.throws(() => typeAt(mine, 'body:Sub/left'), /in types/);
});

test('the census walk visits the operand of a unary minus', () => {
  const visited = expressionsOf(declOf(negateSource).body);
  assert.equal(visited.length, 2);
  assert.ok(visited[0] instanceof R.Arith);
  assert.ok(visited[0].value1 instanceof Negate);
  assert.ok(visited.includes(visited[0].value1.value0), 'the operand');
});

test('the path resolver reads unary minus\'s operand at Neg/operand',
  () => {
    const decl = declOf(negateSource);
    assert.equal(nodeAt(decl, ['Neg', 'operand']), decl.body.value1.value0);
    assert.deepEqual(nodesOf(decl.body).map(found => found.steps),
      [[], ['Neg', 'operand']]);
    assert.throws(() => nodeAt(decl, ['Neg', 'left']), /Neg has no left/);
  });

// Hand-built trees: the elaboration mirror reads only constructor
// names, a checked node's `ty` and `node`, and the operands.
const checkedExpr = node => new Checked.Expr({ ty: 'τ', span: null, node });
const resolvedNegate = { body: new R.Arith(null,
  new Negate(new R.Local(null, 0))) };
const checkedNegate = { body: checkedExpr(new Checked.Arith(
  new Negate(checkedExpr(new Checked.Local(0))))) };
const resolvedOf = operator => ({ body: new R.Arith(null,
  new Binary(operator.value, new R.Local(null, 0),
    new R.Integer(null, 2))) });
const checkedOf = operator => ({ body: checkedExpr(new Checked.Arith(
  new Binary(operator.value, checkedExpr(new Checked.Local(0)),
    checkedExpr(new Checked.Integer(2))))) });
const keysOf = sites => sites.map(site => JSON.parse(site.key));

test('the elaboration mirror names unary minus\'s operand at Neg', () => {
  assert.deepEqual(keysOf(sitesOf(resolvedNegate, checkedNegate)), [
    ['NodeType', ['InBody']],
    ['NodeType', ['InBody', 'Neg', 'operand']]]);
});

test('the elaboration mirror refuses `Negate` beside a `Binary`', () => {
  for (const [other, otherName] of [[Plus, 'Plus'], [Minus, 'Minus'],
    [Times, 'Times']]) {
    assert.throws(() => sitesOf(resolvedNegate, checkedOf(other)),
      new RegExp(`no arm for Negate \\(checked: ${otherName}\\)`));
    assert.throws(() => sitesOf(resolvedOf(other), checkedNegate),
      new RegExp(`no arm for ${otherName} \\(checked: Negate\\)`));
  }
});
