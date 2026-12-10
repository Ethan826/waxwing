// The named fields of the wire arms (test/r0-wire*.mjs; BACKLOG PIN001
// step 2). An arm is [class, wire name, field names]: the wire name is
// set equal to the constructor's name in src today and kept when src
// renames it (owner ruling 2, 2026-11-30); the field names, lower camel
// case, name the constructor's fields in declaration order, chosen from
// the meaning its `data` declaration and comments give (ruling 1). A
// PureScript constructor of n fields holds them as `value0` ..
// `value(n-1)`; `armOf` (test/r0-wire-table.mjs) checks that a value
// holds exactly as many fields as its arm names, so a field added to a
// constructor fails loudly instead of being dropped.
import { inspect } from 'node:util';

export const none = [];

// One value's fields as [name, value] pairs, in declaration order.
export const fieldsOf = (names, value) =>
  names.map((name, index) => [name, value[`value${index}`]]);

const wirePattern = /^[A-Z][A-Za-z0-9]*$/;
const fieldPattern = /^[a-z][A-Za-z0-9]*$/;

const repeated = items => [...new Set(items.filter((item, index) =>
  items.indexOf(item) !== index))];

// A name that is not a string, as the error shows it, value included,
// through one renderer that never coerces (PIN003): `String` would print
// `['Just']` as `Just`, and JSON rewrites what it cannot hold (`[Infinity]`
// as `[null]`, a `toJSON` method's result in place of the object). Fixed
// options keep the text stable: one line, keys sorted, a fixed depth,
// and no custom inspection hook of the value's own.
const shownOptions = { depth: 4, sorted: true, breakLength: Infinity,
  compact: true, customInspect: false, getters: false };
const shown = value => `${typeof value} ${inspect(value, shownOptions)}`;

// Every slot of a list of field names, holes included: `filter` and
// `map` skip the hole of a sparse list (`['first', , 'third']`), which
// would then pass and reach `Object.fromEntries` unnamed (PIN003).
const slotsOf = names => Array.from({ length: names.length },
  (_, slot) => [slot, slot in names, names[slot]]);

// Every arm's wire name and field names that are not strings (PIN003):
// the checks below compare raw values and test them through `RegExp`,
// which coerces, so `null` beside `"null"`, or `['Just']`, would pass
// them, and `Object.fromEntries` would then write one key and drop a
// payload. Checked first; a table with any such name is refused alone.
const nonStrings = arms => Object.entries(arms)
  .flatMap(([type, list]) => list.flatMap(([, wire, names], index) => {
    const arm = `${type}/${typeof wire === 'string' ? wire : shown(wire)}`;
    return [
      ...(typeof wire === 'string' ? [] : [`${type}, arm ${index}: wire `
        + `name not a string (${shown(wire)})`]),
      ...(Array.isArray(names) ? slotsOf(names)
        .filter(([, held, name]) => !held || typeof name !== 'string')
        .map(([slot, held, name]) => held
          ? `${arm}: field name not a string (${shown(name)})`
          : `${arm}: field name not a string (slot ${slot} empty)`) : [])];
  }));

// Every way a table of arms (type to arms) breaks the wire's naming
// rules; [] holds. Every name is a string, checked before the rest
// (PIN003); wire names are unique within each type and field names
// within each arm (ruling 11); a wire name is capitalized and a field
// name lower camel case.
export const wireProblems = arms => {
  const typed = nonStrings(arms);
  return typed.length > 0 ? typed : spellingProblems(arms);
};

const spellingProblems = arms => Object.entries(arms)
  .flatMap(([type, list]) => [
    ...repeated(list.map(([, wire]) => wire))
      .map(wire => `${type}: wire name ${wire} twice`),
    ...list.flatMap(([, wire, names]) => [
      ...(wirePattern.test(wire) ? []
        : [`${type}: wire name ${wire} not capitalized`]),
      ...(Array.isArray(names) ? [
        ...repeated(names).map(name =>
          `${type}/${wire}: field ${name} twice`),
        ...names.filter(name => !fieldPattern.test(name))
          .map(name => `${type}/${wire}: field ${name} not lower camel`)]
        : [`${type}/${wire}: fields not a list`])])]);
