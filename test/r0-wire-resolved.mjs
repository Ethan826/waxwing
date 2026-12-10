// Wire arms for the resolved syntax the census's erased-row detector
// reads one level at a time (test/r0-census-erased.mjs; BACKLOG PIN002,
// Waxwing-10 ruling 7): Domain.Resolved's expressions and patterns
// (src/Domain/Resolved.purs, src/Domain/Resolved/Core.purs) and
// Domain.Row's rows and labels (src/Domain/Row.purs). Every constructor
// of each type, as its `data` declaration lists them; each arm is
// [class, wire name, field names] (test/r0-wire-fields.mjs), the class
// from the injected build. A `Span` is every expression's first field.
export const resolvedArms = async load => ({
  'Resolved.Expr': exprArms(await load('Domain.Resolved')),
  'Resolved.Pattern': patternArms(await load('Domain.Resolved')),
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

// A row: its labels in order and its tail variable, if open; a label:
// the effect, its type arguments and its mark.
const rowArms = Row => ({
  'Row.Row': [[Row.Row, 'Row', ['labels', 'tail']]],
  'Row.Label': [[Row.Label, 'Label', ['effect', 'arguments', 'mark']]]
});
