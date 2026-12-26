// H5f's two sides for a written type (docs/plans/2026-12-26-h5e-h5f-
// links.md, L4): the namings Generate.Marked reads it under, each with
// the variable `recordedWith`'s `forget` gives at the same place, and
// both results in canonical text.
import { stableStringify } from './r0-canonical.mjs';
import { decodeType } from './r0-canonical-decode.mjs';
import { load } from './r0-generate-support.mjs';
import { erase } from './r0-marked-erase.mjs';

const Atom = await load('Domain.Recorded.Atom');
const Origin = await load('Domain.Recorded.Origin');
const { recordedWith } = await load('Features.Check.Generate.Elab.Recorded');

/** The path every example hangs at. */
export const path = { root: Origin.InBody.value, steps: [] };
const rigid = variable => new Atom.RigidVar(variable);
const instance = variable =>
  new Atom.FreshVar(path, new Atom.Inst(variable));

/** Each naming: its name, its value, and the variable it gives. */
export const namingsAt = Marked => [
  ['Declared', Marked.Declared.value, rigid],
  ['AtUse', new Marked.AtUse(path), instance],
  ['InAnnotation', new Marked.InAnnotation(path, 0), rigid]
];

/** A marked type's erasure, as canonical text. */
export const canonicalType = marked => stableStringify(erase(marked));
/** The plain recorded form, its variables named by `variable`. */
export const fromRecorded = (type, variable) =>
  stableStringify(decodeType(recordedWith(variable)(type)));
