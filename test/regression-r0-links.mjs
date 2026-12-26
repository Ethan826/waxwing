// Regression probes for the H5e and H5f checks (docs/plans/
// 2026-12-26-h5e-h5f-links.md), imported through
// test/regression-probes.mjs; rows in scripts/regression-r0-links.mjs.
// Each runs the corpus check's own comparison (test/r0-links-support.mjs)
// over the compiler under test, on one small program.
import { fail, passed, shape, toolkit } from './regression-r0-amin-support.mjs';
import { linksFrom } from './r0-links-support.mjs';

const twoRows = 'fn f(g: Unit -> Unit -> Unit with Console): Int = 0;\n'
  + 'fn main(): Int = 1;\n';
// The payload's element type is a hole. A payload that is itself a hole
// is refused (`Fail needs a concrete error family`).
const holedPayload = 'type L(a) = Nil | Cons(a, L(a));\n'
  + 'fn f(): Int = { let g = fn(x: Unit) => Fail.fail(Nil); 0 };\n'
  + 'fn main(): Int = f();\n';

// The Go today's program gives and the Go its changed form gives.
const compared = async (context, source, change) => {
  const { load } = await toolkit(context);
  const links = await linksFrom(load);
  const program = links.checkedOf(source);
  if (program === null) fail('the probe program does not check');
  const goOf = given => links.lowered(given).go
    ?? fail('the probe program does not lower');
  return goOf(program) === goOf(change(links, program));
};

const variablesIn = value => {
  if (value === null || typeof value !== 'object') return [];
  if ('RigidVar' in value || 'FreshVar' in value)
    return [JSON.stringify(value)];
  return Object.values(value).flatMap(variablesIn);
};

export const r0LinksProbes = {
  'r0-links-lowering-reads-row': async context => {
    if (!await compared(context, twoRows, (links, program) =>
      links.blanked(program).program))
      fail('blanking effect rows changed the Go');
    passed(context);
  },
  'r0-links-hole-default': async context => {
    if (!await compared(context, holedPayload, (links, program) =>
      links.settledProgram(links.blanked(program).program)))
      fail('settling the holes first changed the Go');
    passed(context);
  },
  // `0 -> { x: 1, ...2 }` at a use, marked and plain.
  'r0-links-renamed-variable': async context => {
    const { load, tablesOf } = await toolkit(context);
    const Marked = await load('Features.Check.Generate.Marked');
    const { recordedWith } =
      await load('Features.Check.Generate.Elab.Recorded');
    const Atom = await load('Domain.Recorded.Atom');
    const Origin = await load('Domain.Recorded.Origin');
    const Type = await load('Domain.Type');
    const { closedRow } = await load('Domain.Row');
    const { Tuple } = await load('Data.Tuple');
    const path = { root: Origin.InBody.value, steps: [] };
    const type = new Type.TFun(new Type.TVar(0), closedRow,
      new Type.TRecord({ fields: [new Tuple('x', new Type.TVar(1))],
        tails: [2] }));
    const marked = Marked.marked(tablesOf('fn main(): Unit = ();'))(
      new Marked.AtUse(path))(type);
    const plain = recordedWith(variable =>
      new Atom.FreshVar(path, new Atom.Inst(variable)))(type);
    const [left, right] = [marked.value0, plain].map(found =>
      variablesIn(shape(found)));
    if (right.length !== 3) fail('the plain type lost a variable');
    if (JSON.stringify(left) !== JSON.stringify(right))
      fail('the marked type names other variables than the plain one');
    passed(context);
  }
};
