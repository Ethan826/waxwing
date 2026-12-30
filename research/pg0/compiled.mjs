// P-G0 Part B: the compiled check on the cases of grammar.mjs. It keeps
// one generated problem's site table, as probe.mjs does, and replaces its
// assumptions, atoms and requirements. The calls go to
// `substitutionOnly`, which is `checkSubstitution` on a candidate without
// holes, and to `openAtom`, which finds the requirements that the check
// passes over (§4).
// usage: node research/pg0/compiled.mjs   (counts per family)
//        node research/pg0/compiled.mjs FILE   (every answer, as JSON)
import { writeFileSync } from 'node:fs';
import { pathToFileURL } from 'node:url';
import { load } from '../../test/r0-generate-support.mjs';
import { stubsFrom } from '../../test/r0-stubs.mjs';
import { assumptions, candidates, families, types } from './grammar.mjs';

const Atom = await load('Domain.Recorded.Atom');
const Map = await load('Data.Map.Internal');
const Set = await load('Data.Set');
const { Tuple } = await load('Data.Tuple');
const { Right } = await load('Data.Either');
const { ordInt } = await load('Data.Ord');
const Refusal = await load('Domain.Verdict.Search');
const { substitutionOnly } =
  await load('Features.Check.Strategy.Substitution');
const { openAtom } = await load('Features.Check.Decide.Open');
const { recorded } = await stubsFrom(load);

// Declared in this order, so each type's number is its grammar.mjs id.
const generated = recorded.problem('type N = N(Int);'
  + ' type H = H(Int -> Int); type L(a) = L(a); type F(a) = F(a -> Int);'
  + ' type Z(a) = Z(a);'
  + ' fn f(p: { ...r }, q: { ...s }, o: { ...t }, w: a): Text ='
  + ' { let g = fn(y) => show(y); g(1) }; fn main(): Int = 0;', 'f');
const missing = 4;
// `withSpread` adds a flexible row to the site table; no source gives
// two today.
const extended = recorded.withSpread(recorded.withSpread(generated, 0), 1);
const flexRow = [0, 1].map(index => new Atom.FreshVar(
  generated.b[0].origin.atom.path, new Atom.Spread(index)));
const problem = { ...extended, flexRow, holders: { ...extended.holders,
  declared: Set.delete(ordInt)(missing)(extended.holders.declared) } };

const typeVariables = [...problem.rigidTy, ...problem.flexTy];
const [first, second, third] = problem.rigidRow;
const rowVariables = [first, second, ...flexRow, third];
if (typeVariables.length !== 3 || problem.rigidRow.length !== 3)
  throw new Error('the site table does not give p, x, y and r, s, w');
const labels = ['a', 'b'];
const bases = [Atom.IntBase.value, Atom.BoolBase.value,
  new Atom.DataBase(0), new Atom.DataBase(1)];

const termOf = type => ({
  base: () => new Atom.Base(bases[type.id]),
  variable: () => new Atom.TVar(typeVariables[type.id]),
  arrow: () => new Atom.Arrow(termOf(type.from), termOf(type.to)),
  app: () => new Atom.App(new Atom.DataHead(type.head),
    type.held.map(termOf)),
  record: () => new Atom.Record(type.fields.map(([label, held]) =>
    new Tuple(labels[label], termOf(held))),
  type.tails.map(tail => rowVariables[tail]))
})[type.kind]();
const terms = types.map(termOf);

const atomOf = atom => ({
  equal: () => new Atom.Equal(terms[atom.left], terms[atom.right]),
  lacks: () => new Atom.Lacks(rowVariables[atom.row], labels[atom.label]),
  disjoint: () => new Atom.Disjoint(rowVariables[atom.one],
    rowVariables[atom.other]),
  printable: () => new Atom.Printable(terms[atom.type]),
  comparable: () => new Atom.Comparable(terms[atom.type])
})[atom.kind]();
const isAsk = atom =>
  atom.kind === 'printable' || atom.kind === 'comparable';
const entry = (like, atom) => ({ ...like, value: atomOf(atom) });

const facts = assumptions.map(set =>
  set.map(atom => entry(problem.b[0], atom)));
const bound = (variables, images) => images.map(([id, image]) =>
  [variables[id], termOf(image)]);
const substitutions = candidates.map(candidate =>
  [...bound(typeVariables, candidate.types),
    ...bound(rowVariables, candidate.rows)]
    .reduce((made, [key, image]) =>
      Map.insert(Atom.ordVar)(key)(image)(made), Map.empty));

/** What an answer's number means, on both sides. */
export const answers = ['accepted', 'not generic', 'undefined', 'refused'];
/** The mark of a case with an open requirement, which has no answer. */
export const open = 'open';

const answerOf = result => {
  if (result instanceof Right) return 0;
  if (result.value0 instanceof Refusal.NotGeneric) return 1;
  return result.value0 instanceof Refusal.Undefined ? 2 : 3;
};

/** The compiled check's answer on one case, or `open`. */
export const run = ({ facts: set, chosen, atoms }) => {
  const asked = atoms.filter(isAsk);
  const posed = { ...problem, d: facts[set],
    b: atoms.filter(atom => !isAsk(atom))
      .map(atom => entry(problem.b[0], atom)),
    bq: asked.map(atom => entry(problem.bq[0], atom)) };
  if (asked.length > 0) {
    const isOpen = openAtom(posed);
    if (posed.bq.some(({ value }) => isOpen(value))) return open;
  }
  return answerOf(substitutionOnly(posed)(substitutions[chosen]));
};

/** Every family's answers, in the order of its cases. */
export const runAll = () => Object.fromEntries(
  Object.entries(families).map(([name, cases]) => [name, cases.map(run)]));

/** How many of a family's cases have each answer, and how many are open. */
export const sharesOf = found => [0, 1, 2, 3, open].map(answer =>
  found.filter(other => other === answer).length);

const main = path => {
  const found = runAll();
  if (path !== undefined) writeFileSync(path, JSON.stringify(found));
  else for (const [name, list] of Object.entries(found))
    console.log(name, list.length, sharesOf(list).join(' '));
};
if (import.meta.url === pathToFileURL(process.argv[1]).href)
  main(process.argv[2]);
