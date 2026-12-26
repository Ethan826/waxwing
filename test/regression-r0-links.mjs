// Regression probes for the H5e and H5f checks (docs/plans/
// 2026-12-26-h5e-h5f-links.md), imported through
// test/regression-probes.mjs; rows in scripts/regression-r0-links.mjs.
// Each runs the corpus check's own comparison (test/r0-links-support.mjs)
// over the compiler under test, on one small program.
import { fail, passed, shape, toolkit } from './regression-r0-amin-support.mjs';
import { agrees } from './r0-links-agree.mjs';
import { instancesFrom } from './r0-links-instances.mjs';
import { linkProbes } from './r0-links-probes.mjs';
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
  'r0-links-record-slot': async context => {
    const { source } = linkProbes.find(({ origin }) =>
      origin === 'inline:links-record-slot');
    if (!await compared(context, source, (links, program) =>
      links.settledProgram(links.blanked(program).program)))
      fail('settling a record slot first changed the Go');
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
    if (!agrees(shape(marked.value0), shape(plain)))
      fail('the marked type names other variables than the plain one');
    passed(context);
  },
  // Two calls of one generic function: each recorded instance.
  'r0-links-call-path': async context => {
    const { load, fieldsOf, tablesOf } = await toolkit(context);
    const source = 'fn id(x: a): a = x;\nfn f(): Int = '
      + '{ let a = id(1); let b = id(true); 0 };\nfn main(): Int = f();\n';
    const { agreed, wrong } = (await instancesFrom(load))({
      program: (await linksFrom(load)).resolvedOf(source),
      tables: tablesOf(source), fields: fieldsOf(source, 'f') });
    if (wrong.length > 0)
      fail('a use\'s instance is not its callee\'s signature at that use');
    if (agreed.function !== 2) fail('the probe does not hold two uses');
    passed(context);
  }
};
