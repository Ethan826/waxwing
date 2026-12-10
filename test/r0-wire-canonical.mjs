// Wire arms for the recorded problem's types only the canonical decoder
// reads (test/r0-canonical-decode.mjs; BACKLOG PIN004), one level at a
// time through `readerOf` (test/r0-wire.mjs) and listed in
// `walkTypes.canonical` (test/r0-wire-table.mjs), so the three pinned
// walks' tables do not change. Every constructor of each type, as its
// `data` declaration in src lists them; each arm is [class, wire name,
// field names] (test/r0-wire-fields.mjs), the class from the injected
// build. The decoder's other types (Var, Role, RTExpr, Base, Head,
// PathRoot, Step, RuleId, EffectRef) have their arms in
// test/r0-wire-recorded.mjs.
import { none } from './r0-wire-fields.mjs';

export const canonicalArms = async load => ({
  ...atomArms(await load('Domain.Recorded.Atom')),
  ...originArms(await load('Domain.Recorded.Origin'))
});

const path = ['path'];

// src/Domain/Recorded/Atom.purs: Lean's atoms (`eq t u`, `lacks ρ l`,
// `disjoint ρ σ`, `ff`), requirement atoms, a site's callee, a
// variable's checked-IR position, its sort and its quantifier.
const atomArms = A => ({
  'Atom.Atom': [[A.Equal, 'Equal', ['left', 'right']],
    [A.Lacks, 'Lacks', ['row', 'label']],
    [A.Disjoint, 'Disjoint', ['left', 'right']], [A.Ff, 'Ff', none]],
  'Atom.ReqAtom': [[A.Printable, 'Printable', ['type']],
    [A.Comparable, 'Comparable', ['type']]],
  'Atom.Callee': [[A.CalleeFunction, 'CalleeFunction', ['function']],
    [A.CalleeCtor, 'CalleeCtor', ['ctor']]],
  // `ClauseParamType p c k`: the handler's path, the clause, the
  // parameter (D1's proposed site).
  'Atom.CheckedName': [[A.RigidName, 'RigidName', ['variable']],
    [A.Slot, 'Slot', ['path', 'slot']], [A.NodeType, 'NodeType', path],
    [A.ParamType, 'ParamType', ['path', 'parameter']],
    [A.LambdaBody, 'LambdaBody', path],
    [A.PatternType, 'PatternType', path], [A.RestType, 'RestType', path],
    [A.ClauseParamType, 'ClauseParamType', ['path', 'clause', 'parameter']],
    [A.Auxiliary, 'Auxiliary', none]],
  'Atom.VarSort': [[A.SortType, 'SortType', none],
    [A.SortRow, 'SortRow', none]],
  'Atom.Quant': [[A.Forall, 'Forall', ['variable']],
    [A.Exists, 'Exists', none]]
});

// src/Domain/Recorded/Origin.purs: an origin's kind and its
// recorder-spec row (`SpecRow RowGroup Int`, the group and the row's
// number in it).
const originArms = O => ({
  'Origin.OriginKind': [[O.Contract, 'Contract', none],
    [O.Types, 'Types', none], [O.Body, 'Body', none],
    [O.InstOrigin, 'InstOrigin', none]],
  'Origin.SpecRow': [[O.SpecRow, 'SpecRow', ['group', 'number']]],
  'Origin.RowGroup': [[O.RowA, 'RowA', none], [O.RowB, 'RowB', none],
    [O.RowC, 'RowC', none], [O.RowD, 'RowD', none], [O.RowF, 'RowF', none],
    [O.RowH, 'RowH', none], [O.RowO, 'RowO', none]]
});
