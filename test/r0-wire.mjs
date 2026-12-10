// The named wire format of three pinned walks (BACKLOG PIN001 step 2,
// owner rulings 2026-11-30), from explicit per-type arms
// (test/r0-wire-*.mjs; tables in test/r0-wire-table.mjs):
// - `effectsEncoder(load)`: one effect-problem field
//   (test/r0-effects-canonical.mjs, test/fixtures/r0/effects.json);
// - `decisionText(load)`: a `decide` result as JSON text
//   (test/r0-t2-online-checks.mjs, t2-online-decisions.json);
// - `refusalTextOf(load)`: a refusal or read fault as JSON text
//   (test/r0-t2-honest-report.mjs, t2-honest.json, t2-gap-verdicts.json).
// One form for all three: a constructor is `{"Wire": {"field": value,
// …}}`, an object of one key, its wire name, holding its named fields
// (a nullary one `{"Wire": {}}`); a Data.Map is an array of [key, value]
// pairs in ascending key order; arrays, strings, numbers, booleans and
// null pass as they are; the keys of every object, a constructor's
// fields and a plain record's alike, are written in JavaScript's
// default string order. A text is written by `wireText`, as
// `JSON.stringify` writes it, with no whitespace, keys in that order
// even where integer-like. Any other value, `undefined` and a
// constructor no arm lists included, throws naming its path
// (`flexEff/0/EffFresh/role`).
// The positional form these replaced is kept, for historical records
// only, in test/r0-wire-legacy.mjs.
import { armOf, fail, mapReader, namedStep, rootAt, step, tableFrom,
  tableOf, typeIn, walkTypes } from './r0-wire-table.mjs';

const plainTypes = new Set(['string', 'number', 'boolean']);
// A plain record by its prototype, never by its own fields: a record
// may hold a field named `constructor` (review round 2, F3).
const isRecord = value => {
  const prototype = Object.getPrototypeOf(value);
  return prototype === Object.prototype || prototype === null;
};
// Every index of an array, a hole included (F4): `map` skips holes.
const everyIndex = (array, visit) =>
  Array.from({ length: array.length }, (_, index) => visit(array[index],
    index));
const sorted = entries => Object.fromEntries(entries
  .sort(([left], [right]) => (left < right ? -1 : 1)));

// The format's writer: `JSON.stringify` with no whitespace, but every
// object's keys in default string order (ruling 5). An object keeps
// integer-like keys first in numeric order whatever order they were
// set in ("2" before "10"), so the order is imposed here, as it is
// written, not by building the object.
// A value JSON cannot write (`undefined`, a hole, a function) throws.
export const wireText = value => {
  if (value === null || typeof value !== 'object') {
    const text = JSON.stringify(value);
    if (text === undefined)
      throw new Error(`r0-wire: wireText cannot write ${typeof value}`);
    return text;
  }
  if (Array.isArray(value))
    return `[${everyIndex(value, wireText).join(',')}]`;
  return `{${Object.keys(value).sort().map(key =>
    `${JSON.stringify(key)}:${wireText(value[key])}`).join(',')}}`;
};

// One walk's renderer over this build's classes: the named form above.
export const namedForm = async (load, walk) => {
  const table = await tableOf(load, walkTypes[walk]);
  const maps = await mapReader(load, namedStep);
  const render = (value, at) => {
    if (value === undefined) fail('no value (undefined)', at);
    if (value === null || plainTypes.has(typeof value)) return value;
    if (typeof value !== 'object') fail(`a ${typeof value}`, at);
    if (Array.isArray(value))
      return everyIndex(value, (item, index) =>
        render(item, step(at, index)));
    if (isRecord(value))
      return sorted(Object.keys(value).map(key =>
        [key, render(value[key], step(at, key))]));
    if (maps.isMap(value))
      return maps.pairsOf(value, at).map(([key, item], index) =>
        [render(key, step(step(at, index), 'key')),
          render(item, step(step(at, index), 'value'))]);
    const { wire, fields } = armOf(table, value, at);
    return { [wire]: sorted(fields.map(([name, field]) =>
      [name, render(field, namedStep(at, wire, name))])) };
  };
  return render;
};

// Walk 1: one effect-problem field, rooted at its name.
export const effectsEncoder = async load => {
  const render = await namedForm(load, 'effects');
  return (value, name = 'effects') => render(value, rootAt(name));
};

// Walk 2: a whole `decide` result as JSON text.
export const decisionText = async load => {
  const render = await namedForm(load, 'decisions');
  return value => wireText(render(value, rootAt('decision')));
};

// Walk 3: a refusal or read fault as JSON text, kept a string where it
// is recorded (the gates compare it as one).
export const refusalTextOf = async load => {
  const render = await namedForm(load, 'refusals');
  return refusal => wireText(render(refusal, rootAt('refusal')));
};

// The one-level reader (BACKLOG PIN002, Waxwing-10 ruling 7), for the
// hand-written readers whose output lands in a committed fixture: a
// constructed value's wire name and its fields by name, from the arms,
// never its JavaScript class name or field positions. It does not
// walk: a field's value is returned as it is, the same object. A value
// of a class no arm lists throws naming the class, as the walks do.
// - `read(value)`: `{ wire, fields }`, `fields` an object by field name;
// - `nameOf(value)`: the wire name alone;
// - `fieldOf(value, name)`: one field; a name its arm lacks throws;
// - `typeOf(value)`: the type its arm is listed under, or null (never
//   throws), so a reader expecting one type refuses a value of another
//   whose wire name it shares, with its own diagnostic (PIN004).
// `readerOf(load)` reads the injected build's values (the types of
// `walkTypes.readers`), so a reader comes from the build that made the
// value (Waxwing-10 ruling 8); `readerOver(arms)` reads over arms given
// directly (type to arms), as the reader's own tests build them.
export const readerOf = async load =>
  readerWith(await tableOf(load, walkTypes.readers));

export const readerOver = arms => readerWith(tableFrom(arms));

const readerWith = table => {
  const read = value => {
    const { wire, fields } = armOf(table, value, rootAt('read'));
    return { wire, fields: Object.fromEntries(fields) };
  };
  const fieldOf = (value, name) => {
    const { wire, fields } = read(value);
    if (!Object.hasOwn(fields, name))
      throw new Error(`r0-wire: ${wire} has no field ${name}`);
    return fields[name];
  };
  return { read, nameOf: value => read(value).wire, fieldOf,
    typeOf: value => typeIn(table, value) };
};
