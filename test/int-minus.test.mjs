// Binary `-` on Int (D001 plan, Task 3; design docs/plans/2026-10-23-int-
// arithmetic-design.md, sections 2-4): it wraps at int32 as `+` does,
// shares `+`'s level and groups left, evaluates its operands left then
// right, and a `-` after an operand is binary. Runs are built once (T001).
import test from 'node:test';
import assert from 'node:assert/strict';
import { checked, rejected, rejectedAt } from './support.mjs';
import { runGoBatch } from './go-batch.mjs';

const main = (type, body) => `fn main(): ${type} = ${body};`;
const noisy = 'fn p(n: Int): Int with Console = { Console.print(n); n }; ';
const log = 'effect Log { fn log(n: Int): Unit; }; ';
const install = 'let h = handler Log { log(n) => () }; ';
const sub = 'fn sub(a: Int, b: Int): Int = a - b; ';

// [body of an Int main, what it prints]
const printed = [
  ['7 - 10', '-3'],
  ['10 - 3 - 2', '5'],
  ['10 - 2 + 3', '11'],
  ['1 + 2 - 3', '0'],
  ['5 -1', '4'],
  ['5-1', '4'],
  ['5 - -1', '6'],
  ['5 --1', '6'],
  ['-2147483648 - 1', '2147483647'],
  ['(0 - 2147483647) - 2', '2147483647'],
  ['2147483647 - -1', '-2147483648'],
  ['10 - (3 - 2)', '9']
];
const cases = [
  ...printed.map(([body]) => [body, main('Int', body)]),
  ['parameters wrap', sub + main('Int', 'sub(-2147483648, 1)')],
  ['order', noisy + 'fn main(): Unit with Console = '
    + 'Console.print(p(1) - p(2));'],
  ['in a lambda', main('Int', '{ let f = fn(x: Int) => x - 1; f(3) }')],
  ['in a handled body', log + `fn main(): Int = { ${install}`
    + 'with h { 3 - 1 } };'],
  ['with h { -1 }', log + `fn main(): Int = { ${install}with h { -1 } };`]
];
const batch = runGoBatch(import.meta.url, cases);

for (const [body, expected] of printed)
  test(`${body} prints ${expected}`, () =>
    assert.equal(batch.run(body), `${expected}\n`));

test('parameters keep Go from folding: INT_MIN - 1 wraps', () =>
  assert.equal(batch.run('parameters wrap'), '2147483647\n'));

test('operands evaluate left then right', () =>
  assert.equal(batch.run('order'), '1\n2\n-1\n'));

test('`-` inside a lambda and a handled body', () => {
  assert.equal(batch.run('in a lambda'), '2\n');
  assert.equal(batch.run('in a handled body'), '2\n');
});

test('the `with h -1` migration: a block body', () =>
  assert.equal(batch.run('with h { -1 }'), '-1\n'));

const helper = 'func waxwingSub(a int32, b int32) int32 { return a - b }';

test('waxwingSub is emitted only when the program uses `-`', () => {
  for (const body of ['1 + 2', '-1', '{ let f = fn(x: Int) => x + 1; f(3) }'])
    assert.ok(!checked(main('Int', body)).includes('waxwingSub'), body);
  for (const [name, source] of cases.slice(printed.length))
    if (name !== 'with h { -1 }')
      assert.ok(checked(source).includes(helper), name);
  assert.ok(!checked(cases.at(-1)[1]).includes('waxwingSub'));
  const go = checked(main('Int', '7 - 10'));
  assert.equal(go.split(helper).length, 2, 'the helper once');
  assert.ok(go.includes('waxwingSub(int32(7), int32(10))'), 'the call');
});

test('a non-Int operand is a type error at it, the left one first', () => {
  const rightSide = rejectedAt(main('Int', '1 - true'), 'E_TYPE', 'true');
  assert.equal(rightSide.message, 'Expected Int, found Bool');
  const leftSide = rejectedAt(main('Int', 'true - 1'), 'E_TYPE', 'true');
  assert.equal(leftSide.message, 'Expected Int, found Bool');
});

test('1 - 2 ++ "x" is (1 - 2) ++ "x", an Int on the left', () => {
  const source = main('Text', '1 - 2 ++ "x"');
  const diagnostic = rejectedAt(source, 'E_TYPE', '1 - 2');
  assert.equal(diagnostic.message, 'Expected Text, found Int');
});

test('`(1) - 2` spans from the 1, as `+` does', () => {
  const source = main('Text', '(1) - 2 ++ "x"');
  rejectedAt(source, 'E_TYPE', '1) - 2');
});

// Design §4, accepted 2026-10-24: `with h -1` now reads `h - 1` as the
// handler, so the body is missing; `with h (-1)` reads `h(-1)` as the
// handler, as `with h (x)` already did. `with h { -1 }` is the migration.
test('`with h -1` and `with h (-1)` are E_SYNTAX at the missing body',
  () => {
    for (const written of ['with h -1', 'with h (-1)']) {
      const source = log + `fn main(): Int = { ${install}${written} };`;
      const diagnostic = rejectedAt(source, 'E_SYNTAX', '}', 2);
      assert.equal(diagnostic.message, 'Expected an expression', written);
    }
  });

test('a `-` with no right operand is E_SYNTAX', () =>
  assert.equal(rejected(main('Int', '5 -'), 'E_SYNTAX').message,
    'Expected an expression'));
