// Explicit per-type encoders for three pinned walks (BACKLOG PIN001,
// step 1), replacing generic walks that named any runtime value by its
// JavaScript constructor. Each reproduces today's bytes exactly:
// - `effectsEncoder(load)`: one effect-problem field
//   (test/r0-effects-canonical.mjs, test/fixtures/r0/effects.json):
//   `{ Name: [fields] }`, a Data.Map as [key, value] pairs;
// - `decisionText(load)`: a `decide` result as JSON
//   (test/r0-t2-online-checks.mjs, t2-online-decisions.json):
//   `{ Name: [fields] }`, a Data.Map as its internal tree;
// - `refusalTextOf(load)`: a refusal or read fault as text
//   (test/r0-t2-honest-report.mjs, t2-honest.json): `Name a (B c)`, any
//   other argument as JSON with a nullary constructor as `"Name"`.
// Records, arrays, strings, numbers, booleans, null and undefined pass as
// before. A constructor is matched by class (`instanceof`) against the
// injected build's modules (test/r0-wire-*.mjs list every constructor of
// each type that reaches a walk), never by name; any other value, a Map
// in the refusal walk included, throws naming its constructor and path.
import { libraryArms } from './r0-wire-library.mjs';
import { recordedArms } from './r0-wire-recorded.mjs';
import { readBackArms, searchArms } from './r0-wire-search.mjs';
import { verdictArms } from './r0-wire-verdict.mjs';

const effectTypes = ['Effect.EVar', 'Effect.ERole', 'Effect.Position',
  'Effect.SiteKind', 'Effect.UnsupportedKind', 'Effect.Provenance',
  'Effect.RecordTable', 'Effect.SiteRole', 'Origin.PathRoot', 'Origin.Step',
  'Rule.RuleId', 'Atom.Var', 'Atom.Role', 'Row.EffectRef', 'Maybe',
  'Tuple'];
const searchTypes = ['Search.CheckRefusal', 'Search.Limitation',
  'Search.PackageKey', 'Search.MalformedReason', 'Search.Applied'];

// The types each walk accepts (the census and its reasons:
// docs/progress.md, 2026-11-30).
export const walkTypes = {
  effects: [...effectTypes, 'Effect.Fixed', 'Effect.MarkRef', 'Effect.MTy',
    'Effect.Obligation', 'Atom.Base'],
  decisions: [...effectTypes, ...searchTypes, 'Atom.Base', 'Atom.RTExpr',
    'Atom.Head', 'Atom.OutsideKind', 'Either', 'Map tree',
    'Verdict.Verdict', 'Verdict.Assurance', 'Verdict.Compilation',
    'Verdict.NoWitnessReason', 'Verdict.Evidence', 'Verdict.InternalFault',
    'Verdict.StrategyName', 'Verdict.UnresolvedReason',
    'Verdict.InferenceFailure', 'Verdict.Unsupport', 'Verdict.LimitReached',
    'Verdict.Attempt', 'Verdict.SearchEnd', 'Verdict.Claim',
    'Verdict.RefuterEnd', 'Verdict.SearchFault', 'Internal.Valid',
    'Theorem.TheoremRef', 'Unsound.Unsound', 'Witness.Binding',
    'Counter.CXGround', 'Counter.RefuteRefusal', 'Search.SearchHint'],
  refusals: [...effectTypes, ...searchTypes, 'Fault.ReadFault',
    'Trace.TraceKey', 'Trace.TraceFault']
};

// Every arm of the injected build, by type.
const armsOf = async load => ({ ...await libraryArms(load),
  ...await recordedArms(load), ...await verdictArms(load),
  ...await searchArms(load), ...await readBackArms(load) });

// One walk's table, class to arm. A class the build lacks fails here.
export const tableOf = async (load, walk) => {
  const arms = await armsOf(load);
  const table = new Map();
  for (const type of walkTypes[walk])
    for (const [of, name, fields] of arms[type]) {
      if (typeof of !== 'function')
        throw new Error(`r0-wire: the build has no class ${name} (${type})`);
      table.set(of, { of, name, fields });
    }
  return table;
};

// A path is built lazily, as a chain of steps, and printed only in an
// error: `obligations/0/value/Equal[1]`.
const step = (up, part) => ({ up, part });
const pathText = at => (at.up === null ? at.part
  : `${pathText(at.up)}/${at.part}`);
export const rootAt = name => ({ up: null, part: name });

const fail = (what, at) => {
  throw new Error(`r0-wire: ${what} at ${pathText(at)}`);
};

