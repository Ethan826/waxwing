// The type of every requirement outside the open set (§3.2(a)) must be
// defined under the candidate (design §16.1; BACKLOG PG002). G0 refuses
// `Undefined` a `BQ` type that GroundRule judges `Holds` but that repeats
// a label, whether or not the type has an `app` node. The hand-built cases
// keep a real problem's flexible row variable, with `b` emptied so that
// only the requirement is judged; the last cases judge a generated problem
// whole.

const named = value => value.constructor.name;
const main = 'fn main(): Int = 0;';

export const definedness = async load => {
  const Atom = await load('Domain.Recorded.Atom');
  const Maps = await load('Data.Map.Internal');
  const { Tuple } = await load('Data.Tuple');
  const { stubsFrom } = await import('./r0-stubs.mjs');
  const { g0From } = await import('./r0-g0-support.mjs');
  const stubs = await stubsFrom(load);
  const g0 = await g0From(load, stubs);
  const int = new Atom.Base(Atom.IntBase.value);
  const record = (labels, tails = []) => new Atom.Record(
    labels.map(label => new Tuple(label, int)), tails);
  const twice = record(['x', 'x']);
  const answer = (problem, variable, image) => {
    const found = g0.check(problem, Maps.singleton(variable)(image));
    return named(found) === 'Right' ? 'Right' : named(found.value0);
  };

  const spliced = stubs.recorded.problem('type L(a) = N | C(a, L(a));'
    + ' fn idR(y: { x: Int, ...s }): { x: Int, ...s } = y;'
    + ` fn f(): Int = idR({ x: 1 }).x; ${main}`, 'f');
  const [row] = spliced.flexRow;
  const asking = value => ({ ...spliced, b: [],
    bq: [{ origin: spliced.b[0].origin, value }] });
  const open = record(['x'], [row]);
  const shapes = [
    ['applied', new Atom.Printable(new Atom.App(new Atom.DataHead(0),
      [open]))],
    ['plain', new Atom.Printable(open)],
    ['comparable', new Atom.Comparable(open)],
    ['nested', new Atom.Printable(new Atom.Record(
      [new Tuple('y', open)], []))]
  ];

  // The generated problem's one equation is `Int = Int`, so nothing but
  // the requirement mentions the variable.
  const unused = stubs.recorded.problem('fn f(): Int ='
    + ` { let g = fn(y) => show(y); 0 }; ${main}`, 'f');
  const shown = g0.atomVariable(unused.bq[0]);

  // Fails as printable and repeats a label: the judgement's refusal stands.
  const failing = new Atom.Printable(new Atom.Record([new Tuple('x',
    new Atom.Arrow(int, int))], [row]));

  const cases = [
    ['a failing type keeps its refusal', 'RequirementFails',
      answer(asking(failing), row, record(['x']))],
    ...shapes.flatMap(([name, value]) => [
      [`${name}, repeated`, 'Undefined',
        answer(asking(value), row, record(['x']))],
      [`${name}, control`, 'Right',
        answer(asking(value), row, record(['y']))]]),
    ['generated, repeated', 'Undefined', answer(unused, shown, twice)],
    ['generated, control', 'Right', answer(unused, shown, record(['x']))]
  ];
  const [{ value: only }] = unused.b;
  const ground = side => side instanceof Atom.Base
    && side.value0 instanceof Atom.IntBase;
  return { onlyInts: unused.b.length === 1 && ground(only.value0)
      && ground(only.value1),
    wrong: cases.filter(([, wanted, got]) => got !== wanted)
      .map(([name, , got]) => `${name}: ${got}`) };
};
