import test from 'node:test';
import assert from 'node:assert/strict';
import { load } from './r0-generate-support.mjs';
import { readerOf } from './r0-wire.mjs';

// BACKLOG PIN004 (Waxwing-11 ruling 7): each arm the moved readers added
// (test/r0-wire-{canonical,resolved,checked}.mjs), read through this
// build's reader. Each constructor is built from its class with a
// distinct payload per field, in declaration order, and read back: the
// wire name, the type it is listed under, and every field by its name,
// the same object (`===`), so an arm whose field names are swapped, or a
// reader that walked a payload, fails. The expected names are written
// here, apart from the arms, from src's `data` declarations.
const reader = await readerOf(load);
const nullary = [];

const expected = {
  'Domain.Recorded.Atom': {
    'Atom.Atom': { Equal: ['left', 'right'], Lacks: ['row', 'label'],
      Disjoint: ['left', 'right'], Ff: nullary },
    'Atom.ReqAtom': { Printable: ['type'], Comparable: ['type'] },
    'Atom.Callee': { CalleeFunction: ['function'], CalleeCtor: ['ctor'] },
    'Atom.CheckedName': { RigidName: ['variable'], Slot: ['path', 'slot'],
      NodeType: ['path'], ParamType: ['path', 'parameter'],
      LambdaBody: ['path'], PatternType: ['path'], RestType: ['path'],
      ClauseParamType: ['path', 'clause', 'parameter'], Auxiliary: nullary },
    'Atom.VarSort': { SortType: nullary, SortRow: nullary },
    'Atom.Quant': { Forall: ['variable'], Exists: nullary } },
  'Domain.Recorded.Origin': {
    'Origin.OriginKind': { Contract: nullary, Types: nullary, Body: nullary,
      InstOrigin: nullary },
    'Origin.SpecRow': { SpecRow: ['group', 'number'] },
    'Origin.RowGroup': Object.fromEntries(['A', 'B', 'C', 'D', 'F', 'H', 'O']
      .map(letter => [`Row${letter}`, nullary])) },
  'Domain.Resolved': {
    'Resolved.Item': { Let: ['span', 'local', 'value'],
      Defer: ['span', 'expression'], Discard: ['expression'] },
    'Resolved.LiteralItem': { Given: ['field'],
      Spreading: ['span', 'record'] } },
  'Domain.Arithmetic': {
    'Arithmetic.Arithmetic': { Binary: ['operator', 'left', 'right'],
      Negate: ['operand'] },
    'Arithmetic.BinaryOp': { Plus: nullary, Minus: nullary,
      Times: nullary } },
  'Domain.Type': {
    'Type.Ty': { TInt: nullary, TBool: nullary,
      TData: ['type', 'arguments', 'rows'], TVar: ['variable'],
      TFun: ['parameter', 'row', 'result'], TUnit: nullary,
      THandler: ['label', 'rows'], TText: nullary, TRecord: ['row'] } },
  'Domain.Checked.Internal': {
    'Checked.Expr': { Expr: ['info'] },
    'Checked.Node': { Integer: ['value'], Boolean: ['value'],
      Local: ['local'], FunctionRef: ['function', 'instantiation'],
      CtorRef: ['ctor', 'instantiation'],
      Call: ['function', 'instantiation', 'arguments'],
      Construct: ['ctor', 'instantiation', 'arguments'],
      Arith: ['arithmetic'], Concat: ['left', 'right'], Interpolate: ['parts'],
      Compare: ['operator', 'left', 'right'],
      If: ['condition', 'whenTrue', 'whenFalse'],
      Match: ['scrutinee', 'arms'], Apply: ['function', 'arguments'],
      Lambda: ['parameters', 'body'], Pipe: ['left', 'right'],
      UnitValue: nullary, Block: ['items', 'result'], Print: ['argument'],
      Show: ['argument'], Crash: ['argument'],
      OperationRef: ['effect', 'operation', 'instantiation'],
      Perform: ['effect', 'operation', 'instantiation', 'arguments'],
      Handler: ['effect', 'instantiation', 'clauses'],
      With: ['handler', 'body'], Handle: ['body', 'clauses'],
      Fail: ['payload'], Text: ['text'], RecordLiteral: ['fields'],
      FieldAccess: ['record', 'field'], RecordUpdate: ['record', 'fields'],
      RecordExtension: ['items'], RecordRemoval: ['record', 'labels'] },
    'Checked.Open': { Rigid: ['variable'], Hole: ['index'] } },
  'Domain.Verdict.EffectPackage.Types': {
    'Package.PTail': { PTailRigid: ['variable'], PTailHole: ['index'] } }
};