// The arm of one constructed value: its name and fields, in order. A
// value that is not an object (null, undefined, a number…) has no arm.
export const armOf = (table, value, at) => {
  if (value === null || typeof value !== 'object')
    fail(`no arm for ${value === null ? 'null' : typeof value}`, at);
  const arm = table.get(value.constructor);
  if (arm === undefined || !(value instanceof arm.of))
    fail(`no arm for constructor ${value.constructor?.name}`, at);
  const fields = arm.fields(value);
  const held = Object.keys(value).length;
  if (held !== fields.length)
    fail(`${arm.name} holds ${held} fields, its arm reads ${fields.length}`,
      at);
  return { name: arm.name, fields };
};

const plainTypes = new Set(['string', 'number', 'boolean', 'undefined']);
const isPlain = value => value === null || plainTypes.has(typeof value);
const isRecord = value => typeof value === 'object'
  && value.constructor === Object;
const fieldsAt = (name, at) => (field, index) =>
  [field, step(at, `${name}[${index}]`)];

// The `{ Name: [fields] }` form of walks 1 and 2; `asPairs` reads a
// Data.Map as [key, value] pairs (walk 1), or is null (walk 2).
const nameForm = (table, asPairs) => {
  const render = (value, at) => {
    if (isPlain(value)) return value;
    if (typeof value !== 'object') fail(`a ${typeof value}`, at);
    if (Array.isArray(value))
      return value.map((item, index) => render(item, step(at, index)));
    if (isRecord(value))
      return Object.fromEntries(Object.keys(value).map(key =>
        [key, render(value[key], step(at, key))]));
    if (asPairs !== null && asPairs.isMap(value))
      return asPairs.pairsOf(value, at).map(([key, item], index) =>
        [render(key, step(step(at, index), 'key')),
          render(item, step(step(at, index), 'value'))]);
    const { name, fields } = armOf(table, value, at);
    return { [name]: fields.map(fieldsAt(name, at))
      .map(([field, where]) => render(field, where)) };
  };
  return render;
};

// A Data.Map's [key, value] pairs in ascending key order (the library's
// `toUnfoldable` order): its tree walked in order, each node classified
// by the Leaf and Node arms, so a stray child fails with its path
// (`…/Node[4]` the left subtree, `…/Node[5]` the right).
const pairsIn = tree => (map, at) => {
  const pairs = [];
  const visit = (node, where) => {
    const { name, fields } = armOf(tree, node, where);
    if (fields.length === 0) return;
    const [, , key, value, left, right] = fields;
    visit(left, step(where, `${name}[4]`));
    pairs.push([key, value]);
    visit(right, step(where, `${name}[5]`));
  };
  visit(map, at);
  return pairs;
};

// Walk 1: one effect-problem field, rooted at its name.
export const effectsEncoder = async load => {
  const Maps = await load('Data.Map.Internal');
  const tree = new Map((await libraryArms(load))['Map tree']
    .map(([of, name, fields]) => [of, { of, name, fields }]));
  const asPairs = {
    isMap: value => value instanceof Maps.Leaf || value instanceof Maps.Node,
    pairsOf: pairsIn(tree)
  };
  const render = nameForm(await tableOf(load, 'effects'), asPairs);
  return (value, name = 'effects') => render(value, rootAt(name));
};

// Walk 2: a whole `decide` result as JSON text.
export const decisionText = async load => {
  const render = nameForm(await tableOf(load, 'decisions'), null);
  return value => JSON.stringify(render(value, rootAt('decision')));
};

// Walk 3: a refusal or read fault as text.
export const refusalTextOf = async load => {
  const table = await tableOf(load, 'refusals');
  // JSON's form: a nullary constructor as its bare name.
  const tagged = (value, at) => {
    if (isPlain(value)) return value;
    if (typeof value !== 'object') fail(`a ${typeof value}`, at);
    if (Array.isArray(value))
      return value.map((item, index) => tagged(item, step(at, index)));
    if (isRecord(value))
      return Object.fromEntries(Object.keys(value).map(key =>
        [key, tagged(value[key], step(at, key))]));
    const { name, fields } = armOf(table, value, at);
    return fields.length === 0 ? name : { [name]: fields
      .map(fieldsAt(name, at)).map(([field, where]) => tagged(field, where)) };
  };
  const isData = value => value !== null && typeof value === 'object'
    && !Array.isArray(value) && !isRecord(value);
  // `Name arg …`, an argument that is data with fields in parentheses.
  const shown = (value, at, nested) => {
    if (!isData(value)) return JSON.stringify(tagged(value, at));
    const { name, fields } = armOf(table, value, at);
    if (fields.length === 0) return name;
    const text = [name, ...fields.map(fieldsAt(name, at))
      .map(([field, where]) => shown(field, where, true))].join(' ');
    return nested ? `(${text})` : text;
  };
  return refusal => shown(refusal, rootAt('refusal'), false);
};
