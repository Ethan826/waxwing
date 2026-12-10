// Task 3.5: an explicit walk of resolved syntax for the census's
// erased-row detector (r0-census-erased.mjs). Written from
// Domain.Resolved's constructors, apart from Task 0.7's reference
// reading (r0-erased-criterion.mjs, a generic search by constructor
// name): each constructor's children are listed, and an unknown one
// throws rather than being skipped.
// PIN004 (Waxwing-11): every node, item, type, row and label is named
// and read through the wire arms (test/r0-wire.mjs `readerOf`; arms in
// test/r0-wire-resolved.mjs), never by class name or position, after a
// check of the type expected (`typeOf`), so a value of another type
// sharing a wire name (a checked `Call`) is refused as before.
// `censusWalk(reader)` walks the values of the reader's build; the
// module's own exports walk this checkout's output/.
import { load } from './r0-generate-support.mjs';
import { readerOf } from './r0-wire.mjs';

const R = await load('Domain.Resolved');
const T = await load('Domain.Type');
const Row = await load('Domain.Row');
const { Just } = await load('Data.Maybe');

const none = () => [];
const fieldValues = fields => fields.map(field => field.value);
// `+`, `-` and `*`, the operators today, and unary minus with its one
// operand; another shape or operator throws until it is listed.
const operators = ['Plus', 'Minus', 'Times'];
// Ty's constructors with no types, rows or labels inside; any other
// constructor not handled below throws (fail closed).
const leaves = ['TInt', 'TBool', 'TVar', 'TUnit', 'TText'];

