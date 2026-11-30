// Canonical form of a recorded effect problem (amin tranche 1, Task 1),
// kept apart from test/r0-canonical.mjs so the pinned problem encoding
// is untouched. Maps are arrays of [key, value] pairs, as `vars` and
// `types` are there; each field has one stable form. Each field is
// encoded by test/r0-wire.mjs `effectsEncoder` (PIN001 step 1): every
// constructor of the types that reach it has an explicit arm, matched by
// class and written `{ Name: [fields] }` as the generic walk it replaced
// wrote it, and any other constructor throws naming its path.
import { effectsEncoder } from './r0-wire.mjs';

const healthyLoad = name => import(`../output/${name}/index.js`);

const names = ['obligations', 'instances', 'annotations', 'nodes',
  'rigidMarks', 'effectRigids', 'arities', 'ambient', 'flexEff',
  'positions', 'signature', 'declarations'];

// The encoder over one build's modules (`load` gives a module by name).
// A constructor is recognized by that build's own classes, so a
// regression probe encodes a rebuilt copy's values with the copy's
// modules.
export const encoderFor = async load => {
  const encode = await effectsEncoder(load);
  return effects => {
    fieldsAre(effects);
    return Object.fromEntries(names.map(name =>
      [name, encode(effects[name], name)]));
  };
};

// The effect problem's fields are exactly the encoded `names`, so a field
// added to EffectProblem (Domain/Recorded/Effect.purs) fails loudly
// instead of leaving the pin blind to it.
const fieldsAre = effects => {
  const found = Object.keys(effects).sort();
  if (JSON.stringify(found) !== JSON.stringify([...names].sort()))
    throw new Error(`effect problem fields [${found}] are not the `
      + `encoded [${names}]`);
};

export const effectsOf = await encoderFor(healthyLoad);
