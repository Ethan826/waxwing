// H5f at each use (docs/plans/2026-12-26-h5e-h5f-links.md, L4): the
// marked signature generation records for a use (`effects.instances`)
// against its callee's written signature read plainly at that use's path,
// `recordedWith` with variable v as `FreshVar path (Inst v)`. A
// function's use is found by its `adm` entry, which names the callee. A
// constructor's or an operation's has none, so its instance must be the
// signature of some declared one: a use recorded as another callee with
// an equal signature is not seen. Takes a loader, so that a regression
// probe runs the same check on another build.
import { agrees } from './r0-links-agree.mjs';
import { shape } from './regression-r0-amin-support.mjs';

const key = JSON.stringify;

export const instancesFrom = async load => {
  const Atom = await load('Domain.Recorded.Atom');
  const { recordedWith } = await load('Features.Check.Generate.Elab.Recorded');
  const Lookup = await load('Features.Check.Generate.Lookup');
  const Maps = await load('Data.Map.Internal');
  const { unfoldableArray } = await load('Data.Unfoldable');

  const found = result => result.value0;
  const constructors = tables => tables.ctors.map((_, id) =>
    found(Lookup.ctorShape(tables)(id))).map(({ fields, owner }) =>
    ({ kind: 'ctor', parameters: fields, result: owner }));
  const operations = tables => tables.effects.flatMap((effect, id) =>
    effect.operations.map((_, at) =>
      ({ kind: 'operation',
        ...found(Lookup.operationShape(tables)(id)(at)) })));

  /** The uses whose instance is no callee's signature there, and how
   * many of each kind agree. */
  return ({ program, tables, fields }) => {
    const unnamed = [...constructors(tables), ...operations(tables)];
    const callees = new Map(fields.adm.filter(({ value }) =>
      value.callee instanceof Atom.CalleeFunction).map(entry =>
      [key(shape(entry.origin.atom.path)), entry.value.callee.value0]));
    const agreed = { function: 0, ctor: 0, operation: 0 };
    const wrong = [];
    for (const { value0: path, value1: instance }
      of Maps.toUnfoldable(unfoldableArray)(fields.effects.instances)) {
      const plain = recordedWith(variable =>
        new Atom.FreshVar(path, new Atom.Inst(variable)));
      const marked = [...instance.parameters, instance.result].map(shape);
      const matches = ({ parameters, result }) => {
        const types = [...parameters, result];
        return types.length === marked.length && types.every((type, at) =>
          agrees(marked[at], shape(plain(type))));
      };
      const place = key(shape(path));
      const candidates = callees.has(place)
        ? [{ kind: 'function', ...program.functions[callees.get(place)] }]
        : unnamed;
      // A function's written parameters hold their type under `ty`.
      const match = candidates.find(one => matches({ ...one,
        parameters: one.parameters.map(each => each.ty ?? each) }));
      if (match === undefined) wrong.push(place);
      else agreed[match.kind] += 1;
    }
    return { agreed, wrong };
  };
};
