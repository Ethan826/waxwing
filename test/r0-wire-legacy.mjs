// LEGACY: for comparisons against historical records only. PIN001 step 1's
// encoders (Waxwing-8), kept when step 2 (Waxwing-9) moved the three
// pins to the named wire format (test/r0-wire.mjs). They write the
// positional form the historical records hold:
// t2-annotation-row-before.json (test/r0-t2-annotation-repin.serial
// .test.mjs's contents check) and the pins as they stood before the
// re-pin (.build/legacy-check.mjs, .build/translate-check.mjs). No live
// pin reads them; a new comparison uses test/r0-wire.mjs.
// - `legacyEffectsEncoder(load)`: one effect-problem field as
//   `{ Name: [fields] }`, a Data.Map as [key, value] pairs;
//   `legacyEncoderFor(load)` the whole problem, its fields in
//   test/r0-effects-canonical.mjs's `effectFields` order;
// - `legacyDecisionText(load)`: a `decide` result as JSON,
//   `{ Name: [fields] }`, a Data.Map as its internal tree;
// - `legacyRefusalTextOf(load)`: a refusal or read fault as text,
//   `Name a (B c)`, any other argument as JSON with a nullary
//   constructor as `"Name"`.
// Records keep their own key order; undefined passes. Names are the
// arms' wire names, which equal the constructor names these records
// were written with.
import { effectFields, fieldsAre } from './r0-effects-canonical.mjs';
import { armOf, fail, indexedStep, mapReader, rootAt, step, tableOf,
  walkTypes } from './r0-wire-table.mjs';

const plainTypes = new Set(['string', 'number', 'boolean', 'undefined']);
const isPlain = value => value === null || plainTypes.has(typeof value);
const isRecord = value => typeof value === 'object'
  && value.constructor === Object;

// A value's arm with its fields by position, each with its path.
const positional = (table, value, at) => {
  const { wire, fields } = armOf(table, value, at);
  return { wire, fields: fields.map(([name, field], index) =>
    [field, indexedStep(at, wire, name, index)]) };
};

// The `{ Name: [fields] }` form of walks 1 and 2; `maps` reads a
// Data.Map as [key, value] pairs (walk 1), or is null (walk 2, whose
// table holds the tree's arms).
const nameForm = (table, maps) => {
  const render = (value, at) => {
    if (isPlain(value)) return value;
    if (typeof value !== 'object') fail(`a ${typeof value}`, at);
    if (Array.isArray(value))
      return value.map((item, index) => render(item, step(at, index)));
    if (isRecord(value))
      return Object.fromEntries(Object.keys(value).map(key =>
        [key, render(value[key], step(at, key))]));
    if (maps !== null && maps.isMap(value))
      return maps.pairsOf(value, at).map(([key, item], index) =>
        [render(key, step(step(at, index), 'key')),
          render(item, step(step(at, index), 'value'))]);
    const { wire, fields } = positional(table, value, at);
    return { [wire]: fields.map(([field, where]) => render(field, where)) };
  };
  return render;
};

// Walk 1: one effect-problem field, rooted at its name.
export const legacyEffectsEncoder = async load => {
  const render = nameForm(await tableOf(load, walkTypes.effects),
    await mapReader(load, indexedStep));
  return (value, name = 'effects') => render(value, rootAt(name));
};

// Walk 1 over a whole effect problem, as test/r0-effects-canonical.mjs
// wrote it before step 2.
export const legacyEncoderFor = async load => {
  const encode = await legacyEffectsEncoder(load);
  return effects => {
    fieldsAre(effects);
    return Object.fromEntries(effectFields.map(name =>
      [name, encode(effects[name], name)]));
  };
};

// Walk 2: a whole `decide` result as JSON text.
export const legacyDecisionText = async load => {
  const render = nameForm(await tableOf(load,
    [...walkTypes.decisions, 'Map tree']), null);
  return value => JSON.stringify(render(value, rootAt('decision')));
};

// Walk 3: a refusal or read fault as text.
export const legacyRefusalTextOf = async load => {
  const table = await tableOf(load, walkTypes.refusals);
  // JSON's form: a nullary constructor as its bare name.
  const tagged = (value, at) => {
    if (isPlain(value)) return value;
    if (typeof value !== 'object') fail(`a ${typeof value}`, at);
    if (Array.isArray(value))
      return value.map((item, index) => tagged(item, step(at, index)));
    if (isRecord(value))
      return Object.fromEntries(Object.keys(value).map(key =>
        [key, tagged(value[key], step(at, key))]));
    const { wire, fields } = positional(table, value, at);
    return fields.length === 0 ? wire : { [wire]: fields
      .map(([field, where]) => tagged(field, where)) };
  };
  const isData = value => value !== null && typeof value === 'object'
    && !Array.isArray(value) && !isRecord(value);
  // `Name arg …`, an argument that is data with fields in parentheses.
  const shown = (value, at, nested) => {
    if (!isData(value)) return JSON.stringify(tagged(value, at));
    const { wire, fields } = positional(table, value, at);
    if (fields.length === 0) return wire;
    const text = [wire, ...fields.map(([field, where]) =>
      shown(field, where, true))].join(' ');
    return nested ? `(${text})` : text;
  };
  return refusal => shown(refusal, rootAt('refusal'), false);
};
