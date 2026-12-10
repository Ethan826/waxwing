// Decoding a compiled recorded problem into test/r0-canonical.mjs's
// canonical data, through Domain.Recorded's read-only `fields` (ruling
// R4). Every constructor has its own arm; an unknown value throws, so a
// constructor added to Domain.Recorded.Atom or .Origin fails here loudly
// instead of being encoded as something else.
// PIN004 (Waxwing-11): every value is named and read through the wire
// arms (test/r0-wire.mjs `readerOf`; arms in test/r0-wire-recorded.mjs
// and test/r0-wire-canonical.mjs), never by class name or position.
// `decoderOf(load)` reads the injected build's values, so a caller given
// a loader (a regression probe's) decodes that build's values. This
// module loads nothing itself, at import or after (correction F1): the
// decoder over this checkout's output/ is test/r0-canonical-decode.mjs.
// Each decoder checks the type it expects before reading a wire name
// (`typeOf`): wire names are unique per type only, so a value of another
// type sharing one is refused with the decoder's own `not a …`.
import { readerOf } from './r0-wire.mjs';

export const decoderOf = async load => {
  const reader = await readerOf(load);
  const { fields } = await load('Domain.Recorded');
  const Maps = await load('Data.Map.Internal');
  const { unfoldableArray } = await load('Data.Unfoldable');
  const Sets = await load('Data.Set');
  return decoderOver(reader, { fields,
    pairsOf: map => Maps.toUnfoldable(unfoldableArray)(map)
      .map(pair => [reader.fieldOf(pair, 'first'),
        reader.fieldOf(pair, 'second')]),
    // A set of type ids, ascending (a `TypeId` is a newtype of Int).
    idsOf: set => Sets.toUnfoldable(unfoldableArray)(set) });
};

const constant = name => () => name;

