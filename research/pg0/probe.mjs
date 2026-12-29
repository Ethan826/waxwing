// P-G0 (docs/plans/2026-12-29-pg0-statements.md): what the compiled G0
// check says of hand-built problems that separate its statements from
// their neighbors. Each row gives the answer expected before the run; a
// different answer exits 1. The problems keep one generated problem's
// site table and replace its atoms, so they show what the check accepts,
// not what generation emits.
// usage: node research/pg0/probe.mjs
import { load } from '../../test/r0-generate-support.mjs';
import { stubsFrom } from '../../test/r0-stubs.mjs';
import { g0From } from '../../test/r0-g0-support.mjs';

const stubs = await stubsFrom(load);
const g0 = await g0From(load, stubs);
const { Atom, Map } = g0;
const { Tuple } = await load('Data.Tuple');
const Set = await load('Data.Set');
const { unfoldableArray } = await load('Data.Unfoldable');
const found = stubs.recorded.problem('type Box(a) = Box(a);'
  + ' fn f(p: { ...r }, q: a): Text = { let g = fn(y) => show(y); g(1) };'
  + ' fn main(): Int = 0;', 'f');

const int = new Atom.Base(Atom.IntBase.value);
const record = (labels, tails = []) => new Atom.Record(
  labels.map(label => new Tuple(label, int)), tails);
const [row] = found.rigidRow;
const [flex] = found.flexTy;
const [typeId] = Set.toUnfoldable(unfoldableArray)(found.holders.declared);
const box = argument => new Atom.App(new Atom.DataHead(typeId), [argument]);
const entry = (like, value) => ({ ...like, value });
const answer = (b, bq, bindings = []) => {
  const candidate = bindings.reduce((made, [key, image]) =>
    Map.insert(Atom.ordVar)(key)(image)(made), Map.empty);
  const result = g0.check({ ...found, d: [],
    b: b.map(value => entry(found.b[0], value)),
    bq: bq.map(value => entry(found.bq[0], value)) }, candidate);
  return result.constructor.name === 'Right' ? 'accepted'
    : result.value0.constructor.name;
};
const printable = ty => new Atom.Printable(ty);
const equal = ty => new Atom.Equal(ty, ty);
const twice = record(['a', 'a']);

const rows = [
  ['an equation between equal undefined records', 'Undefined',
    [equal(twice)], []],
  ['printable, a repeated label, no application', 'accepted',
    [], [printable(twice)]],
  ['printable, a repeated label inside an application', 'Undefined',
    [], [printable(box(twice))]],
  ['printable, a variable bound to a repeated label', 'accepted',
    [], [printable(new Atom.TVar(flex))], [[flex, twice]]],
  ['the same variable, also in an equation', 'Undefined',
    [equal(new Atom.TVar(flex))], [printable(new Atom.TVar(flex))],
    [[flex, twice]]],
  ['an unused binding to a repeated label', 'accepted', [], [],
    [[flex, twice]]],
  ['a rigid key', 'NotGeneric', [], [], [[row, record([])]]],
  ['a rigid row read as a type', 'accepted',
    [equal(new Atom.TVar(row))], []]
];
let wrong = 0;
for (const [name, expected, b, bq, bindings] of rows) {
  const got = answer(b, bq, bindings);
  if (got !== expected) wrong += 1;
  console.log(`${got === expected ? 'as expected' : 'UNEXPECTED'}: `
    + `${name}: ${got} (expected ${expected})`);
}
process.exitCode = wrong === 0 ? 0 : 1;
