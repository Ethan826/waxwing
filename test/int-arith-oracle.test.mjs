// Int arithmetic against the independent BigInt model of
// test/int-arith-oracle.mjs, through the Go backend (D001 plan, Task 2).
// Each tree is compiled twice, fully parenthesized and with minimal
// parentheses; parameter cases keep the operands out of Go's constant
// folding. The printed value checks the operation. For `+` alone it
// cannot establish the parser's grouping: int32 addition is associative,
// so every grouping prints the same value (dossier §18.87). With `-`
// (Task 3) a minimal rendering drops the parentheses of a left-nested
// `-` and keeps those of a right-nested one, so a wrong grouping of a
// chain holding `-` changes the value in general; an unparenthesized `+`
// chain's grouping is still not pinned structurally here. With `*`
// (Task 4) a minimal rendering also drops the parentheses of a `*`
// beneath `+` or `-`, so a wrong precedence changes the value in general.
// Unary `-` (Task 5) is drawn below the root only; it is written `-(n)`
// over a literal, so it stays a negation and reaches `-(-2147483648)`.
import assert from 'node:assert/strict';
import test from 'node:test';
import { runGoBatch } from './go-batch.mjs';
import {
  binary, boundary, evaluate, generate, leaf, negate, parameter, random,
  render, unaryMinus, wraps
} from './int-arith-oracle.mjs';

const ops = ['+', '-', '*', unaryMinus];
const seed = 1;
const literalCount = 200;
const parameterCount = 50;
const parameterSeed = 2;
const names = ['a', 'b', 'c'];
// At least this many trees must wrap somewhere, or the run says little
// about overflow (a guard against a generator drifting into small values).
const minimumWrapping = 50;

const literalTrees = generate(seed, literalCount, ops);
const choose = random(parameterSeed);
const parameterLeaf = stream => parameter(stream.pick(names));
const parameterTrees = generate(parameterSeed, parameterCount, ops,
  parameterLeaf).map(tree => ({ tree,
  env: Object.fromEntries(names.map(name => [name, choose.pick(boundary)]))
}));

const literalProgram = (tree, minimal) =>
  `fn main(): Int = ${render(tree, { minimal })};`;
const parameterProgram = ({ tree, env }) =>
  `fn g(a: Int, b: Int, c: Int): Int = ${render(tree)}; `
  + `fn main(): Int = g(${names.map(name => env[name]).join(', ')});`;

const cases = [
  ...literalTrees.map((tree, index) =>
    [`full ${index}`, literalProgram(tree, false)]),
  ...literalTrees.map((tree, index) =>
    [`minimal ${index}`, literalProgram(tree, true)]),
  ...parameterTrees.map((entry, index) =>
    [`parameter ${index}`, parameterProgram(entry)])
];
const batch = runGoBatch(import.meta.url, cases);
const sourceOf = new Map(cases);

const holdsNegation = tree => tree.kind === 'unary'
  || (tree.kind === 'binary'
    && (holdsNegation(tree.left) || holdsNegation(tree.right)));

const agrees = (name, expected) => assert.equal(batch.run(name),
  `${expected}\n`, `${name}: ${sourceOf.get(name)}`);

test('the model wraps at the int32 bounds', () => {
  const sum = (left, right) => evaluate(binary('+', leaf(left), leaf(right)));
  assert.equal(sum(2147483647, 1), -2147483648n);
  assert.equal(sum(-2147483648, -1), 2147483647n);
  assert.equal(sum(-2147483648, -2147483648), 0n);
  assert.equal(sum(2147483647, 2147483647), -2n);
  assert.equal(sum(1073741824, 1073741824), -2147483648n);
  assert.equal(sum(-1, 1), 0n);
});

test('the model wraps `-` at the int32 bounds', () => {
  const difference = (left, right) =>
    evaluate(binary('-', leaf(left), leaf(right)));
  assert.equal(difference(-2147483648, 1), 2147483647n);
  assert.equal(difference(2147483647, -1), -2147483648n);
  assert.equal(difference(0, -2147483648), -2147483648n);
  assert.equal(difference(-1, 2147483647), -2147483648n);
  assert.equal(difference(7, 10), -3n);
});

test('the renderings keep only the parentheses `-` needs', () => {
  const tree = binary('-', binary('-', leaf(1), leaf(2)),
    binary('-', leaf(3), leaf(-4)));
  assert.equal(render(tree), '(1 - 2) - (3 - -4)');
  assert.equal(render(tree, { minimal: true }), '1 - 2 - (3 - -4)');
  const mixed = binary('-', leaf(1), binary('+', leaf(2), leaf(3)));
  assert.equal(render(mixed, { minimal: true }), '1 - (2 + 3)');
  assert.equal(evaluate(mixed), -4n);
});