const decoderOver = (reader, { fields, pairsOf, idsOf }) => {
  const { read, typeOf, fieldOf } = reader;
  // A value of `type` read by its arm, or null: not a constructed value,
  // a class no arm lists, or a value of another type.
  const readAs = (type, value) => (typeOf(value) === type ? read(value)
    : null);
  // Decoders by wire name, for the values of one type; `kind` names the
  // type for the error.
  const by = (kind, type, arms) => value => {
    const found = readAs(type, value);
    if (found === null || !Object.hasOwn(arms, found.wire))
      throw new Error(`r0-canonical: not a ${kind}: ${String(value)}`);
    return arms[found.wire](found.fields);
  };

  const root = by('PathRoot', 'Origin.PathRoot', { InBody: constant('body'),
    InConstraints: constant('constraints'),
    InParameters: constant('parameters'), InResult: constant('result'),
    InJoined: constant('joined') });
  const step = by('Step', 'Origin.Step', { Named: s => s.name,
    Index: s => s.index });
  // Path is a newtype: erased to its record.
  const path = found => ({ root: root(found.root),
    steps: found.steps.map(item => step(item)) });

  const role = by('Role', 'Atom.Role', { Inst: r => ({ inst: r.variable }),
    Res: constant('res'), Param: r => ({ param: r.index }),
    Field: r => ({ field: r.name }), Rest: constant('rest'),
    Upd: r => ({ upd: r.field }), UpdRest: r => ({ updrest: r.field }),
    Spread: r => ({ spread: r.index }) });

  const variable = by('Var', 'Atom.Var', {
    RigidVar: v => ({ rigid: v.variable }),
    FreshVar: v => ({ fresh: { path: path(v.path), role: role(v.role) } }) });
  const variables = list => list.map(item => variable(item));

  const base = by('Base', 'Atom.Base', { IntBase: constant('Int'),
    BoolBase: constant('Bool'), TextBase: constant('Text'),
    UnitBase: constant('Unit'), DataBase: b => ({ data: b.type }) });
  // A handler head's effect: a declared one by its id, a builtin by name.
  const effect = by('EffectRef', 'Row.EffectRef', {
    UserEffect: e => e.effect, ConsoleEffect: constant('Console'),
    FailEffect: constant('Fail') });
  const head = by('Head', 'Atom.Head', { DataHead: h => ({ data: h.type }),
    HandlerHead: h => ({ handler: effect(h.effect) }) });

  // An arrow spine by a loop: an 80,000-parameter spine must not recurse.
  const spine = first => {
    const params = [];
    for (let arrow = first; ;) {
      params.push(rtexpr(arrow.parameter));
      const rest = readAs('Atom.RTExpr', arrow.result);
      if (rest === null || rest.wire !== 'Arrow')
        return { fun: { params, result: rtexpr(arrow.result) } };
      arrow = rest.fields;
    }
  };

  const rtexpr = by('RTExpr', 'Atom.RTExpr', {
    Base: t => ({ base: base(t.base) }), Arrow: spine,
    TVar: t => ({ tvar: variable(t.variable) }),
    Record: t => ({ record: {
      fields: t.fields.map(pair => [fieldOf(pair, 'first'),
        rtexpr(fieldOf(pair, 'second'))]),
      tails: variables(t.rest) } }),
    App: t => ({ app: { head: head(t.head),
      args: t.arguments.map(item => rtexpr(item)) } }) });

  const atom = by('Atom', 'Atom.Atom', {
    Equal: a => ({ eq: [rtexpr(a.left), rtexpr(a.right)] }),
    Lacks: a => ({ lacks: [variable(a.row), a.label] }),
    Disjoint: a => ({ disjoint: [variable(a.left), variable(a.right)] }),
    Ff: constant('ff') });
  const requirement = by('ReqAtom', 'Atom.ReqAtom', {
    Printable: a => ({ pr: rtexpr(a.type) }),
    Comparable: a => ({ cmp: rtexpr(a.type) }) });
  // A marker is written as its name: its wire name, which is today's
  // constructor name and is kept across a rename in src; every
  // constructor of OutsideKind has an arm (test/r0-wire-recorded.mjs).
  const outside = value => {
    const found = readAs('Atom.OutsideKind', value);
    if (found === null)
      throw new Error(`r0-canonical: not a OutsideKind: ${String(value)}`);
    return found.wire;
  };
  const callee = by('Callee', 'Atom.Callee', {
    CalleeFunction: c => ({ function: c.function }),
    CalleeCtor: c => ({ ctor: c.ctor }) });
  const site = found => ({ callee: callee(found.callee),
    slots: variables(found.slots) });

  const rule = by('RuleId', 'Rule.RuleId', {
    SigRule: r => `Sig${r.number}`, ExprRule: r => `E${r.number}`,
    PatternRule: r => `P${r.number}` });
  const groups = by('RowGroup', 'Origin.RowGroup', Object.fromEntries(
    ['A', 'B', 'C', 'D', 'F', 'H', 'O']
      .map(letter => [`Row${letter}`, constant(letter)])));
  const row = by('SpecRow', 'Origin.SpecRow', {
    SpecRow: r => `${groups(r.group)}${r.number}` });
  const kind = by('OriginKind', 'Origin.OriginKind', {
    Contract: constant('contract'), Types: constant('types'),
    Body: constant('body'), InstOrigin: constant('inst') });
  const span = found => ({ start: { ...found.start }, end: { ...found.end } });
  const origin = found => ({
    atom: { decl: found.atom.decl, path: path(found.atom.path),
      index: found.atom.index },
    rule: rule(found.rule), row: row(found.row), span: span(found.span),
    kind: kind(found.kind) });
  const entries = value => list => list.map(entry =>
    ({ origin: origin(entry.origin), value: value(entry.value) }));

  const position = by('CheckedName', 'Atom.CheckedName', {
    RigidName: p => ({ rigidName: p.variable }),
    Slot: p => ({ slot: [path(p.path), p.slot] }),
    NodeType: p => ({ nodeType: path(p.path) }),
    ParamType: p => ({ paramType: [path(p.path), p.parameter] }),
    LambdaBody: p => ({ lambdaBody: path(p.path) }),
    PatternType: p => ({ patternType: path(p.path) }),
    RestType: p => ({ restType: path(p.path) }),
    ClauseParamType: p =>
      ({ clauseParamType: [path(p.path), p.clause, p.parameter] }),
    Auxiliary: constant('auxiliary') });
  const sort = by('VarSort', 'Atom.VarSort', { SortType: constant('type'),
    SortRow: constant('row') });
  const quant = by('Quant', 'Atom.Quant', {
    Forall: q => ({ forall: q.variable }), Exists: constant('exists') });
  const maybeRole = by('Maybe Role', 'Maybe', { Just: m => role(m.value),
    Nothing: () => null });
  const info = found => ({ sort: sort(found.sort), quant: quant(found.quant),
    origin: { path: path(found.origin.path),
      role: maybeRole(found.origin.role), rule: rule(found.origin.rule),
      span: span(found.origin.span) },
    position: position(found.position) });

  const canonicalOf = problem => {
    const found = fields(problem);
    return {
      decl: found.decl,
      rigidTy: variables(found.rigidTy), rigidRow: variables(found.rigidRow),
      flexTy: variables(found.flexTy), flexRow: variables(found.flexRow),
      d: entries(atom)(found.d), q: entries(requirement)(found.q),
      b: entries(atom)(found.b), bq: entries(requirement)(found.bq),
      outside: entries(outside)(found.outside),
      adm: entries(site)(found.adm), split: entries(site)(found.split),
      vars: pairsOf(found.vars).map(([key, value]) =>
        [variable(key), info(value)]),
      types: pairsOf(found.types).map(([key, value]) =>
        [path(key), rtexpr(value)]),
      holders: { declared: idsOf(found.holders.declared),
        holding: idsOf(found.holders.holding),
        admitted: idsOf(found.holders.admitted),
        overRecords: idsOf(found.holders.overRecords) }
    };
  };
  // One recorded type, variable or path in canonical form (Task 4.3's
  // read-back tests decode a candidate's bindings with them).
  return { canonicalOf, decodeType: rtexpr, decodeVar: variable,
    decodePath: path };
};
