// Wire arms for the resolved syntax the census's erased-row detector
// reads one level at a time (test/r0-census-erased.mjs; BACKLOG PIN002,
// Waxwing-10 ruling 7): Domain.Resolved's expressions and patterns
// (src/Domain/Resolved.purs, src/Domain/Resolved/Core.purs) and
// Domain.Row's rows and labels (src/Domain/Row.purs). Every constructor
// of each type, as its `data` declaration lists them; each arm is
// [class, wire name, field names] (test/r0-wire-fields.mjs), the class
// from the injected build. A `Span` is every expression's first field.
// The census walk's own types (test/r0-census-walk.mjs; BACKLOG PIN004):
// a block's items, a record literal's items, arithmetic and its
// operators (src/Domain/Arithmetic.purs) and types
// (src/Domain/Type/Core.purs), listed in `walkTypes.census`.
import { none } from './r0-wire-fields.mjs';

export const resolvedArms = async load => ({
  'Resolved.Expr': exprArms(await load('Domain.Resolved')),
  'Resolved.Pattern': patternArms(await load('Domain.Resolved')),
  ...itemArms(await load('Domain.Resolved')),
  ...arithmeticArms(await load('Domain.Arithmetic')),
  'Type.Ty': tyArms(await load('Domain.Type')),
  ...rowArms(await load('Domain.Row'))
});

const span = ['span'];
const spanAnd = (...names) => ['span', ...names];
const call = spanAnd('function', 'arguments');

// The leaves and references, then the compound forms, in the order of
// Expr's declaration.
const exprArms = R => [[R.Integer, 'Integer', spanAnd('value')],
  [R.Boolean, 'Boolean', spanAnd('value')],
  [R.Local, 'Local', spanAnd('local')],
  [R.FunctionRef, 'FunctionRef', spanAnd('function')],
  [R.CtorRef, 'CtorRef', spanAnd('ctor')], [R.Call, 'Call', call],
  [R.Construct, 'Construct', spanAnd('ctor', 'arguments')],
  [R.Arith, 'Arith', spanAnd('arithmetic')],
  [R.Concat, 'Concat', spanAnd('left', 'right')],
  [R.Interpolate, 'Interpolate', spanAnd('parts')],
  [R.Compare, 'Compare', spanAnd('operator', 'left', 'right')],
  [R.If, 'If', spanAnd('condition', 'whenTrue', 'whenFalse')],
  [R.Match, 'Match', spanAnd('scrutinee', 'arms')],
  [R.Lambda, 'Lambda', spanAnd('parameters', 'body')],
  [R.Apply, 'Apply', call], [R.Pipe, 'Pipe', spanAnd('left', 'right')],
  [R.UnitValue, 'UnitValue', span],
  [R.Block, 'Block', spanAnd('items', 'result')],
  [R.OperationRef, 'OperationRef', spanAnd('effect', 'operation')],
  [R.Perform, 'Perform', spanAnd('effect', 'operation', 'arguments')],
  [R.PrintRef, 'PrintRef', span], [R.Print, 'Print', spanAnd('arguments')],
  [R.ShowRef, 'ShowRef', span], [R.Show, 'Show', spanAnd('arguments')],
  [R.CrashRef, 'CrashRef', span], [R.Crash, 'Crash', spanAnd('arguments')],
  [R.Handler, 'Handler', spanAnd('label', 'clauses')],
  [R.With, 'With', spanAnd('handler', 'body')],
  [R.Handle, 'Handle', spanAnd('body', 'clauses')],
  // `fail(e)`: the family an import writes, if any, and the payload.
  [R.Fail, 'Fail', spanAnd('family', 'payload')],
  [R.TextLiteral, 'TextLiteral', spanAnd('text')],
  [R.RecordLiteral, 'RecordLiteral', spanAnd('fields')],
  [R.FieldAccess, 'FieldAccess', spanAnd('record', 'field')],
  [R.RecordUpdate, 'RecordUpdate', spanAnd('record', 'fields')],
  [R.RecordExtension, 'RecordExtension', spanAnd('items')],
  [R.RecordRemoval, 'RecordRemoval', spanAnd('record', 'labels')]];

const patternArms = R => [[R.Wildcard, 'Wildcard', span],
  [R.Bind, 'Bind', spanAnd('local')], [R.IntLit, 'IntLit', spanAnd('value')],
  [R.BoolLit, 'BoolLit', spanAnd('value')],
  [R.Ctor, 'Ctor', spanAnd('ctor', 'patterns')],
  [R.Record, 'Record', spanAnd('fields', 'rest')]];

// A block item: `let` (its span, the local or `_`, the bound value),
// `defer` (its span, the deferred expression) or a discarded value; a
// record literal's item: a given field, or a spread (its span, the
// spread record).
const itemArms = R => ({
  'Resolved.Item': [[R.Let, 'Let', spanAnd('local', 'value')],
    [R.Defer, 'Defer', spanAnd('expression')],
    [R.Discard, 'Discard', ['expression']]],
  'Resolved.LiteralItem': [[R.Given, 'Given', ['field']],
    [R.Spreading, 'Spreading', spanAnd('record')]]
});

// `Binary op left right` or unary minus with its one operand.
const arithmeticArms = M => ({
  'Arithmetic.Arithmetic': [[M.Binary, 'Binary', ['operator', 'left',
    'right']], [M.Negate, 'Negate', ['operand']]],
  'Arithmetic.BinaryOp': [[M.Plus, 'Plus', none], [M.Minus, 'Minus', none],
    [M.Times, 'Times', none]]
});

// A type: a data type's id, type arguments and row arguments; an arrow's
// parameter, effect row and result; a handler type's label and rows; a
// record's row.
const tyArms = T => [[T.TInt, 'TInt', none], [T.TBool, 'TBool', none],
  [T.TData, 'TData', ['type', 'arguments', 'rows']],
  [T.TVar, 'TVar', ['variable']],
  [T.TFun, 'TFun', ['parameter', 'row', 'result']],
  [T.TUnit, 'TUnit', none], [T.THandler, 'THandler', ['label', 'rows']],
  [T.TText, 'TText', none], [T.TRecord, 'TRecord', ['row']]];

// A row: its labels in order and its tail variable, if open; a label:
// the effect, its type arguments and its mark.
const rowArms = Row => ({
  'Row.Row': [[Row.Row, 'Row', ['labels', 'tail']]],
  'Row.Label': [[Row.Label, 'Label', ['effect', 'arguments', 'mark']]]
});
