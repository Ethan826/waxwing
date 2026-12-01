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
export const none = [];

// One value's fields as [name, value] pairs, in declaration order.
export const fieldsOf = (names, value) =>
  names.map((name, index) => [name, value[`value${index}`]]);

const wirePattern = /^[A-Z][A-Za-z0-9]*$/;
const fieldPattern = /^[a-z][A-Za-z0-9]*$/;

const repeated = items => [...new Set(items.filter((item, index) =>
  items.indexOf(item) !== index))];

// Every way a table of arms (type to arms) breaks the wire's naming
// rules; [] holds. Wire names are unique within each type and field
// names within each arm (ruling 11); a wire name is capitalized and a
// field name lower camel case.
export const wireProblems = arms => Object.entries(arms)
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
