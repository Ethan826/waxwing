// The arm tables of the pinned walks (BACKLOG PIN001), shared by the
// named wire format (test/r0-wire.mjs) and the legacy encoders kept for
// historical records (test/r0-wire-legacy.mjs): the types each walk
// accepts, one walk's table from class to arm, the arm of one value,
// Data.Map's pairs, and the paths an error names. A constructor is
// matched by class (`instanceof`) against the injected build's modules,
// never by name.
import { canonicalArms } from './r0-wire-canonical.mjs';
import { checkedArms } from './r0-wire-checked.mjs';
import { fieldsOf, wireProblems } from './r0-wire-fields.mjs';
import { libraryArms } from './r0-wire-library.mjs';
import { readerArms } from './r0-wire-readers.mjs';
import { recordedArms } from './r0-wire-recorded.mjs';
import { resolvedArms } from './r0-wire-resolved.mjs';
import { readBackArms, searchArms } from './r0-wire-search.mjs';
import { verdictArms } from './r0-wire-verdict.mjs';

const effectTypes = ['Effect.EVar', 'Effect.ERole', 'Effect.Position',
  'Effect.SiteKind', 'Effect.UnsupportedKind', 'Effect.Provenance',
  'Effect.RecordTable', 'Effect.SiteRole', 'Origin.PathRoot', 'Origin.Step',
  'Rule.RuleId', 'Atom.Var', 'Atom.Role', 'Row.EffectRef', 'Maybe',
  'Tuple'];
const searchTypes = ['Search.CheckRefusal', 'Search.Limitation',
  'Search.PackageKey', 'Search.MalformedReason', 'Search.Applied'];
// The readers PIN004 moved (test/r0-wire-{canonical,resolved,checked}.mjs
// hold their new arms): the canonical decoder's, the census walk's, and
// the honest stages', the effects boundary run's and `finishedWith`'s.
const canonicalTypes = ['Origin.PathRoot', 'Origin.Step', 'Rule.RuleId',
  'Atom.Var', 'Atom.Role', 'Atom.RTExpr', 'Atom.Base', 'Atom.Head',
  'Row.EffectRef', 'Atom.Atom', 'Atom.ReqAtom', 'Atom.OutsideKind',
  'Atom.Callee', 'Atom.CheckedName', 'Atom.VarSort', 'Atom.Quant',
  'Origin.OriginKind', 'Origin.SpecRow', 'Origin.RowGroup', 'Maybe',
  'Tuple'];
const censusTypes = ['Resolved.Expr', 'Resolved.Pattern', 'Resolved.Item',
  'Resolved.LiteralItem', 'Arithmetic.Arithmetic', 'Arithmetic.BinaryOp',
  'Type.Ty', 'Row.Row', 'Row.Label', 'Maybe', 'Tuple'];
const checkedTypes = ['Checked.Expr', 'Checked.Node', 'Checked.Open',
  'Package.PTail', 'Effect.Obligation', 'Effect.Provenance',
  'Effect.SiteKind', 'Effect.SiteRole', 'Effect.EVar', 'Effect.ERole',
  'Effect.MTy', 'Atom.OutsideKind', 'Trace.TraceFault', 'Row.Row',
  'Either', 'Maybe'];
const unique = types => [...new Set(types)];

// The types each walk accepts (the census and its reasons:
// docs/progress.md, 2026-11-30). Data.Map's tree is no type of any
// walk: every walk of the named format reads a Map as its pairs
// (`mapReader`; owner rulings 3 and 4), the refusals' included, though
// no pinned refusal holds one today.
export const walkTypes = {
  effects: [...effectTypes, 'Effect.Fixed', 'Effect.MarkRef', 'Effect.MTy',
    'Effect.Obligation', 'Atom.Base'],
  decisions: [...effectTypes, ...searchTypes, 'Atom.Base', 'Atom.RTExpr',
    'Atom.Head', 'Atom.OutsideKind', 'Either',
    'Verdict.Verdict', 'Verdict.Assurance', 'Verdict.Compilation',
    'Verdict.NoWitnessReason', 'Verdict.Evidence', 'Verdict.InternalFault',
    'Verdict.StrategyName', 'Verdict.UnresolvedReason',
    'Verdict.InferenceFailure', 'Verdict.Unsupport', 'Verdict.LimitReached',
    'Verdict.Attempt', 'Verdict.SearchEnd', 'Verdict.Claim',
    'Verdict.RefuterEnd', 'Verdict.SearchFault', 'Internal.Valid',
    'Theorem.TheoremRef', 'Unsound.Unsound', 'Witness.Binding',
    'Counter.CXGround', 'Counter.RefuteRefusal', 'Search.SearchHint'],
  refusals: [...effectTypes, ...searchTypes, 'Fault.ReadFault',
    'Trace.TraceKey', 'Trace.TraceFault'],
  canonical: canonicalTypes,
  census: censusTypes,
  checked: checkedTypes,
  // The one-level reader's (test/r0-wire.mjs `readerOf`; PIN002): every
  // type a fixture reader names a value of or reads a field from, those
  // three lists included (PIN004).
  readers: unique(['Either', 'Maybe', 'Tuple', 'Verdict.Verdict',
    'Verdict.Compilation', 'Verdict.NoWitnessReason', 'Verdict.Evidence',
    'Verdict.InternalFault', 'Verdict.UnresolvedReason',
    'Verdict.InferenceFailure', 'Verdict.Unsupport', 'Verdict.LimitReached',
    'Verdict.Attempt', 'Verdict.SearchEnd', 'Verdict.Claim',
    'Verdict.RefuterEnd', 'Verdict.SearchFault', 'Unsound.Unsound',
    'Search.CheckRefusal', 'Search.Limitation', 'Effect.UnsupportedKind',
    'Effect.Provenance', 'Origin.PathRoot', 'Atom.Var', 'Atom.Role',
    'Atom.OutsideKind', 'Row.EffectRef', 'Reading.Reading',
    'Generate.GenerationFault', 'Strategy.Search', 'Entailed.Reduction',
    'Walk.Node', 'Checked.Pattern', 'Static.StaticRefusal',
    'Static.StaticCode', 'Static.PolicyCode', 'Resolved.Expr',
    'Resolved.Pattern', 'Row.Row', 'Row.Label', ...canonicalTypes,
    ...censusTypes, ...checkedTypes])
};