test('the model wraps `*` at the int32 bounds', () => {
  const product = (left, right) =>
    evaluate(binary('*', leaf(left), leaf(right)));
  assert.equal(product(65536, 65536), 0n);
  assert.equal(product(-2147483648, -1), -2147483648n);
  assert.equal(product(2147483647, 2), -2n);
  assert.equal(product(2147483647, 2147483647), 1n);
  assert.equal(product(-7, 6), -42n);
});

test('the renderings keep only the parentheses `*` needs', () => {
  const tree = binary('*', binary('+', leaf(2), leaf(3)),
    binary('*', leaf(4), leaf(-5)));
  assert.equal(render(tree), '(2 + 3) * (4 * -5)');
  assert.equal(render(tree, { minimal: true }), '(2 + 3) * (4 * -5)');
  const beneath = binary('-', binary('*', leaf(2), leaf(3)),
    binary('*', leaf(4), leaf(5)));
  assert.equal(render(beneath, { minimal: true }), '2 * 3 - 4 * 5');
  assert.equal(evaluate(beneath), -14n);
});

test('the model wraps unary `-` at the int32 bounds', () => {
  const negation = value => evaluate(negate(leaf(value)));
  assert.equal(negation(-2147483648), -2147483648n);
  assert.equal(negation(2147483647), -2147483647n);
  assert.equal(negation(0), 0n);
  assert.equal(negation(-7), 7n);
  assert.ok(wraps(negate(leaf(-2147483648))));
  assert.ok(!wraps(negate(leaf(2147483647))));
  assert.equal(evaluate(negate(negate(parameter('a'))), { a: 5 }), 5n);
});

// `-(n)`, never `-n`, which would fold into one literal (design 4).
test('the renderings write unary `-` so that it stays a negation', () => {
  const both = (tree, text) => {
    assert.equal(render(tree), text);
    assert.equal(render(tree, { minimal: true }), text);
  };
  both(binary('-', leaf(1), negate(leaf(-4))), '1 - -(-4)');
  both(binary('-', leaf(3), leaf(-4)), '3 - -4');
  both(binary('*', negate(parameter('a')), leaf(2)), '-a * 2');
  both(negate(negate(leaf(-2147483648))), '--(-2147483648)');
  both(negate(binary('*', leaf(2), leaf(3))), '-(2 * 3)');
  assert.equal(render(binary('+', leaf(1), negate(binary('+', leaf(2),
    binary('+', leaf(3), leaf(4)))))), '1 + -(2 + (3 + 4))');
  assert.equal(render(binary('+', leaf(1), negate(binary('+', leaf(2),
    binary('+', leaf(3), leaf(4))))), { minimal: true }),
  '1 + -(2 + (3 + 4))');
});

test('the renderings keep only the parentheses `+` needs', () => {
  const tree = binary('+', binary('+', leaf(1), leaf(2)),
    binary('+', leaf(3), leaf(-4)));
  assert.equal(render(tree), '(1 + 2) + (3 + -4)');
  assert.equal(render(tree, { minimal: true }), '1 + 2 + (3 + -4)');
});

test('the generated trees exercise wrapping and the boundary', () => {
  const wrapping = literalTrees.filter(tree => wraps(tree)).length
    + parameterTrees.filter(({ tree, env }) => wraps(tree, env)).length;
  assert.ok(wrapping >= minimumWrapping, `only ${wrapping} trees wrap`);
  assert.ok(literalTrees.every(tree => tree.kind === 'binary'));
  assert.ok(literalTrees.some(holdsNegation), 'no literal tree negates');
  assert.ok(parameterTrees.some(({ tree }) => holdsNegation(tree)),
    'no parameter tree negates');
});

test(`${literalCount} literal trees, in both renderings, print the model's `
  + 'value after Go execution', () => {
  literalTrees.forEach((tree, index) => {
    agrees(`full ${index}`, evaluate(tree));
    agrees(`minimal ${index}`, evaluate(tree));
  });
});

test(`${parameterCount} trees over parameters bound to boundary values `
  + "print the model's value after Go execution", () => {
  parameterTrees.forEach(({ tree, env }, index) => {
    agrees(`parameter ${index}`, evaluate(tree, env));
  });
});