// A constructor's value, as PureScript builds it: a nullary one is its
// class's `value`, any other is built from its payloads in order.
const built = (Class, payloads) => (payloads.length === 0 ? Class.value
  : new Class(...payloads));

// Each payload is a registered constructor instance of this build (a
// `TVar` of Domain.Type, a type the reader lists), one new object per
// field, carrying its field's path. The reader ignores declared field
// types, as the plain payloads before did, so a registered instance
// stands in every field and no field keeps a plain value. Being
// registered, a payload is what a reader that walked one level deeper
// would decode; being a new object per field, a swap of two fields
// hands back the other one. Both fail `strictEqual` (identity).
const { TVar } = await load('Domain.Type');
const payloadOf = (wire, name) => {
  const payload = new TVar(`${wire}/${name}`);
  assert.equal(reader.nameOf(payload), 'TVar', `${wire}/${name}`);
  return payload;
};

for (const [module, types] of Object.entries(expected))
  test(`the arms of ${module} read every field by name`, async () => {
    const Module = await load(module);
    for (const [type, constructors] of Object.entries(types))
      for (const [wire, names] of Object.entries(constructors)) {
        const payloads = names.map(name => payloadOf(wire, name));
        const value = built(Module[wire], payloads);
        assert.equal(reader.typeOf(value), type, wire);
        assert.equal(reader.nameOf(value), wire);
        const { fields } = reader.read(value);
        assert.deepEqual(Object.keys(fields), names, wire);
        names.forEach((name, at) => {
          assert.strictEqual(fields[name], payloads[at], `${wire}/${name}`);
          assert.strictEqual(reader.fieldOf(value, name), payloads[at],
            `${wire}/${name}`);
        });
      }
  });

// Ruling 6: the reader resolves classes globally and wire names are
// unique per type only. A real registered value of one type whose wire
// name is a constructor of another is told apart by `typeOf`, and the
// decoder and the census walk, expecting the other type, refuse it with
// their own diagnostics, not the reader's.
test('a shared wire name of another type is refused in context',
  async () => {
    const Resolved = await load('Domain.Resolved');
    const Checked = await load('Domain.Checked.Internal');
    const Atom = await load('Domain.Recorded.Atom');
    const { decodeType } = await import('./r0-canonical-decode.mjs');
    const { expressionsOf } = await import('./r0-census-walk.mjs');
    const pattern = new Resolved.Record({ start: 0, end: 0 }, [],
      Resolved.Wildcard.create({ start: 0, end: 0 }));
    const recorded = new Atom.Record([], []);
    assert.equal(reader.nameOf(pattern), 'Record');
    assert.equal(reader.typeOf(pattern), 'Resolved.Pattern');
    assert.equal(reader.typeOf(recorded), 'Atom.RTExpr');
    assert.deepEqual(decodeType(recorded),
      { record: { fields: [], tails: [] } });
    assert.throws(() => decodeType(pattern),
      /^Error: r0-canonical: not a RTExpr: /);
    const call = new Checked.Call(0, [], []);
    assert.equal(reader.nameOf(call), 'Call');
    assert.equal(reader.typeOf(call), 'Checked.Node');
    assert.throws(() => expressionsOf(call),
      /^Error: r0-census-walk: not an Expr: /);
  });