export const censusWalk = ({ read, typeOf, fieldOf: field }) => {
  // A value's wire name if it is of `type`, else null.
  const nameAs = (type, value) => (typeOf(value) === type
    ? read(value).wire : null);
  const item = found => {
    switch (nameAs('Resolved.Item', found)) {
      case 'Let': return field(found, 'value');
      case 'Defer': case 'Discard': return field(found, 'expression');
      default:
        throw new Error(`r0-census-walk: not an Item: ${String(found)}`);
    }
  };
  const literalItem = found => {
    switch (nameAs('Resolved.LiteralItem', found)) {
      case 'Given': return field(found, 'field').value;
      case 'Spreading': return field(found, 'record');
      default: throw new Error(
        `r0-census-walk: not a LiteralItem: ${String(found)}`);
    }
  };
  const plus = found => {
    const arith = field(found, 'arithmetic');
    const shape = nameAs('Arithmetic.Arithmetic', arith);
    if (shape === 'Negate') return [field(arith, 'operand')];
    if (shape === 'Binary' && operators.includes(
      nameAs('Arithmetic.BinaryOp', field(arith, 'operator'))))
      return [field(arith, 'left'), field(arith, 'right')];
    throw new Error('r0-census-walk: not a Plus, Minus, Times or Negate: '
      + String(arith));
  };
  const both = (e, one, other) => [field(e, one), field(e, other)];

  // Each Expr constructor, by wire name: its child expressions.
  const children = {
    Integer: none, Boolean: none, Local: none, FunctionRef: none,
    CtorRef: none, UnitValue: none, OperationRef: none, PrintRef: none,
    ShowRef: none, CrashRef: none, TextLiteral: none,
    Call: e => field(e, 'arguments'), Construct: e => field(e, 'arguments'),
    Arith: plus, Concat: e => both(e, 'left', 'right'),
    Interpolate: e => field(e, 'parts'),
    Compare: e => both(e, 'left', 'right'),
    If: e => [field(e, 'condition'), field(e, 'whenTrue'),
      field(e, 'whenFalse')],
    Match: e => [field(e, 'scrutinee'),
      ...field(e, 'arms').map(arm => arm.body)],
    Lambda: e => [field(e, 'body')],
    Apply: e => [field(e, 'function'), ...field(e, 'arguments')],
    Pipe: e => both(e, 'left', 'right'),
    Block: e => [...field(e, 'items').map(item), field(e, 'result')],
    Perform: e => field(e, 'arguments'),
    Print: e => field(e, 'arguments'), Show: e => field(e, 'arguments'),
    Crash: e => field(e, 'arguments'),
    Handler: e => field(e, 'clauses').map(clause => clause.body),
    With: e => both(e, 'handler', 'body'),
    Handle: e => [field(e, 'body'),
      ...field(e, 'clauses').map(clause => clause.body)],
    Fail: e => [field(e, 'payload')],
    RecordLiteral: e => fieldValues(field(e, 'fields')),
    FieldAccess: e => [field(e, 'record')],
    RecordUpdate: e => [field(e, 'record'),
      ...fieldValues(field(e, 'fields'))],
    RecordExtension: e => field(e, 'items').map(literalItem),
    RecordRemoval: e => [field(e, 'record')]
  };
  const childrenOf = expression => {
    const wire = nameAs('Resolved.Expr', expression);
    if (wire === null || !Object.hasOwn(children, wire))
      throw new Error(`r0-census-walk: not an Expr: ${String(expression)}`);
    return children[wire](expression);
  };

  // Every expression of `body`, dead code included, in pre-order.
  const expressionsOf = body => {
    const found = [];
    const pending = [body];
    while (pending.length > 0) {
      const next = pending.pop();
      found.push(next);
      // A copy: a child list may be the node's own array (Task 4.5).
      pending.push(...[...childrenOf(next)].reverse());
    }
    return found;
  };

  const subpatterns = pattern => {
    switch (nameAs('Resolved.Pattern', pattern)) {
      case 'Ctor': return field(pattern, 'patterns');
      case 'Record': return field(pattern, 'fields').map(f => f.pattern);
      case 'Wildcard': case 'Bind': case 'IntLit': case 'BoolLit': return [];
      default:
        throw new Error(`r0-census-walk: not a Pattern: ${String(pattern)}`);
    }
  };

  // Every pattern of `body`'s match arms, nested ones included.
  const patternsOf = body => {
    const found = [];
    const pending = expressionsOf(body)
      .filter(e => nameAs('Resolved.Expr', e) === 'Match')
      .flatMap(e => field(e, 'arms').map(arm => arm.pattern));
    while (pending.length > 0) {
      const next = pending.pop();
      found.push(next);
      pending.push(...subpatterns(next));
    }
    return found;
  };

  const rowLabels = row => field(row, 'labels');
  const handlerRows = rows => [rows.inference,
    ...(nameAs('Maybe', rows.clauses) === 'Just'
      ? [field(rows.clauses, 'value')] : [])];

  // A type's constructor's wire name; a value of no Ty arm throws.
  const tyName = ty => {
    const wire = nameAs('Type.Ty', ty);
    if (wire === null)
      throw new Error(`r0-census-walk: not a Ty: ${String(ty)}`);
    return wire;
  };

  // The types and rows directly inside a type (an arrow's spine walked by
  // a loop), and the labels written there.
  const parts = ty => {
    const wire = tyName(ty);
    if (wire === 'TFun') {
      const types = [];
      const rows = [];
      let rest = ty;
      for (; nameAs('Type.Ty', rest) === 'TFun';
        rest = field(rest, 'result')) {
        types.push(field(rest, 'parameter'));
        rows.push(field(rest, 'row'));
      }
      return { types: [...types, rest], rows, labels: [] };
    }
    if (wire === 'TData')
      return { types: field(ty, 'arguments'), rows: field(ty, 'rows'),
        labels: [] };
    if (wire === 'THandler')
      return { types: [], rows: handlerRows(field(ty, 'rows')),
        labels: [field(ty, 'label')] };
    if (wire === 'TRecord')
      return { types: field(ty, 'row').fields.map(pair =>
        field(pair, 'second')), rows: [], labels: [] };
    if (leaves.includes(wire)) return { types: [], rows: [], labels: [] };
    throw new Error(`r0-census-walk: not a Ty: ${String(ty)}`);
  };

  // Every label of `ty` at any depth, and every row there.
  const shapeOf = ty => {
    const labels = [];
    const rows = [];
    const pending = [ty];
    const enterLabel = label => {
      labels.push(label);
      pending.push(...field(label, 'arguments'));
    };
    while (pending.length > 0) {
      const found = parts(pending.pop());
      pending.push(...found.types);
      found.labels.forEach(enterLabel);
      for (const row of found.rows) {
        rows.push(row);
        rowLabels(row).forEach(enterLabel);
      }
    }
    return { labels, rows };
  };

  // Whether `ty`, translated with its effect rows erased (T-R0b §2.2),
  // holds a record or a type or record variable.
  const recordOrVariable = ty => {
    const wire = tyName(ty);
    if (wire === 'TRecord' || wire === 'TVar') return true;
    if (wire === 'THandler')
      return field(field(ty, 'label'), 'arguments').some(recordOrVariable);
    return parts(ty).types.some(recordOrVariable);
  };

  return { expressionsOf, patternsOf, shapeOf, recordOrVariable };
};

export const { expressionsOf, patternsOf, shapeOf, recordOrVariable } =
  censusWalk(await readerOf(load));

export { R, T, Row, Just };
