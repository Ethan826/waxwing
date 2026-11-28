// Binary `*` on Int (D001 plan, Task 4; design docs/plans/2026-10-23-int-
// arithmetic-design.md, sections 2-4): it wraps at int32 as `+` and `-`
// do, binds tighter than them and groups left, evaluates its operands
// left then right, and `**` is two tokens. Runs are built once (T001).
import test from 'node:test';
import assert from 'node:assert/strict';
import { Right } from '../output/Data.Either/index.js';
import { lex } from '../output/Format.Lex/index.js';
import { checked, rejectedAt } from './support.mjs';
import { runGoBatch } from './go-batch.mjs';

const main = (type, body) => `fn main(): ${type} = ${body};`;
const noisy = 'fn p(n: Int): Int with Console = { Console.print(n); n }; ';
const log = 'effect Log { fn log(n: Int): Unit; }; ';
const install = 'let h = handler Log { log(n) => () }; ';
const mul = 'fn mul(a: Int, b: Int): Int = a * b; ';

// [main's result type, its body, what it prints]
const printed = [
  ['Int', '2 + 3 * 4', '14'],
  ['Int', '2 * 3 + 4', '10'],
  ['Int', '2 * 3 * 4', '24'],
  ['Int', '10 - 2 * 3', '4'],
  ['Int', '100 - 3 * 4 - 5', '83'],
  ['Int', '(2 + 3) * 4', '20'],
  ['Int', '7 * -1', '-7'],
  ['Int', '65536 * 65536', '0'],
  ['Int', '-2147483648 * -1', '-2147483648'],
  ['Int', '2147483647 * 2', '-2'],
  ['Bool', '(1 < 2 * 3) == true', 'true'],
  ['Bool', '2 * 3 < 7', 'true'],
  ['Bool', '1 + 2 * 3 == 7', 'true']
];
const cases = [
  ...printed.map(([type, body]) => [body, main(type, body)]),
  ['parameters wrap', mul + main('Int', 'mul(65536, 65536)')],
  ['parameters at INT_MIN', mul + main('Int', 'mul(-2147483648, -1)')],
  ['order', noisy + 'fn main(): Unit with Console = '
    + 'Console.print(p(1) - p(2) * p(3));'],
  ['in a lambda', main('Int', '{ let f = fn(x: Int) => x * 3; f(3) }')],
  ['in a handled body', log + `fn main(): Int = { ${install}`
    + 'with h { 3 * 2 } };']
];
const batch = runGoBatch(import.meta.url, cases);

for (const [, body, expected] of printed)
  test(`${body} prints ${expected}`, () =>
    assert.equal(batch.run(body), `${expected}\n`));

test('parameters keep Go from folding: `*` wraps at run time', () => {
  assert.equal(batch.run('parameters wrap'), '0\n');
  assert.equal(batch.run('parameters at INT_MIN'), '-2147483648\n');
});

test('operands evaluate left then right, across levels', () =>
  assert.equal(batch.run('order'), '1\n2\n3\n-5\n'));

test('`*` inside a lambda and a handled body', () => {
  assert.equal(batch.run('in a lambda'), '9\n');
  assert.equal(batch.run('in a handled body'), '6\n');
});

const helper = 'func waxwingMul(a int32, b int32) int32 { return a * b }';

test('waxwingMul is emitted only when the program uses `*`', () => {
  for (const body of ['1 + 2', '7 - 10', '-1',
    '{ let f = fn(x: Int) => x + 1; f(3) }'])
    assert.ok(!checked(main('Int', body)).includes('waxwingMul'), body);
  for (const [name, source] of cases)
    assert.ok(checked(source).includes(helper), name);
  const go = checked(main('Int', '2 * 3'));
  assert.equal(go.split(helper).length, 2, 'the helper once');
  assert.ok(go.includes('waxwingMul(int32(2), int32(3))'), 'the call');
  assert.ok(!go.includes('waxwingSub'), 'no `-` helper');
});

test('`**` lexes as two `*` tokens; `*` beside `-` and `=`', () => {
  const tokens = source => {
    const result = lex(source);
    assert.ok(result instanceof Right, source);
    return result.value0.map(token => token.text);
  };
  assert.deepEqual(tokens('2 ** 3'), ['2', '*', '*', '3']);
  assert.deepEqual(tokens('2**3'), ['2', '*', '*', '3']);
  assert.deepEqual(tokens('x*-1'), ['x', '*', '-', '1']);
  assert.deepEqual(tokens('a=*b'), ['a', '=', '*', 'b']);
});

test('`2 ** 3` is E_SYNTAX at the second `*`', () => {
  const diagnostic = rejectedAt(main('Int', '2 ** 3'), 'E_SYNTAX', '*', 1);
  assert.equal(diagnostic.message, 'Expected an expression');
});

test('a `*` with no right operand is E_SYNTAX at the `;`', () => {
  const diagnostic = rejectedAt(main('Int', '2 *'), 'E_SYNTAX', ';');
  assert.equal(diagnostic.message, 'Expected an expression');
});

test('a non-Int operand is a type error at it, the left one first', () => {
  const rightSide = rejectedAt(main('Int', '1 * true'), 'E_TYPE', 'true');
  assert.equal(rightSide.message, 'Expected Int, found Bool');
  const leftSide = rejectedAt(main('Int', 'true * 1'), 'E_TYPE', 'true');
  assert.equal(leftSide.message, 'Expected Int, found Bool');
});

test('an out-of-range literal operand is E_INTEGER at the literal', () =>
  rejectedAt(main('Int', '2147483648 * 1'), 'E_INTEGER', '2147483648'));

// `*` binds tighter than `++` too: `"x" ++ 2 * 3` is `"x" ++ (2 * 3)`, so
// the Int is the whole product; the other grouping would fail at `2`.
test('`*` binds tighter than `++`, and spans from its left operand', () => {
  const tighter = rejectedAt(main('Text', '"x" ++ 2 * 3'), 'E_TYPE',
    '2 * 3');
  assert.equal(tighter.message, 'Expected Text, found Int');
  rejectedAt(main('Text', '(1) * 2 ++ "x"'), 'E_TYPE', '1) * 2');
});
