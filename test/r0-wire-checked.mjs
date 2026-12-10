// Wire arms for the checked IR and the effect package the honest
// stages read (test/r0-t2-honest-stages.mjs; BACKLOG PIN004), one level
// at a time through `readerOf` (test/r0-wire.mjs) and listed in
// `walkTypes.checked` (test/r0-wire-table.mjs). Every constructor of
// each type, as its `data` declaration in src lists them; each arm is
// [class, wire name, field names] (test/r0-wire-fields.mjs), the class
// from the injected build. A checked pattern's arm is in
// test/r0-wire-readers.mjs.
import { none } from './r0-wire-fields.mjs';

export const checkedArms = async load => ({
  ...nodeArms(await load('Domain.Checked.Internal')),
  'Package.PTail': tailArms(
    await load('Domain.Verdict.EffectPackage.Types'))
});

const instantiated = (...names) => [...names, 'instantiation'];

// src/Domain/Checked/Internal.purs: an expression (one record: its
// type, span and node), its node, in the order of Node's declaration,
// and an open variable (a rigid one or a hole).
const nodeArms = C => ({
  'Checked.Expr': [[C.Expr, 'Expr', ['info']]],
  'Checked.Node': [[C.Integer, 'Integer', ['value']],
    [C.Boolean, 'Boolean', ['value']], [C.Local, 'Local', ['local']],
    [C.FunctionRef, 'FunctionRef', instantiated('function')],
    [C.CtorRef, 'CtorRef', instantiated('ctor')],
    [C.Call, 'Call', [...instantiated('function'), 'arguments']],
    [C.Construct, 'Construct', [...instantiated('ctor'), 'arguments']],
    [C.Arith, 'Arith', ['arithmetic']], [C.Concat, 'Concat', ['left', 'right']],
    [C.Interpolate, 'Interpolate', ['parts']],
    [C.Compare, 'Compare', ['operator', 'left', 'right']],
    [C.If, 'If', ['condition', 'whenTrue', 'whenFalse']],
    [C.Match, 'Match', ['scrutinee', 'arms']],
    [C.Apply, 'Apply', ['function', 'arguments']],
    [C.Lambda, 'Lambda', ['parameters', 'body']],
    [C.Pipe, 'Pipe', ['left', 'right']], [C.UnitValue, 'UnitValue', none],
    [C.Block, 'Block', ['items', 'result']],
    [C.Print, 'Print', ['argument']], [C.Show, 'Show', ['argument']],
    [C.Crash, 'Crash', ['argument']],
    [C.OperationRef, 'OperationRef', instantiated('effect', 'operation')],
    [C.Perform, 'Perform',
      [...instantiated('effect', 'operation'), 'arguments']],
    [C.Handler, 'Handler', [...instantiated('effect'), 'clauses']],
    [C.With, 'With', ['handler', 'body']],
    [C.Handle, 'Handle', ['body', 'clauses']],
    [C.Fail, 'Fail', ['payload']], [C.Text, 'Text', ['text']],
    [C.RecordLiteral, 'RecordLiteral', ['fields']],
    [C.FieldAccess, 'FieldAccess', ['record', 'field']],
    [C.RecordUpdate, 'RecordUpdate', ['record', 'fields']],
    [C.RecordExtension, 'RecordExtension', ['items']],
    [C.RecordRemoval, 'RecordRemoval', ['record', 'labels']]],
  'Checked.Open': [[C.Rigid, 'Rigid', ['variable']],
    [C.Hole, 'Hole', ['index']]]
});

// src/Domain/Verdict/EffectPackage/Types.purs: a package row's tail.
const tailArms = P => [[P.PTailRigid, 'PTailRigid', ['variable']],
  [P.PTailHole, 'PTailHole', ['index']]];
