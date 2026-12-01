// Reading the named wire format's text (test/r0-wire.mjs; BACKLOG PIN001
// step 2), for the gates that test a recorded refusal or read fault by
// its wire name and named fields (test/r0-t2-honest-gate.mjs,
// test/r0-t2-gap-verdicts.mjs, test/r0-t2-activation-pin.mjs). Pure;
// a value that is not a string, text that is not JSON, or not one
// constructor, reads as null and matches nothing, and nothing here
// throws.
import { isDeepStrictEqual } from 'node:util';

const isObject = value => value !== null && typeof value === 'object'
  && !Array.isArray(value);

// A value as one constructor, `{ wire, fields }`, or null.
export const wireOfValue = value => {
  if (!isObject(value)) return null;
  const keys = Object.keys(value);
  return keys.length === 1 && isObject(value[keys[0]])
    ? { wire: keys[0], fields: value[keys[0]] } : null;
};

// A text as one constructor, or null. Only a string is text (ruling 6):
// anything else, an array holding a wire text included (`JSON.parse`
// would coerce it to that text), is null.
export const wireOf = text => {
  if (typeof text !== 'string') return null;
  try {
    return wireOfValue(JSON.parse(text));
  } catch {
    return null;
  }
};

// Whether `text` is the constructor `wire` holding exactly the fields
// `names`, in any order.
export const isWire = (text, wire, names) => {
  const found = wireOf(text);
  return found !== null && found.wire === wire && isDeepStrictEqual(
    Object.keys(found.fields).sort(), [...names].sort());
};
