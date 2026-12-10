import test from 'node:test';
import assert from 'node:assert/strict';
import { dirname, join } from 'node:path';
import { fileURLToPath, pathToFileURL } from 'node:url';
import { decodeType, decodeVar } from './r0-canonical-decode.mjs';
import { decoderOf } from './r0-canonical-decoder.mjs';
import { load } from './r0-generate-support.mjs';

// BACKLOG PIN004 (Waxwing-11 ruling 7): the canonical decoder reads the
// values of the build its caller gives it. A second build is simulated
// by loading the same compiled modules under another URL: each module
// loaded through it is a new instance, with classes of its own, as a
// regression probe's clone (`context.compilerPath`) has. Its values
// decode through `decoderOf(second)`; the decoder over this checkout's
// output/ (the module's own exports) refuses them, and the second
// decoder refuses this build's.
const root = join(dirname(fileURLToPath(import.meta.url)), '..');
const output = pathToFileURL(join(root, 'output')).href;
const second = name => import(`${output}/${name}/index.js?build=second`);

const Atom = await load('Domain.Recorded.Atom');
const Origin = await load('Domain.Recorded.Origin');
const Atom2 = await second('Domain.Recorded.Atom');
const Origin2 = await second('Domain.Recorded.Origin');

// `⟨Call/2, res⟩ : Int → a` in either build's classes (Path is a
// newtype: its record).
const valuesOf = (A, O) => {
  const path = { root: O.InBody.value,
    steps: [O.Named.create('Call'), O.Index.create(2)] };
  const variable = new A.FreshVar(path, A.Res.value);
  return { path, variable, type: new A.Arrow(new A.Base(A.IntBase.value),
    new A.TVar(variable)) };
};
const canonicalVariable = { fresh: { path: { root: 'body',
  steps: ['Call', 2] }, role: 'res' } };
const canonicalType = { fun: { params: [{ base: 'Int' }],
  result: { tvar: canonicalVariable } } };

test('the second build is distinct classes', () => {
  assert.notEqual(Atom2.Arrow, Atom.Arrow);
  assert.notEqual(Origin2.Named, Origin.Named);
});

test('a decoder reads the values of the build it is given', async () => {
  const decoder = await decoderOf(second);
  const theirs = valuesOf(Atom2, Origin2);
  assert.deepEqual(decoder.decodeVar(theirs.variable), canonicalVariable);
  assert.deepEqual(decoder.decodeType(theirs.type), canonicalType);
  assert.deepEqual(decoder.decodePath(theirs.path),
    canonicalVariable.fresh.path);
});

test('a decoder of another build refuses them', async () => {
  const theirs = valuesOf(Atom2, Origin2);
  assert.throws(() => decodeVar(theirs.variable),
    /^Error: r0-canonical: not a Var: /);
  assert.throws(() => decodeType(theirs.type),
    /^Error: r0-canonical: not a RTExpr: /);
  const ours = valuesOf(Atom, Origin);
  assert.deepEqual(decodeType(ours.type), canonicalType);
  const decoder = await decoderOf(second);
  assert.throws(() => decoder.decodeType(ours.type),
    /^Error: r0-canonical: not a RTExpr: /);
});
