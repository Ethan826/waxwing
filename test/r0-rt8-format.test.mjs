import test from 'node:test';
import assert from 'node:assert/strict';
import { load } from './r0-generate-support.mjs';
import { onlineFrom } from './r0-online-support.mjs';
import { rt8Table } from './r0-rt8-run.mjs';
import { readerOf } from './r0-wire.mjs';

// BACKLOG PIN004 (Waxwing-11 ruling 7): rt8.json's `noWitness` and
// `positions` are formatted through the canonical decoder (`decodeVar`;
// `decodePath` and `decodeType` in `typeFindings`). Both are empty in the
// committed fixture, so its bytes cannot show their text: these cases
// fix it, the expected text written from the code as it stood before
// PIN004 (test/r0-rt8-run.mjs `rt8Table`, test/r0-online-support.mjs
// `typeFindings`, test/r0-canonical.mjs `stableStringify`).
const A = await load('Domain.Recorded.Atom');
const O = await load('Domain.Recorded.Origin');
const Recorded = await load('Domain.Recorded');
const Internal = await load('Domain.Recorded.Internal');
const Maps = await load('Data.Map.Internal');
const { foldableArray } = await load('Data.Foldable');
const { Tuple } = await load('Data.Tuple');
const { nameOf, fieldOf } = await readerOf(load);
const online = await onlineFrom(load);

const at = (...steps) => ({ root: O.InBody.value, steps });
const row = (name, positions, witness) => ({ at: `a.wxw#${name}`,
  class: 'Sound', positions, holes: [], witness });

test('noWitness names each variable in canonical text', () => {
  const fresh = new A.FreshVar(at(O.Named.create('Call'), O.Index.create(2)),
    A.Spread.create(1));
  const table = rt8Table([
    row('f', [], { class: 'NoWitnessFresh', variable: fresh }),
    row('g', [], { class: 'NoWitnessRigid', variable: new A.RigidVar(3) }),
    row('h', [], { class: 'NoWitnessNone', variable: null }),
    row('i', [], { class: 'Witnessed', variable: null })]);
  assert.deepEqual(table.noWitness, [
    'a.wxw#f: NoWitnessFresh {"fresh":{"path":{"root":"body",'
      + '"steps":["Call",2]},"role":{"spread":1}}}',
    'a.wxw#g: NoWitnessRigid {"rigid":3}',
    'a.wxw#h: NoWitnessNone ']);
});

// A real candidate's certificate for `main`, beside a problem whose
// `types` are written here: at the body (path ε) a type its node does
// not have, and a path with no node.
test('positions name each finding in canonical text', () => {
  const program = online.programOf('fn main(): Int = 0;\n');
  const problem = online.problemOf(program, 'main');
  const found = online.search(program, problem);
  assert.equal(nameOf(found), 'Candidate');
  const types = Maps.fromFoldable(O.ordPath)(foldableArray)([
    Tuple.create(at())(new A.Base(A.BoolBase.value)),
    Tuple.create(at(O.Named.create('nope')))(new A.Base(A.IntBase.value))]);
  const written = Internal.RecordedProblem({ ...Recorded.fields(problem),
    types });
  const findings = online.typeFindings(written,
    fieldOf(found, 'certificate'));
  assert.deepEqual(findings, ['[]: {"base":"Bool"} against {"base":"Int"}',
    'no node at ["nope"]']);
  assert.deepEqual(rt8Table([row('main', findings, null)]).positions,
    ['a.wxw#main: []: {"base":"Bool"} against {"base":"Int"}']);
});
