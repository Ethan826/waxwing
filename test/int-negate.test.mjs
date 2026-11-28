// Unary minus on Int (D001 plan, Task 5; design docs/plans/2026-10-23-int-
// arithmetic-design.md, sections 2-4): `-a` wraps at int32, so
// `-(-2147483648)` is INT_MIN; it binds tighter than `*` and looser than
// a postfix operation; where an operand is expected, `-` before digits
// stays one literal. Runs are built once (T001).
import test from 'node:test';
import assert from 'node:assert/strict';
import { checked, rejectedAt } from './support.mjs';
import { runGoBatch } from './go-batch.mjs';

const main = (type, body) => `fn main(): ${type} = ${body};`;
const noisy = 'fn p(n: Int): Int with Console = { Console.print(n); n }; ';
const log = 'effect Log { fn log(n: Int): Unit; }; ';
const install = 'let h = handler Log { log(n) => () }; ';
const neg = 'fn neg(a: Int): Int = -a; ';
// `g` applied to 5, its body over the parameter `x`.
const atFive = body => 'fn f(x: Int): Int = x; '
  + `fn g(x: Int): Int = ${body}; fn main(): Int = g(5);`;

// [main's result type, its body, what it prints]
const printed = [
  ['Int', '-(1 + 2)', '-3'],
  ['Int', '-2 - 3', '-5'],
  ['Int', '- -7', '7'],
  ['Int', '--7', '7'],
  ['Int', '--2147483648', '-2147483648'],
  ['Int', '-(-2147483648)', '-2147483648'],
  ['Int', '-2147483648', '-2147483648'],
  ['Int', '- 2147483648', '-2147483648'],
  ['Int', '-(2147483647)', '-2147483647'],
  ['Int', '-(0)', '0'],
  ['Int', '3 - -(4)', '7'],
  ['Int', '2 * -(3)', '-6'],
  ['Bool', '-(1) < 0', 'true']
];
// [g's body, what g(5) prints]
const overX = [
  ['-x + 1', '-4'],
  ['-f(x)', '-5'],
  ['-x * x', '-25'],
  ['x * -x', '-25'],
  ['-(x + 1)', '-6'],
  ['- x', '-5'],
  ['- - x', '5'],
  ['1 - -x', '6']
];
const cases = [
  ...printed.map(([type, body]) => [body, main(type, body)]),
  ...overX.map(([body]) => [`x: ${body}`, atFive(body)]),
  ['field', main('Int', '{ let p = { a: 5 }; -p.a }')],
  ['parameters wrap', neg + main('Int', 'neg(-2147483648)')],
  ['parameters', neg + main('Int', 'neg(7)')],
  ['order', noisy + 'fn main(): Unit with Console = '
    + 'Console.print(-p(1) * p(2));'],
  ['in a lambda', main('Int', '{ let f = fn(x: Int) => -x; f(3) }')],
  ['in a handled body', log + `fn main(): Int = { ${install}`
    + 'with h { -(3) } };']
];
const batch = runGoBatch(import.meta.url, cases);

for (const [, body, expected] of printed)
  test(`${body} prints ${expected}`, () =>
    assert.equal(batch.run(body), `${expected}\n`));

for (const [body, expected] of overX)
  test(`with x = 5, ${body} prints ${expected}`, () =>
    assert.equal(batch.run(`x: ${body}`), `${expected}\n`));

test('a postfix operation binds tighter: -p.a is -(p.a)', () =>
  assert.equal(batch.run('field'), '-5\n'));

test('parameters keep Go from folding: -INT_MIN wraps at run time', () => {
  assert.equal(batch.run('parameters wrap'), '-2147483648\n');
  assert.equal(batch.run('parameters'), '-7\n');
});

test('the operand evaluates before the other operand of `*`', () =>
  assert.equal(batch.run('order'), '1\n2\n-2\n'));

test('unary minus inside a lambda and a handled body', () => {
  assert.equal(batch.run('in a lambda'), '-3\n');
  assert.equal(batch.run('in a handled body'), '-3\n');
});

const helper = 'func waxwingNeg(a int32) int32 { return -a }';

test('waxwingNeg is emitted only when the program negates', () => {
  for (const body of ['1 + 2', '7 - 10', '-1', '-2147483648',
    '- 2147483648', '5 --1', '2 * -3', '-2 - 3'])
    assert.ok(!checked(main('Int', body)).includes('waxwingNeg'), body);
  for (const [name, source] of cases.filter(([name]) =>
    !['-2147483648', '- 2147483648', '-2 - 3'].includes(name)))
    assert.ok(checked(source).includes(helper), name);
  const go = checked(main('Int', '-(5)'));
  assert.equal(go.split(helper).length, 2, 'the helper once');
  assert.ok(go.includes('waxwingNeg(int32(5))'), 'the call');
  assert.ok(!go.includes('waxwingSub'), 'no `-` helper');
  assert.ok(!go.includes('waxwingMul'), 'no `*` helper');
});

test('`-(2147483648)` is E_INTEGER at the literal: no folding', () =>
  rejectedAt(main('Int', '-(2147483648)'), 'E_INTEGER', '2147483648'));

test('a non-Int operand is a type error at the operand', () => {
  const found = rejectedAt(main('Int', '-true'), 'E_TYPE', 'true');
  assert.equal(found.message, 'Expected Int, found Bool');
  const inner = rejectedAt(main('Int', '-(1 < 2)'), 'E_TYPE', '1 < 2');
  assert.equal(inner.message, 'Expected Int, found Bool');
});

test('a `-` with no operand is E_SYNTAX at the `;`', () => {
  const found = rejectedAt(main('Int', '-'), 'E_SYNTAX', ';');
  assert.equal(found.message, 'Expected an expression');
});

test('patterns are unchanged: `-x` there is not a literal', () => {
  const source = main('Int', 'match 1 { -x => 1 }');
  const found = rejectedAt(source, 'E_SYNTAX', 'x');
  assert.equal(found.message, 'Expected digits after minus');
});

// The `++` operand is the whole negation, so the mismatch is reported at
// its span, from the `-` through the operand.
test('unary minus spans from its `-` to the end of its operand', () => {
  const head = 'fn f(x: Int): Int = x; '
    + 'fn h(x: Int, p: { a: Int }): Text = "a" ++ ';
  for (const body of ['-x', '- x', '-f(x)', '--x', '-p.a']) {
    const source = `${head}${body}; fn main(): Int = 0;`;
    const found = rejectedAt(source, 'E_TYPE', body);
    assert.equal(found.message, 'Expected Text, found Int', body);
  }
});