// Every arm of the injected build, by type.
export const armsOf = async load => ({ ...await libraryArms(load),
  ...await recordedArms(load), ...await verdictArms(load),
  ...await searchArms(load), ...await readBackArms(load),
  ...await readerArms(load), ...await resolvedArms(load),
  ...await canonicalArms(load), ...await checkedArms(load) });

// A table of the given types, class to arm. A class the build lacks, or
// a name that breaks the naming rules (`wireProblems`), fails here.
export const tableOf = async (load, types) => {
  const arms = await armsOf(load);
  return tableFrom(Object.fromEntries(types.map(type =>
    [type, arms[type]])));
};

// The same from arms given directly (type to arms), as a test builds
// them around a class of its own.
export const tableFrom = chosen => {
  const problems = wireProblems(chosen);
  if (problems.length > 0) throw new Error(`r0-wire: ${problems[0]}`);
  const table = new Map();
  for (const [type, list] of Object.entries(chosen))
    for (const [of, wire, names] of list) {
      if (typeof of !== 'function')
        throw new Error(`r0-wire: the build has no class ${wire} (${type})`);
      table.set(of, { of, wire, names, type });
    }
  return table;
};

// The type a value's arm is listed under in `table`, or null: a value
// that is not an object, or of a class the table does not list, has
// none (nothing here throws). The table resolves classes globally and
// wire names are unique per type only, so a reader that expects one
// type checks it here before reading the wire name (PIN004, ruling 6).
export const typeIn = (table, value) => {
  if (value === null || typeof value !== 'object') return null;
  const arm = table.get(value.constructor);
  return arm !== undefined && value instanceof arm.of ? arm.type : null;
};

// A path is built lazily, as a chain of steps, and printed only in an
// error: `obligations/0/value/Equal/right` (a named field) or
// `obligations/0/value/Equal[1]` (the legacy walks' positions).
export const step = (up, part) => ({ up, part });
const pathText = at => (at.up === null ? at.part
  : `${pathText(at.up)}/${at.part}`);
export const rootAt = name => ({ up: null, part: name });
export const namedStep = (at, wire, name) => step(step(at, wire), name);
export const indexedStep = (at, wire, name, index) =>
  step(at, `${wire}[${index}]`);

export const fail = (what, at) => {
  throw new Error(`r0-wire: ${what} at ${pathText(at)}`);
};

// The arm of one constructed value: its wire name and its fields as
// [name, value] pairs, in order. A value that is not an object (null,
// undefined, a number…) has no arm.
export const armOf = (table, value, at) => {
  if (value === null || typeof value !== 'object')
    fail(`no arm for ${value === null ? 'null' : typeof value}`, at);
  const arm = table.get(value.constructor);
  if (arm === undefined || !(value instanceof arm.of))
    fail(`no arm for constructor ${value.constructor?.name}`, at);
  const held = Object.keys(value).length;
  if (held !== arm.names.length)
    fail(`${arm.wire} holds ${held} fields, its arm reads `
      + `${arm.names.length}`, at);
  return { wire: arm.wire, fields: fieldsOf(arm.names, value) };
};

// A Data.Map's reader: `isMap` and its [key, value] pairs in ascending
// key order (the library's `toUnfoldable` order), its tree walked in
// order, each node classified by the Leaf and Node arms, so a stray
// child fails with its path (`childStep` names it: `…/Node/left`).
export const mapReader = async (load, childStep) => {
  const Maps = await load('Data.Map.Internal');
  const tree = await tableOf(load, ['Map tree']);
  const pairsOf = (map, at) => {
    const pairs = [];
    const visit = (node, where) => {
      const { wire, fields } = armOf(tree, node, where);
      if (fields.length === 0) return;
      const [, , [, key], [, value], [, left], [, right]] = fields;
      visit(left, childStep(where, wire, 'left', 4));
      pairs.push([key, value]);
      visit(right, childStep(where, wire, 'right', 5));
    };
    visit(map, at);
    return pairs;
  };
  return { pairsOf,
    isMap: value => value instanceof Maps.Leaf || value instanceof Maps.Node };
};
